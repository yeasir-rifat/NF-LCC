// Convert camera frames (Android YUV420 / iOS BGRA8888) to a small RGB image.
import 'dart:typed_data';

import 'package:camera/camera.dart';

import '../core/leaf_color.dart';

/// Downsamples by [step] while converting, so analysis stays fast on low-end phones.
RgbImage? cameraImageToRgb(CameraImage img, {int step = 4}) {
  final w = img.width ~/ step, h = img.height ~/ step;
  final out = Uint8List(w * h * 3);
  switch (img.format.group) {
    case ImageFormatGroup.yuv420:
      final y = img.planes[0], u = img.planes[1], v = img.planes[2];
      final uvPixel = u.bytesPerPixel ?? 1;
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
    case ImageFormatGroup.bgra8888:
      final p = img.planes[0];
      for (var oy = 0; oy < h; oy++) {
        for (var ox = 0; ox < w; ox++) {
          final i = oy * step * p.bytesPerRow + ox * step * 4;
          final o = (oy * w + ox) * 3;
          out[o] = p.bytes[i + 2];
          out[o + 1] = p.bytes[i + 1];
          out[o + 2] = p.bytes[i];
        }
      }
    default:
      return null;
  }
  return RgbImage(w, h, out);
}
