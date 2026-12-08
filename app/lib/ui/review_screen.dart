import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'design.dart';
import 'format.dart';
import 'result_screen.dart';
import 'speaker.dart';

/// The ten leaves before the result (design: Review.dc.html).
///
/// Pops with a leaf index when the farmer wants to retake that leaf; the
/// camera screen below takes it, so only one camera is ever open.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  void _seeResult(BuildContext context) {
    final advice = AppScope.of(context).finishSession(DateTime.now());
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => ResultScreen(advice: advice)), (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final f = s.field;
    final thr = f == null ? 3.5 : threshold[f.method]!;
    final shots = s.shots;
    final okCount = shots.where((x) => x != null && x.ok).length;
    final redo = shots.indexWhere((x) => x != null && !x.ok); // first failed leaf
    final missing = shots.any((x) => x == null); // opened from the camera mid-way

    return Theme(
      data: dlccLightTheme(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: Dl.ground,
          body: SafeArea(
            child: Column(children: [
              DlHeader(
                title: t.reviewTitle,
                backLabel: t.back,
                actions: [DlSpeaker(text: t.reviewSpeech)],
              ),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 8), children: [
                  Text(t.reviewIntro(digits(context, '$okCount')), style: dlTs(15, 24, color: Dl.ink2)),
                  const SizedBox(height: 12),
                  for (var r = 0; r < shots.length; r += 2) ...[
                    if (r > 0) const SizedBox(height: 8),
                    Row(children: [
                      for (var i = r; i < r + 2 && i < shots.length; i++) ...[
                        if (i > r) const SizedBox(width: 8),
                        Expanded(child: _LeafTile(index: i, shot: shots[i], threshold: thr)),
                      ],
                    ]),
                  ],
                  const SizedBox(height: 12),
                  _SummaryCard(shots: shots, threshold: thr, field: f),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                child: Column(children: [
                  if (redo >= 0)
                    DlPrimaryButton(
                      icon: Icons.photo_camera_outlined,
                      label: t.retakeLeaf(digits(context, '${redo + 1}')),
                      onTap: () => Navigator.pop(context, redo),
                    )
                  else if (missing)
                    DlPrimaryButton(
                      icon: Icons.photo_camera_outlined,
                      label: t.continueMeasuring,
                      onTap: () => Navigator.pop(context),
                    )
                  else
                    DlPrimaryButton(icon: Icons.task_alt, label: t.seeResult, onTap: () => _seeResult(context)),
                  if (redo >= 0 || missing)
                    SizedBox(
                      height: 40,
                      child: Center(
                        child: Text(t.resultAfterAll, style: dlTs(14, 20, weight: FontWeight.w700, color: Dl.muted)),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Opens one leaf large; pops the review with the index to retake it.
Future<void> _showLeaf(BuildContext context, int index, LeafShot? shot, double thr) async {
  final t = AppLocalizations.of(context);
  final retake = await showDialog<bool>(
    context: context,
    builder: (ctx) => Theme(
      data: dlccLightTheme(),
      child: Dialog(
        backgroundColor: Dl.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dl.rCard)),
        clipBehavior: Clip.antiAlias,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(aspectRatio: 4 / 3, child: _Photo(shot: shot, big: true)),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(t.leafN(digits(ctx, '${index + 1}')), style: dlTs(17, 24, weight: FontWeight.w700))),
                if (shot != null && shot.ok) _Tag(low: shot.lcc! < thr),
              ]),
              const SizedBox(height: 6),
              if (shot != null && shot.ok) ...[
                Text('LCC ${num1(ctx, shot.lcc!)}', style: dlTs(24, 30, weight: FontWeight.w700)),
                const SizedBox(height: 6),
                LccMiniBar(value: shot.lcc!, threshold: thr),
              ] else
                Text(shot?.problem == null ? t.retake : problemText(t, shot!.problem!),
                    style: dlTs(15, 22, weight: FontWeight.w700, color: Dl.errorInk)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(ctx, true),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(t.retake),
                  style: TextButton.styleFrom(
                      foregroundColor: Dl.primary,
                      minimumSize: const Size(0, 48),
                      textStyle: dlTs(15, 20, weight: FontWeight.w700)),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  style: FilledButton.styleFrom(
                      backgroundColor: Dl.primary,
                      minimumSize: const Size(0, 48),
                      textStyle: dlTs(15, 20, weight: FontWeight.w700)),
                  child: Text(t.close),
                ),
              ),
            ]),
          ),
        ]),
      ),
    ),
  );
  if (retake == true && context.mounted) Navigator.pop(context, index);
}

class _LeafTile extends StatelessWidget {
  final int index;
  final LeafShot? shot;
  final double threshold;
  const _LeafTile({required this.index, required this.shot, required this.threshold});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final x = shot;
    final ok = x != null && x.ok;
    final missing = x == null;
    final r = BorderRadius.circular(Dl.rLeafCard);
    final ink = missing ? Dl.muted : Dl.errorInk;

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      child: Row(children: [
        // Narrower box on a failed leaf so "Retake" and the reason fit.
        SizedBox(
            width: ok ? 64 : 40,
            height: ok ? 58 : 40,
            child: ClipRRect(borderRadius: BorderRadius.circular(7), child: _Photo(shot: x))),
        const SizedBox(width: 10),
        Expanded(
          child: ok
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      // Leaf number with the badge top right; the number shrinks
                      // a little instead of being cut ("Leaf 10" in English).
                      Row(children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            // Sized by the longest label ("Leaf 10"), so every
                            // tile shrinks by the same amount.
                            child: Stack(children: [
                              ExcludeSemantics(
                                child: Opacity(
                                  opacity: 0,
                                  child: Text(t.leafN(digits(context, '10')),
                                      style: dlTs(11, 14, weight: FontWeight.w700, color: Dl.muted)),
                                ),
                              ),
                              Text(t.leafN(digits(context, '${index + 1}')),
                                  style: dlTs(11, 14, weight: FontWeight.w700, color: Dl.muted)),
                            ]),
                          ),
                        ),
                        const SizedBox(width: 4),
                        _Tag(low: x.lcc! < threshold, compact: true),
                      ]),
                      const SizedBox(height: 2),
                      Text(num1(context, x.lcc!), style: dlTs(20, 22, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      LccMiniBar(value: x.lcc!),
                    ])
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Text(t.leafN(digits(context, '${index + 1}')),
                          style: dlTs(11, 14, weight: FontWeight.w700, color: ink)),
                      Text(missing ? t.notTakenYet : t.retake,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: dlTs(missing ? 14 : 16, missing ? 18 : 22, weight: FontWeight.w700, color: ink)),
                      if (x?.problem != null)
                        Text(problemText(t, x!.problem!),
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: dlTs(12, 16, color: Dl.errorInk)),
                    ]),
        ),
      ]),
    );

    return Semantics(
      button: true,
      child: Material(
        color: ok ? Dl.surface : (missing ? Dl.ground : Dl.errorSoft),
        shape: ok
            ? RoundedRectangleBorder(borderRadius: r, side: const BorderSide(color: Dl.line))
            : RoundedRectangleBorder(borderRadius: r),
        elevation: 0,
        child: InkWell(
          borderRadius: r,
          onTap: missing ? null : () => _showLeaf(context, index, x, threshold),
          // At least the design's 74; taller with large system text.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 74),
            child: ok
                ? content
                : CustomPaint(
                    foregroundPainter: _DashedBorder(missing ? Dl.line : Dl.error, Dl.rLeafCard), child: content),
          ),
        ),
      ),
    );
  }
}

/// Leaf photo, or a plain swatch/icon when there is none.
class _Photo extends StatelessWidget {
  final LeafShot? shot;
  final bool big;
  const _Photo({required this.shot, this.big = false});

  @override
  Widget build(BuildContext context) {
    final x = shot;
    final ok = x != null && x.ok;
    final Widget base;
    if (x?.photo != null) {
      base = Image.memory(x!.photo!, fit: BoxFit.cover, gaplessPlayback: true, filterQuality: FilterQuality.medium);
    } else if (ok) {
      base = ColoredBox(color: LccMiniBar.panels[(x.lcc! - 2).round().clamp(0, 3)]);
    } else {
      base = ColoredBox(
        color: Dl.surface,
        child: x == null
            ? Icon(Icons.photo_camera_outlined, color: Dl.muted, size: big ? 48 : 22)
            : Icon(Icons.sync, color: Dl.errorInk, size: big ? 48 : 22),
      );
    }
    if (big || !ok || x.photo == null) return base;
    // Small "enlarge" hint on photos.
    return Stack(fit: StackFit.expand, children: [
      base,
      Positioned(
        right: 4,
        top: 4,
        child: Container(
          width: 16,
          height: 16,
          decoration: const BoxDecoration(color: Color(0x8C0B1510), shape: BoxShape.circle),
          child: const Icon(Icons.open_in_full, size: 10, color: Colors.white),
        ),
      ),
    ]);
  }
}

class _Tag extends StatelessWidget {
  final bool low;
  final bool compact;
  const _Tag({required this.low, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 7, vertical: 1),
      decoration: BoxDecoration(color: low ? Dl.actSoft : Dl.tint, borderRadius: BorderRadius.circular(Dl.rBadge)),
      child: Text(low ? t.tagLow : t.tagOk,
          style: dlTs(11, 16, weight: FontWeight.w700, color: low ? Dl.actInk : Dl.primary)),
    );
  }
}

/// "6/10 leaves below limit", the ten leaves and a legend.
class _SummaryCard extends StatelessWidget {
  final List<LeafShot?> shots;
  final double threshold;
  final FieldInfo? field;
  const _SummaryCard({required this.shots, required this.threshold, required this.field});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final f = field;
    bool low(LeafShot? x) => x != null && x.ok && x.lcc! < threshold;
    final below = shots.where(low).length;
    final left = shots.where((x) => x == null || !x.ok).length;
    final okCount = shots.length - below - left;
    final (badge, soft, ink) = below >= minBelow
        ? (t.mayNeedUrea, Dl.actSoft, Dl.actInk)
        : below + left < minBelow
            ? (t.likelyNoUrea, Dl.tint, Dl.primary)
            : (null, Dl.tint, Dl.primary);

    Widget key(Widget box, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 9, height: 9, child: box),
          const SizedBox(width: 5),
          Text(label, style: dlTs(12, 16, color: Dl.ink2)),
        ]);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Dl.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Dl.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: digits(context, '$below'), style: dlTs(26, 30, weight: FontWeight.w700)),
            TextSpan(text: '/${digits(context, '${shots.length}')}', style: dlTs(15, 30, color: Dl.muted)),
          ])),
          const SizedBox(width: 8),
          Expanded(child: Text(t.leavesBelowLimit, style: dlTs(14, 20, color: Dl.ink2))),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(Dl.rBadge)),
              child: Text(badge, style: dlTs(12, 18, weight: FontWeight.w700, color: ink)),
            ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          for (var i = 0; i < shots.length; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(child: _MiniLeaf(index: i, shot: shots[i], low: low(shots[i]))),
          ],
        ]),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Wrap(spacing: 12, runSpacing: 4, children: [
              key(
                  const DecoratedBox(
                      decoration: BoxDecoration(color: Dl.amber, borderRadius: BorderRadius.all(Radius.circular(2)))),
                  t.legendBelowN(digits(context, '$below'))),
              key(
                  const DecoratedBox(
                      decoration: BoxDecoration(color: Dl.leaf, borderRadius: BorderRadius.all(Radius.circular(2)))),
                  t.legendOkN(digits(context, '$okCount'))),
              if (left > 0)
                key(const CustomPaint(painter: _DashedBorder(Dl.error, 2)), t.legendLeftN(digits(context, '$left'))),
            ]),
            if (f != null)
              Text(
                  '${t.limitValue(num1(context, threshold))} · '
                  '${f.method == Method.transplanted ? t.transplanted : t.directSeededShort} '
                  '${f.season == Season.aman ? t.aman : t.boro}',
                  style: dlTs(12, 16, color: Dl.muted)),
          ],
        ),
      ]),
    );
  }
}

class _MiniLeaf extends StatelessWidget {
  final int index;
  final LeafShot? shot;
  final bool low;
  const _MiniLeaf({required this.index, required this.shot, required this.low});

  @override
  Widget build(BuildContext context) {
    final ok = shot != null && shot!.ok;
    final label = Text(digits(context, '${index + 1}'),
        style: dlTs(11, 14,
            weight: FontWeight.w700, color: !ok ? Dl.error : (low ? const Color(0xFF4A2A03) : Colors.white)));
    if (!ok) {
      return SizedBox(
        height: 26,
        child: CustomPaint(painter: const _DashedBorder(Dl.error, 5), child: Center(child: label)),
      );
    }
    return Container(
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: low ? Dl.amber : Dl.leaf, borderRadius: BorderRadius.circular(5)),
      child: label,
    );
  }
}

/// 1.5px dashed rounded border.
class _DashedBorder extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorder(this.color, this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.75), Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 6) {
        canvas.drawPath(m.extractPath(d, d + 3.5), p);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color || old.radius != radius;
}
