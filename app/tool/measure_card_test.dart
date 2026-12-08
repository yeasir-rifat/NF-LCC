// Measures the IRRI card patches in docs/lcc-card/card-front-chart.jpg with
// the app's own leaf colour code; prints the values for lcc_presets.dart.
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:dlcc/core/color.dart';
import 'package:dlcc/core/leaf_color.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('measure', (tester) async {
    await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(File('../docs/lcc-card/card-front-chart.jpg').readAsBytesSync());
      final img = (await codec.getNextFrame()).image;
      final rgba = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
      final rgb = Uint8List(img.width * img.height * 3);
      for (var i = 0, o = 0; i < rgba.length; i += 4, o += 3) {
        rgb[o] = rgba[i];
        rgb[o + 1] = rgba[i + 1];
        rgb[o + 2] = rgba[i + 2];
      }
      final im = RgbImage(img.width, img.height, rgb);
      // Patch interiors (inside the white frame, away from edges and dirt).
      for (final (v, y0, y1) in [(2, 315, 455), (3, 525, 670), (4, 735, 885), (5, 945, 1095)]) {
        final c = extractLeafColor(im, roi: Roi(410, y0, 310, y1 - y0), segment: false, step: 1);
        final s = labToSrgb8(c.lab!);
        // ignore: avoid_print
        print('$v: ${c.lab}  srgb $s  px ${c.usedPixels}');
      }
    });
  });
}
