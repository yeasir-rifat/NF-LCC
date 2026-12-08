// Match a leaf colour to the LCC.
//
// The phone sets the exposure itself (a leaf filling the frame is made
// brighter or darker), so lightness says little about the leaf. The colour's
// chromaticity in linear light does not change with exposure: the share of
// red and blue in R+G+B. Along the chart, darker panels are bluer and less
// red, so the four panels lie on a line in that plane. A leaf is placed on
// that line (projection): its position gives the LCC, its distance from the
// line says whether it looks like a leaf of this chart at all.
import 'dart:math' as math;

import 'color.dart';
import 'lcc_presets.dart';

/// A leaf farther than this from the chart line (in chromaticity, about
/// half the step between two panels) is not trusted -> rescan.
const double maxOffChart = 0.04;

/// How far past the first or last panel a leaf may lie (in LCC units) and
/// still be read as that panel (e.g. a very pale leaf reads 2).
const double maxBeyondEnds = 1.0;

enum MatchReason { ok, tooFarFromChart }

class LccMatch {
  /// Nearest half level, 2.0 .. 5.0.
  final double lcc;

  /// Position on the chart before rounding (may lie outside 2..5).
  final double exact;

  /// Distance from the chart line in chromaticity.
  final double offChart;
  final MatchReason reason;
  const LccMatch(this.lcc, this.exact, this.offChart, this.reason);
  bool get ok => reason == MatchReason.ok;
}

/// Share of red and blue in linear R+G+B: unchanged by exposure.
(double, double) chromaticity(Lab lab) {
  final (r, g, b) = labToLinear(lab);
  final rr = math.max(r, 0.0), gg = math.max(g, 0.0), bb = math.max(b, 0.0);
  final s = rr + gg + bb;
  if (s <= 0) return (1 / 3, 1 / 3);
  return (rr / s, bb / s);
}

LccMatch matchLcc(Lab leaf, {List<LccLevel> levels = lccLevels}) {
  final panels = [
    for (final l in levels)
      if (l.value == l.value.roundToDouble()) (l.value, chromaticity(l.lab)),
  ];
  final (px, py) = chromaticity(leaf);
  var bestD = double.infinity, bestV = panels.first.$1;
  for (var i = 0; i + 1 < panels.length; i++) {
    final (v0, (ax, ay)) = panels[i];
    final (v1, (bx, by)) = panels[i + 1];
    final dx = bx - ax, dy = by - ay;
    var t = ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy);
    // Inner ends are closed; the first and last segments run on past the chart.
    final lo = i == 0 ? -maxBeyondEnds / (v1 - v0) : 0.0;
    final hi = i + 2 == panels.length ? 1 + maxBeyondEnds / (v1 - v0) : 1.0;
    t = t.clamp(lo, hi);
    final d = math.sqrt(math.pow(px - ax - t * dx, 2) + math.pow(py - ay - t * dy, 2));
    if (d < bestD) {
      bestD = d;
      bestV = v0 + t * (v1 - v0);
    }
  }
  final first = panels.first.$1, last = panels.last.$1;
  final lcc = ((bestV.clamp(first, last)) * 2).round() / 2;
  return LccMatch(lcc, bestV, bestD, bestD > maxOffChart ? MatchReason.tooFarFromChart : MatchReason.ok);
}

/// Median of the burst-frame LCC values, on the 0.5 grid (upper median on ties).
double medianOfFrames(List<double> values) {
  final v = [...values]..sort();
  return (v[v.length ~/ 2] * 2).round() / 2;
}
