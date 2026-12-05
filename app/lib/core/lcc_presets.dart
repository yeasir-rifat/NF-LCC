// Built-in LCC reference colors (CIELAB D65).
//
// PLACEHOLDER: taken from the IRRI Rice Knowledge Bank chart image
// (docs/lcc-card/irri/leaf-color-chart-device.jpg) by prototype/build_presets.py.
// Web JPEG colors are not colorimetric. Replace with colorimeter measurements
// of a physical IRRI LCC before giving fertilizer advice to farmers.
import 'color.dart';

const bool lccPresetsArePlaceholder = true;

class LccLevel {
  final double value;
  final Lab lab;
  const LccLevel(this.value, this.lab);
}

const List<LccLevel> lccLevels = [
  LccLevel(2.0, Lab(48.16, -19.54, 46.70)),
  LccLevel(2.5, Lab(42.42, -18.02, 39.87)),
  LccLevel(3.0, Lab(36.68, -16.51, 33.04)),
  LccLevel(3.5, Lab(31.16, -14.30, 26.91)),
  LccLevel(4.0, Lab(25.64, -12.09, 20.78)),
  LccLevel(4.5, Lab(19.98, -10.01, 15.28)),
  LccLevel(5.0, Lab(14.32, -7.94, 9.79)),
];
