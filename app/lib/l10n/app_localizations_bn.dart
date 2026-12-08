// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'DLCC';

  @override
  String get tagline => 'পাতা দেখে সার দিন';

  @override
  String get language => 'ভাষা';

  @override
  String get home => 'হোম';

  @override
  String get myField => 'আমার জমি';

  @override
  String get noFieldYet => 'এখনো জমির তথ্য দেওয়া হয়নি';

  @override
  String get setUpField => 'জমির তথ্য দিন';

  @override
  String get editField => 'জমির তথ্য বদলান';

  @override
  String get season => 'মৌসুম';

  @override
  String get aman => 'আমন';

  @override
  String get boro => 'বোরো';

  @override
  String get method => 'চাষের ধরন';

  @override
  String get transplanted => 'রোপা';

  @override
  String get directSeeded => 'বোনা (গজানো বীজ)';

  @override
  String get plantingDateTransplanted => 'রোপণের তারিখ';

  @override
  String get plantingDateDirect => 'বীজ বপনের তারিখ';

  @override
  String get area => 'জমির পরিমাণ (শতাংশ)';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get startScan => 'স্ক্যান শুরু করুন';

  @override
  String get lccScale => 'LCC স্কেল';

  @override
  String get lastResult => 'গতবারের ফলাফল';

  @override
  String get noResultYet => 'এখনো কোনো মাপ নেই';

  @override
  String get prepTitle => 'মাপার আগে';

  @override
  String get prepLeaf =>
      'গাছের সবচেয়ে উপরের পুরোপুরি বের হওয়া পাতার মাঝের অংশ মাপুন';

  @override
  String get prepShade =>
      'পাতাটি নিজের শরীরের ছায়ায় রাখুন, সূর্য পেছনে রাখুন';

  @override
  String get prepHealthy =>
      'রোগ, পোকা ও দাগমুক্ত সুস্থ পাতা বাছুন; পাতা ছিঁড়বেন না';

  @override
  String get prepTen => 'জমির বিভিন্ন জায়গা থেকে ১০টি গোছার পাতা মাপুন';

  @override
  String get iUnderstand => 'বুঝেছি, শুরু করি';

  @override
  String get scanHint => 'পাতাটি সবুজ ফ্রেমের ভেতরে রাখুন';

  @override
  String get capture => 'মাপুন';

  @override
  String leafCounter(String count, String total) {
    return 'পাতা $count/$total';
  }

  @override
  String leafRecorded(String n, String value) {
    return '$n নম্বর পাতা নেওয়া হয়েছে: LCC $value';
  }

  @override
  String get rescan => 'আবার মাপুন';

  @override
  String get reasonNoLeaf => 'ফ্রেমে পাতা পাওয়া যায়নি';

  @override
  String get reasonLeafSmall => 'পাতাটি ফ্রেমে আরও কাছে আনুন';

  @override
  String get reasonGlare => 'আলো বেশি — পাতাটি শরীরের ছায়ায় আনুন';

  @override
  String get reasonDark => 'আলো কম — একটু আলোর দিকে যান';

  @override
  String get reasonFar => 'রঙ চার্টের সাথে মিলছে না — আবার চেষ্টা করুন';

  @override
  String get reasonAmbiguous => 'ফলাফল নিশ্চিত নয় — আবার মাপুন';

  @override
  String get undo => 'শেষটা বাদ দিন';

  @override
  String get resultTitle => 'ফলাফল';

  @override
  String get applyUrea => 'ইউরিয়া সার দিন';

  @override
  String get noUrea => 'এখন সার লাগবে না';

  @override
  String get tooEarly => 'এখনো মাপার সময় হয়নি';

  @override
  String get stopBooting => 'থোড় এসে গেছে — আর মাপার দরকার নেই';

  @override
  String ureaAmount(String kg) {
    return '$kg কেজি ইউরিয়া';
  }

  @override
  String belowCount(String n, String thr) {
    return '১০টির মধ্যে $nটি পাতা $thr-এর কম';
  }

  @override
  String nextMeasure(String date) {
    return 'পরের মাপ: $date';
  }

  @override
  String get averageLcc => 'গড় LCC';

  @override
  String get done => 'শেষ';

  @override
  String get history => 'ইতিহাস';

  @override
  String get help => 'সাহায্য';

  @override
  String get placeholderWarning =>
      'পরীক্ষামূলক সংস্করণ: LCC রং একটি ফোনে তোলা আসল চার্টের ছবি থেকে নেওয়া, ল্যাবে মাপা নয়। সার দেওয়ার আগে কৃষি অফিসের পরামর্শ নিন।';

  @override
  String get helpContacts =>
      'যোগাযোগ: উপজেলা কৃষি অফিস (DAE), অথবা পরিচালক (গবেষণা), বাংলাদেশ ধান গবেষণা ইনস্টিটিউট, গাজীপুর।';

  @override
  String get helpSource =>
      'নিয়মের উৎস: BRRI ও DAE-এর এলসিসি ব্যবহার নির্দেশিকা। LCC রঙ: IRRI Leaf Color Chart।';

  @override
  String get cameraDenied => 'ক্যামেরার অনুমতি দিন';

  @override
  String get licenses => 'লাইসেন্স';

  @override
  String get fieldNav => 'জমি';

  @override
  String get change => 'বদলান';

  @override
  String get addField => 'যোগ করুন';

  @override
  String get daysAfterTransplant => 'রোপণের পর';

  @override
  String get daysAfterSowing => 'বপনের পর';

  @override
  String daysCount(String n) {
    return '$n দিন';
  }

  @override
  String measuredTimes(String n) {
    return '$n বার মাপা হয়েছে';
  }

  @override
  String get tlTransplant => 'রোপণ';

  @override
  String get tlSowing => 'বপন';

  @override
  String get tlStart => 'মাপা শুরু';

  @override
  String get tlToday => 'আজ';

  @override
  String get tlBooting => 'থোড়';

  @override
  String lastReadingOn(String date) {
    return 'শেষ মাপ · $date';
  }

  @override
  String get badgeNeedUrea => 'সার লাগবে';

  @override
  String get badgeNoUrea => 'সার লাগেনি';

  @override
  String get belowLimit => 'সীমার নিচে';

  @override
  String belowOfTen(String n) {
    return '১০টির $nটি';
  }

  @override
  String limitValue(String v) {
    return 'সীমা $v';
  }

  @override
  String get nextReadingToday => 'পরের মাপ আজ';

  @override
  String nextReadingOn(String date) {
    return 'পরের মাপ $date';
  }

  @override
  String readingStartsOn(String date) {
    return 'মাপা শুরু $date';
  }

  @override
  String get bestTimeHint => 'সকাল ৮-১০টায় মাপলে ভালো';

  @override
  String get start => 'শুরু করুন';

  @override
  String get startHint => '১০টি গাছের উপরের পাতা · প্রায় ৩ মিনিট';

  @override
  String get fieldInfo => 'জমির তথ্য';

  @override
  String get fieldName => 'জমির নাম';

  @override
  String get fieldNameHint => 'যেমন: পুকুরপাড়ের জমি';

  @override
  String get transplantedHint => 'চারা লাগানো';

  @override
  String get directSeededShort => 'বোনা';

  @override
  String get directSeededHint => 'গজানো বীজ বপন';

  @override
  String get fieldArea => 'জমির পরিমাণ';

  @override
  String get unitDecimal => 'শতাংশ';

  @override
  String get unitBigha => 'বিঘা';

  @override
  String get unitKatha => 'কাঠা';

  @override
  String get unitAcre => 'একর';

  @override
  String get variety => 'ধানের জাত';

  @override
  String get optional => '(ইচ্ছা হলে)';

  @override
  String get varietyHint => 'যেমন: ব্রি ধান ৮৭';

  @override
  String get saveField => 'সংরক্ষণ করুন';

  @override
  String daysAgo(String n) {
    return '$n দিন আগে';
  }

  @override
  String get back => 'ফিরে যান';

  @override
  String get listen => 'শুনুন';

  @override
  String get stopListening => 'থামান';

  @override
  String get noBanglaVoice =>
      'এই ফোনে বাংলা ভয়েস নেই। সেটিংস › ভাষা › টেক্সট-টু-স্পিচ থেকে বাংলা ভয়েস নামিয়ে নিন।';

  @override
  String get noVoice =>
      'এই ফোনে পড়ে শোনানোর ভয়েস নেই। সেটিংস › টেক্সট-টু-স্পিচ দেখুন।';

  @override
  String get fieldSpeech =>
      'জমির তথ্য দিন। জমির একটা নাম লিখুন। মৌসুম বাছুন, আমন না বোরো। চাষের ধরন বাছুন, রোপা না বোনা। চারা লাগানোর বা বীজ বোনার তারিখ দিন। জমির পরিমাণ লিখুন, শতাংশ, বিঘা, কাঠা বা একরে। ধানের জাত দেওয়া ইচ্ছা হলে। শেষে সংরক্ষণ করুন চাপুন।';

  @override
  String get chartTitle => 'গড় LCC, প্রতি মাপে';

  @override
  String get ureaZone => 'সার দেওয়ার এলাকা';

  @override
  String get legendBelow => 'সীমার নিচে · সার দিন';

  @override
  String get legendOk => 'ঠিক আছে';

  @override
  String get legendUrea => 'ইউরিয়া দেওয়া';

  @override
  String todayValue(String v) {
    return 'আজ $v';
  }

  @override
  String get allReadings => 'সব মাপ';

  @override
  String readingsSummary(String n, String u) {
    return '$nটি মাপ · $uটিতে সার';
  }

  @override
  String avgValue(String v) {
    return 'গড় $v';
  }

  @override
  String get kgUnit => 'কেজি';

  @override
  String get ureaWord => 'ইউরিয়া';

  @override
  String get downloadReport => 'রিপোর্ট ডাউনলোড করুন';

  @override
  String get reportSaved => 'রিপোর্ট Downloads ফোল্ডারে সেভ হয়েছে';

  @override
  String get openFile => 'খুলুন';

  @override
  String get reportFailed => 'রিপোর্ট সেভ করা যায়নি';

  @override
  String get reportTitle => 'LCC মাপের রিপোর্ট';

  @override
  String reportMade(String date) {
    return 'তৈরি: $date';
  }

  @override
  String get reportDate => 'তারিখ';

  @override
  String get reportBelow => 'সীমার নিচে';

  @override
  String get reportUrea => 'ইউরিয়া (কেজি)';

  @override
  String reportTotalUrea(String kg) {
    return 'মোট ইউরিয়া: $kg কেজি';
  }

  @override
  String get reportFooter => 'DLCC · BRRI/DAE এলসিসি নির্দেশিকা অনুযায়ী';

  @override
  String get historySpeech =>
      'এখানে আপনার জমির আগের সব মাপ আছে। উপরের গ্রাফে প্রতিবারের গড় LCC দেখানো হয়েছে। দাগ দেওয়া লাইনের নিচে গেলে সার দিতে হয়। নিচে প্রতিটি মাপের তারিখ, গড় আর কত কেজি ইউরিয়া দিতে হয়েছে তা আছে। রিপোর্ট ডাউনলোড করুন চাপলে পুরো হিসাব ফোনে সেভ হবে।';

  @override
  String get reportAdvice => 'পরামর্শ';

  @override
  String get resultNeedUrea => 'সার দিতে হবে';

  @override
  String get resultNeedUreaSub => 'নাইট্রোজেন কম, তাই আজই উপরি প্রয়োগ';

  @override
  String get resultOkSub => 'পাতার রং ঠিক আছে, নাইট্রোজেন যথেষ্ট';

  @override
  String get resultBootingSub => 'থোড় আসার পর LCC দিয়ে মাপা হয় না';

  @override
  String get badgeToday => 'আজই';

  @override
  String get badgeOk => 'ঠিক আছে';

  @override
  String get ureaNeededLine => 'ইউরিয়া সার লাগবে';

  @override
  String get ureaNotNeededLine => 'ইউরিয়া লাগবে না';

  @override
  String get statArea => 'জমি';

  @override
  String get statPerDecimal => 'প্রতি শতাংশে';

  @override
  String gramsValue(String g) {
    return '$g গ্রাম';
  }

  @override
  String get statRule => 'নিয়ম';

  @override
  String get leavesBelowLimit => 'পাতা সীমার নিচে';

  @override
  String ureaFromCount(String n) {
    return '$nটি হলেই সার';
  }

  @override
  String get nextReadingLabel => 'পরের মাপ';

  @override
  String inDays(String n) {
    return '$n দিন পর';
  }

  @override
  String get whatToDo => 'এখন কী করবেন';

  @override
  String get stepWeed => 'আগাছা পরিষ্কার করে নিন';

  @override
  String get stepSpread => 'ছিপছিপে পানিতে সমানভাবে ছিটান';

  @override
  String get stepRain => 'ভারী বৃষ্টির ঠিক আগে দেবেন না, ধুয়ে যাবে';

  @override
  String get stepNoUrea => 'এখন ইউরিয়া দেবেন না';

  @override
  String get stepCare => 'পানি ও আগাছা স্বাভাবিকভাবে দেখাশোনা করুন';

  @override
  String stepRemeasure(String n) {
    return '$n দিন পর আবার মাপুন';
  }

  @override
  String get resultTrialNote =>
      'পরীক্ষামূলক: LCC রং এখনো ল্যাবে মাপা হয়নি। সার দেওয়ার আগে কৃষি অফিসের পরামর্শ নিন।';

  @override
  String resultSpeechUrea(String kg, String n, String date) {
    return 'ফলাফল: সার দিতে হবে। আজই $kg কেজি ইউরিয়া সার দিন। দশটির মধ্যে $nটি পাতা সীমার নিচে। আগাছা পরিষ্কার করে ছিপছিপে পানিতে সমানভাবে ছিটান। ভারী বৃষ্টির ঠিক আগে দেবেন না। পরের মাপ $date।';
  }

  @override
  String resultSpeechOk(String n, String date) {
    return 'ফলাফল: এখন সার লাগবে না। পাতার রং ঠিক আছে। দশটির মধ্যে $nটি পাতা সীমার নিচে। এখন ইউরিয়া দেবেন না। $date আবার মাপুন।';
  }

  @override
  String get reviewTitle => 'পাতাগুলো দেখে নিন';

  @override
  String reviewIntro(String n) {
    return '$nটি পাতা ঠিকমতো মাপা হয়েছে। যেকোনো ছবিতে ট্যাপ করে বড় করে দেখুন বা আবার তুলুন।';
  }

  @override
  String leafN(String n) {
    return 'পাতা $n';
  }

  @override
  String get tagLow => 'কম';

  @override
  String get tagOk => 'ঠিক';

  @override
  String get retake => 'আবার তুলুন';

  @override
  String retakeLeaf(String n) {
    return 'পাতা $n আবার তুলুন';
  }

  @override
  String get problemSmall => 'পাতা ছোট দেখা গেছে';

  @override
  String get problemGlare => 'আলো বেশি ছিল';

  @override
  String get problemDark => 'আলো কম ছিল';

  @override
  String get problemFar => 'রং চার্টে মেলেনি';

  @override
  String get problemAmbiguous => 'ফল নিশ্চিত নয়';

  @override
  String get mayNeedUrea => 'সার লাগতে পারে';

  @override
  String get likelyNoUrea => 'সার না-ও লাগতে পারে';

  @override
  String legendBelowN(String n) {
    return 'নিচে $n';
  }

  @override
  String legendOkN(String n) {
    return 'ঠিক $n';
  }

  @override
  String legendLeftN(String n) {
    return 'বাকি $n';
  }

  @override
  String get seeResult => 'ফলাফল দেখুন';

  @override
  String get resultAfterAll => '১০টি ঠিক হলে ফলাফল খুলবে';

  @override
  String leafFailedNext(String n, String reason) {
    return '$n নম্বর পাতা মাপা যায়নি: $reason। পরে আবার তুলবেন।';
  }

  @override
  String get checkLeaves => 'পাতাগুলো দেখুন';

  @override
  String retakingLeaf(String n) {
    return 'পাতা $n আবার তুলছেন';
  }

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get reviewSpeech =>
      'এখানে দশটি পাতার ছবি আর মাপ আছে। কোনো ছবিতে ট্যাপ করলে বড় করে দেখা যাবে, চাইলে আবার তুলতে পারবেন। লাল দাগের ঘরের পাতা মাপা যায়নি, সেটা আবার তুলুন। সব পাতা ঠিক হলে ফলাফল দেখুন চাপুন।';

  @override
  String get problemBlurry => 'ছবি ঝাপসা হয়েছে';

  @override
  String get camLeaves => '/ ১০ পাতা';

  @override
  String get camAim => 'পাতার মাঝখান ফ্রেমে রাখুন';

  @override
  String get camTake => 'ছবি তুলুন';

  @override
  String get camMeasuring => 'মাপা হচ্ছে…';

  @override
  String get camHoldStill => 'স্থির রাখুন।';

  @override
  String get camOkTitle => 'সব ঠিক আছে';

  @override
  String get camOkBody => 'আলো, পাতা আর ফোন ঠিক আছে। স্থির রাখুন।';

  @override
  String get camNoLeafTitle => 'পাতা খুঁজছি';

  @override
  String get camNoLeafBody => 'পাতার মাঝখান দাগ দেওয়া ঘরে আনুন।';

  @override
  String get camSmallTitle => 'পাতা ছোট দেখাচ্ছে';

  @override
  String get camSmallBody => 'ফোন পাতার আরও কাছে আনুন।';

  @override
  String get camGlareTitle => 'আলো বেশি';

  @override
  String get camGlareBody => 'রোদের দিকে পিঠ দিন, পাতা শরীরের ছায়ায় আনুন।';

  @override
  String get camDarkTitle => 'আলো কম';

  @override
  String get camDarkBody => 'খোলা জায়গায় যান, ছায়া যেন খুব গাঢ় না হয়।';

  @override
  String get camBlurTitle => 'ছবি ঝাপসা';

  @override
  String get camBlurBody => 'ফোন পাতা থেকে এক বিঘত দূরে রেখে স্থির রাখুন।';

  @override
  String get camMovingTitle => 'ফোন নড়ছে';

  @override
  String get camMovingBody => 'হাত স্থির রাখুন।';

  @override
  String get camColourTitle => 'রং মিলছে না';

  @override
  String get camColourBody => 'পাতাটি সুস্থ কিনা দেখুন, পাতা ছায়ায় রাখুন।';

  @override
  String get camUnsureTitle => 'রং পরিষ্কার নয়';

  @override
  String get camUnsureBody => 'একটু স্থির রাখুন, নিজে থেকেই আবার দেখবে।';

  @override
  String get camNextTitle => 'পরের গাছের পাতা ধরুন';

  @override
  String get camNextBody => 'পরের গাছের সবচেয়ে উপরের পাতা ফ্রেমে আনুন।';

  @override
  String camGotTitle(String n) {
    return 'পাতা $n নেওয়া হয়েছে';
  }

  @override
  String camGotBody(String v) {
    return 'LCC $v। পরের গাছের পাতা ধরুন।';
  }

  @override
  String camFailTitle(String n) {
    return 'পাতা $n মাপা যায়নি';
  }

  @override
  String camFailBody(String reason) {
    return '$reason। পরে রিভিউতে আবার তুলবেন।';
  }

  @override
  String get camAutoHint => 'নিজে থেকেই উঠবে, চাইলে নিজেও তুলুন';

  @override
  String get camFixLightHint => 'আলো ঠিক হলে নিজে থেকেই উঠবে';

  @override
  String get camFixHint => 'ঠিক হলে নিজে থেকেই উঠবে';

  @override
  String get camSeeReview => 'রিভিউ দেখুন →';

  @override
  String get tagGlare => 'ঝলক';

  @override
  String get tagDark => 'অন্ধকার';

  @override
  String get tagBlur => 'ঝাপসা';

  @override
  String get tagMoving => 'নড়ছে';

  @override
  String get tagFar => 'দূরে';

  @override
  String get tagColour => 'রং';

  @override
  String get camGuide => 'নির্দেশনা';

  @override
  String get camVoiceOn => 'কথা বলে সাহায্য চালু';

  @override
  String get camVoiceOff => 'কথা বলে সাহায্য বন্ধ';

  @override
  String get camStopTitle => 'মাপা বন্ধ করবেন?';

  @override
  String get camStopBody => 'এখন পর্যন্ত নেওয়া পাতাগুলো মুছে যাবে।';

  @override
  String get camStop => 'বন্ধ করুন';

  @override
  String get camContinue => 'চালিয়ে যান';

  @override
  String get camStarting => 'ক্যামেরা চালু হচ্ছে…';

  @override
  String get camRetry => 'আবার চেষ্টা করুন';

  @override
  String get okGotIt => 'ঠিক আছে';

  @override
  String get continueMeasuring => 'মাপা চালিয়ে যান';

  @override
  String get notTakenYet => 'এখনো তোলা হয়নি';

  @override
  String guideStep(String n, String total) {
    return 'ধাপ $n / $total';
  }

  @override
  String get guideNext => 'পরের ধাপ';

  @override
  String get guideSkip => 'বাদ দিন';

  @override
  String get guideStart => 'মাপা শুরু করুন';

  @override
  String get guideDone => 'ঠিক আছে';

  @override
  String get g1Chip => 'পাতা';

  @override
  String get g1Title => 'সবচেয়ে উপরের পুরো খোলা পাতা';

  @override
  String get g1Body =>
      'একদম নতুন গোটানো পাতা নয়, তার ঠিক নিচের পুরো খোলা পাতাটি নিন। পাতা ছিঁড়বেন না, গাছেই থাকুক।';

  @override
  String get g2Chip => 'ছায়া';

  @override
  String get g2Title => 'পাতা নিজের ছায়ায় রাখুন';

  @override
  String get g2Body =>
      'সূর্যকে পিঠের দিকে রেখে দাঁড়ান, যাতে পাতাটি আপনার শরীরের ছায়ায় পড়ে। সরাসরি রোদে পাতা চকচক করে, রং ভুল আসে।';

  @override
  String get g3Chip => 'সাদা কাগজ';

  @override
  String get g3Title => 'পেছনে সাদা কাগজ ধরুন';

  @override
  String get g3Body =>
      'সম্ভব হলে পাতার পেছনে একটা সাদা কাগজ বা খাতার পাতা ধরুন। তাতে ক্যামেরা পাতার আসল রং ঠিকমতো দেখে।';

  @override
  String get g4Chip => '১০টি গাছ';

  @override
  String get g4Title => 'জমির ১০ জায়গার ১০টি গাছ';

  @override
  String get g4Body =>
      'আইল থেকে একটু ভেতরে গিয়ে আঁকাবাঁকা পথে হেঁটে ১০টি আলাদা গোছার পাতা মাপুন। রোগ বা পোকা লাগা পাতা বাদ দিন।';

  @override
  String get g5Chip => 'স্থির';

  @override
  String get g5Title => 'ফোন স্থির রাখুন';

  @override
  String get g5Body =>
      'পাতার মাঝখান ফ্রেমের ভেতরে এনে ফোন এক বিঘত দূরে স্থির ধরুন। সব ঠিক থাকলে অ্যাপ নিজেই ছবি তুলবে।';

  @override
  String get gFlagLeaf => 'ফ্ল্যাগ লিফ';

  @override
  String get gMeasureThis => 'এই পাতা মাপুন';

  @override
  String get gEar => 'শীষ';

  @override
  String get gLowerLeaf => 'নিচের পাতা';

  @override
  String get gStem => 'কাণ্ড';

  @override
  String get gSunBehind => 'সূর্য পেছনে';

  @override
  String get gLeafInShade => 'পাতা ছায়ায়';

  @override
  String get gWhitePaper => 'সাদা কাগজ';

  @override
  String get gZigzag => 'আঁকাবাঁকা পথে';

  @override
  String get gHandSpan => 'এক বিঘত';

  @override
  String get gAuto => 'নিজেই তুলবে';

  @override
  String get helpHowTitle => 'কীভাবে মাপবেন';

  @override
  String get helpHowBody =>
      'গাছের সবচেয়ে উপরের পুরো খোলা পাতা ছায়ায় রেখে ফ্রেমে আনুন। ১০টি গাছের পাতা মাপলে অ্যাপ ফল দেখাবে।';

  @override
  String get helpSeeSteps => 'ধাপে ধাপে দেখুন';

  @override
  String get helpChartTitle => 'পাতার রং চার্ট (LCC)';

  @override
  String get helpChartBody =>
      'হালকা হলুদাভ সবুজ পাতা (২, ৩) মানে নাইট্রোজেন কম; গাঢ় সবুজ (৪, ৫) মানে যথেষ্ট। অ্যাপ পাতার রং এই চার্টের সাথে মিলিয়ে মান দেয়। দুই ঘরের মাঝামাঝি হলে মান হয় ২.৫, ৩.৫ বা ৪.৫।';

  @override
  String get helpChartLight => 'নাইট্রোজেন কম';

  @override
  String get helpChartDark => 'যথেষ্ট';

  @override
  String get helpRuleTitle => 'ইউরিয়া কখন দেবেন';

  @override
  String get helpRuleBody =>
      '১০টি পাতার মধ্যে ৬টি বা তার বেশি পাতা সীমার নিচে হলে এখনই ইউরিয়া দিন। রোপা ধানে সীমা ৩.৫, বোনা ধানে ৩। এরপর ১০ দিন পরপর মাপুন, থোড় আসা পর্যন্ত।';

  @override
  String get helpContactTitle => 'যোগাযোগ';

  @override
  String get helpSourceTitle => 'তথ্যের উৎস';

  @override
  String get helpAppTitle => 'অ্যাপ সম্পর্কে';

  @override
  String get helpOffline =>
      'অ্যাপ পুরোপুরি ইন্টারনেট ছাড়া চলে। ছবি ফোনের বাইরে কোথাও যায় না, মাপা শেষে মুছে যায়।';
}
