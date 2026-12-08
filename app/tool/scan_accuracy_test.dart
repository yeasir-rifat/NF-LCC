// Scan accuracy report: runs the app's own camera pipeline (CameraX-like
// YUV frame -> background checks -> LCC match -> automatic capture) on
//  1. a real phone photo of the IRRI LCC card (docs/lcc-card/card-front-chart.jpg),
//  2. real rice leaves from the IRRI field photo,
//  3. synthetic leaves of every LCC level under many field conditions.
//
// Prints a table; not part of the normal test run.
//   flutter test tool/scan_accuracy_test.dart
import 'dart:io';

import 'package:dlcc/core/capture_coach.dart';
import 'package:dlcc/core/frame_quality.dart';
import 'package:dlcc/core/lcc_match.dart';
import 'package:dlcc/core/lcc_presets.dart';
import 'package:dlcc/core/leaf_color.dart';
import 'package:dlcc/scan/frame_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support/scan_sim.dart';

String fmtQ(FrameQuality q) =>
    '${q.check.name.padRight(9)} lcc ${q.lcc?.toStringAsFixed(1) ?? '-'}  sharp ${q.sharpness.toStringAsFixed(0).padLeft(4)}'
    '  leaf ${(q.leafFraction * 100).round()}%';

String fmtE(CoachEvent? e) => switch (e) {
      LeafDone(:final lcc) => 'TAKEN  LCC $lcc',
      LeafFailed(:final why) => 'FAILED ${why.name}',
      NoLeafToTake() => 'no leaf',
      null => 'nothing (never steady/good)',
    };

void main() {
  final report = StringBuffer();
  void out(String s) {
    report.writeln(s);
    // ignore: avoid_print
    print(s);
  }

  testWidgets('scan accuracy', (tester) async {
    await tester.runAsync(() async {
      final a = FrameAnalyzer.inline();

      // 1. Real phone photo of the IRRI card in the field.
      out('== 1. Real phone photo of the IRRI LCC card (docs/lcc-card/card-front-chart.jpg) ==');
      final card = await loadJpeg('../docs/lcc-card/card-front-chart.jpg');
      final patches = {2.0: 385.0, 3.0: 598.0, 4.0: 810.0, 5.0: 1020.0}; // centre y of each patch
      for (final e in patches.entries) {
        final scene = cutScene(card, 565, e.value, 1.6);
        a.reset();
        final q = (await a.analyze(jobFor(scene)))!;
        final leaf = extractLeafColor(scene,
            roi: Roi(inner.left.round(), inner.top.round(), inner.width.round(), inner.height.round()), step: 1);
        final (ev, _) = await capture(a, [scene]);
        final m = matchLcc(leaf.lab!);
        out('uneven ${leaf.unevenness.toStringAsFixed(2)}');
        out('card ${e.key}: frame ${fmtQ(q)}  exact ${m.exact.toStringAsFixed(2)} off ${m.offChart.toStringAsFixed(3)}  -> ${fmtE(ev)}');
      }

      // 2. Real rice leaves (IRRI field photo, young bright leaves).
      out('\n== 2. Real rice leaves (docs/lcc-card/irri/leaf-color-chart-measure.jpg) ==');
      final field = await loadJpeg('../docs/lcc-card/irri/leaf-color-chart-measure.jpg');
      for (final (cx, cy, name) in [(60.0, 240.0, 'left leaves'), (420.0, 120.0, 'top-middle leaves')]) {
        final scene = cutScene(field, cx, cy, 2.0);
        a.reset();
        final q = (await a.analyze(jobFor(scene)))!;
        final (ev, _) = await capture(a, [scene]);
        final leaf = extractLeafColor(scene,
            roi: Roi(inner.left.round(), inner.top.round(), inner.width.round(), inner.height.round()), step: 1);
        final m = matchLcc(leaf.lab!);
        out('$name: ${fmtQ(q)} lab ${leaf.lab} exact ${m.exact.toStringAsFixed(2)} off ${m.offChart.toStringAsFixed(3)} -> ${fmtE(ev)}');
      }

      // 3. Synthetic leaves, every level x field conditions.
      out('\n== 3. Synthetic leaves: every LCC level under field conditions ==');
      const conds = [
        Cond('ideal'),
        Cond('noise 4', noise: 4),
        Cond('darker -0.5EV', exposure: 0.71, noise: 3),
        Cond('brighter +0.5EV', exposure: 1.41, noise: 3),
        Cond('warm 3%', r: 1.03, b: 0.96, noise: 3),
        Cond('cool 3%', r: 0.97, b: 1.04, noise: 3),
        Cond('warm 8%', r: 1.08, b: 0.88, noise: 3),
        Cond('cool 8%', r: 0.92, b: 1.12, noise: 3),
        Cond('phone auto exposure', autoExposure: true, noise: 3),
        Cond('glare spot 0.3', glare: 0.3, noise: 3),
        Cond('glare spot 0.6', glare: 0.6, noise: 3),
      ];
      final header = 'condition'.padRight(22) + [for (final l in lccLevels) 'LCC ${l.value}'.padRight(12)].join();
      out(header);
      final misses = <String>[];
      final unevenAll = <String>[];
      for (final c in conds) {
        final row = StringBuffer(c.name.padRight(22));
        for (final l in lccLevels) {
          final frames = [for (var k = 0; k < 3; k++) applyCond(leafScene(l.value), c, k)];
          a.reset();
          final (ev, _) = await capture(a, frames);
          final lc = extractLeafColor(frames[0],
              roi: Roi(inner.left.round(), inner.top.round(), inner.width.round(), inner.height.round()), step: 1);
          unevenAll.add('${c.name} ${l.value}: ${lc.unevenness.toStringAsFixed(2)}');
          final cell = switch (ev) {
            LeafDone(:final lcc) => lcc == l.value ? 'ok' : '$lcc!',
            LeafFailed(:final why) => 'F:${why.name}',
            NoLeafToTake() => 'noleaf',
            null => '-',
          };
          if (cell != 'ok') misses.add('${c.name} / LCC ${l.value}: ${fmtE(ev)}');
          row.write(cell.padRight(12));
        }
        out(row.toString());
      }

      // 4. Framing: narrow blade, tilted leaf.
      out('\n== 4. Framing (LCC 3.5) ==');
      for (final (name, scene) in [
        ('blade fills 80 % of frame', leafScene(3.5)),
        ('blade 45 % of frame', leafScene(3.5, bladeFrac: 0.45)),
        ('blade 30 % of frame', leafScene(3.5, bladeFrac: 0.30)),
        ('tilted 15°', leafScene(3.5, tilt: 15)),
        ('tilted 30°', leafScene(3.5, tilt: 30)),
      ]) {
        a.reset();
        final (ev, seen) = await capture(a, [applyCond(scene, const Cond('n', noise: 3), 1)]);
        out('${name.padRight(28)} ${fmtQ(seen.first)} -> ${fmtE(ev)}');
      }

      out('\nUnevenness (saturation p90/p10 in the colour box):');
      for (var i = 0; i < unevenAll.length; i += lccLevels.length) {
        out('  ${unevenAll.sublist(i, i + lccLevels.length).join('  ')}');
      }
      out('\nMisses (synthetic): ${misses.length}');
      for (final m in misses) {
        out('  $m');
      }
      File('build/scan_accuracy.txt')
        ..createSync(recursive: true)
        ..writeAsStringSync(report.toString());
    });
  }, timeout: const Timeout(Duration(minutes: 5)));
}
