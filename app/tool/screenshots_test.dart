// Renders every app screen to PNG with the real fonts, for design review.
//
//   flutter test tool/screenshots_test.dart --dart-define=OUT=../docs/screens
//
// Not part of the normal test run (lives outside test/).
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dlcc/core/frame_quality.dart';
import 'package:dlcc/core/leaf_color.dart';
import 'package:dlcc/core/urea_advice.dart';
import 'package:dlcc/main.dart';
import 'package:dlcc/scan/leaf_photo.dart';
import 'package:dlcc/state/app_state.dart';
import 'package:dlcc/ui/field_setup_screen.dart';
import 'package:dlcc/ui/help_screen.dart';
import 'package:dlcc/ui/history_screen.dart';
import 'package:dlcc/ui/report.dart';
import 'package:dlcc/ui/home_screen.dart';
import 'package:dlcc/ui/prep_screen.dart';
import 'package:dlcc/ui/result_screen.dart';
import 'package:dlcc/ui/review_screen.dart';
import 'package:dlcc/ui/scan_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const outDir = String.fromEnvironment('OUT', defaultValue: 'build/screens');
final today = DateTime.now();

Future<void> loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final l = FontLoader(family);
    for (final a in assets) {
      l.addFont(rootBundle.load(a));
    }
    await l.load();
  }

  await load('Kalpurush', ['assets/fonts/kalpurush.ttf']);
  await load('Lato', ['assets/fonts/Lato-Regular.ttf', 'assets/fonts/Lato-Bold.ttf']);
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? 'D:/tools/flutter';
  final icons = File('$sdk/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  final l = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
  await l.load();
}

Map<String, Object> prefs({required String locale, bool withData = true}) {
  if (!withData) return {'locale': locale};
  final field = sampleField();
  return {
    'locale': locale,
    'field': jsonEncode(field.toJson()),
    'history': jsonEncode([for (final x in sampleSessions()) x.toJson()]),
  };
}

FieldInfo sampleField() => FieldInfo(
      season: Season.boro,
      method: Method.transplanted,
      plantingDate: today.subtract(const Duration(days: 38)),
      areaDecimal: 66,
      name: 'পুকুরপাড়ের জমি',
      variety: 'ব্রি ধান ৮৯',
    );

/// Five readings like the design, newest first.
List<Session> sampleSessions() {
  Session s(int daysAgo, List<double> r, AdviceStatus st, double kg) =>
      Session(today.subtract(Duration(days: daysAgo)), r, st, kg, today.add(Duration(days: 10 - daysAgo)));
  return [
    s(0, const [3.0, 3.0, 3.5, 3.0, 4.0, 3.0, 3.5, 3.0, 3.0, 3.0], AdviceStatus.applyUrea, 18),
    s(10, const [4.0, 3.5, 4.0, 3.5, 4.0, 4.5, 3.5, 4.0, 3.0, 4.0], AdviceStatus.noUrea, 0),
    s(17, const [3.5, 3.5, 4.0, 3.5, 3.5, 4.0, 3.0, 3.5, 3.5, 4.0], AdviceStatus.noUrea, 0),
    s(27, const [3.0, 3.5, 3.0, 3.0, 3.5, 3.5, 3.0, 2.5, 3.5, 3.5], AdviceStatus.noUrea, 0),
    s(37, const [3.0, 2.5, 3.0, 3.0, 3.0, 3.0, 2.5, 3.0, 3.0, 3.0], AdviceStatus.applyUrea, 18),
  ];
}

/// Stand-in leaf photo: a sensor frame with a vertical leaf band of the
/// colour of [lcc], turned upright like a real capture.
Uint8List fakeLeafPhoto(double lcc, int seed) {
  const w = 360, h = 240;
  final rnd = math.Random(seed);
  final t = ((lcc - 2) / 3).clamp(0.0, 1.0);
  int mix(int a, int b) => (a + (b - a) * t).round();
  final leaf = [mix(150, 35), mix(172, 72), mix(62, 26)];
  final data = Uint8List(w * h * 3);
  final tilt = rnd.nextDouble() * 0.3 - 0.15;
  for (var y = 0; y < h; y++) {
    final centre = w / 2 + (y - h / 2) * tilt + rnd.nextInt(3);
    final half = 26 + 6 * math.sin(y / h * math.pi);
    for (var x = 0; x < w; x++) {
      final d = (x - centre).abs();
      final n = rnd.nextInt(14) - 7;
      final o = (y * w + x) * 3;
      if (d < half) {
        final shade = d < 2 ? 18 : (-(d / half) * 14).round(); // midrib, darker edges
        for (var c = 0; c < 3; c++) {
          data[o + c] = (leaf[c] + shade + n).clamp(0, 255);
        }
      } else {
        final soil = [30 + n, 48 + n + (x % 23 < 3 ? 12 : 0), 24 + n];
        for (var c = 0; c < 3; c++) {
          data[o + c] = soil[c].clamp(0, 255);
        }
      }
    }
  }
  return leafPhotoBmp(RgbImage(w, h, data), sensorOrientation: 90);
}

void reviewShots(AppState s, {bool withFailure = true}) {
  const values = [3.0, 3.5, 3.0, 4.0, 3.0, 2.5, 3.0, 3.5, 3.5, 3.0];
  s.startSession();
  for (var i = 0; i < values.length; i++) {
    s.setShot(
        i,
        withFailure && i == 7
            ? const LeafShot.failed(LeafProblem.glare)
            : LeafShot.ok(values[i], photo: fakeLeafPhoto(values[i], i)));
  }
}

Future<void> shoot(WidgetTester tester, String name, Widget Function(AppState) screen,
    {String locale = 'bn', bool withData = true, void Function(AppState)? prepare, Future<void> Function()? act}) async {
  SharedPreferences.setMockInitialValues(prefs(locale: locale, withData: withData));
  final state = await AppState.load();
  prepare?.call(state);
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: key, child: NfLccApp(state: state, home: screen(state))));
  await tester.pumpAndSettle();
  if (act != null) {
    await act();
    await tester.pumpAndSettle();
  }
  // Decode in-memory photos (review screen) before the capture.
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final f = File('$outDir/$name.png')..createSync(recursive: true);
    f.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Stand-in for the live camera: a rice field with one leaf held upright
/// through the middle, like the design photo.
Widget leafPreview({bool bright = false}) => CustomPaint(painter: _FieldPainter(bright), size: Size.infinite);

class _FieldPainter extends CustomPainter {
  final bool bright;
  _FieldPainter(this.bright);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3B5A2A), Color(0xFF22381C), Color(0xFF1A2B16)],
        ).createShader(Offset.zero & size),
    );
    // Background leaves, leaning both ways.
    final rnd = math.Random(7);
    for (var i = 0; i < 70; i++) {
      final x = rnd.nextDouble() * w, y = h * (0.2 + rnd.nextDouble() * 0.9);
      final len = h * (0.25 + rnd.nextDouble() * 0.35), lean = (rnd.nextDouble() - 0.5) * w * 0.5;
      final g = 70 + rnd.nextInt(70);
      _leaf(canvas, Offset(x, y), Offset(x + lean, y - len), 5 + rnd.nextDouble() * 5,
          Color.fromARGB(255, (g * 0.55).round(), g, (g * 0.3).round()));
    }
    // The measured leaf, upright through the guide frame.
    _leaf(canvas, Offset(w * 0.52, h * 1.02), Offset(w * 0.47, h * 0.08), w * 0.075,
        bright ? const Color(0xFF8FAF3A) : const Color(0xFF5E7E24), midrib: true);
    if (bright) {
      // Sun glare on the leaf.
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.5, h * 0.36), width: w * 0.26, height: h * 0.18),
        Paint()
          ..shader = const RadialGradient(colors: [Color(0xF2FFFFFA), Color(0x8CFFFDF0), Color(0x00FFFDF0)], stops: [0, 0.45, 1])
              .createShader(Rect.fromCenter(center: Offset(w * 0.5, h * 0.36), width: w * 0.26, height: h * 0.18)),
      );
    }
  }

  void _leaf(Canvas c, Offset base, Offset tip, double width, Color color, {bool midrib = false}) {
    final d = tip - base, n = Offset(-d.dy, d.dx) / d.distance;
    final path = Path()
      ..moveTo(base.dx - n.dx * width / 2, base.dy - n.dy * width / 2)
      ..quadraticBezierTo(base.dx + d.dx * 0.6 - n.dx * width * 0.6, base.dy + d.dy * 0.6 - n.dy * width * 0.6, tip.dx, tip.dy)
      ..quadraticBezierTo(base.dx + d.dx * 0.6 + n.dx * width * 0.6, base.dy + d.dy * 0.6 + n.dy * width * 0.6,
          base.dx + n.dx * width / 2, base.dy + n.dy * width / 2)
      ..close();
    c.drawPath(path, Paint()..color = color);
    if (midrib) {
      c.drawLine(base, tip, Paint()
        ..color = Color.lerp(color, Colors.white, 0.25)!
        ..strokeWidth = 1.5);
    }
  }

  @override
  bool shouldRepaint(_FieldPainter old) => old.bright != bright;
}

void main() {
  setUpAll(() async {
    HomeScreen.liveClock = false;
    await loadFonts();
  });

  setUp(() {
    final v = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    v.physicalSize = const Size(1080, 2340);
    v.devicePixelRatio = 3; // 360 x 780 logical, a common Android phone
    v.padding = const FakeViewPadding(top: 72, bottom: 48); // 24dp status bar, 16dp gesture bar
    v.viewPadding = const FakeViewPadding(top: 72, bottom: 48);
  });

  final apply = advise(
    FieldInfo(
        season: Season.boro,
        method: Method.transplanted,
        plantingDate: today.subtract(const Duration(days: 38)),
        areaDecimal: 66),
    const [3.0, 3.0, 3.5, 3.0, 4.0, 3.0, 3.5, 3.0, 4.0, 3.0],
    today,
  );

  testWidgets('screens', (tester) async {
    await shoot(tester, '01_home_first_run', (_) => const HomeScreen(), withData: false);
    await shoot(tester, '02_home', (_) => const HomeScreen());
    await shoot(tester, '03_home_english', (_) => const HomeScreen(), locale: 'en');
    await shoot(tester, '04_field_setup', (_) => const FieldSetupScreen());
    for (var i = 0; i < 5; i++) {
      await shoot(tester, '05_prep_${i + 1}', (_) => const PrepScreen(), act: () async {
        for (var k = 0; k < i; k++) {
          await tester.tap(find.text('পরের ধাপ'));
          await tester.pumpAndSettle();
        }
      });
    }
    await shoot(tester, '05_prep_english', (_) => const PrepScreen(), locale: 'en');
    await shoot(
      tester,
      '06_scan',
      (_) => ScanScreen(previewOverride: leafPreview(), checkOverride: Check.ok, progressOverride: 0.35),
      prepare: (s) => [3.0, 3.5, 3.0].forEach(s.addReading),
    );
    await shoot(
      tester,
      '07_scan_rescan',
      (_) => ScanScreen(previewOverride: leafPreview(bright: true), checkOverride: Check.glare),
      prepare: (s) => [3.0, 3.5, 3.0].forEach(s.addReading),
    );
    await shoot(
      tester,
      '07_scan_english',
      (_) => ScanScreen(previewOverride: leafPreview(), checkOverride: Check.ok, progressOverride: 0.7),
      prepare: (s) => [3.0, 3.5, 3.0].forEach(s.addReading),
      locale: 'en',
    );
    await shoot(tester, '07_review', (_) => const ReviewScreen(), prepare: reviewShots);
    await shoot(tester, '07_review_done', (_) => const ReviewScreen(),
        prepare: (s) => reviewShots(s, withFailure: false));
    await shoot(tester, '07_review_english', (_) => const ReviewScreen(), prepare: reviewShots, locale: 'en');
    await shoot(tester, '08_result_urea', (_) => ResultScreen(advice: apply));
    await shoot(
      tester,
      '08_result_ok',
      (_) => ResultScreen(
        advice: UreaAdvice(AdviceStatus.noUrea, 0, 2, 3.5, today.add(const Duration(days: 5)), 38),
        readings: const [4.0, 4.0, 3.0, 4.0, 3.5, 4.0, 3.0, 4.5, 4.0, 3.5],
        date: today,
      ),
    );
    await shoot(
      tester,
      '09_result_too_early',
      (_) => ResultScreen(
          advice: UreaAdvice(AdviceStatus.tooEarly, 0, 0, 3.5, today.add(const Duration(days: 6)), 15)),
    );
    await shoot(tester, '10_history', (_) => const HistoryScreen());
    await shoot(tester, '11_help', (_) => const HelpScreen());
    await shoot(tester, '11_help_english', (_) => const HelpScreen(), locale: 'en');
    await shoot(tester, '12_result_english', (_) => ResultScreen(advice: apply), locale: 'en');
    await shoot(tester, '13_history_english', (_) => const HistoryScreen(), locale: 'en');
    await shoot(tester, '14_history_empty', (_) => const HistoryScreen(), withData: false);

    // PDF report pages, as images.
    for (final locale in const ['bn', 'en']) {
      await tester.runAsync(() async {
        final pages = await renderReportPages(
            locale: Locale(locale), field: sampleField(), sessions: sampleSessions(), now: today);
        for (var i = 0; i < pages.length; i++) {
          File('$outDir/15_report_${locale}_p${i + 1}.png').writeAsBytesSync(pages[i]);
        }
      });
    }
  });
}
