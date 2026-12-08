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
    {String locale = 'bn', bool withData = true, void Function(AppState)? prepare}) async {
  SharedPreferences.setMockInitialValues(prefs(locale: locale, withData: withData));
  final state = await AppState.load();
  prepare?.call(state);
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: key, child: NfLccApp(state: state, home: screen(state))));
  await tester.pumpAndSettle();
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

Widget leafPreview() {
  // Stand-in for the live camera: green leaf band across a darker field.
  return const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF243B1E), Color(0xFF243B1E), Color(0xFF5E7A22), Color(0xFF6A8726),
          Color(0xFF5E7A22), Color(0xFF2B4422), Color(0xFF2B4422)],
        stops: [0, 0.38, 0.40, 0.5, 0.60, 0.62, 1],
      ),
    ),
  );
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
    await shoot(tester, '05_prep', (_) => const PrepScreen());
    await shoot(
      tester,
      '06_scan',
      (_) => ScanScreen(previewOverride: leafPreview(), messageOverride: '৩ নম্বর পাতা নেওয়া হয়েছে: LCC ৩.৫'),
      prepare: (s) => [3.0, 3.0, 3.5].forEach(s.addReading),
    );
    await shoot(
      tester,
      '07_scan_rescan',
      (_) => ScanScreen(
          previewOverride: leafPreview(), messageOverride: 'আলো বেশি — পাতাটি শরীরের ছায়ায় আনুন'),
      prepare: (s) => [3.0, 3.0, 3.5, 3.0, 4.0].forEach(s.addReading),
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
