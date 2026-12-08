import 'dart:convert';
import 'dart:typed_data';

import 'package:dlcc/core/capture_coach.dart';
import 'package:dlcc/core/color.dart';
import 'package:dlcc/core/frame_quality.dart';
import 'package:dlcc/core/lcc_presets.dart';
import 'package:dlcc/core/leaf_color.dart';
import 'package:dlcc/core/urea_advice.dart';
import 'package:dlcc/main.dart';
import 'package:dlcc/scan/frame_analyzer.dart';
import 'package:dlcc/scan/frame_data.dart';
import 'package:dlcc/scan/guide_mapping.dart';
import 'package:dlcc/state/app_state.dart';
import 'package:dlcc/ui/home_screen.dart';
import 'package:dlcc/ui/scan_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A BGRA camera frame of [w] x [h] filled by [rgb] (x, y) -> [r, g, b].
FrameData bgraFrame(int w, int h, List<int> Function(int x, int y) rgb) {
  final b = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final c = rgb(x, y), i = (y * w + x) * 4;
      b[i] = c[2];
      b[i + 1] = c[1];
      b[i + 2] = c[0];
      b[i + 3] = 255;
    }
  }
  return FrameData(w, h, FrameFormat.bgra8888, [PlaneData(b, w * 4, 4)]);
}

/// Leaf of LCC [value] filling the frame, with vein texture unless [flat].
FrameData leafFrame(double value, {bool flat = false, int brighten = 0}) {
  final leaf = labToSrgb8(lccLevels.firstWhere((l) => l.value == value).lab);
  return bgraFrame(160, 120, (x, y) {
    final vein = flat ? 0 : (x % 4 == 0 ? 6 : (x % 4 == 2 ? -6 : 0));
    return [for (final c in leaf) (c + vein + brighten).clamp(0, 255)];
  });
}

AnalysisJob job(FrameData f) {
  final all = Roi(0, 0, f.width, f.height);
  return AnalysisJob(f, all, Roi.center(f.width, f.height, fw: 0.5, fh: 0.5), 90);
}

FrameQuality q(Check c, {double? lcc, double motion = 0}) => FrameQuality(c, lcc, 50, motion, 0.9, const []);

void main() {
  group('frame data', () {
    test('BGRA converts to RGB exactly; YUV grey stays grey', () {
      final f = bgraFrame(8, 8, (x, y) => [10, 120, 200]);
      final rgb = frameToRgb(f, step: 2);
      expect(rgb.width, 4);
      expect(rgb.data.sublist(0, 3), [10, 120, 200]);

      final y = Uint8List(8 * 8)..fillRange(0, 64, 90);
      final uv = Uint8List(4 * 4)..fillRange(0, 16, 128);
      final yuv = FrameData(8, 8, FrameFormat.yuv420, [PlaneData(y, 8), PlaneData(uv, 4), PlaneData(uv, 4)]);
      expect(frameToRgb(yuv, step: 2).data.sublist(0, 3), [90, 90, 90]);
      expect(lumaCrop(yuv, const Roi(0, 0, 8, 8), step: 2).data.every((v) => v == 90), isTrue);
    });
  });

  group('guide mapping', () {
    // A 720 x 480 sensor turned 90 degrees, shown on a 360 x 780 screen
    // (cover: the preview is cropped left and right).
    test('the centred guide lands in the middle of the frame', () {
      const view = Size(360, 780);
      final guide = Rect.fromCenter(center: const Offset(180, 390), width: 100, height: 180);
      final r = guideToFrame(guide, view, 720, 480, 90);
      final s = 780 / 720; // cover scale
      expect((r.x + r.w / 2 - 360).abs(), lessThan(2));
      expect((r.y + r.h / 2 - 240).abs(), lessThan(2));
      // Turned: screen height runs along the sensor's width.
      expect((r.w - 180 / s).abs(), lessThan(2));
      expect((r.h - 100 / s).abs(), lessThan(2));
    });

    test('top of the screen is the start of the sensor rows at 90, the end at 270', () {
      const view = Size(360, 780);
      const top = Rect.fromLTWH(130, 20, 100, 60);
      expect(guideToFrame(top, view, 720, 480, 90).x, lessThan(100));
      expect(guideToFrame(top, view, 720, 480, 270).x, greaterThan(600));
    });

    test('grow and scale stay inside the frame', () {
      final g = growRoi(const Roi(0, 0, 100, 100), 1.5, 120, 120);
      expect((g.x, g.y, g.w, g.h), (0, 0, 120, 120));
      final s = scaleRoi(const Roi(10, 20, 30, 40), 2);
      expect((s.x, s.y, s.w, s.h), (5, 10, 15, 20));
    });
  });

  group('frame checks', () {
    test('sharpness: texture is sharp, flat is not', () {
      final flat = LumaImage(20, 20, Uint8List(400)..fillRange(0, 400, 100));
      final checks = LumaImage(20, 20, Uint8List.fromList([for (var i = 0; i < 400; i++) (i + i ~/ 20) % 2 * 200]));
      expect(sharpness(flat), 0);
      expect(sharpness(checks), greaterThan(ScanTuning.blurMin));
    });

    test('motion: same picture 0, changed picture above the limit', () {
      final a = LumaImage(24, 24, Uint8List(576)..fillRange(0, 576, 80));
      final b = LumaImage(24, 24, Uint8List(576)..fillRange(0, 288, 160)..fillRange(288, 576, 80));
      expect(gridMotion(lumaGrid(a), lumaGrid(a)), 0);
      expect(gridMotion(lumaGrid(a), lumaGrid(b)), greaterThan(ScanTuning.moveMax));
    });

    test('a textured leaf reads its LCC; a flat one is blurred; soil has no leaf', () async {
      final a = FrameAnalyzer.inline();
      final good = await a.analyze(job(leafFrame(3.5)));
      expect(good!.check, Check.ok);
      expect(good.lcc, 3.5);

      a.reset();
      expect((await a.analyze(job(leafFrame(3.5, flat: true))))!.check, Check.blurry);

      a.reset();
      final soil = bgraFrame(160, 120, (x, y) => [120, 95, 70 + x % 3 * 20]);
      expect((await a.analyze(job(soil)))!.check, Check.noLeaf);
    });

    test('a big change between frames is movement', () async {
      final a = FrameAnalyzer.inline();
      await a.analyze(job(leafFrame(3.5)));
      final q = await a.analyze(job(leafFrame(3.5, brighten: 40)));
      expect(q!.check, isNot(Check.ok));
      expect(q.motion, greaterThan(ScanTuning.moveMax));
    });

    test('the photo is an upright BMP of the guide frame', () async {
      final a = FrameAnalyzer.inline();
      await a.analyze(job(leafFrame(3.0)));
      final bmp = await a.photo();
      expect(ascii.decode(bmp!.sublist(0, 2)), 'BM');
      final bd = ByteData.sublistView(bmp);
      expect(bd.getInt32(22, Endian.little), greaterThan(bd.getInt32(18, Endian.little))); // portrait
    });

    test('NV21 (one plane, V/U interleaved) converts like YUV', () {
      const w = 8, h = 8;
      final b = Uint8List(w * h * 3 ~/ 2);
      for (var i = 0; i < w * h; i++) {
        b[i] = 100;
      }
      for (var i = w * h; i < b.length; i += 2) {
        b[i] = 160; // V: more red
        b[i + 1] = 128; // U
      }
      final rgb = frameToRgb(FrameData(w, h, FrameFormat.nv21, [PlaneData(b, w)]), step: 2);
      expect(rgb.data[0], greaterThan(rgb.data[1])); // red above green
      expect(rgb.data[0], greaterThan(140));
    });

    test('the background checks survive a bad frame and keep answering', () async {
      final a = await FrameAnalyzer.start();
      addTearDown(a.dispose);
      final f = leafFrame(3.5);
      final bad = AnalysisJob(f, Roi(0, 0, f.width * 4, f.height * 4), Roi(0, 0, 10, 10), 90);
      await expectLater(a.analyze(bad), throwsA(isA<AnalysisError>()));
      final r = await a.analyze(job(leafFrame(3.5)));
      expect(r!.check, isNot(Check.noLeaf));
    });

    test('the background isolate gives the same answer', () async {
      final a = await FrameAnalyzer.start();
      addTearDown(a.dispose);
      final r = await a.analyze(job(leafFrame(4.0)));
      expect(r!.check, Check.ok);
      expect(r.lcc, 4.0);
      expect(await a.photo(), isNotNull);
    });
  });

  group('automatic capture', () {
    final t0 = DateTime(2026, 12, 8, 9);
    DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

    test('takes the leaf after it is steady, then waits for the next plant', () {
      final c = CaptureCoach();
      CoachEvent? e;
      var ms = 0;
      for (; ms <= 700; ms += 100) {
        e = c.onFrame(q(Check.ok, lcc: 3.5), at(ms));
      }
      expect(c.phase, CoachPhase.capturing);
      expect(e, isNull);
      for (final v in [3.5, 3.0, 3.5, 3.5, 4.0]) {
        e = c.onFrame(q(Check.ok, lcc: v), at(ms += 100));
      }
      expect(e, isA<LeafDone>().having((d) => d.lcc, 'lcc', 3.5));
      expect(c.waitingForNextLeaf, isTrue);

      // Same leaf still in view: nothing more is taken.
      for (var i = 0; i < 20; i++) {
        expect(c.onFrame(q(Check.ok, lcc: 3.5), at(ms += 100)), isNull);
      }
      expect(c.phase, CoachPhase.aiming);

      // Leaf leaves the frame: ready for the next one.
      c.onFrame(q(Check.noLeaf), at(ms += 100));
      expect(c.waitingForNextLeaf, isFalse);
    });

    test('a bad frame while aiming starts the steady wait again', () {
      final c = CaptureCoach();
      c.onFrame(q(Check.ok, lcc: 3.0), at(0));
      c.onFrame(q(Check.ok, lcc: 3.0), at(500));
      c.onFrame(q(Check.glare), at(600));
      c.onFrame(q(Check.ok, lcc: 3.0), at(700));
      expect(c.phase, CoachPhase.aiming);
      c.onFrame(q(Check.ok, lcc: 3.0), at(1400));
      expect(c.phase, CoachPhase.capturing);
    });

    test('an automatic burst spoiled by glare goes back to aiming without marking', () {
      final c = CaptureCoach();
      c.onFrame(q(Check.ok, lcc: 3.0), at(0));
      c.onFrame(q(Check.ok, lcc: 3.0), at(700));
      CoachEvent? e;
      for (var i = 0; i < 4; i++) {
        e = c.onFrame(q(Check.glare), at(800 + i * 100));
      }
      expect(e, isNull);
      expect(c.phase, CoachPhase.aiming);
    });

    test('a colour that never matches the chart is marked for a retake', () {
      final c = CaptureCoach();
      c.onFrame(q(Check.colourFar), at(0));
      c.onFrame(q(Check.colourFar), at(700));
      CoachEvent? e;
      for (var i = 0; i < 4; i++) {
        e = c.onFrame(q(Check.colourFar), at(800 + i * 100));
      }
      expect(e, isA<LeafFailed>().having((f) => f.why, 'why', Check.colourFar));
    });

    test('the button: blurred frames mark the leaf, no leaf does not', () {
      final c = CaptureCoach()..startManual();
      CoachEvent? e;
      for (var i = 0; i < 4; i++) {
        e = c.onFrame(q(Check.blurry), at(i * 100));
      }
      expect(e, isA<LeafFailed>().having((f) => f.why, 'why', Check.blurry));

      c
        ..reset()
        ..startManual();
      for (var i = 0; i < 4; i++) {
        e = c.onFrame(q(Check.noLeaf), at(i * 100));
      }
      expect(e, isA<NoLeafToTake>());
      expect(c.waitingForNextLeaf, isFalse);
    });

    test('messages wait a moment before changing (no flicker)', () {
      final c = CaptureCoach();
      c.onFrame(q(Check.ok, lcc: 3.0), at(0));
      expect(c.shown, Check.ok);
      c.onFrame(q(Check.glare), at(100));
      expect(c.shown, Check.ok);
      c.onFrame(q(Check.glare), at(600));
      expect(c.shown, Check.glare);
    });
  });

  group('camera screen', () {
    setUp(() => HomeScreen.liveClock = false);

    Future<AppState> state() async {
      SharedPreferences.setMockInitialValues({
        'locale': 'bn',
        'field': jsonEncode(FieldInfo(
          season: Season.aman,
          method: Method.transplanted,
          plantingDate: DateTime.now().subtract(const Duration(days: 30)),
          areaDecimal: 33,
        ).toJson()),
      });
      return AppState.load();
    }

    Future<void> pump(WidgetTester tester, AppState s, {Check check = Check.ok}) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(NfLccApp(
        state: s,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ScanScreen(previewOverride: const ColoredBox(color: Colors.green), checkOverride: check))),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the count, the live check and the ten leaves', (tester) async {
      final s = await state();
      s.startSession();
      for (final v in [3.0, 3.5, 3.0]) {
        s.addReading(v);
      }
      await pump(tester, s, check: Check.glare);
      expect(find.text('৩'), findsWidgets);
      expect(find.text('আলো বেশি'), findsOneWidget);
      expect(find.text('ঝলক'), findsOneWidget);
      expect(find.text('৩.৫'), findsOneWidget); // leaf 2 in the panel
      expect(find.text('ছবি তুলুন'), findsOneWidget);
    });

    testWidgets('closing after some leaves asks first and then clears them', (tester) async {
      final s = await state();
      s.startSession();
      s.addReading(3.0);
      await pump(tester, s);
      await tester.tap(find.byTooltip('বন্ধ করুন'));
      await tester.pumpAndSettle();
      expect(find.text('মাপা বন্ধ করবেন?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'বন্ধ করুন'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      expect(s.takenCount, 0);
    });

    testWidgets('the guide button shows the tips', (tester) async {
      final s = await state();
      s.startSession();
      await pump(tester, s);
      await tester.tap(find.byTooltip('নির্দেশনা'));
      await tester.pumpAndSettle();
      expect(find.text('মাপার আগে'), findsOneWidget);
    });
  });
}
