// Urea advice exactly as printed on the BRRI/DAE "এলসিসি ব্যবহার নির্দেশিকা" card.
// Port of prototype/lcc/decision.py.

enum Season { aman, boro }

enum Method { transplanted, directSeeded }

/// Units the farmer can enter the field area in. Area is always stored in
/// decimal (শতাংশ); 1 bigha = 33 decimal as on the BRRI/DAE card,
/// 1 katha = 1/20 bigha, 1 acre = 100 decimal.
enum AreaUnit {
  decimal(1),
  bigha(33),
  katha(1.65),
  acre(100);

  final double decimals;
  const AreaUnit(this.decimals);
}

enum AdviceStatus { tooEarly, stopBooting, applyUrea, noUrea }

const Map<(Method, Season), int> startDay = {
  (Method.transplanted, Season.boro): 21,
  (Method.transplanted, Season.aman): 15,
  (Method.directSeeded, Season.aman): 15,
  (Method.directSeeded, Season.boro): 25,
};
const Map<Method, double> threshold = {Method.transplanted: 3.5, Method.directSeeded: 3.0};
const Map<Season, double> ureaKgPer33Decimal = {Season.aman: 7.5, Season.boro: 9.0};
const int readingsPerField = 10;
const int minBelow = 6;
const int intervalDays = 10;
const int recheckDays = 5;

/// LCC readings are 2..5 in 0.5 steps (card rule 5: midway = average of two panels).
bool isValidReading(double r) => r >= 2 && r <= 5 && (r * 2) == (r * 2).roundToDouble();

class FieldInfo {
  final Season season;
  final Method method;
  final DateTime plantingDate; // transplanting date, or sowing date for direct seeded
  final double areaDecimal; // শতাংশ
  final DateTime? bootingDate; // থোড় এলে মাপা বন্ধ
  final String? name; // farmer's own name for the field
  final String? variety; // rice variety, optional
  final AreaUnit areaUnit; // unit the area was entered in (display only)

  const FieldInfo({
    required this.season,
    required this.method,
    required this.plantingDate,
    required this.areaDecimal,
    this.bootingDate,
    this.name,
    this.variety,
    this.areaUnit = AreaUnit.decimal,
  });

  /// Area in the unit the farmer entered it in.
  double get areaInUnit => areaDecimal / areaUnit.decimals;

  Map<String, Object?> toJson() => {
        'season': season.name,
        'method': method.name,
        'plantingDate': plantingDate.toIso8601String(),
        'areaDecimal': areaDecimal,
        'bootingDate': bootingDate?.toIso8601String(),
        'name': name,
        'variety': variety,
        'areaUnit': areaUnit.name,
      };

  factory FieldInfo.fromJson(Map<String, Object?> j) => FieldInfo(
        season: Season.values.byName(j['season'] as String),
        method: Method.values.byName(j['method'] as String),
        plantingDate: DateTime.parse(j['plantingDate'] as String),
        areaDecimal: (j['areaDecimal'] as num).toDouble(),
        bootingDate: j['bootingDate'] == null ? null : DateTime.parse(j['bootingDate'] as String),
        name: j['name'] as String?,
        variety: j['variety'] as String?,
        areaUnit: AreaUnit.values.asNameMap()[j['areaUnit']] ?? AreaUnit.decimal,
      );
}

class UreaAdvice {
  final AdviceStatus status;
  final double ureaKg;
  final int belowCount;
  final double threshold;
  final DateTime? nextMeasure;
  final int daysAfterPlanting;
  const UreaAdvice(this.status, this.ureaKg, this.belowCount, this.threshold, this.nextMeasure, this.daysAfterPlanting);
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime firstMeasureDate(FieldInfo f) =>
    _dateOnly(f.plantingDate).add(Duration(days: startDay[(f.method, f.season)]!));

double ureaKg(FieldInfo f) => (f.areaDecimal / 33 * ureaKgPer33Decimal[f.season]! * 100).round() / 100;

/// Whether leaves may be measured today: the "too early" or "stop, booting"
/// advice, or null when measuring is open. Needs no readings.
UreaAdvice? measureGate(FieldInfo f, DateTime today) {
  today = _dateOnly(today);
  final dap = today.difference(_dateOnly(f.plantingDate)).inDays;
  final thr = threshold[f.method]!;
  if (f.bootingDate != null && !today.isBefore(_dateOnly(f.bootingDate!))) {
    return UreaAdvice(AdviceStatus.stopBooting, 0, 0, thr, null, dap);
  }
  final start = firstMeasureDate(f);
  if (today.isBefore(start)) {
    return UreaAdvice(AdviceStatus.tooEarly, 0, 0, thr, start, dap);
  }
  return null;
}

UreaAdvice advise(FieldInfo f, List<double> readings, DateTime today) {
  final gate = measureGate(f, today);
  if (gate != null) return gate;
  today = _dateOnly(today);
  final dap = today.difference(_dateOnly(f.plantingDate)).inDays;
  final thr = threshold[f.method]!;
  if (readings.length != readingsPerField) {
    throw ArgumentError('need exactly $readingsPerField readings, got ${readings.length}');
  }
  final bad = readings.where((r) => !isValidReading(r)).toList();
  if (bad.isNotEmpty) throw ArgumentError('readings must be on the 0.5 grid 2..5: $bad');
  final below = readings.where((r) => r < thr).length;
  if (below >= minBelow) {
    return UreaAdvice(
        AdviceStatus.applyUrea, ureaKg(f), below, thr, today.add(const Duration(days: intervalDays)), dap);
  }
  return UreaAdvice(AdviceStatus.noUrea, 0, below, thr, today.add(const Duration(days: recheckDays)), dap);
}
