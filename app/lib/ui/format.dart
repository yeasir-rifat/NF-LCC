import 'package:flutter/widgets.dart';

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

String date(BuildContext c, DateTime d) => isBn(c)
    ? digits(c, '${d.day} ${_bnMonths[d.month - 1]} ${d.year}')
    : '${d.day} ${_enMonths[d.month - 1]} ${d.year}';
