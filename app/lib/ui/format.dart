import 'package:flutter/widgets.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';

const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

bool isBn(BuildContext c) => Localizations.localeOf(c).languageCode == 'bn';

/// Uses Bangla digits in Bangla mode, ASCII digits in English mode.
String digits(BuildContext c, String s) =>
    isBn(c) ? s.replaceAllMapped(RegExp('[0-9]'), (m) => _bnDigits[int.parse(m[0]!)]) : s;

String num1(BuildContext c, double v) =>
    digits(c, v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1));

String num2(BuildContext c, double v) {
  var s = v.toStringAsFixed(2);
  s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return digits(c, s);
}

const _bnMonths = [
  'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
  'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
];
const _enMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

const _enMonthsFull = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _bnWeekdays = ['সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার', 'রবিবার'];
const _enWeekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// "২৭ নভেম্বর" / "27 November" (no year).
String dayMonth(BuildContext c, DateTime d) => isBn(c)
    ? digits(c, '${d.day} ${_bnMonths[d.month - 1]}')
    : '${d.day} ${_enMonthsFull[d.month - 1]}';

/// "সোমবার, ৭ ডিসেম্বর" / "Monday, 7 December".
String weekdayDate(BuildContext c, DateTime d) =>
    '${isBn(c) ? _bnWeekdays[d.weekday - 1] : _enWeekdays[d.weekday - 1]}, ${dayMonth(c, d)}';

/// Bangla part of day used before a 12-hour time.
String bnDayPart(int hour) {
  if (hour >= 4 && hour < 6) return 'ভোর';
  if (hour >= 6 && hour < 12) return 'সকাল';
  if (hour >= 12 && hour < 15) return 'দুপুর';
  if (hour >= 15 && hour < 18) return 'বিকাল';
  if (hour >= 18 && hour < 20) return 'সন্ধ্যা';
  return 'রাত';
}

/// "সকাল ০৯:৪৫:৩৪" / "9:45:34 AM".
String clock(BuildContext c, DateTime t) {
  final h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  String two(int v) => v.toString().padLeft(2, '0');
  if (isBn(c)) return '${bnDayPart(t.hour)} ${digits(c, '${two(h12)}:${two(t.minute)}:${two(t.second)}')}';
  return '$h12:${two(t.minute)}:${two(t.second)} ${t.hour < 12 ? 'AM' : 'PM'}';
}

String date(BuildContext c, DateTime d) => isBn(c)
    ? digits(c, '${d.day} ${_bnMonths[d.month - 1]} ${d.year}')
    : '${d.day} ${_enMonths[d.month - 1]} ${d.year}';

/// Name of an area unit in the current language.
String areaUnitLabel(AppLocalizations t, AreaUnit u) => switch (u) {
      AreaUnit.decimal => t.unitDecimal,
      AreaUnit.bigha => t.unitBigha,
      AreaUnit.katha => t.unitKatha,
      AreaUnit.acre => t.unitAcre,
    };

/// Parses a number typed with ASCII or Bangla digits.
double? parseNumber(String s) => double.tryParse(s
    .trim()
    .replaceAllMapped(RegExp('[০-৯]'), (m) => '${_bnDigits.indexOf(m[0]!)}'));

const _bnMonthsShort = [
  'জানু', 'ফেব্রু', 'মার্চ', 'এপ্রি', 'মে', 'জুন',
  'জুলা', 'আগ', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে',
];

/// Short month name: "ডিসে" / "Dec".
String monthShort(BuildContext c, DateTime d) =>
    isBn(c) ? _bnMonthsShort[d.month - 1] : _enMonths[d.month - 1];

/// "৭ ডিসে" / "7 Dec".
String dayMonthShort(BuildContext c, DateTime d) => '${digits(c, '${d.day}')} ${monthShort(c, d)}';

/// Short reason a leaf has to be retaken.
String problemText(AppLocalizations t, LeafProblem p) => switch (p) {
      LeafProblem.leafSmall => t.problemSmall,
      LeafProblem.glare => t.problemGlare,
      LeafProblem.dark => t.problemDark,
      LeafProblem.far => t.problemFar,
      LeafProblem.ambiguous => t.problemAmbiguous,
      LeafProblem.blurry => t.problemBlurry,
    };
