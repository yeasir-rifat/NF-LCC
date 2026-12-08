// A small upright photo of the leaf for the review screen. Kept in memory
// only for the current measurement; never saved.
import 'dart:typed_data';

import '../core/leaf_color.dart';

/// Crops the area around the guide frame from a sensor frame, turns it
/// upright for [sensorOrientation] (0/90/180/270) and returns it as a BMP
/// that `Image.memory` can show.
///
/// [fw] x [fh] is the crop in sensor coordinates. With the usual 90/270
/// sensors the on-screen horizontal guide is a vertical band, so the
/// default is narrow and tall.
/// [crop] (in [src] pixels) overrides the centred [fw] x [fh] box.
Uint8List leafPhotoBmp(RgbImage src,
    {required int sensorOrientation, Roi? crop, double fw = 0.45, double fh = 0.8}) {
  final rotated = sensorOrientation % 180 != 0;
  final roi = crop ??
      (rotated
          ? Roi.center(src.width, src.height, fw: fw, fh: fh)
          : Roi.center(src.width, src.height, fw: fh, fh: fw));
  final w = roi.w, h = roi.h;
  final outW = rotated ? h : w, outH = rotated ? w : h;
  final out = Uint8List(outW * outH * 3);
  for (var oy = 0; oy < outH; oy++) {
    for (var ox = 0; ox < outW; ox++) {
      // Source pixel inside the crop for this output pixel.
      final (sx, sy) = switch (sensorOrientation % 360) {
        90 => (oy, h - 1 - ox), // turn clockwise
        180 => (w - 1 - ox, h - 1 - oy),
        270 => (w - 1 - oy, ox), // turn anticlockwise
        _ => (ox, oy),
      };
      final i = ((roi.y + sy) * src.width + roi.x + sx) * 3;
      final o = (oy * outW + ox) * 3;
      out[o] = src.data[i];
      out[o + 1] = src.data[i + 1];
      out[o + 2] = src.data[i + 2];
    }
  }
  return bmp(RgbImage(outW, outH, out));
}

/// Uncompressed 24-bit BMP.
Uint8List bmp(RgbImage img) {
  final rowBytes = (img.width * 3 + 3) & ~3;
  final size = 54 + rowBytes * img.height;
  final b = ByteData(size);
  b.setUint8(0, 0x42); // 'B'
  b.setUint8(1, 0x4D); // 'M'
  b.setUint32(2, size, Endian.little);
  b.setUint32(10, 54, Endian.little);
  b.setUint32(14, 40, Endian.little);
  b.setInt32(18, img.width, Endian.little);
  b.setInt32(22, img.height, Endian.little); // positive: rows bottom-up
  b.setUint16(26, 1, Endian.little);
  b.setUint16(28, 24, Endian.little);
  b.setUint32(34, rowBytes * img.height, Endian.little);
  final bytes = b.buffer.asUint8List();
  for (var y = 0; y < img.height; y++) {
    final row = 54 + (img.height - 1 - y) * rowBytes;
    for (var x = 0; x < img.width; x++) {
      final i = (y * img.width + x) * 3;
      bytes[row + x * 3] = img.data[i + 2];
      bytes[row + x * 3 + 1] = img.data[i + 1];
      bytes[row + x * 3 + 2] = img.data[i];
    }
  }
  return bytes;
}
