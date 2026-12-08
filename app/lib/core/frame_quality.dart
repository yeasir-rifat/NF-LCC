// Live checks on one camera frame: is there a leaf, is the light right,
// is the picture sharp and the phone still, does the colour match the chart.
import 'lcc_match.dart';
import 'leaf_color.dart';

/// What the camera screen tells the farmer, most important first.
enum Check { ok, noLeaf, leafSmall, glare, dark, moving, blurry, colourFar, ambiguous }

extension CheckKind on Check {
  /// Picture is good enough to measure; only the colour may still disagree.
  bool get usable => this == Check.ok || this == Check.colourFar || this == Check.ambiguous;
}

/// Limits for the checks. Set from first field tests; adjust here after
/// calibrating on real phones (see README).
class ScanTuning {
  ScanTuning._();

  /// Variance of the Laplacian of the grey image below which it is blurred.
  /// Kept low on purpose: rice leaves are smooth, and a false "blurred"
  /// only delays the automatic photo (manual capture still works).
  static const blurMin = 6.0;

  /// Mean change of the frame's grey levels (0..1) between frames above
  /// which the phone is moving.
  static const moveMax = 0.035;

  /// A change this big means the farmer moved to another leaf.
  static const nextLeafMotion = 0.10;
}

class FrameQuality {
  final Check check;
  final double? lcc;
  final double sharpness;
  final double motion;
  final double leafFraction;

  /// Coarse grey grid of the frame, to measure motion against the next one.
  final List<double> grid;

  const FrameQuality(this.check, this.lcc, this.sharpness, this.motion, this.leafFraction, this.grid);
}

/// Sharpness: variance of the 4-neighbour Laplacian.
double sharpness(LumaImage l) {
  final w = l.width, h = l.height, d = l.data;
  if (w < 3 || h < 3) return 0;
  var sum = 0.0, sum2 = 0.0;
  var n = 0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final v = (4 * d[i] - d[i - 1] - d[i + 1] - d[i - w] - d[i + w]).toDouble();
      sum += v;
      sum2 += v * v;
      n++;
    }
  }
  final mean = sum / n;
  return sum2 / n - mean * mean;
}

/// Mean grey level (0..1) of each cell of an [n] x [n] grid.
List<double> lumaGrid(LumaImage l, {int n = 12}) {
  final out = List<double>.filled(n * n, 0);
  final counts = List<int>.filled(n * n, 0);
  for (var y = 0; y < l.height; y++) {
    final gy = y * n ~/ l.height;
    for (var x = 0; x < l.width; x++) {
      final c = gy * n + x * n ~/ l.width;
      out[c] += l.data[y * l.width + x];
      counts[c]++;
    }
  }
  for (var i = 0; i < out.length; i++) {
    out[i] = counts[i] == 0 ? 0 : out[i] / counts[i] / 255;
  }
  return out;
}

/// How much the picture changed between two grids (0 = same).
double gridMotion(List<double>? a, List<double> b) {
  if (a == null || a.length != b.length) return 0;
  var s = 0.0;
  for (var i = 0; i < a.length; i++) {
    s += (a[i] - b[i]).abs();
  }
  return s / a.length;
}

/// Checks one frame. [rgb] is the downsampled colour frame and [colourRoi]
/// the leaf-centre box in it; [luma] is the grey guide frame for sharpness
/// and motion; [prevGrid] is the previous frame's [FrameQuality.grid].
FrameQuality assessFrame({
  required RgbImage rgb,
  required Roi colourRoi,
  required LumaImage luma,
  List<double>? prevGrid,
}) {
  final grid = lumaGrid(luma);
  final motion = gridMotion(prevGrid, grid);
  final sharp = sharpness(luma);
  final leaf = extractLeafColor(rgb, roi: colourRoi, step: 1);

  Check check;
  double? lcc;
  if (leaf.reason == LeafReason.noLeafFound) {
    check = Check.noLeaf;
  } else if (leaf.reason == LeafReason.leafTooSmall) {
    check = Check.leafSmall;
  } else if (leaf.reason == LeafReason.tooMuchGlare) {
    check = Check.glare;
  } else if (leaf.reason == LeafReason.tooDark) {
    check = Check.dark;
  } else if (motion > ScanTuning.moveMax) {
    check = Check.moving;
  } else if (sharp < ScanTuning.blurMin) {
    check = Check.blurry;
  } else {
    final m = matchLcc(leaf.lab!, kL: 2); // camera mode: exposure not controlled
    lcc = m.lcc;
    check = switch (m.reason) {
      MatchReason.ok => Check.ok,
      MatchReason.tooFarFromChart => Check.colourFar,
      MatchReason.ambiguous => Check.ambiguous,
    };
  }
  return FrameQuality(check, lcc, sharp, motion, leaf.leafFraction, grid);
}

/// Most frequent item, first one on ties.
T mostCommon<T>(List<T> items) {
  final counts = <T, int>{};
  for (final i in items) {
    counts[i] = (counts[i] ?? 0) + 1;
  }
  return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}
