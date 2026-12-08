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
  /// **'DLCC'**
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
  /// **'Test version: LCC colours come from a phone photo of a real chart, not a lab measurement. Consult your agriculture office before applying fertilizer.'**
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

  /// No description provided for @fieldNav.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get fieldNav;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @addField.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addField;

  /// No description provided for @daysAfterTransplant.
  ///
  /// In en, this message translates to:
  /// **'Planted'**
  String get daysAfterTransplant;

  /// No description provided for @daysAfterSowing.
  ///
  /// In en, this message translates to:
  /// **'Sown'**
  String get daysAfterSowing;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{n} days ago'**
  String daysCount(String n);

  /// No description provided for @measuredTimes.
  ///
  /// In en, this message translates to:
  /// **'{n} readings'**
  String measuredTimes(String n);

  /// No description provided for @tlTransplant.
  ///
  /// In en, this message translates to:
  /// **'Planted'**
  String get tlTransplant;

  /// No description provided for @tlSowing.
  ///
  /// In en, this message translates to:
  /// **'Sown'**
  String get tlSowing;

  /// No description provided for @tlStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tlStart;

  /// No description provided for @tlToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tlToday;

  /// No description provided for @tlBooting.
  ///
  /// In en, this message translates to:
  /// **'Booting'**
  String get tlBooting;

  /// No description provided for @lastReadingOn.
  ///
  /// In en, this message translates to:
  /// **'Last reading · {date}'**
  String lastReadingOn(String date);

  /// No description provided for @badgeNeedUrea.
  ///
  /// In en, this message translates to:
  /// **'Urea needed'**
  String get badgeNeedUrea;

  /// No description provided for @badgeNoUrea.
  ///
  /// In en, this message translates to:
  /// **'No urea'**
  String get badgeNoUrea;

  /// No description provided for @belowLimit.
  ///
  /// In en, this message translates to:
  /// **'Below limit'**
  String get belowLimit;

  /// No description provided for @belowOfTen.
  ///
  /// In en, this message translates to:
  /// **'{n} of 10'**
  String belowOfTen(String n);

  /// No description provided for @limitValue.
  ///
  /// In en, this message translates to:
  /// **'Limit {v}'**
  String limitValue(String v);

  /// No description provided for @nextReadingToday.
  ///
  /// In en, this message translates to:
  /// **'Next reading today'**
  String get nextReadingToday;

  /// No description provided for @nextReadingOn.
  ///
  /// In en, this message translates to:
  /// **'Next reading {date}'**
  String nextReadingOn(String date);

  /// No description provided for @readingStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Readings start {date}'**
  String readingStartsOn(String date);

  /// No description provided for @bestTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Best between 8 and 10 am'**
  String get bestTimeHint;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @startHint.
  ///
  /// In en, this message translates to:
  /// **'Top leaf of 10 plants · about 3 min'**
  String get startHint;

  /// No description provided for @fieldInfo.
  ///
  /// In en, this message translates to:
  /// **'Field details'**
  String get fieldInfo;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Field name'**
  String get fieldName;

  /// No description provided for @fieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Pond-side field'**
  String get fieldNameHint;

  /// No description provided for @transplantedHint.
  ///
  /// In en, this message translates to:
  /// **'Seedlings planted'**
  String get transplantedHint;

  /// No description provided for @directSeededShort.
  ///
  /// In en, this message translates to:
  /// **'Direct seeded'**
  String get directSeededShort;

  /// No description provided for @directSeededHint.
  ///
  /// In en, this message translates to:
  /// **'Sprouted seed sown'**
  String get directSeededHint;

  /// No description provided for @fieldArea.
  ///
  /// In en, this message translates to:
  /// **'Field area'**
  String get fieldArea;

  /// No description provided for @unitDecimal.
  ///
  /// In en, this message translates to:
  /// **'Decimal'**
  String get unitDecimal;

  /// No description provided for @unitBigha.
  ///
  /// In en, this message translates to:
  /// **'Bigha'**
  String get unitBigha;

  /// No description provided for @unitKatha.
  ///
  /// In en, this message translates to:
  /// **'Katha'**
  String get unitKatha;

  /// No description provided for @unitAcre.
  ///
  /// In en, this message translates to:
  /// **'Acre'**
  String get unitAcre;

  /// No description provided for @variety.
  ///
  /// In en, this message translates to:
  /// **'Rice variety'**
  String get variety;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get optional;

  /// No description provided for @varietyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. BRRI dhan 87'**
  String get varietyHint;

  /// No description provided for @saveField.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveField;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} days ago'**
  String daysAgo(String n);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopListening;

  /// No description provided for @noBanglaVoice.
  ///
  /// In en, this message translates to:
  /// **'No Bangla voice on this phone. Download one in Settings › Language › Text-to-speech.'**
  String get noBanglaVoice;

  /// No description provided for @noVoice.
  ///
  /// In en, this message translates to:
  /// **'No voice for reading aloud on this phone. Check Settings › Text-to-speech.'**
  String get noVoice;

  /// No description provided for @fieldSpeech.
  ///
  /// In en, this message translates to:
  /// **'Enter your field details. Give the field a name. Choose the season, Aman or Boro. Choose the planting method, transplanted or direct seeded. Enter the transplanting or sowing date. Enter the field area in decimal, bigha, katha or acre. The rice variety is optional. Then tap Save.'**
  String get fieldSpeech;

  /// No description provided for @chartTitle.
  ///
  /// In en, this message translates to:
  /// **'Average LCC per reading'**
  String get chartTitle;

  /// No description provided for @ureaZone.
  ///
  /// In en, this message translates to:
  /// **'Urea zone'**
  String get ureaZone;

  /// No description provided for @legendBelow.
  ///
  /// In en, this message translates to:
  /// **'Below limit · apply urea'**
  String get legendBelow;

  /// No description provided for @legendOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get legendOk;

  /// No description provided for @legendUrea.
  ///
  /// In en, this message translates to:
  /// **'Urea applied'**
  String get legendUrea;

  /// No description provided for @todayValue.
  ///
  /// In en, this message translates to:
  /// **'Today {v}'**
  String todayValue(String v);

  /// No description provided for @allReadings.
  ///
  /// In en, this message translates to:
  /// **'All readings'**
  String get allReadings;

  /// No description provided for @readingsSummary.
  ///
  /// In en, this message translates to:
  /// **'{n} readings · urea in {u}'**
  String readingsSummary(String n, String u);

  /// No description provided for @avgValue.
  ///
  /// In en, this message translates to:
  /// **'Avg {v}'**
  String avgValue(String v);

  /// No description provided for @kgUnit.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kgUnit;

  /// No description provided for @ureaWord.
  ///
  /// In en, this message translates to:
  /// **'Urea'**
  String get ureaWord;

  /// No description provided for @downloadReport.
  ///
  /// In en, this message translates to:
  /// **'Download report'**
  String get downloadReport;

  /// No description provided for @reportSaved.
  ///
  /// In en, this message translates to:
  /// **'Report saved to Downloads'**
  String get reportSaved;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openFile;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the report'**
  String get reportFailed;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'LCC reading report'**
  String get reportTitle;

  /// No description provided for @reportMade.
  ///
  /// In en, this message translates to:
  /// **'Made on {date}'**
  String reportMade(String date);

  /// No description provided for @reportDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get reportDate;

  /// No description provided for @reportBelow.
  ///
  /// In en, this message translates to:
  /// **'Below limit'**
  String get reportBelow;

  /// No description provided for @reportUrea.
  ///
  /// In en, this message translates to:
  /// **'Urea (kg)'**
  String get reportUrea;

  /// No description provided for @reportTotalUrea.
  ///
  /// In en, this message translates to:
  /// **'Total urea: {kg} kg'**
  String reportTotalUrea(String kg);

  /// No description provided for @reportFooter.
  ///
  /// In en, this message translates to:
  /// **'DLCC · following the BRRI/DAE LCC guide'**
  String get reportFooter;

  /// No description provided for @historySpeech.
  ///
  /// In en, this message translates to:
  /// **'Here are all past readings of your field. The chart shows the average LCC of each reading. Below the dashed line, urea is needed. The list shows each date, the average and how much urea was advised. Tap Download report to save everything on the phone.'**
  String get historySpeech;

  /// No description provided for @reportAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get reportAdvice;

  /// No description provided for @resultNeedUrea.
  ///
  /// In en, this message translates to:
  /// **'Apply urea'**
  String get resultNeedUrea;

  /// No description provided for @resultNeedUreaSub.
  ///
  /// In en, this message translates to:
  /// **'Nitrogen is low, top-dress today'**
  String get resultNeedUreaSub;

  /// No description provided for @resultOkSub.
  ///
  /// In en, this message translates to:
  /// **'Leaf colour is fine, enough nitrogen'**
  String get resultOkSub;

  /// No description provided for @resultBootingSub.
  ///
  /// In en, this message translates to:
  /// **'LCC is not used after booting'**
  String get resultBootingSub;

  /// No description provided for @badgeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get badgeToday;

  /// No description provided for @badgeOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get badgeOk;

  /// No description provided for @ureaNeededLine.
  ///
  /// In en, this message translates to:
  /// **'of urea needed'**
  String get ureaNeededLine;

  /// No description provided for @ureaNotNeededLine.
  ///
  /// In en, this message translates to:
  /// **'no urea needed'**
  String get ureaNotNeededLine;

  /// No description provided for @statArea.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get statArea;

  /// No description provided for @statPerDecimal.
  ///
  /// In en, this message translates to:
  /// **'Per decimal'**
  String get statPerDecimal;

  /// No description provided for @gramsValue.
  ///
  /// In en, this message translates to:
  /// **'{g} g'**
  String gramsValue(String g);

  /// No description provided for @statRule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get statRule;

  /// No description provided for @leavesBelowLimit.
  ///
  /// In en, this message translates to:
  /// **'leaves below limit'**
  String get leavesBelowLimit;

  /// No description provided for @ureaFromCount.
  ///
  /// In en, this message translates to:
  /// **'Urea at {n}'**
  String ureaFromCount(String n);

  /// No description provided for @nextReadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Next reading'**
  String get nextReadingLabel;

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'In {n} days'**
  String inDays(String n);

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do now'**
  String get whatToDo;

  /// No description provided for @stepWeed.
  ///
  /// In en, this message translates to:
  /// **'Clear the weeds first'**
  String get stepWeed;

  /// No description provided for @stepSpread.
  ///
  /// In en, this message translates to:
  /// **'Spread evenly over shallow water'**
  String get stepSpread;

  /// No description provided for @stepRain.
  ///
  /// In en, this message translates to:
  /// **'Not just before heavy rain, it washes away'**
  String get stepRain;

  /// No description provided for @stepNoUrea.
  ///
  /// In en, this message translates to:
  /// **'Do not apply urea now'**
  String get stepNoUrea;

  /// No description provided for @stepCare.
  ///
  /// In en, this message translates to:
  /// **'Look after water and weeds as usual'**
  String get stepCare;

  /// No description provided for @stepRemeasure.
  ///
  /// In en, this message translates to:
  /// **'Measure again in {n} days'**
  String stepRemeasure(String n);

  /// No description provided for @resultTrialNote.
  ///
  /// In en, this message translates to:
  /// **'Test version: LCC colours are not yet lab-measured. Consult your agriculture office before applying fertilizer.'**
  String get resultTrialNote;

  /// No description provided for @resultSpeechUrea.
  ///
  /// In en, this message translates to:
  /// **'Result: apply urea. Apply {kg} kilograms of urea today. {n} of 10 leaves are below the limit. Clear the weeds and spread it evenly over shallow water. Do not apply just before heavy rain. Next reading {date}.'**
  String resultSpeechUrea(String kg, String n, String date);

  /// No description provided for @resultSpeechOk.
  ///
  /// In en, this message translates to:
  /// **'Result: no urea needed now. The leaf colour is fine. {n} of 10 leaves are below the limit. Do not apply urea now. Measure again on {date}.'**
  String resultSpeechOk(String n, String date);

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the leaves'**
  String get reviewTitle;

  /// No description provided for @reviewIntro.
  ///
  /// In en, this message translates to:
  /// **'{n} leaves measured. Tap any photo to see it larger or take it again.'**
  String reviewIntro(String n);

  /// No description provided for @leafN.
  ///
  /// In en, this message translates to:
  /// **'Leaf {n}'**
  String leafN(String n);

  /// No description provided for @tagLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get tagLow;

  /// No description provided for @tagOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get tagOk;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @retakeLeaf.
  ///
  /// In en, this message translates to:
  /// **'Retake leaf {n}'**
  String retakeLeaf(String n);

  /// No description provided for @problemSmall.
  ///
  /// In en, this message translates to:
  /// **'Leaf looked too small'**
  String get problemSmall;

  /// No description provided for @problemGlare.
  ///
  /// In en, this message translates to:
  /// **'Too bright'**
  String get problemGlare;

  /// No description provided for @problemDark.
  ///
  /// In en, this message translates to:
  /// **'Too dark'**
  String get problemDark;

  /// No description provided for @problemFar.
  ///
  /// In en, this message translates to:
  /// **'Colour did not match'**
  String get problemFar;

  /// No description provided for @problemAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Result not certain'**
  String get problemAmbiguous;

  /// No description provided for @mayNeedUrea.
  ///
  /// In en, this message translates to:
  /// **'Urea may be needed'**
  String get mayNeedUrea;

  /// No description provided for @likelyNoUrea.
  ///
  /// In en, this message translates to:
  /// **'Urea may not be needed'**
  String get likelyNoUrea;

  /// No description provided for @legendBelowN.
  ///
  /// In en, this message translates to:
  /// **'Below {n}'**
  String legendBelowN(String n);

  /// No description provided for @legendOkN.
  ///
  /// In en, this message translates to:
  /// **'OK {n}'**
  String legendOkN(String n);

  /// No description provided for @legendLeftN.
  ///
  /// In en, this message translates to:
  /// **'Left {n}'**
  String legendLeftN(String n);

  /// No description provided for @seeResult.
  ///
  /// In en, this message translates to:
  /// **'See result'**
  String get seeResult;

  /// No description provided for @resultAfterAll.
  ///
  /// In en, this message translates to:
  /// **'The result opens when all 10 are done'**
  String get resultAfterAll;

  /// No description provided for @leafFailedNext.
  ///
  /// In en, this message translates to:
  /// **'Leaf {n} could not be measured: {reason}. You can retake it later.'**
  String leafFailedNext(String n, String reason);

  /// No description provided for @checkLeaves.
  ///
  /// In en, this message translates to:
  /// **'Check the leaves'**
  String get checkLeaves;

  /// No description provided for @retakingLeaf.
  ///
  /// In en, this message translates to:
  /// **'Retaking leaf {n}'**
  String retakingLeaf(String n);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @reviewSpeech.
  ///
  /// In en, this message translates to:
  /// **'Here are the photos and readings of the ten leaves. Tap a photo to see it larger, or take it again. A leaf in a red dashed box could not be measured; take it again. When all leaves are done, tap See result.'**
  String get reviewSpeech;

  /// No description provided for @problemBlurry.
  ///
  /// In en, this message translates to:
  /// **'Photo was blurred'**
  String get problemBlurry;

  /// No description provided for @camLeaves.
  ///
  /// In en, this message translates to:
  /// **'/ 10 leaves'**
  String get camLeaves;

  /// No description provided for @camAim.
  ///
  /// In en, this message translates to:
  /// **'Keep the middle of the leaf in the frame'**
  String get camAim;

  /// No description provided for @camTake.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get camTake;

  /// No description provided for @camMeasuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring…'**
  String get camMeasuring;

  /// No description provided for @camHoldStill.
  ///
  /// In en, this message translates to:
  /// **'Hold still.'**
  String get camHoldStill;

  /// No description provided for @camOkTitle.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get camOkTitle;

  /// No description provided for @camOkBody.
  ///
  /// In en, this message translates to:
  /// **'Light, leaf and phone are right. Hold still.'**
  String get camOkBody;

  /// No description provided for @camNoLeafTitle.
  ///
  /// In en, this message translates to:
  /// **'Looking for the leaf'**
  String get camNoLeafTitle;

  /// No description provided for @camNoLeafBody.
  ///
  /// In en, this message translates to:
  /// **'Bring the middle of the leaf into the dashed box.'**
  String get camNoLeafBody;

  /// No description provided for @camSmallTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaf looks too small'**
  String get camSmallTitle;

  /// No description provided for @camSmallBody.
  ///
  /// In en, this message translates to:
  /// **'Bring the phone closer to the leaf.'**
  String get camSmallBody;

  /// No description provided for @camGlareTitle.
  ///
  /// In en, this message translates to:
  /// **'Too bright'**
  String get camGlareTitle;

  /// No description provided for @camGlareBody.
  ///
  /// In en, this message translates to:
  /// **'Turn your back to the sun and keep the leaf in your shadow.'**
  String get camGlareBody;

  /// No description provided for @camDarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Too dark'**
  String get camDarkTitle;

  /// No description provided for @camDarkBody.
  ///
  /// In en, this message translates to:
  /// **'Move to an open spot; the shade should not be too deep.'**
  String get camDarkBody;

  /// No description provided for @camBlurTitle.
  ///
  /// In en, this message translates to:
  /// **'Picture is blurred'**
  String get camBlurTitle;

  /// No description provided for @camBlurBody.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone a hand-span from the leaf and keep it still.'**
  String get camBlurBody;

  /// No description provided for @camMovingTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone is moving'**
  String get camMovingTitle;

  /// No description provided for @camMovingBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your hand still.'**
  String get camMovingBody;

  /// No description provided for @camColourTitle.
  ///
  /// In en, this message translates to:
  /// **'Colour does not match'**
  String get camColourTitle;

  /// No description provided for @camColourBody.
  ///
  /// In en, this message translates to:
  /// **'Check the leaf is healthy and keep it in shade.'**
  String get camColourBody;

  /// No description provided for @camUnsureTitle.
  ///
  /// In en, this message translates to:
  /// **'Colour not clear'**
  String get camUnsureTitle;

  /// No description provided for @camUnsureBody.
  ///
  /// In en, this message translates to:
  /// **'Hold still a moment; it will check again.'**
  String get camUnsureBody;

  /// No description provided for @camNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Go to the next plant'**
  String get camNextTitle;

  /// No description provided for @camNextBody.
  ///
  /// In en, this message translates to:
  /// **'Bring the top leaf of the next plant into the frame.'**
  String get camNextBody;

  /// No description provided for @camGotTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaf {n} taken'**
  String camGotTitle(String n);

  /// No description provided for @camGotBody.
  ///
  /// In en, this message translates to:
  /// **'LCC {v}. Go to the next plant.'**
  String camGotBody(String v);

  /// No description provided for @camFailTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaf {n} not measured'**
  String camFailTitle(String n);

  /// No description provided for @camFailBody.
  ///
  /// In en, this message translates to:
  /// **'{reason}. You can retake it from the review.'**
  String camFailBody(String reason);

  /// No description provided for @camAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Takes itself; you can also tap'**
  String get camAutoHint;

  /// No description provided for @camFixLightHint.
  ///
  /// In en, this message translates to:
  /// **'Takes itself once the light is right'**
  String get camFixLightHint;

  /// No description provided for @camFixHint.
  ///
  /// In en, this message translates to:
  /// **'Takes itself once this is fixed'**
  String get camFixHint;

  /// No description provided for @camSeeReview.
  ///
  /// In en, this message translates to:
  /// **'See review →'**
  String get camSeeReview;

  /// No description provided for @tagGlare.
  ///
  /// In en, this message translates to:
  /// **'Glare'**
  String get tagGlare;

  /// No description provided for @tagDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get tagDark;

  /// No description provided for @tagBlur.
  ///
  /// In en, this message translates to:
  /// **'Blurred'**
  String get tagBlur;

  /// No description provided for @tagMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get tagMoving;

  /// No description provided for @tagFar.
  ///
  /// In en, this message translates to:
  /// **'Too far'**
  String get tagFar;

  /// No description provided for @tagColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get tagColour;

  /// No description provided for @camGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get camGuide;

  /// No description provided for @camVoiceOn.
  ///
  /// In en, this message translates to:
  /// **'Voice guidance on'**
  String get camVoiceOn;

  /// No description provided for @camVoiceOff.
  ///
  /// In en, this message translates to:
  /// **'Voice guidance off'**
  String get camVoiceOff;

  /// No description provided for @camStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop measuring?'**
  String get camStopTitle;

  /// No description provided for @camStopBody.
  ///
  /// In en, this message translates to:
  /// **'The leaves taken so far will be lost.'**
  String get camStopBody;

  /// No description provided for @camStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get camStop;

  /// No description provided for @camContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get camContinue;

  /// No description provided for @camStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting camera…'**
  String get camStarting;

  /// No description provided for @camRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get camRetry;

  /// No description provided for @okGotIt.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okGotIt;

  /// No description provided for @continueMeasuring.
  ///
  /// In en, this message translates to:
  /// **'Continue measuring'**
  String get continueMeasuring;

  /// No description provided for @notTakenYet.
  ///
  /// In en, this message translates to:
  /// **'Not taken yet'**
  String get notTakenYet;

  /// No description provided for @guideStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {total}'**
  String guideStep(String n, String total);

  /// No description provided for @guideNext.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get guideNext;

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get guideSkip;

  /// No description provided for @guideStart.
  ///
  /// In en, this message translates to:
  /// **'Start measuring'**
  String get guideStart;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get guideDone;

  /// No description provided for @g1Chip.
  ///
  /// In en, this message translates to:
  /// **'Leaf'**
  String get g1Chip;

  /// No description provided for @g1Title.
  ///
  /// In en, this message translates to:
  /// **'The top fully open leaf'**
  String get g1Title;

  /// No description provided for @g1Body.
  ///
  /// In en, this message translates to:
  /// **'Not the new rolled leaf, but the fully open leaf just below it. Don\'t tear it off; leave it on the plant.'**
  String get g1Body;

  /// No description provided for @g2Chip.
  ///
  /// In en, this message translates to:
  /// **'Shade'**
  String get g2Chip;

  /// No description provided for @g2Title.
  ///
  /// In en, this message translates to:
  /// **'Keep the leaf in your shade'**
  String get g2Title;

  /// No description provided for @g2Body.
  ///
  /// In en, this message translates to:
  /// **'Stand with the sun at your back so the leaf is in your body\'s shadow. In direct sun the leaf shines and the colour comes out wrong.'**
  String get g2Body;

  /// No description provided for @g3Chip.
  ///
  /// In en, this message translates to:
  /// **'White paper'**
  String get g3Chip;

  /// No description provided for @g3Title.
  ///
  /// In en, this message translates to:
  /// **'Hold white paper behind it'**
  String get g3Title;

  /// No description provided for @g3Body.
  ///
  /// In en, this message translates to:
  /// **'If you can, hold a sheet of white paper behind the leaf. It helps the camera see the leaf\'s true colour.'**
  String get g3Body;

  /// No description provided for @g4Chip.
  ///
  /// In en, this message translates to:
  /// **'10 plants'**
  String get g4Chip;

  /// No description provided for @g4Title.
  ///
  /// In en, this message translates to:
  /// **'10 plants across the field'**
  String get g4Title;

  /// No description provided for @g4Body.
  ///
  /// In en, this message translates to:
  /// **'Walk a zigzag a little way in from the bund and measure leaves of 10 different hills. Skip leaves with disease or insect damage.'**
  String get g4Body;

  /// No description provided for @g5Chip.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get g5Chip;

  /// No description provided for @g5Title.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone steady'**
  String get g5Title;

  /// No description provided for @g5Body.
  ///
  /// In en, this message translates to:
  /// **'Bring the middle of the leaf into the frame and hold the phone still, a hand span away. When all is right the app takes the photo itself.'**
  String get g5Body;

  /// No description provided for @gFlagLeaf.
  ///
  /// In en, this message translates to:
  /// **'Flag leaf'**
  String get gFlagLeaf;

  /// No description provided for @gMeasureThis.
  ///
  /// In en, this message translates to:
  /// **'Measure this leaf'**
  String get gMeasureThis;

  /// No description provided for @gEar.
  ///
  /// In en, this message translates to:
  /// **'Panicle'**
  String get gEar;

  /// No description provided for @gLowerLeaf.
  ///
  /// In en, this message translates to:
  /// **'Lower leaf'**
  String get gLowerLeaf;

  /// No description provided for @gStem.
  ///
  /// In en, this message translates to:
  /// **'Stem'**
  String get gStem;

  /// No description provided for @gSunBehind.
  ///
  /// In en, this message translates to:
  /// **'Sun behind you'**
  String get gSunBehind;

  /// No description provided for @gLeafInShade.
  ///
  /// In en, this message translates to:
  /// **'Leaf in shade'**
  String get gLeafInShade;

  /// No description provided for @gWhitePaper.
  ///
  /// In en, this message translates to:
  /// **'White paper'**
  String get gWhitePaper;

  /// No description provided for @gZigzag.
  ///
  /// In en, this message translates to:
  /// **'Zigzag'**
  String get gZigzag;

  /// No description provided for @gHandSpan.
  ///
  /// In en, this message translates to:
  /// **'A hand span'**
  String get gHandSpan;

  /// No description provided for @gAuto.
  ///
  /// In en, this message translates to:
  /// **'Takes it itself'**
  String get gAuto;

  /// No description provided for @helpHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How to measure'**
  String get helpHowTitle;

  /// No description provided for @helpHowBody.
  ///
  /// In en, this message translates to:
  /// **'Bring the top fully open leaf into the frame, in shade. After leaves of 10 plants the app shows the result.'**
  String get helpHowBody;

  /// No description provided for @helpSeeSteps.
  ///
  /// In en, this message translates to:
  /// **'See the steps'**
  String get helpSeeSteps;

  /// No description provided for @helpChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaf Color Chart (LCC)'**
  String get helpChartTitle;

  /// No description provided for @helpChartBody.
  ///
  /// In en, this message translates to:
  /// **'Pale yellowish green (2, 3) means low nitrogen; dark green (4, 5) means enough. The app matches the leaf colour to this chart. Between two panels the value is 2.5, 3.5 or 4.5.'**
  String get helpChartBody;

  /// No description provided for @helpChartLight.
  ///
  /// In en, this message translates to:
  /// **'Low nitrogen'**
  String get helpChartLight;

  /// No description provided for @helpChartDark.
  ///
  /// In en, this message translates to:
  /// **'Enough'**
  String get helpChartDark;

  /// No description provided for @helpRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'When to apply urea'**
  String get helpRuleTitle;

  /// No description provided for @helpRuleBody.
  ///
  /// In en, this message translates to:
  /// **'If 6 or more of the 10 leaves are below the limit, apply urea now. The limit is 3.5 for transplanted rice and 3 for direct-seeded rice. Then measure every 10 days until booting.'**
  String get helpRuleBody;

  /// No description provided for @helpContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get helpContactTitle;

  /// No description provided for @helpSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get helpSourceTitle;

  /// No description provided for @helpAppTitle.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get helpAppTitle;

  /// No description provided for @helpOffline.
  ///
  /// In en, this message translates to:
  /// **'The app works fully offline. Photos never leave the phone and are deleted after the measurement.'**
  String get helpOffline;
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
