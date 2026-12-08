import 'dart:convert';

import 'package:dlcc/core/urea_advice.dart';
import 'package:dlcc/main.dart';
import 'package:dlcc/state/app_state.dart';
import 'package:dlcc/ui/history_screen.dart';
import 'package:dlcc/ui/home_screen.dart';
import 'package:dlcc/ui/report.dart';
import 'package:dlcc/ui/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _today = DateTime(2026, 12, 8);

final _field = FieldInfo(
  season: Season.boro,
  method: Method.transplanted,
  plantingDate: _today.subtract(const Duration(days: 38)),
  areaDecimal: 66,
  name: 'পুকুরপাড়ের জমি',
);

final _sessions = [
  Session(_today, const [3.0, 3.0, 3.5, 3.0, 4.0, 3.0, 3.5, 3.0, 3.0, 3.0], AdviceStatus.applyUrea, 18, null),
  Session(_today.subtract(const Duration(days: 10)), const [4.0, 3.5, 4.0, 3.5, 4.0, 4.5, 3.5, 4.0, 3.0, 4.0],
      AdviceStatus.noUrea, 0, null),
];

void main() {
  setUp(() => HomeScreen.liveClock = false);

  testWidgets('history lists readings with field tab and report button', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'locale': 'bn',
      'field': jsonEncode(_field.toJson()),
      'history': jsonEncode([for (final s in _sessions) s.toJson()]),
    });
    final state = await AppState.load();
    await tester.pumpWidget(NfLccApp(state: state, home: const HistoryScreen()));
    await tester.pumpAndSettle();

    expect(find.text('পুকুরপাড়ের জমি'), findsOneWidget);
    expect(find.text('২টি মাপ · ১টিতে সার'), findsOneWidget);
    expect(find.text('গড় ৩.২'), findsOneWidget);
    expect(find.text('সার লাগবে'), findsOneWidget);
    expect(find.text('রিপোর্ট ডাউনলোড করুন'), findsOneWidget);

    // Tapping a record opens its result.
    await tester.scrollUntilVisible(find.text('গড় ৩.৮'), 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('গড় ৩.৮'));
    await tester.pumpAndSettle();
    expect(find.text('এখন সার লাগবে না'), findsOneWidget);
  });

  testWidgets('history without readings hides the report button', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'bn'});
    final state = await AppState.load();
    await tester.pumpWidget(NfLccApp(state: state, home: const HistoryScreen()));
    await tester.pumpAndSettle();
    expect(find.text('এখনো কোনো মাপ নেই'), findsOneWidget);
    expect(find.text('রিপোর্ট ডাউনলোড করুন'), findsNothing);
  });

  testWidgets('report builds a PDF', (tester) async {
    final bytes = await tester.runAsync(() => buildReportPdf(
        locale: const Locale('bn'), field: _field, sessions: _sessions, now: _today));
    expect(bytes, isNotNull);
    expect(ascii.decode(bytes!.sublist(0, 5)), '%PDF-');
  });

  testWidgets('result shows urea, leaves and next steps', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'locale': 'bn', 'field': jsonEncode(_field.toJson())});
    final state = await AppState.load();
    final s = _sessions.first;
    final advice = UreaAdvice(s.status, s.ureaKg, 9, 3.5, _today.add(const Duration(days: 10)), 38);
    await tester.pumpWidget(NfLccApp(
        state: state, home: ResultScreen(advice: advice, readings: s.readings, date: _today)));
    await tester.pumpAndSettle();

    expect(find.text('সার দিতে হবে'), findsOneWidget);
    expect(find.text('১৮'), findsOneWidget); // kg
    expect(find.text('২৭৩ গ্রাম'), findsOneWidget); // boro: 9 kg per 33 decimal
    expect(find.text('৮ ডিসেম্বর · পুকুরপাড়ের জমি'), findsOneWidget);
    expect(find.text('১৮ ডিসেম্বর'), findsOneWidget);
    expect(find.text('১০ দিন পর'), findsOneWidget);
    expect(find.text('আগাছা পরিষ্কার করে নিন'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
