// Match a leaf color to the nearest built-in LCC level (CIEDE2000).
import 'color.dart';
import 'lcc_presets.dart';

/// A leaf farther than this from every level is not trusted -> rescan.
const double maxDeltaE = 12.0;
const double minMargin = 0.5;

enum MatchReason { ok, tooFarFromChart, ambiguous }

class LccMatch {
  final double lcc;
  final double deltaE;
  final double margin;
  final MatchReason reason;
  const LccMatch(this.lcc, this.deltaE, this.margin, this.reason);
  bool get ok => reason == MatchReason.ok;
}

LccMatch matchLcc(Lab leaf, {List<LccLevel> levels = lccLevels, double kL = 1}) {
  final d = [for (final lv in levels) (lv, deltaE2000(leaf, lv.lab, kL: kL))]
    ..sort((x, y) => x.$2.compareTo(y.$2));
  final best = d[0], second = d[1];
  final margin = second.$2 - best.$2;
  var reason = MatchReason.ok;
  if (best.$2 > maxDeltaE) {
    reason = MatchReason.tooFarFromChart;
  } else if (margin < minMargin && (best.$1.value - second.$1.value).abs() > 0.5) {
    reason = MatchReason.ambiguous;
  }
  return LccMatch(best.$1.value, best.$2, margin, reason);
}

/// Median of the burst-frame LCC values, on the 0.5 grid (upper median on ties).
double medianOfFrames(List<double> values) {
  final v = [...values]..sort();
  return (v[v.length ~/ 2] * 2).round() / 2;
}
