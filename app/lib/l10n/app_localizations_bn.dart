// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'NF LCC';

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
      'পরীক্ষামূলক সংস্করণ: LCC রঙ এখনো ল্যাবে মাপা হয়নি। সার দেওয়ার আগে কৃষি অফিসের পরামর্শ নিন।';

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
}
