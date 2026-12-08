// Camera simulation for tests: field scenes of rice leaves turned into
// CameraX-like YUV frames, run through the app's own checks and capture.
// Used by test/flow_test.dart and tool/scan_accuracy_test.dart.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dlcc/core/capture_coach.dart';
import 'package:dlcc/core/color.dart';
import 'package:dlcc/core/frame_quality.dart';
import 'package:dlcc/core/lcc_presets.dart';
import 'package:dlcc/core/leaf_color.dart';
import 'package:dlcc/scan/frame_analyzer.dart';
import 'package:dlcc/scan/frame_data.dart';
import 'package:dlcc/scan/guide_mapping.dart';
import 'package:flutter/painting.dart' show Rect, Size;

// ---------- scene -> camera frame ----------

/// Upright scene the size of the preview (no cover crop: view == scene).
const sceneW = 480, sceneH = 640;
const view = Size(480, 640);

/// Guide frame and colour box, laid out like the camera screen.
final guide = () {
  final fw = (sceneW * 0.31).clamp(100.0, 150.0);
  final fh = math.min(fw * 2.9, 440.0);
  return Rect.fromLTWH((sceneW - fw) / 2, (sceneH - fh) / 2, fw, fh);
}();
final inner = Rect.fromCenter(center: guide.center, width: guide.width * 0.30, height: guide.height * 0.343);

/// Upright RGB scene -> CameraX YUV_420_888 frame from a sensor turned 90°
/// (landscape 640 x 480), U/V interleaved with pixel stride 2, chroma 2x2.
FrameData toCameraX(RgbImage s) {
  const w = sceneH, h = sceneW; // sensor frame is landscape
  final y = Uint8List(w * h);
  final u = Uint8List(w * h ~/ 2), v = Uint8List(w * h ~/ 2);
  // Upright (sx, sy) for sensor (x, y) at 90°: x = sy, y = sceneW-1-sx.
  (int, int, int) px(int x, int yy) {
    final sx = sceneW - 1 - yy, sy = x;
    final i = (sy * s.width + sx) * 3;
    return (s.data[i], s.data[i + 1], s.data[i + 2]);
  }

  for (var yy = 0; yy < h; yy++) {
    for (var x = 0; x < w; x++) {
      final (r, g, b) = px(x, yy);
      y[yy * w + x] = (0.299 * r + 0.587 * g + 0.114 * b).round().clamp(0, 255);
    }
  }
  for (var yy = 0; yy < h; yy += 2) {
    for (var x = 0; x < w; x += 2) {
      var r = 0, g = 0, b = 0;
      for (final (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)]) {
        final c = px(x + dx, yy + dy);
        r += c.$1;
        g += c.$2;
        b += c.$3;
      }
      r ~/= 4;
      g ~/= 4;
      b ~/= 4;
      final i = (yy >> 1) * w + x; // row stride w, pixel stride 2
      u[i] = (128 - 0.168736 * r - 0.331264 * g + 0.5 * b).round().clamp(0, 255);
      v[i] = (128 + 0.5 * r - 0.418688 * g - 0.081312 * b).round().clamp(0, 255);
    }
  }
  return FrameData(w, h, FrameFormat.yuv420, [PlaneData(y, w), PlaneData(u, w, 2), PlaneData(v, w, 2)]);
}

AnalysisJob jobFor(RgbImage scene) {
  final f = toCameraX(scene);
  return AnalysisJob(
      f, guideToFrame(guide, view, f.width, f.height, 90), guideToFrame(inner, view, f.width, f.height, 90), 90);
}

/// Runs the automatic capture on [frames] (a steady leaf) and returns the
/// event, like the camera screen does (9 checks a second).
Future<(CoachEvent?, List<FrameQuality>)> capture(FrameAnalyzer a, List<RgbImage> frames) async {
  final coach = CaptureCoach();
  var t = DateTime(2026);
  final seen = <FrameQuality>[];
  for (var i = 0; i < 40; i++) {
    final q = (await a.analyze(jobFor(frames[i % frames.length])))!;
    seen.add(q);
    final e = coach.onFrame(q, t);
    if (e != null) return (e, seen);
    t = t.add(const Duration(milliseconds: 110));
  }
  return (null, seen);
}

// ---------- images ----------

Future<RgbImage> loadJpeg(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  final img = (await codec.getNextFrame()).image;
  final bd = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  final rgba = bd.buffer.asUint8List();
  final out = Uint8List(img.width * img.height * 3);
  for (var i = 0, o = 0; i < rgba.length; i += 4, o += 3) {
    out[o] = rgba[i];
    out[o + 1] = rgba[i + 1];
    out[o + 2] = rgba[i + 2];
  }
  return RgbImage(img.width, img.height, out);
}

/// Scene cut from [src] around (cx, cy), scaled by [scale], bilinear.
RgbImage cutScene(RgbImage src, double cx, double cy, double scale) {
  final out = Uint8List(sceneW * sceneH * 3);
  for (var y = 0; y < sceneH; y++) {
    for (var x = 0; x < sceneW; x++) {
      final fx = (cx + (x - sceneW / 2) / scale).clamp(0.0, src.width - 1.001);
      final fy = (cy + (y - sceneH / 2) / scale).clamp(0.0, src.height - 1.001);
      final x0 = fx.floor(), y0 = fy.floor(), ax = fx - x0, ay = fy - y0;
      for (var c = 0; c < 3; c++) {
        double p(int xx, int yy) => src.data[(yy * src.width + xx) * 3 + c].toDouble();
        final v = (p(x0, y0) * (1 - ax) + p(x0 + 1, y0) * ax) * (1 - ay) +
            (p(x0, y0 + 1) * (1 - ax) + p(x0 + 1, y0 + 1) * ax) * ay;
        out[(y * sceneW + x) * 3 + c] = v.round();
      }
    }
  }
  return RgbImage(sceneW, sceneH, out);
}

/// Field conditions applied to a scene in linear light.
class Cond {
  final String name;
  final double exposure; // linear gain
  final double r, b; // white balance gains
  final double noise; // 8-bit sigma
  final bool autoExposure; // phone meters the guide frame to mid grey
  final double glare; // 0..1 bright spot over the leaf centre
  const Cond(this.name,
      {this.exposure = 1, this.r = 1, this.b = 1, this.noise = 0, this.autoExposure = false, this.glare = 0});
}

RgbImage applyCond(RgbImage s, Cond c, int seed) {
  final rnd = math.Random(seed);
  final lin = List<double>.generate(256, (i) => srgbToLinear(i / 255));
  var gain = c.exposure;
  if (c.autoExposure) {
    // Mean luminance inside the guide frame -> 18 % grey (centre-weighted AE).
    var sum = 0.0, n = 0;
    for (var y = guide.top.toInt(); y < guide.bottom; y += 2) {
      for (var x = guide.left.toInt(); x < guide.right; x += 2) {
        final i = (y * s.width + x) * 3;
        sum += 0.2126 * lin[s.data[i]] + 0.7152 * lin[s.data[i + 1]] + 0.0722 * lin[s.data[i + 2]];
        n++;
      }
    }
    gain *= 0.18 / (sum / n);
  }
  final out = Uint8List(s.data.length);
  for (var y = 0; y < s.height; y++) {
    for (var x = 0; x < s.width; x++) {
      final i = (y * s.width + x) * 3;
      final d = c.glare == 0
          ? 0.0
          : math.exp(-(math.pow(x - inner.center.dx, 2) + math.pow(y - inner.center.dy, 2)) / (2 * 30 * 30)) * c.glare;
      for (var k = 0; k < 3; k++) {
        final wb = k == 0 ? c.r : (k == 2 ? c.b : 1.0);
        var v = lin[s.data[i + k]] * gain * wb;
        v = v + (1 - v) * d;
        var e = linearToSrgb(v) * 255;
        if (c.noise > 0) e += _gauss(rnd) * c.noise;
        out[i + k] = e.round().clamp(0, 255);
      }
    }
  }
  return RgbImage(s.width, s.height, out);
}

double _gauss(math.Random r) =>
    math.sqrt(-2 * math.log(r.nextDouble() + 1e-12)) * math.cos(2 * math.pi * r.nextDouble());

/// A rice leaf of LCC [value] standing upright in the frame: a blade
/// [bladeFrac] of the guide width wide, light midrib, fine veins, on wet
/// soil; [tilt] in degrees.
RgbImage leafScene(double value, {double bladeFrac = 0.8, double tilt = 0}) {
  final leaf = labToSrgb8(lccLevels.firstWhere((l) => l.value == value).lab);
  final mid = labToSrgb8(Lab(lccLevels.firstWhere((l) => l.value == value).lab.l + 8,
      lccLevels.firstWhere((l) => l.value == value).lab.a, lccLevels.firstWhere((l) => l.value == value).lab.b - 6));
  final out = Uint8List(sceneW * sceneH * 3);
  final half = guide.width * bladeFrac / 2;
  final t = math.tan(tilt * math.pi / 180);
  for (var y = 0; y < sceneH; y++) {
    final cx = guide.center.dx + (y - guide.center.dy) * t;
    for (var x = 0; x < sceneW; x++) {
      final dx = x - cx;
      List<int> c;
      if (dx.abs() <= half) {
        final vein = (dx * 1.3).round() % 5 == 0 ? -7 : ((dx * 1.3).round() % 5 == 2 ? 4 : 0);
        c = dx.abs() < 2.5 ? mid : [for (final k in leaf) (k + vein).clamp(0, 255)];
      } else {
        // muddy water / soil with texture
        final n = ((x * 7 + y * 13) % 11) - 5;
        c = [(96 + n).clamp(0, 255), (84 + n).clamp(0, 255), (66 + n).clamp(0, 255)];
      }
      final i = (y * sceneW + x) * 3;
      out[i] = c[0];
      out[i + 1] = c[1];
      out[i + 2] = c[2];
    }
  }
  return RgbImage(sceneW, sceneH, out);
}
