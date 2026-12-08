// End to end: a farmer's field visit. Ten flag leaves are shown to the
// camera as CameraX-like frames under changing light; the app's own checks
// (background isolate), automatic capture, review state and BRRI/DAE rule
// must give the right nitrogen decision. Plus the guide and help flows.
@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';

import 'package:dlcc/core/capture_coach.dart';
import 'package:dlcc/core/urea_advice.dart';
import 'package:dlcc/main.dart';
import 'package:dlcc/scan/frame_analyzer.dart';
import 'package:dlcc/state/app_state.dart';
import 'package:dlcc/ui/help_screen.dart';
import 'package:dlcc/ui/home_screen.dart';
import 'package:dlcc/ui/prep_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/scan_sim.dart';

final _field = FieldInfo(
  season: Season.boro,
  method: Method.transplanted, // limit 3.5
  plantingDate: DateTime.now().subtract(const Duration(days: 40)),
  areaDecimal: 66,
);

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({'locale': 'bn', 'field': jsonEncode(_field.toJson())});
  return AppState.load();
}

/// Light changes from plant to plant, as in a real field walk.
const _light = [
  Cond('auto exposure', autoExposure: true, noise: 3),
  Cond('darker', exposure: 0.71, noise: 3),
  Cond('brighter', exposure: 1.41, noise: 3),
  Cond('warm 3%', r: 1.03, b: 0.96, noise: 3),
  Cond('cool 3%', r: 0.97, b: 1.04, noise: 3),
];

/// Measures ten leaves of the given LCC values the way the camera screen
/// does, then finishes the session.
Future<(UreaAdvice, List<double>)> _visit(AppState s, FrameAnalyzer a, List<double> leaves) async {
  s.startSession();
  for (var i = 0; i < leaves.length; i++) {
    final c = _light[i % _light.length];
    final frames = [
      for (var k = 0; k < 3; k++) applyCond(leafScene(leaves[i], tilt: (i % 3 - 1) * 10.0), c, i * 7 + k)
    ];
    a.reset();
    final (e, _) = await capture(a, frames);
    expect(e, isA<LeafDone>(), reason: 'leaf ${i + 1} (LCC ${leaves[i]}, ${c.name}) was not taken: $e');
    final photo = await a.photo();
    expect(photo, isNotNull);
    s.setShot(s.nextSlot!, LeafShot.ok((e! as LeafDone).lcc, photo: photo));
  }
  expect(s.allTaken && s.allOk, isTrue);
  final read = List.of(s.currentReadings);
  return (s.finishSession(DateTime.now()), read);
}

void main() {
  setUp(() => HomeScreen.liveClock = false);

  group('field visit, camera to decision', () {
    late FrameAnalyzer a;
    setUpAll(() async => a = await FrameAnalyzer.start()); // the real background isolate
    tearDownAll(() => a.dispose());

    test('pale leaves on 7 of 10 plants: apply urea now, 18 kg for 66 decimal (Boro)', () async {
      final s = await _state();
      final leaves = [3.0, 3.0, 4.0, 2.5, 3.0, 4.0, 3.0, 2.5, 4.0, 3.0];
      final (advice, read) = await _visit(s, a, leaves);
      expect(read, leaves);
      expect(advice.status, AdviceStatus.applyUrea);
      expect(advice.belowCount, 7);
      expect(advice.ureaKg, closeTo(18, 0.01));
      expect(s.history.first.status, AdviceStatus.applyUrea);
    });

    test('dark green leaves: no urea, measure again later', () async {
      final s = await _state();
      final leaves = [4.0, 4.5, 4.0, 3.5, 4.0, 5.0, 4.5, 4.0, 3.5, 4.0];
      final (advice, read) = await _visit(s, a, leaves);
      expect(read, leaves);
      expect(advice.status, AdviceStatus.noUrea);
      expect(advice.belowCount, 0);
      expect(advice.ureaKg, 0);
    });

    test('the 6-of-10 rule: 5 pale leaves is no urea, 6 is urea', () async {
      final s = await _state();
      final five = [3.0, 3.0, 3.0, 3.0, 3.0, 4.0, 4.0, 4.0, 4.0, 4.0];
      expect((await _visit(s, a, five)).$1.status, AdviceStatus.noUrea);
      final six = [3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 4.0, 4.0, 4.0, 4.0];
      expect((await _visit(s, a, six)).$1.status, AdviceStatus.applyUrea);
    });
  });

  group('guide and help', () {
    Future<void> pump(WidgetTester tester, Widget home) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(NfLccApp(state: await _state(), home: home));
      await tester.pumpAndSettle();
    }

    testWidgets('home "start" opens the guide when it is time to measure (was: nothing happened)', (tester) async {
      await pump(tester, const HomeScreen());
      await tester.tap(find.text('শুরু করুন'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('ধাপ ১ / ৫'), findsOneWidget);
    });

    testWidgets('home "start" explains when it is too early to measure', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final young =
          FieldInfo(season: Season.boro, method: Method.transplanted, plantingDate: DateTime.now(), areaDecimal: 33);
      SharedPreferences.setMockInitialValues({'locale': 'bn', 'field': jsonEncode(young.toJson())});
      await tester.pumpWidget(NfLccApp(state: await AppState.load(), home: const HomeScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('শুরু করুন'));
      await tester.pumpAndSettle();
      expect(find.text('এখনো মাপার সময় হয়নি'), findsOneWidget);
    });

    testWidgets('the guide walks through five steps and ends with the camera button', (tester) async {
      await pump(tester, const PrepScreen());
      expect(find.text('ধাপ ১ / ৫'), findsOneWidget);
      expect(find.text('বাদ দিন'), findsOneWidget);
      for (var i = 2; i <= 5; i++) {
        await tester.tap(find.text('পরের ধাপ'));
        await tester.pumpAndSettle();
      }
      expect(find.text('ধাপ ৫ / ৫'), findsOneWidget);
      expect(find.text('মাপা শুরু করুন'), findsOneWidget);
      // Steps can be picked directly.
      await tester.tap(find.text('ছায়া'));
      await tester.pumpAndSettle();
      expect(find.text('ধাপ ২ / ৫'), findsOneWidget);
    });

    testWidgets('help opens the guide to read, without skip or camera', (tester) async {
      await pump(tester, const HelpScreen());
      expect(find.text('পাতার রং চার্ট (LCC)'), findsOneWidget);
      await tester.tap(find.text('ধাপে ধাপে দেখুন'));
      await tester.pumpAndSettle();
      expect(find.text('বাদ দিন'), findsNothing);
      for (var i = 2; i <= 5; i++) {
        await tester.tap(find.text('পরের ধাপ'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('ঠিক আছে'));
      await tester.pumpAndSettle();
      expect(find.text('পাতার রং চার্ট (LCC)'), findsOneWidget); // back on help
    });
  });
}
