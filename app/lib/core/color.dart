// Color math: sRGB <-> CIELAB (D65) and CIEDE2000.
// Port of prototype/lcc/color.py; both are tested against Sharma et al. (2005).
import 'dart:math' as math;

class Lab {
  final double l, a, b;
  const Lab(this.l, this.a, this.b);

  List<double> toList() => [l, a, b];

  @override
  String toString() =>
      'Lab(${l.toStringAsFixed(2)}, ${a.toStringAsFixed(2)}, ${b.toStringAsFixed(2)})';
}

const _m = [
  [0.4124564, 0.3575761, 0.1804375],
  [0.2126729, 0.7151522, 0.0721750],
  [0.0193339, 0.1191920, 0.9503041],
];
const _white = [0.95047, 1.0, 1.08883];
const _eps = 216 / 24389;
const _kappa = 24389 / 27;

double srgbToLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double linearToSrgb(double c) {
  c = c.clamp(0.0, 1.0);
  return c <= 0.0031308 ? c * 12.92 : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
}

double _cbrt(double x) => x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();

/// Linear RGB (0..1) -> Lab.
Lab linearToLab(double r, double g, double b) {
  final xyz = [
    for (final row in _m) row[0] * r + row[1] * g + row[2] * b,
  ];
  final f = [
    for (var i = 0; i < 3; i++)
      () {
        final t = xyz[i] / _white[i];
        return t > _eps ? _cbrt(t) : (_kappa * t + 16) / 116;
      }(),
  ];
  return Lab(116 * f[1] - 16, 500 * (f[0] - f[1]), 200 * (f[1] - f[2]));
}

/// 8-bit sRGB -> Lab.
Lab srgb8ToLab(int r, int g, int b) =>
    linearToLab(srgbToLinear(r / 255), srgbToLinear(g / 255), srgbToLinear(b / 255));

/// Lab -> linear RGB (may leave 0..1 for colours outside sRGB).
(double, double, double) labToLinear(Lab lab) {
  final fy = (lab.l + 16) / 116;
  final fx = fy + lab.a / 500;
  final fz = fy - lab.b / 200;
  double inv(double f) {
    final f3 = f * f * f;
    return f3 > _eps ? f3 : (116 * f - 16) / _kappa;
  }

  final x = inv(fx) * _white[0], y = inv(fy) * _white[1], z = inv(fz) * _white[2];
  return (
    3.2404542 * x - 1.5371385 * y - 0.4985314 * z,
    -0.9692660 * x + 1.8760108 * y + 0.0415560 * z,
    0.0556434 * x - 0.2040259 * y + 1.0572252 * z,
  );
}

/// Lab -> 8-bit sRGB (for drawing swatches).
List<int> labToSrgb8(Lab lab) {
  final fy = (lab.l + 16) / 116;
  final fx = fy + lab.a / 500;
  final fz = fy - lab.b / 200;
  double inv(double f) {
    final f3 = f * f * f;
    return f3 > _eps ? f3 : (116 * f - 16) / _kappa;
  }

  final x = inv(fx) * _white[0], y = inv(fy) * _white[1], z = inv(fz) * _white[2];
  final r = 3.2404542 * x - 1.5371385 * y - 0.4985314 * z;
  final g = -0.9692660 * x + 1.8760108 * y + 0.0415560 * z;
  final bl = 0.0556434 * x - 0.2040259 * y + 1.0572252 * z;
  return [for (final c in [r, g, bl]) (linearToSrgb(c) * 255).round()];
}

double _deg(double rad) => rad * 180 / math.pi;
double _rad(double deg) => deg * math.pi / 180;

/// CIEDE2000 color difference. kL > 1 down-weights lightness.
double deltaE2000(Lab x, Lab y, {double kL = 1, double kC = 1, double kH = 1}) {
  final c1 = math.sqrt(x.a * x.a + x.b * x.b);
  final c2 = math.sqrt(y.a * y.a + y.b * y.b);
  final cBar = (c1 + c2) / 2;
  final cBar7 = math.pow(cBar, 7);
  final g = 0.5 * (1 - math.sqrt(cBar7 / (cBar7 + math.pow(25, 7))));
  final a1p = (1 + g) * x.a, a2p = (1 + g) * y.a;
  final c1p = math.sqrt(a1p * a1p + x.b * x.b);
  final c2p = math.sqrt(a2p * a2p + y.b * y.b);
  double hue(double b, double ap) {
    if (b == 0 && ap == 0) return 0;
    final h = _deg(math.atan2(b, ap));
    return h < 0 ? h + 360 : h;
  }

  final h1p = hue(x.b, a1p), h2p = hue(y.b, a2p);
  final dLp = y.l - x.l;
  final dCp = c2p - c1p;
  final zero = c1p * c2p == 0;
  var dh = h2p - h1p;
  if (dh > 180) dh -= 360;
  if (dh < -180) dh += 360;
  if (zero) dh = 0;
  final dHp = 2 * math.sqrt(c1p * c2p) * math.sin(_rad(dh) / 2);

  final lBp = (x.l + y.l) / 2;
  final cBp = (c1p + c2p) / 2;
  final hSum = h1p + h2p;
  double hBp;
  if (zero) {
    hBp = hSum;
  } else if ((h1p - h2p).abs() <= 180) {
    hBp = hSum / 2;
  } else {
    hBp = hSum < 360 ? (hSum + 360) / 2 : (hSum - 360) / 2;
  }

  final t = 1 -
      0.17 * math.cos(_rad(hBp - 30)) +
      0.24 * math.cos(_rad(2 * hBp)) +
      0.32 * math.cos(_rad(3 * hBp + 6)) -
      0.20 * math.cos(_rad(4 * hBp - 63));
  final dTheta = 30 * math.exp(-math.pow((hBp - 275) / 25, 2));
  final cBp7 = math.pow(cBp, 7);
  final rc = 2 * math.sqrt(cBp7 / (cBp7 + math.pow(25, 7)));
  final sl = 1 + 0.015 * math.pow(lBp - 50, 2) / math.sqrt(20 + math.pow(lBp - 50, 2));
  final sc = 1 + 0.045 * cBp;
  final sh = 1 + 0.015 * cBp * t;
  final rt = -math.sin(_rad(2 * dTheta)) * rc;

  final l = dLp / (kL * sl), c = dCp / (kC * sc), h = dHp / (kH * sh);
  return math.sqrt(l * l + c * c + h * h + rt * c * h);
}
