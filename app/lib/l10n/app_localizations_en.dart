// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NF LCC';

  @override
  String get tagline => 'Read the leaf, then fertilize';

  @override
  String get language => 'Language';

  @override
  String get home => 'Home';

  @override
  String get myField => 'My field';

  @override
  String get noFieldYet => 'No field information yet';

  @override
  String get setUpField => 'Set up field';

  @override
  String get editField => 'Edit field';

  @override
  String get season => 'Season';

  @override
  String get aman => 'Aman';

  @override
  String get boro => 'Boro';

  @override
  String get method => 'Planting method';

  @override
  String get transplanted => 'Transplanted';

  @override
  String get directSeeded => 'Direct seeded (sprouted seed)';

  @override
  String get plantingDateTransplanted => 'Transplanting date';

  @override
  String get plantingDateDirect => 'Sowing date';

  @override
  String get area => 'Field area (decimal)';

  @override
  String get save => 'Save';

  @override
  String get startScan => 'Start scan';

  @override
  String get lccScale => 'LCC scale';

  @override
  String get lastResult => 'Last result';

  @override
  String get noResultYet => 'No readings yet';

  @override
  String get prepTitle => 'Before you measure';

  @override
  String get prepLeaf =>
      'Measure the middle of the topmost fully expanded leaf';

  @override
  String get prepShade =>
      'Keep the leaf in your body\'s shadow, with the sun behind you';

  @override
  String get prepHealthy =>
      'Pick a healthy leaf without disease, insects or spots; do not tear it';

  @override
  String get prepTen =>
      'Measure leaves from 10 hills in different parts of the field';

  @override
  String get iUnderstand => 'Got it, start';

  @override
  String get scanHint => 'Place the leaf inside the green frame';

  @override
  String get capture => 'Measure';

  @override
  String leafCounter(String count, String total) {
    return 'Leaf $count/$total';
  }

  @override
  String leafRecorded(String n, String value) {
    return 'Leaf $n recorded: LCC $value';
  }

  @override
  String get rescan => 'Measure again';

  @override
  String get reasonNoLeaf => 'No leaf found in the frame';

  @override
  String get reasonLeafSmall => 'Bring the leaf closer to fill the frame';

  @override
  String get reasonGlare => 'Too bright — bring the leaf into your shadow';

  @override
  String get reasonDark => 'Too dark — move toward the light';

  @override
  String get reasonFar => 'Color does not match the chart — try again';

  @override
  String get reasonAmbiguous => 'Result not certain — measure again';

  @override
  String get undo => 'Remove last';

  @override
  String get resultTitle => 'Result';

  @override
  String get applyUrea => 'Apply urea';

  @override
  String get noUrea => 'No urea needed now';

  @override
  String get tooEarly => 'Too early to measure';

  @override
  String get stopBooting => 'Booting has started — no more readings needed';

  @override
  String ureaAmount(String kg) {
    return '$kg kg urea';
  }

  @override
  String belowCount(String n, String thr) {
    return '$n of 10 leaves below $thr';
  }

  @override
  String nextMeasure(String date) {
    return 'Next reading: $date';
  }

  @override
  String get averageLcc => 'Average LCC';

  @override
  String get done => 'Done';

  @override
  String get history => 'History';

  @override
  String get help => 'Help';

  @override
  String get placeholderWarning =>
      'Test version: LCC colors are not yet lab-measured. Consult your agriculture office before applying fertilizer.';

  @override
  String get helpContacts =>
      'Contact: Upazila Agriculture Office (DAE), or Director (Research), Bangladesh Rice Research Institute, Gazipur.';

  @override
  String get helpSource =>
      'Rules: BRRI & DAE LCC user guide. LCC colors: IRRI Leaf Color Chart.';

  @override
  String get cameraDenied => 'Please allow camera access';

  @override
  String get licenses => 'Licenses';
}
