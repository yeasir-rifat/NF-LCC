// A camera frame as plain data, so it can be sent to the analysis isolate
// and built in tests. No dependency on the camera plugin.
import 'dart:typed_data';

import '../core/leaf_color.dart';

enum FrameFormat { yuv420, bgra8888 }

class PlaneData {
  final Uint8List bytes;
  final int bytesPerRow;
  final int bytesPerPixel;
  const PlaneData(this.bytes, this.bytesPerRow, [this.bytesPerPixel = 1]);
}

class FrameData {
  final int width, height;
  final FrameFormat format;
  final List<PlaneData> planes;
  const FrameData(this.width, this.height, this.format, this.planes);
}

/// RGB image downsampled by [step] (fast enough for low-end phones).
RgbImage frameToRgb(FrameData f, {int step = 4}) {
  final w = f.width ~/ step, h = f.height ~/ step;
  final out = Uint8List(w * h * 3);
  switch (f.format) {
    case FrameFormat.yuv420:
      final y = f.planes[0], u = f.planes[1], v = f.planes[2];
      final uvPixel = u.bytesPerPixel;
      for (var oy = 0; oy < h; oy++) {
        final sy = oy * step;
        for (var ox = 0; ox < w; ox++) {
          final sx = ox * step;
          final yv = y.bytes[sy * y.bytesPerRow + sx];
          final uvi = (sy >> 1) * u.bytesPerRow + (sx >> 1) * uvPixel;
          final uu = u.bytes[uvi] - 128, vv = v.bytes[uvi] - 128;
          final o = (oy * w + ox) * 3;
          out[o] = (yv + 1.402 * vv).round().clamp(0, 255);
          out[o + 1] = (yv - 0.344136 * uu - 0.714136 * vv).round().clamp(0, 255);
          out[o + 2] = (yv + 1.772 * uu).round().clamp(0, 255);
        }
      }
    case FrameFormat.bgra8888:
      final p = f.planes[0];
      for (var oy = 0; oy < h; oy++) {
        for (var ox = 0; ox < w; ox++) {
          final i = oy * step * p.bytesPerRow + ox * step * 4;
          final o = (oy * w + ox) * 3;
          out[o] = p.bytes[i + 2];
          out[o + 1] = p.bytes[i + 1];
          out[o + 2] = p.bytes[i];
        }
      }
  }
  return RgbImage(w, h, out);
}

/// Grey (luma) values inside [roi] (full-resolution frame coordinates),
/// sampled every [step] pixels. Used for sharpness and motion.
LumaImage lumaCrop(FrameData f, Roi roi, {int step = 2}) {
  final w = roi.w ~/ step, h = roi.h ~/ step;
  final out = Uint8List(w * h);
  final p = f.planes[0];
  for (var oy = 0; oy < h; oy++) {
    final sy = roi.y + oy * step;
    for (var ox = 0; ox < w; ox++) {
      final sx = roi.x + ox * step;
      if (f.format == FrameFormat.yuv420) {
        out[oy * w + ox] = p.bytes[sy * p.bytesPerRow + sx];
      } else {
        final i = sy * p.bytesPerRow + sx * 4;
        out[oy * w + ox] = (p.bytes[i + 2] * 77 + p.bytes[i + 1] * 150 + p.bytes[i] * 29) >> 8;
      }
    }
  }
  return LumaImage(w, h, out);
}
