// Convert camera plugin frames (Android YUV420 / iOS BGRA8888) to plain
// frame data and RGB.
import 'package:camera/camera.dart';

import '../core/leaf_color.dart';
import 'frame_data.dart';

/// Copies a camera frame into plain [FrameData], or null for other formats.
FrameData? frameData(CameraImage img) {
  final format = switch (img.format.group) {
    ImageFormatGroup.yuv420 when img.planes.length >= 3 => FrameFormat.yuv420,
    ImageFormatGroup.nv21 || ImageFormatGroup.yuv420 when img.planes.length == 1 => FrameFormat.nv21,
    ImageFormatGroup.bgra8888 => FrameFormat.bgra8888,
    _ => null,
  };
  if (format == null) return null;
  return FrameData(img.width, img.height, format, [
    for (final p in img.planes) PlaneData(p.bytes, p.bytesPerRow, p.bytesPerPixel ?? 1),
  ]);
}

/// Downsamples by [step] while converting, so analysis stays fast on low-end phones.
RgbImage? cameraImageToRgb(CameraImage img, {int step = 4}) {
  final f = frameData(img);
  return f == null ? null : frameToRgb(f, step: step);
}
