// Where the on-screen guide frame falls in the camera frame.
import 'dart:math' as math;
import 'dart:ui' show Rect, Size;

import '../core/leaf_color.dart';

/// Maps [guide] (in the coordinates of a preview of size [view] that fills
/// it like `BoxFit.cover`) to pixels of a camera frame of [frameW] x
/// [frameH] as the sensor delivers it, turned by [sensorOrientation]
/// (0/90/180/270) to show upright.
///
/// The preview is cropped to fill the screen, so the screen edges are not
/// the frame edges; this accounts for that.
Roi guideToFrame(Rect guide, Size view, int frameW, int frameH, int sensorOrientation) {
  final turned = sensorOrientation % 180 != 0;
  final uw = turned ? frameH : frameW, uh = turned ? frameW : frameH; // upright size
  final s = math.max(view.width / uw, view.height / uh);
  final ox = (view.width - uw * s) / 2, oy = (view.height - uh * s) / 2;
  double cx(double x) => ((x - ox) / s).clamp(0, uw.toDouble());
  double cy(double y) => ((y - oy) / s).clamp(0, uh.toDouble());
  final u0 = cx(guide.left), u1 = cx(guide.right), v0 = cy(guide.top), v1 = cy(guide.bottom);

  // Upright (u, v) -> sensor (x, y); the inverse of how the preview is turned.
  final (x0, x1, y0, y1) = switch (sensorOrientation % 360) {
    90 => (v0, v1, frameH - u1, frameH - u0),
    180 => (frameW - u1, frameW - u0, frameH - v1, frameH - v0),
    270 => (frameW - v1, frameW - v0, u0, u1),
    _ => (u0, u1, v0, v1),
  };
  final x = x0.floor().clamp(0, frameW - 1), y = y0.floor().clamp(0, frameH - 1);
  final w = (x1.ceil() - x).clamp(1, frameW - x), h = (y1.ceil() - y).clamp(1, frameH - y);
  return Roi(x, y, w, h);
}

/// [roi] grown by [factor] around its centre, kept inside the frame.
Roi growRoi(Roi roi, double factor, int frameW, int frameH) {
  final w = math.min(frameW, (roi.w * factor).round()), h = math.min(frameH, (roi.h * factor).round());
  final x = (roi.x + roi.w / 2 - w / 2).round().clamp(0, frameW - w);
  final y = (roi.y + roi.h / 2 - h / 2).round().clamp(0, frameH - h);
  return Roi(x, y, w, h);
}

/// [roi] in a frame downsampled by [step].
Roi scaleRoi(Roi roi, int step) =>
    Roi(roi.x ~/ step, roi.y ~/ step, math.max(1, roi.w ~/ step), math.max(1, roi.h ~/ step));
