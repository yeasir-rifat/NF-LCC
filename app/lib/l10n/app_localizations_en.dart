// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'DLCC';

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
      'Test version: LCC colours come from a phone photo of a real chart, not a lab measurement. Consult your agriculture office before applying fertilizer.';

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

  @override
  String get fieldNav => 'Field';

  @override
  String get change => 'Change';

  @override
  String get addField => 'Add';

  @override
  String get daysAfterTransplant => 'Planted';

  @override
  String get daysAfterSowing => 'Sown';

  @override
  String daysCount(String n) {
    return '$n days ago';
  }

  @override
  String measuredTimes(String n) {
    return '$n readings';
  }

  @override
  String get tlTransplant => 'Planted';

  @override
  String get tlSowing => 'Sown';

  @override
  String get tlStart => 'Start';

  @override
  String get tlToday => 'Today';

  @override
  String get tlBooting => 'Booting';

  @override
  String lastReadingOn(String date) {
    return 'Last reading · $date';
  }

  @override
  String get badgeNeedUrea => 'Urea needed';

  @override
  String get badgeNoUrea => 'No urea';

  @override
  String get belowLimit => 'Below limit';

  @override
  String belowOfTen(String n) {
    return '$n of 10';
  }

  @override
  String limitValue(String v) {
    return 'Limit $v';
  }

  @override
  String get nextReadingToday => 'Next reading today';

  @override
  String nextReadingOn(String date) {
    return 'Next reading $date';
  }

  @override
  String readingStartsOn(String date) {
    return 'Readings start $date';
  }

  @override
  String get bestTimeHint => 'Best between 8 and 10 am';

  @override
  String get start => 'Start';

  @override
  String get startHint => 'Top leaf of 10 plants · about 3 min';

  @override
  String get fieldInfo => 'Field details';

  @override
  String get fieldName => 'Field name';

  @override
  String get fieldNameHint => 'e.g. Pond-side field';

  @override
  String get transplantedHint => 'Seedlings planted';

  @override
  String get directSeededShort => 'Direct seeded';

  @override
  String get directSeededHint => 'Sprouted seed sown';

  @override
  String get fieldArea => 'Field area';

  @override
  String get unitDecimal => 'Decimal';

  @override
  String get unitBigha => 'Bigha';

  @override
  String get unitKatha => 'Katha';

  @override
  String get unitAcre => 'Acre';

  @override
  String get variety => 'Rice variety';

  @override
  String get optional => '(optional)';

  @override
  String get varietyHint => 'e.g. BRRI dhan 87';

  @override
  String get saveField => 'Save';

  @override
  String daysAgo(String n) {
    return '$n days ago';
  }

  @override
  String get back => 'Back';

  @override
  String get listen => 'Listen';

  @override
  String get stopListening => 'Stop';

  @override
  String get noBanglaVoice =>
      'No Bangla voice on this phone. Download one in Settings › Language › Text-to-speech.';

  @override
  String get noVoice =>
      'No voice for reading aloud on this phone. Check Settings › Text-to-speech.';

  @override
  String get fieldSpeech =>
      'Enter your field details. Give the field a name. Choose the season, Aman or Boro. Choose the planting method, transplanted or direct seeded. Enter the transplanting or sowing date. Enter the field area in decimal, bigha, katha or acre. The rice variety is optional. Then tap Save.';

  @override
  String get chartTitle => 'Average LCC per reading';

  @override
  String get ureaZone => 'Urea zone';

  @override
  String get legendBelow => 'Below limit · apply urea';

  @override
  String get legendOk => 'OK';

  @override
  String get legendUrea => 'Urea applied';

  @override
  String todayValue(String v) {
    return 'Today $v';
  }

  @override
  String get allReadings => 'All readings';

  @override
  String readingsSummary(String n, String u) {
    return '$n readings · urea in $u';
  }

  @override
  String avgValue(String v) {
    return 'Avg $v';
  }

  @override
  String get kgUnit => 'kg';

  @override
  String get ureaWord => 'Urea';

  @override
  String get downloadReport => 'Download report';

  @override
  String get reportSaved => 'Report saved to Downloads';

  @override
  String get openFile => 'Open';

  @override
  String get reportFailed => 'Could not save the report';

  @override
  String get reportTitle => 'LCC reading report';

  @override
  String reportMade(String date) {
    return 'Made on $date';
  }

  @override
  String get reportDate => 'Date';

  @override
  String get reportBelow => 'Below limit';

  @override
  String get reportUrea => 'Urea (kg)';

  @override
  String reportTotalUrea(String kg) {
    return 'Total urea: $kg kg';
  }

  @override
  String get reportFooter => 'DLCC · following the BRRI/DAE LCC guide';

  @override
  String get historySpeech =>
      'Here are all past readings of your field. The chart shows the average LCC of each reading. Below the dashed line, urea is needed. The list shows each date, the average and how much urea was advised. Tap Download report to save everything on the phone.';

  @override
  String get reportAdvice => 'Advice';

  @override
  String get resultNeedUrea => 'Apply urea';

  @override
  String get resultNeedUreaSub => 'Nitrogen is low, top-dress today';

  @override
  String get resultOkSub => 'Leaf colour is fine, enough nitrogen';

  @override
  String get resultBootingSub => 'LCC is not used after booting';

  @override
  String get badgeToday => 'Today';

  @override
  String get badgeOk => 'OK';

  @override
  String get ureaNeededLine => 'of urea needed';

  @override
  String get ureaNotNeededLine => 'no urea needed';

  @override
  String get statArea => 'Field';

  @override
  String get statPerDecimal => 'Per decimal';

  @override
  String gramsValue(String g) {
    return '$g g';
  }

  @override
  String get statRule => 'Rule';

  @override
  String get leavesBelowLimit => 'leaves below limit';

  @override
  String ureaFromCount(String n) {
    return 'Urea at $n';
  }

  @override
  String get nextReadingLabel => 'Next reading';

  @override
  String inDays(String n) {
    return 'In $n days';
  }

  @override
  String get whatToDo => 'What to do now';

  @override
  String get stepWeed => 'Clear the weeds first';

  @override
  String get stepSpread => 'Spread evenly over shallow water';

  @override
  String get stepRain => 'Not just before heavy rain, it washes away';

  @override
  String get stepNoUrea => 'Do not apply urea now';

  @override
  String get stepCare => 'Look after water and weeds as usual';

  @override
  String stepRemeasure(String n) {
    return 'Measure again in $n days';
  }

  @override
  String get resultTrialNote =>
      'Test version: LCC colours are not yet lab-measured. Consult your agriculture office before applying fertilizer.';

  @override
  String resultSpeechUrea(String kg, String n, String date) {
    return 'Result: apply urea. Apply $kg kilograms of urea today. $n of 10 leaves are below the limit. Clear the weeds and spread it evenly over shallow water. Do not apply just before heavy rain. Next reading $date.';
  }

  @override
  String resultSpeechOk(String n, String date) {
    return 'Result: no urea needed now. The leaf colour is fine. $n of 10 leaves are below the limit. Do not apply urea now. Measure again on $date.';
  }

  @override
  String get reviewTitle => 'Check the leaves';

  @override
  String reviewIntro(String n) {
    return '$n leaves measured. Tap any photo to see it larger or take it again.';
  }

  @override
  String leafN(String n) {
    return 'Leaf $n';
  }

  @override
  String get tagLow => 'Low';

  @override
  String get tagOk => 'OK';

  @override
  String get retake => 'Retake';

  @override
  String retakeLeaf(String n) {
    return 'Retake leaf $n';
  }

  @override
  String get problemSmall => 'Leaf looked too small';

  @override
  String get problemGlare => 'Too bright';

  @override
  String get problemDark => 'Too dark';

  @override
  String get problemFar => 'Colour did not match';

  @override
  String get problemAmbiguous => 'Result not certain';

  @override
  String get mayNeedUrea => 'Urea may be needed';

  @override
  String get likelyNoUrea => 'Urea may not be needed';

  @override
  String legendBelowN(String n) {
    return 'Below $n';
  }

  @override
  String legendOkN(String n) {
    return 'OK $n';
  }

  @override
  String legendLeftN(String n) {
    return 'Left $n';
  }

  @override
  String get seeResult => 'See result';

  @override
  String get resultAfterAll => 'The result opens when all 10 are done';

  @override
  String leafFailedNext(String n, String reason) {
    return 'Leaf $n could not be measured: $reason. You can retake it later.';
  }

  @override
  String get checkLeaves => 'Check the leaves';

  @override
  String retakingLeaf(String n) {
    return 'Retaking leaf $n';
  }

  @override
  String get close => 'Close';

  @override
  String get reviewSpeech =>
      'Here are the photos and readings of the ten leaves. Tap a photo to see it larger, or take it again. A leaf in a red dashed box could not be measured; take it again. When all leaves are done, tap See result.';

  @override
  String get problemBlurry => 'Photo was blurred';

  @override
  String get camLeaves => '/ 10 leaves';

  @override
  String get camAim => 'Keep the middle of the leaf in the frame';

  @override
  String get camTake => 'Take photo';

  @override
  String get camMeasuring => 'Measuring…';

  @override
  String get camHoldStill => 'Hold still.';

  @override
  String get camOkTitle => 'All good';

  @override
  String get camOkBody => 'Light, leaf and phone are right. Hold still.';

  @override
  String get camNoLeafTitle => 'Looking for the leaf';

  @override
  String get camNoLeafBody =>
      'Bring the middle of the leaf into the dashed box.';

  @override
  String get camSmallTitle => 'Leaf looks too small';

  @override
  String get camSmallBody => 'Bring the phone closer to the leaf.';

  @override
  String get camGlareTitle => 'Too bright';

  @override
  String get camGlareBody =>
      'Turn your back to the sun and keep the leaf in your shadow.';

  @override
  String get camDarkTitle => 'Too dark';

  @override
  String get camDarkBody =>
      'Move to an open spot; the shade should not be too deep.';

  @override
  String get camBlurTitle => 'Picture is blurred';

  @override
  String get camBlurBody =>
      'Hold the phone a hand-span from the leaf and keep it still.';

  @override
  String get camMovingTitle => 'Phone is moving';

  @override
  String get camMovingBody => 'Keep your hand still.';

  @override
  String get camColourTitle => 'Colour does not match';

  @override
  String get camColourBody => 'Check the leaf is healthy and keep it in shade.';

  @override
  String get camUnsureTitle => 'Colour not clear';

  @override
  String get camUnsureBody => 'Hold still a moment; it will check again.';

  @override
  String get camNextTitle => 'Go to the next plant';

  @override
  String get camNextBody =>
      'Bring the top leaf of the next plant into the frame.';

  @override
  String camGotTitle(String n) {
    return 'Leaf $n taken';
  }

  @override
  String camGotBody(String v) {
    return 'LCC $v. Go to the next plant.';
  }

  @override
  String camFailTitle(String n) {
    return 'Leaf $n not measured';
  }

  @override
  String camFailBody(String reason) {
    return '$reason. You can retake it from the review.';
  }

  @override
  String get camAutoHint => 'Takes itself; you can also tap';

  @override
  String get camFixLightHint => 'Takes itself once the light is right';

  @override
  String get camFixHint => 'Takes itself once this is fixed';

  @override
  String get camSeeReview => 'See review →';

  @override
  String get tagGlare => 'Glare';

  @override
  String get tagDark => 'Dark';

  @override
  String get tagBlur => 'Blurred';

  @override
  String get tagMoving => 'Moving';

  @override
  String get tagFar => 'Too far';

  @override
  String get tagColour => 'Colour';

  @override
  String get camGuide => 'Guide';

  @override
  String get camVoiceOn => 'Voice guidance on';

  @override
  String get camVoiceOff => 'Voice guidance off';

  @override
  String get camStopTitle => 'Stop measuring?';

  @override
  String get camStopBody => 'The leaves taken so far will be lost.';

  @override
  String get camStop => 'Stop';

  @override
  String get camContinue => 'Continue';

  @override
  String get camStarting => 'Starting camera…';

  @override
  String get camRetry => 'Try again';

  @override
  String get okGotIt => 'OK';

  @override
  String get continueMeasuring => 'Continue measuring';

  @override
  String get notTakenYet => 'Not taken yet';

  @override
  String guideStep(String n, String total) {
    return 'Step $n of $total';
  }

  @override
  String get guideNext => 'Next step';

  @override
  String get guideSkip => 'Skip';

  @override
  String get guideStart => 'Start measuring';

  @override
  String get guideDone => 'OK';

  @override
  String get g1Chip => 'Leaf';

  @override
  String get g1Title => 'The top fully open leaf';

  @override
  String get g1Body =>
      'Not the new rolled leaf, but the fully open leaf just below it. Don\'t tear it off; leave it on the plant.';

  @override
  String get g2Chip => 'Shade';

  @override
  String get g2Title => 'Keep the leaf in your shade';

  @override
  String get g2Body =>
      'Stand with the sun at your back so the leaf is in your body\'s shadow. In direct sun the leaf shines and the colour comes out wrong.';

  @override
  String get g3Chip => 'White paper';

  @override
  String get g3Title => 'Hold white paper behind it';

  @override
  String get g3Body =>
      'If you can, hold a sheet of white paper behind the leaf. It helps the camera see the leaf\'s true colour.';

  @override
  String get g4Chip => '10 plants';

  @override
  String get g4Title => '10 plants across the field';

  @override
  String get g4Body =>
      'Walk a zigzag a little way in from the bund and measure leaves of 10 different hills. Skip leaves with disease or insect damage.';

  @override
  String get g5Chip => 'Steady';

  @override
  String get g5Title => 'Hold the phone steady';

  @override
  String get g5Body =>
      'Bring the middle of the leaf into the frame and hold the phone still, a hand span away. When all is right the app takes the photo itself.';

  @override
  String get gFlagLeaf => 'Flag leaf';

  @override
  String get gMeasureThis => 'Measure this leaf';

  @override
  String get gEar => 'Panicle';

  @override
  String get gLowerLeaf => 'Lower leaf';

  @override
  String get gStem => 'Stem';

  @override
  String get gSunBehind => 'Sun behind you';

  @override
  String get gLeafInShade => 'Leaf in shade';

  @override
  String get gWhitePaper => 'White paper';

  @override
  String get gZigzag => 'Zigzag';

  @override
  String get gHandSpan => 'A hand span';

  @override
  String get gAuto => 'Takes it itself';

  @override
  String get helpHowTitle => 'How to measure';

  @override
  String get helpHowBody =>
      'Bring the top fully open leaf into the frame, in shade. After leaves of 10 plants the app shows the result.';

  @override
  String get helpSeeSteps => 'See the steps';

  @override
  String get helpChartTitle => 'Leaf Color Chart (LCC)';

  @override
  String get helpChartBody =>
      'Pale yellowish green (2, 3) means low nitrogen; dark green (4, 5) means enough. The app matches the leaf colour to this chart. Between two panels the value is 2.5, 3.5 or 4.5.';

  @override
  String get helpChartLight => 'Low nitrogen';

  @override
  String get helpChartDark => 'Enough';

  @override
  String get helpRuleTitle => 'When to apply urea';

  @override
  String get helpRuleBody =>
      'If 6 or more of the 10 leaves are below the limit, apply urea now. The limit is 3.5 for transplanted rice and 3 for direct-seeded rice. Then measure every 10 days until booting.';

  @override
  String get helpContactTitle => 'Contact';

  @override
  String get helpSourceTitle => 'Source';

  @override
  String get helpAppTitle => 'About the app';

  @override
  String get helpOffline =>
      'The app works fully offline. Photos never leave the phone and are deleted after the measurement.';
}
