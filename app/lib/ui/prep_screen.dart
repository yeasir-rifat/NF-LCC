// Guide before measuring: five short steps with a picture each
// (design Guide.dc.html). Opened before the camera, or from Help to read.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'design.dart';
import 'format.dart';
import 'guide_art.dart';
import 'scan_screen.dart';
import 'speaker.dart';

class PrepScreen extends StatefulWidget {
  /// Opened from Help: no camera at the end, no "skip".
  final bool readOnly;
  const PrepScreen({super.key, this.readOnly = false});

  @override
  State<PrepScreen> createState() => _PrepScreenState();
}

class _PrepScreenState extends State<PrepScreen> {
  static const _count = 5;
  int _step = 0;

  List<({String chip, String title, String body, IconData icon})> _steps(AppLocalizations t) => [
        (chip: t.g1Chip, title: t.g1Title, body: t.g1Body, icon: Icons.eco_outlined),
        (chip: t.g2Chip, title: t.g2Title, body: t.g2Body, icon: Icons.wb_sunny_outlined),
        (chip: t.g3Chip, title: t.g3Title, body: t.g3Body, icon: Icons.description_outlined),
        (chip: t.g4Chip, title: t.g4Title, body: t.g4Body, icon: Icons.scatter_plot_outlined),
        (chip: t.g5Chip, title: t.g5Title, body: t.g5Body, icon: Icons.smartphone),
      ];

  void _toCamera() {
    if (widget.readOnly) {
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ScanScreen()));
  }

  void _next() {
    if (_step + 1 < _count) {
      setState(() => _step++);
    } else {
      _toCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final steps = _steps(t);
    final st = steps[_step];
    final last = _step + 1 == _count;
    final labels = GuideArtLabels(
      flagLeaf: t.gFlagLeaf,
      measureThis: t.gMeasureThis,
      ear: t.gEar,
      lowerLeaf: t.gLowerLeaf,
      stem: t.gStem,
      sunBehind: t.gSunBehind,
      leafInShade: t.gLeafInShade,
      whitePaper: t.gWhitePaper,
      zigzag: t.gZigzag,
      handSpan: t.gHandSpan,
      auto: t.gAuto,
    );

    return Theme(
      data: dlccLightTheme(),
      child: Scaffold(
        backgroundColor: Dl.ground,
        body: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Top bar: close, progress, skip, speaker.
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
              child: Row(children: [
                IconButton(
                  tooltip: t.camStop,
                  onPressed: () => Navigator.maybePop(context),
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: const Icon(Icons.close, color: Dl.ink, size: 24),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Row(children: [
                      for (var i = 0; i < _count; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 6,
                            decoration: BoxDecoration(
                              color: i <= _step ? Dl.primary : Dl.line,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ],
                    ]),
                  ),
                ),
                if (!widget.readOnly)
                  TextButton(
                    onPressed: _toCamera,
                    style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: Dl.primary),
                    child: Text(t.guideSkip, style: dlTs(15, 20, weight: FontWeight.w700, color: Dl.primary)),
                  ),
                DlSpeaker(key: ValueKey(_step), text: '${st.title}। ${st.body}'),
              ]),
            ),
            Expanded(
              child: GestureDetector(
                // Swipe between steps.
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v < -200 && _step + 1 < _count) setState(() => _step++);
                  if (v > 200 && _step > 0) setState(() => _step--);
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Column(
                      key: ValueKey(_step),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AspectRatio(
                          aspectRatio: 350 / 340,
                          child: GuideArt(step: _step, labels: labels, bangla: isBn(context)),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(
                              t.guideStep(digits(context, '${_step + 1}'), digits(context, '$_count')),
                              style: dlTs(14, 20, weight: FontWeight.w700, color: Dl.leaf),
                            ),
                            const SizedBox(height: 4),
                            Text(st.title, style: dlTs(26, 36, weight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Text(st.body, style: dlTs(17, 28, color: Dl.ink2)),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // The five steps as small labelled icons; tap to jump.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (var i = 0; i < _count; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(child: _StepChip(steps[i].icon, steps[i].chip, i == _step, () => setState(() => _step = i))),
                ],
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: DlPrimaryButton(
                label: last ? (widget.readOnly ? t.guideDone : t.guideStart) : t.guideNext,
                icon: last && !widget.readOnly ? Icons.photo_camera_outlined : null,
                trailingIcon: last ? null : Icons.arrow_forward,
                onTap: _next,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _StepChip(this.icon, this.label, this.active, this.onTap);

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ExcludeSemantics(
            child: Column(children: [
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: active ? Dl.tint : Dl.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 24, color: active ? Dl.primary : Dl.ink2),
              ),
              const SizedBox(height: 4),
              Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: dlTs(12, 16,
                      weight: active ? FontWeight.w700 : FontWeight.w400, color: active ? Dl.primary : Dl.muted)),
            ]),
          ),
        ),
      );
}
