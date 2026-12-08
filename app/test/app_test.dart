import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dlcc/core/urea_advice.dart';
import 'package:dlcc/main.dart';
import 'package:dlcc/state/app_state.dart';
import 'package:dlcc/ui/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => HomeScreen.liveClock = false);

  testWidgets('home opens in Bangla and switches to English', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await tester.pumpWidget(NfLccApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('DLCC'), findsOneWidget);
    expect(find.text('এখনো জমির তথ্য দেওয়া হয়নি'), findsOneWidget);
    expect(find.text('জমির তথ্য দিন'), findsOneWidget); // no field yet -> set up first

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('No field information yet'), findsOneWidget);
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
    await tester.enterText(find.byKey(const Key('fieldName')), 'পুকুরপাড়');
    await tester.scrollUntilVisible(find.text('বিঘা'), 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('বিঘা'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('fieldArea')), '২'); // Bangla digit
    await tester.tap(find.text('সংরক্ষণ করুন'));
    await tester.pumpAndSettle();

    expect(state.field, isNotNull);
    expect(state.field!.season, Season.aman);
    expect(state.field!.areaDecimal, 66); // 2 bigha = 66 decimal
    expect(state.field!.areaUnit, AreaUnit.bigha);
    expect(state.field!.name, 'পুকুরপাড়');
    expect(find.text('পুকুরপাড়'), findsOneWidget);
    expect(find.text('শুরু করুন'), findsOneWidget);
    expect(find.text('বদলান'), findsOneWidget);
  });

  testWidgets('speaker explains when the phone has no voice', (tester) async {
    // A phone whose TTS engine has no Bangla voice.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (call) async => call.method == 'isLanguageAvailable' ? false : 1);
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), null));
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await tester.pumpWidget(NfLccApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('জমির তথ্য দিন'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('শুনুন'));
    await tester.pumpAndSettle();
    expect(find.textContaining('বাংলা ভয়েস নেই'), findsOneWidget);
  });
}
