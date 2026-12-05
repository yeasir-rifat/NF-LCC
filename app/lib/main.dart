import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'state/app_state.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final state = await AppState.load();
  runApp(NfLccApp(state: state));
}

void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
        ['Kalpurush'], await rootBundle.loadString('assets/licenses/kalpurush_OFL.txt'));
    yield LicenseEntryWithLineBreaks(
        ['Inter'], await rootBundle.loadString('assets/licenses/inter_OFL.txt'));
  });
}

class NfLccApp extends StatelessWidget {
  final AppState state;

  /// First screen; defaults to [HomeScreen]. Used by the screenshot tool.
  final Widget? home;
  const NfLccApp({super.key, required this.state, this.home});

  @override
  Widget build(BuildContext context) => AppScope(
        state: state,
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) => MaterialApp(
            title: 'NF LCC',
            debugShowCheckedModeBanner: false,
            locale: state.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: buildTheme(state.locale),
            home: home ?? const HomeScreen(),
          ),
        ),
      );
}
