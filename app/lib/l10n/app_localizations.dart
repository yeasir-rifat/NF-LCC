import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'NF LCC'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Read the leaf, then fertilize'**
  String get tagline;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @myField.
  ///
  /// In en, this message translates to:
  /// **'My field'**
  String get myField;

  /// No description provided for @noFieldYet.
  ///
  /// In en, this message translates to:
  /// **'No field information yet'**
  String get noFieldYet;

  /// No description provided for @setUpField.
  ///
  /// In en, this message translates to:
  /// **'Set up field'**
  String get setUpField;

  /// No description provided for @editField.
  ///
  /// In en, this message translates to:
  /// **'Edit field'**
  String get editField;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @aman.
  ///
  /// In en, this message translates to:
  /// **'Aman'**
  String get aman;

  /// No description provided for @boro.
  ///
  /// In en, this message translates to:
  /// **'Boro'**
  String get boro;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Planting method'**
  String get method;

  /// No description provided for @transplanted.
  ///
  /// In en, this message translates to:
  /// **'Transplanted'**
  String get transplanted;

  /// No description provided for @directSeeded.
  ///
  /// In en, this message translates to:
  /// **'Direct seeded (sprouted seed)'**
  String get directSeeded;

  /// No description provided for @plantingDateTransplanted.
  ///
  /// In en, this message translates to:
  /// **'Transplanting date'**
  String get plantingDateTransplanted;

  /// No description provided for @plantingDateDirect.
  ///
  /// In en, this message translates to:
  /// **'Sowing date'**
  String get plantingDateDirect;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Field area (decimal)'**
  String get area;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @startScan.
  ///
  /// In en, this message translates to:
  /// **'Start scan'**
  String get startScan;

  /// No description provided for @lccScale.
  ///
  /// In en, this message translates to:
  /// **'LCC scale'**
  String get lccScale;

  /// No description provided for @lastResult.
  ///
  /// In en, this message translates to:
  /// **'Last result'**
  String get lastResult;

  /// No description provided for @noResultYet.
  ///
  /// In en, this message translates to:
  /// **'No readings yet'**
  String get noResultYet;

  /// No description provided for @prepTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you measure'**
  String get prepTitle;

  /// No description provided for @prepLeaf.
  ///
  /// In en, this message translates to:
  /// **'Measure the middle of the topmost fully expanded leaf'**
  String get prepLeaf;

  /// No description provided for @prepShade.
  ///
  /// In en, this message translates to:
  /// **'Keep the leaf in your body\'s shadow, with the sun behind you'**
  String get prepShade;

  /// No description provided for @prepHealthy.
  ///
  /// In en, this message translates to:
  /// **'Pick a healthy leaf without disease, insects or spots; do not tear it'**
  String get prepHealthy;

  /// No description provided for @prepTen.
  ///
  /// In en, this message translates to:
  /// **'Measure leaves from 10 hills in different parts of the field'**
  String get prepTen;

  /// No description provided for @iUnderstand.
  ///
  /// In en, this message translates to:
  /// **'Got it, start'**
  String get iUnderstand;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Place the leaf inside the green frame'**
  String get scanHint;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get capture;

  /// No description provided for @leafCounter.
  ///
  /// In en, this message translates to:
  /// **'Leaf {count}/{total}'**
  String leafCounter(String count, String total);

  /// No description provided for @leafRecorded.
  ///
  /// In en, this message translates to:
  /// **'Leaf {n} recorded: LCC {value}'**
  String leafRecorded(String n, String value);

  /// No description provided for @rescan.
  ///
  /// In en, this message translates to:
  /// **'Measure again'**
  String get rescan;

  /// No description provided for @reasonNoLeaf.
  ///
  /// In en, this message translates to:
  /// **'No leaf found in the frame'**
  String get reasonNoLeaf;

  /// No description provided for @reasonLeafSmall.
  ///
  /// In en, this message translates to:
  /// **'Bring the leaf closer to fill the frame'**
  String get reasonLeafSmall;

  /// No description provided for @reasonGlare.
  ///
  /// In en, this message translates to:
  /// **'Too bright — bring the leaf into your shadow'**
  String get reasonGlare;

  /// No description provided for @reasonDark.
  ///
  /// In en, this message translates to:
  /// **'Too dark — move toward the light'**
  String get reasonDark;

  /// No description provided for @reasonFar.
  ///
  /// In en, this message translates to:
  /// **'Color does not match the chart — try again'**
  String get reasonFar;

  /// No description provided for @reasonAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Result not certain — measure again'**
  String get reasonAmbiguous;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Remove last'**
  String get undo;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultTitle;

  /// No description provided for @applyUrea.
  ///
  /// In en, this message translates to:
  /// **'Apply urea'**
  String get applyUrea;

  /// No description provided for @noUrea.
  ///
  /// In en, this message translates to:
  /// **'No urea needed now'**
  String get noUrea;

  /// No description provided for @tooEarly.
  ///
  /// In en, this message translates to:
  /// **'Too early to measure'**
  String get tooEarly;

  /// No description provided for @stopBooting.
  ///
  /// In en, this message translates to:
  /// **'Booting has started — no more readings needed'**
  String get stopBooting;

  /// No description provided for @ureaAmount.
  ///
  /// In en, this message translates to:
  /// **'{kg} kg urea'**
  String ureaAmount(String kg);

  /// No description provided for @belowCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of 10 leaves below {thr}'**
  String belowCount(String n, String thr);

  /// No description provided for @nextMeasure.
  ///
  /// In en, this message translates to:
  /// **'Next reading: {date}'**
  String nextMeasure(String date);

  /// No description provided for @averageLcc.
  ///
  /// In en, this message translates to:
  /// **'Average LCC'**
  String get averageLcc;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @placeholderWarning.
  ///
  /// In en, this message translates to:
  /// **'Test version: LCC colors are not yet lab-measured. Consult your agriculture office before applying fertilizer.'**
  String get placeholderWarning;

  /// No description provided for @helpContacts.
  ///
  /// In en, this message translates to:
  /// **'Contact: Upazila Agriculture Office (DAE), or Director (Research), Bangladesh Rice Research Institute, Gazipur.'**
  String get helpContacts;

  /// No description provided for @helpSource.
  ///
  /// In en, this message translates to:
  /// **'Rules: BRRI & DAE LCC user guide. LCC colors: IRRI Leaf Color Chart.'**
  String get helpSource;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Please allow camera access'**
  String get cameraDenied;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
