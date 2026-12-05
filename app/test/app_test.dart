import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nf_lcc/main.dart';
import 'package:nf_lcc/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home opens in Bangla and switches to English', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await tester.pumpWidget(NfLccApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('পাতা দেখে সার দিন'), findsOneWidget);
    expect(find.text('জমির তথ্য দিন'), findsOneWidget); // no field yet -> set up first

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Read the leaf, then fertilize'), findsOneWidget);
    expect(find.text('Set up field'), findsOneWidget);
    expect(state.locale, const Locale('en'));
  });

  testWidgets('field setup is saved', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await tester.pumpWidget(NfLccApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('জমির তথ্য দিন'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('আমন'));
    await tester.enterText(find.byType(TextField), '66');
    await tester.tap(find.text('সংরক্ষণ'));
    await tester.pumpAndSettle();

    expect(state.field, isNotNull);
    expect(state.field!.areaDecimal, 66);
    expect(find.text('স্ক্যান শুরু করুন'), findsOneWidget);
  });
}
