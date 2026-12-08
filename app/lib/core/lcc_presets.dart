// Built-in LCC reference colors (CIELAB D65).
//
// Measured with the app's own colour code (tool/measure_card_test.dart) on
// a phone photo of a physical IRRI 4-panel Leaf Color Chart in daylight
// (docs/lcc-card/card-front-chart.jpg). Matching uses only the colour's
// chromaticity, so the photo's exposure does not matter; its white balance
// does. Half levels are the linear-light midpoints of two panels.
//
// Still provisional: one photo, one phone. Replace with measurements of
// several cards and phones (or a colorimeter) before wide use.
import 'color.dart';

const bool lccPresetsArePlaceholder = true;

class LccLevel {
  final double value;
  final Lab lab;
  const LccLevel(this.value, this.lab);
}

const List<LccLevel> lccLevels = [
  LccLevel(2.0, Lab(57.29, -19.39, 40.77)),
  LccLevel(2.5, Lab(53.20, -18.70, 34.96)),
  LccLevel(3.0, Lab(48.57, -17.98, 28.23)),
  LccLevel(3.5, Lab(43.22, -15.95, 22.13)),
  LccLevel(4.0, Lab(36.67, -13.31, 14.24)),
  LccLevel(4.5, Lab(34.23, -12.15, 11.06)),
  LccLevel(5.0, Lab(31.52, -10.81, 7.46)),
];
