// Extract one robust leaf color from an RGB frame inside the guide frame.
// Port of prototype/lcc/segment.py (without connected components: inside the
// guide frame the leaf is the dominant green object). A TFLite segmentation
// model trained on our own field photos will replace `isLeafPixel` later.
import 'dart:math' as math;
import 'dart:typed_data';

import 'color.dart';

/// Saturation spread (p90/p10) above which the leaf has sun sheen on it.
/// Even leaves and real chart panels stay below 2.0 (tool/scan_accuracy_test.dart).
const double maxUnevenness = 2.1;

enum LeafReason { ok, noLeafFound, leafTooSmall, tooMuchGlare, tooDark }

class LeafColor {
  final Lab? lab;
  final double leafFraction;
  final double glareFraction;
  final double darkFraction;
  final int usedPixels;

  /// Spread of saturation across the box (1 = even); high means sun sheen.
  final double unevenness;
  final LeafReason reason;
  const LeafColor(this.lab, this.leafFraction, this.glareFraction, this.darkFraction, this.usedPixels, this.reason,
      {this.unevenness = 1});
  bool get ok => reason == LeafReason.ok;
}

/// Simple RGB image: row-major, 3 bytes per pixel.
class RgbImage {
  final int width, height;
  final Uint8List data;
  RgbImage(this.width, this.height, this.data) : assert(data.length == width * height * 3);
}

/// Grey image, one byte per pixel.
class LumaImage {
  final int width, height;
  final Uint8List data;
  const LumaImage(this.width, this.height, this.data);
}

class Roi {
  final int x, y, w, h;
  const Roi(this.x, this.y, this.w, this.h);

  /// Centered box covering [fw] x [fh] of the image.
  factory Roi.center(int width, int height, {double fw = 0.6, double fh = 0.3}) {
    final w = (width * fw).round(), h = (height * fh).round();
    return Roi((width - w) ~/ 2, (height - h) ~/ 2, w, h);
  }
}

(double, double, double) _hsv(int r, int g, int b) {
  final mx = math.max(r, math.max(g, b)), mn = math.min(r, math.min(g, b));
  final d = mx - mn;
  double h = 0;
  if (d != 0) {
    if (mx == r) {
      h = 60 * (((g - b) / d) % 6);
    } else if (mx == g) {
      h = 60 * ((b - r) / d + 2);
    } else {
      h = 60 * ((r - g) / d + 4);
    }
  }
  if (h < 0) h += 360;
  final s = mx == 0 ? 0.0 : d / mx * 255;
  return (h, s, mx.toDouble());
}

bool isLeafPixel(int r, int g, int b) {
  final sum = r + g + b + 3.0;
  final exg = (2 * (g + 1) - (r + 1) - (b + 1)) / sum;
  final (h, s, _) = _hsv(r, g, b);
  // OpenCV hue 20..90 (0..180 scale) == 40..180 degrees
  return exg > 0.05 && h >= 40 && h <= 180 && s > 40;
}

LeafColor extractLeafColor(RgbImage img, {Roi? roi, bool segment = true, int step = 2}) {
  roi ??= Roi(0, 0, img.width, img.height);
  final labs = <Lab>[];
  var total = 0, leaf = 0, glare = 0, dark = 0;
  for (var y = roi.y; y < roi.y + roi.h; y += step) {
    for (var x = roi.x; x < roi.x + roi.w; x += step) {
      final i = (y * img.width + x) * 3;
      final r = img.data[i], g = img.data[i + 1], b = img.data[i + 2];
      total++;
      if (segment && !isLeafPixel(r, g, b)) continue;
      leaf++;
      final (_, s, v) = _hsv(r, g, b);
      if (v > 235 || (v > 200 && s < 50)) {
        glare++;
        continue;
      }
      if (v < 25) {
        dark++;
        continue;
      }
      labs.add(srgb8ToLab(r, g, b));
    }
  }
  final leafFraction = total == 0 ? 0.0 : leaf / total;
  final n = math.max(leaf, 1);
  final glareF = glare / n, darkF = dark / n;
  if (labs.length < 50) {
    return LeafColor(null, leafFraction, glareF, darkF, labs.length, LeafReason.noLeafFound);
  }
  // Keep the middle 20..80 % by lightness (drops midrib, veins, local shadow).
  labs.sort((p, q) => p.l.compareTo(q.l));
  final kept = labs.sublist((labs.length * 0.2).floor(), (labs.length * 0.8).ceil());
  // Sun sheen washes the colour out (whiter, less saturated) well beyond
  // the white spot itself, and a washed-out leaf reads as a darker LCC. A
  // leaf's own colour is even, so a big spread of saturation across the box
  // means sheen: p90 / p10 of chroma over lightness.
  final sats = [for (final c in labs) math.sqrt(c.a * c.a + c.b * c.b) / (c.l + 5)]..sort();
  final p10 = sats[(sats.length * 0.1).floor()], p90 = sats[(sats.length * 0.9).floor()];
  final unevenness = p10 <= 0 ? 99.0 : p90 / p10;
  double med(double Function(Lab) f) {
    final v = kept.map(f).toList()..sort();
    return v[v.length ~/ 2];
  }

  final lab = Lab(med((c) => c.l), med((c) => c.a), med((c) => c.b));
  var reason = LeafReason.ok;
  if (leafFraction < 0.15) {
    reason = LeafReason.leafTooSmall;
  } else if (glareF > 0.25 || unevenness > maxUnevenness) {
    reason = LeafReason.tooMuchGlare;
  } else if (darkF > 0.25) {
    reason = LeafReason.tooDark;
  }
  return LeafColor(lab, leafFraction, glareF, darkF, kept.length, reason, unevenness: unevenness);
}
