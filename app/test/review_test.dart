import 'dart:convert';
import 'dart:typed_data';

import 'package:dlcc/core/leaf_color.dart';
import 'package:dlcc/core/urea_advice.dart';
import 'package:dlcc/main.dart';
import 'package:dlcc/scan/leaf_photo.dart';
import 'package:dlcc/state/app_state.dart';
import 'package:dlcc/ui/home_screen.dart';
import 'package:dlcc/ui/review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _field = FieldInfo(
  season: Season.aman,
  method: Method.transplanted,
  plantingDate: DateTime.now().subtract(const Duration(days: 30)),
  areaDecimal: 33,
);

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({'locale': 'bn', 'field': jsonEncode(_field.toJson())});
  return AppState.load();
}

/// Pumps a page that opens the review screen and records what it pops with.
Future<List<int?>> _openReview(WidgetTester tester, AppState state) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final popped = <int?>[];
  await tester.pumpWidget(NfLccApp(
    state: state,
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async =>
              popped.add(await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => const ReviewScreen()))),
          child: const Text('open'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return popped;
}

void main() {
  setUp(() => HomeScreen.liveClock = false);

  test('leaf photo is cropped, turned upright and encoded as BMP', () {
    // 10 x 10 sensor frame; pixel value = x for red, y for green.
    final data = Uint8List(10 * 10 * 3);
    for (var y = 0; y < 10; y++) {
      for (var x = 0; x < 10; x++) {
        data[(y * 10 + x) * 3] = x;
        data[(y * 10 + x) * 3 + 1] = y;
      }
    }
    final src = RgbImage(10, 10, data);
    final b = leafPhotoBmp(src, sensorOrientation: 90, fw: 0.4, fh: 0.8); // crop x 3..6, y 1..8
    final bd = ByteData.sublistView(b);
    expect(ascii.decode(b.sublist(0, 2)), 'BM');
    final w = bd.getInt32(18, Endian.little), h = bd.getInt32(22, Endian.little);
    expect((w, h), (8, 4)); // turned: tall crop becomes wide
    // Top-left output pixel is the bottom-left of the crop (clockwise turn).
    final rowBytes = (w * 3 + 3) & ~3;
    final topRow = 54 + (h - 1) * rowBytes; // BMP rows are stored bottom-up
    expect((b[topRow + 2], b[topRow + 1]), (3, 8)); // (R = x, G = y)
  });

  test('leaf slots: failed leaves are skipped, retakes replace them, undo goes back', () async {
    final s = await _state();
    s.startSession();
    for (var i = 0; i < 7; i++) {
      s.addReading(3.0);
    }
    s.setShot(7, const LeafShot.failed(LeafProblem.glare));
    s.addReading(4.0);
    s.addReading(4.0);
    expect(s.allTaken, isTrue);
    expect(s.allOk, isFalse);
    expect(s.currentReadings.length, 9);

    s.setShot(7, const LeafShot.ok(3.5));
    expect(s.allOk, isTrue);
    expect(s.currentReadings[7], 3.5);

    s.removeLastShot(); // the retake was taken last
    expect(s.shots[7], isNull);
    expect(s.nextSlot, 7);
  });

  testWidgets('review marks a failed leaf and asks to retake it', (tester) async {
    final s = await _state();
    s.startSession();
    for (final v in const [3.0, 3.5, 3.0, 4.0, 3.0, 2.5, 3.0]) {
      s.addReading(v);
    }
    s.setShot(7, const LeafShot.failed(LeafProblem.glare));
    s.addReading(3.5);
    s.addReading(3.0);
    final popped = await _openReview(tester, s);

    expect(find.text('৯টি পাতা ঠিকমতো মাপা হয়েছে। যেকোনো ছবিতে ট্যাপ করে বড় করে দেখুন বা আবার তুলুন।'), findsOneWidget);
    expect(find.text('আলো বেশি ছিল'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('বাকি ১'), 100, scrollable: find.byType(Scrollable).first);
    expect(find.text('সার লাগতে পারে'), findsOneWidget); // 6 below 3.5
    expect(find.text('বাকি ১'), findsOneWidget);
    expect(find.text('১০টি ঠিক হলে ফলাফল খুলবে'), findsOneWidget);

    await tester.tap(find.text('পাতা ৮ আবার তুলুন'));
    await tester.pumpAndSettle();
    expect(popped, [7]);
  });

  testWidgets('tapping a leaf opens it large with a retake button', (tester) async {
    final s = await _state();
    s.startSession();
    for (var i = 0; i < 10; i++) {
      s.addReading(4.0);
    }
    final popped = await _openReview(tester, s);
    await tester.tap(find.text('পাতা ২'));
    await tester.pumpAndSettle();
    expect(find.text('LCC ৪'), findsOneWidget);
    await tester.tap(find.text('আবার তুলুন'));
    await tester.pumpAndSettle();
    expect(popped, [1]);
  });

  testWidgets('with all leaves done the review opens the result and saves it', (tester) async {
    final s = await _state();
    s.startSession();
    for (var i = 0; i < 10; i++) {
      s.addReading(4.0);
    }
    await _openReview(tester, s);
    await tester.scrollUntilVisible(find.text('সার না-ও লাগতে পারে'), 100,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('ফলাফল দেখুন'));
    await tester.pumpAndSettle();
    expect(find.text('এখন সার লাগবে না'), findsOneWidget);
    expect(s.history.length, 1);
  });
}
