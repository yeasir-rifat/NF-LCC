import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:dlcc/core/color.dart';
import 'package:dlcc/core/lcc_match.dart';
import 'package:dlcc/core/lcc_presets.dart';
import 'package:dlcc/core/leaf_color.dart';
import 'package:dlcc/core/urea_advice.dart';

// Sharma, Wu & Dalal (2005) CIEDE2000 test data.
const sharma = [
  ([50.0, 2.6772, -79.7751], [50.0, 0.0, -82.7485], 2.0425),
  ([50.0, 3.1571, -77.2803], [50.0, 0.0, -82.7485], 2.8615),
  ([50.0, 2.8361, -74.0200], [50.0, 0.0, -82.7485], 3.4412),
  ([50.0, 0.0, 0.0], [50.0, -1.0, 2.0], 2.3669),
  ([50.0, 2.5, 0.0], [73.0, 25.0, -18.0], 27.1492),
  ([50.0, 2.5, 0.0], [61.0, -5.0, 29.0], 22.8977),
  ([50.0, 2.5, 0.0], [56.0, -27.0, -3.0], 31.9030),
  ([50.0, 2.5, 0.0], [58.0, 24.0, 15.0], 19.4535),
  ([50.0, 2.5, 0.0], [50.0, 3.1736, 0.5854], 1.0000),
  ([60.2574, -34.0099, 36.2677], [60.4626, -34.1751, 39.4387], 1.2644),
  ([63.0109, -31.0961, -5.8663], [62.8187, -29.7946, -4.0864], 1.2630),
];

Lab lab(List<double> v) => Lab(v[0], v[1], v[2]);

void main() {
  group('CIEDE2000', () {
    for (final (a, b, e) in sharma) {
      test('$a vs $b', () {
        expect(deltaE2000(lab(a), lab(b)), closeTo(e, 1e-4));
        expect(deltaE2000(lab(b), lab(a)), closeTo(e, 1e-4));
      });
    }
    test('white is L=100', () {
      final w = srgb8ToLab(255, 255, 255);
      expect(w.l, closeTo(100, 0.05));
      expect(w.a.abs() + w.b.abs(), lessThan(0.1));
    });
    test('Lab -> sRGB roundtrip', () {
      expect(labToSrgb8(srgb8ToLab(105, 122, 25)), [105, 122, 25]);
    });
  });

  group('LCC match', () {
    test('every preset matches itself', () {
      for (final lv in lccLevels) {
        final m = matchLcc(lv.lab);
        expect(m.lcc, lv.value);
        expect(m.ok, isTrue);
      }
    });
    test('far color is rejected', () {
      expect(matchLcc(const Lab(60, 40, -30)).reason, MatchReason.tooFarFromChart);
    });
    test('the phone exposure does not change the reading', () {
      for (final lv in lccLevels) {
        final (r, g, b) = labToLinear(lv.lab);
        for (final gain in [0.5, 0.71, 1.41, 2.0]) {
          expect(matchLcc(linearToLab(r * gain, g * gain, b * gain)).lcc, lv.value, reason: 'LCC ${lv.value} x$gain');
        }
      }
    });
    test('a leaf paler than panel 2 reads 2; a darker one than 5 reads 5', () {
      final (r2, g2, b2) = labToLinear(lccLevels.first.lab);
      final (r5, g5, b5) = labToLinear(lccLevels.last.lab);
      expect(matchLcc(linearToLab(r2 * 1.1, g2 * 1.05, b2 * 0.7)).lcc, 2.0);
      expect(matchLcc(linearToLab(r5 * 0.9, g5, b5 * 1.1)).lcc, 5.0);
    });
    test('median of frames', () {
      expect(medianOfFrames([3.0, 3.5, 3.0, 4.0, 3.5]), 3.5);
    });
  });

  testWidgets('the phone photo of the real IRRI card reads 2, 3, 4, 5', (tester) async {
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
      final card = RgbImage(img.width, img.height, rgb);
      // A small box in the middle of each panel, like the camera's colour box.
      for (final (v, y) in [(2.0, 385), (3.0, 598), (4.0, 810), (5.0, 1020)]) {
        final c = extractLeafColor(card, roi: Roi(540, y - 50, 50, 100), step: 1);
        expect(c.ok, isTrue, reason: 'panel $v: ${c.reason}');
        expect(matchLcc(c.lab!).lcc, v, reason: 'panel $v');
      }
    });
  });

  group('leaf color', () {
    RgbImage synthetic(double value) {
      const w = 160, h = 120;
      final data = Uint8List(w * h * 3);
      final leaf = labToSrgb8(lccLevels.firstWhere((l) => l.value == value).lab);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final i = (y * w + x) * 3;
          final inLeaf = y >= 30 && y < 90;
          final c = inLeaf ? leaf : [120, 95, 70];
          final rib = inLeaf && y >= 58 && y < 62 ? 40 : 0;
          for (var k = 0; k < 3; k++) {
            data[i + k] = (c[k] + rib).clamp(0, 255);
          }
        }
      }
      return RgbImage(w, h, data);
    }

    test('sun sheen over the leaf is refused, not read as a darker LCC', () {
      final img = synthetic(2.5);
      for (var y = 30; y < 90; y++) {
        for (var x = 0; x < 160; x++) {
          final d = 0.6 * math.exp(-((x - 80) * (x - 80) + (y - 60) * (y - 60)) / (2 * 22.0 * 22));
          final i = (y * 160 + x) * 3;
          for (var k = 0; k < 3; k++) {
            final v = srgbToLinear(img.data[i + k] / 255);
            img.data[i + k] = (linearToSrgb(v + (1 - v) * d) * 255).round();
          }
        }
      }
      expect(extractLeafColor(img, roi: Roi(0, 30, 160, 60), step: 1).reason, LeafReason.tooMuchGlare);
    });

    for (final v in [2.0, 3.0, 3.5, 4.0]) {
      test('synthetic leaf $v', () {
        final c = extractLeafColor(synthetic(v), step: 1);
        expect(c.lab, isNotNull);
        expect(matchLcc(c.lab!).lcc, v);
      });
    }
  });

  group('BRRI/DAE urea advice', () {
    final d0 = DateTime(2026, 1, 1);
    FieldInfo field(Season s, Method m, {double area = 33, DateTime? booting}) => FieldInfo(
        season: s, method: m, plantingDate: d0, areaDecimal: area, bootingDate: booting);

    test('start days match the card', () {
      expect(firstMeasureDate(field(Season.boro, Method.transplanted)).difference(d0).inDays, 21);
      expect(firstMeasureDate(field(Season.aman, Method.transplanted)).difference(d0).inDays, 15);
      expect(firstMeasureDate(field(Season.aman, Method.directSeeded)).difference(d0).inDays, 15);
      expect(firstMeasureDate(field(Season.boro, Method.directSeeded)).difference(d0).inDays, 25);
    });
    test('urea per 33 decimal', () {
      expect(ureaKg(field(Season.aman, Method.transplanted)), 7.5);
      expect(ureaKg(field(Season.boro, Method.transplanted, area: 66)), 18.0);
    });
    test('6 of 10 below 3.5 -> urea, next in 10 days', () {
      final a = advise(field(Season.boro, Method.transplanted),
          [...List.filled(6, 3.0), ...List.filled(4, 4.0)], DateTime(2026, 2, 1));
      expect(a.status, AdviceStatus.applyUrea);
      expect(a.ureaKg, 9.0);
      expect(a.nextMeasure, DateTime(2026, 2, 11));
    });
    test('5 below -> no urea, recheck in 5 days', () {
      final a = advise(field(Season.aman, Method.transplanted),
          [...List.filled(5, 3.0), ...List.filled(5, 4.0)], DateTime(2026, 2, 1));
      expect(a.status, AdviceStatus.noUrea);
      expect(a.nextMeasure, DateTime(2026, 2, 6));
    });
    test('direct seeded threshold is 3', () {
      expect(advise(field(Season.aman, Method.directSeeded), List.filled(10, 3.0),
              DateTime(2026, 2, 1)).status,
          AdviceStatus.noUrea);
    });
    test('too early and booting', () {
      final f = field(Season.boro, Method.transplanted, booting: DateTime(2026, 3, 1));
      expect(advise(f, [], DateTime(2026, 1, 10)).status, AdviceStatus.tooEarly);
      expect(advise(f, [], DateTime(2026, 3, 2)).status, AdviceStatus.stopBooting);
    });
  });

  test('FieldInfo keeps name, variety and area unit; old saves still load', () {
    final f = FieldInfo(
      season: Season.boro,
      method: Method.transplanted,
      plantingDate: DateTime(2026, 11, 5),
      areaDecimal: 66,
      areaUnit: AreaUnit.bigha,
      name: 'পুকুরপাড়',
      variety: 'ব্রি ধান ৮৭',
    );
    final back = FieldInfo.fromJson(f.toJson());
    expect(back.name, 'পুকুরপাড়');
    expect(back.variety, 'ব্রি ধান ৮৭');
    expect(back.areaUnit, AreaUnit.bigha);
    expect(back.areaInUnit, 2);

    final old = FieldInfo.fromJson({
      'season': 'aman',
      'method': 'directSeeded',
      'plantingDate': '2026-07-01T00:00:00.000',
      'areaDecimal': 33,
      'bootingDate': null,
    });
    expect(old.name, isNull);
    expect(old.areaUnit, AreaUnit.decimal);
  });
}
