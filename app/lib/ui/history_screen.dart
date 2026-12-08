import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'bottom_nav.dart';
import 'design.dart';
import 'format.dart';
import 'report.dart';
import 'result_screen.dart';
import 'speaker.dart';

/// Past readings of the field (design: History.dc.html).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final f = s.field;
    final h = s.history; // newest first
    final thr = f == null ? 3.5 : threshold[f.method]!;

    return Theme(
      data: dlccLightTheme(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: Dl.ground,
          body: SafeArea(
            bottom: false,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
                child: Row(children: [
                  Expanded(child: Text(t.history, style: dlTs(28, 38, weight: FontWeight.w700))),
                  DlSpeaker(text: t.historySpeech),
                ]),
              ),
              if (f != null) _FieldTabs(names: [f.name ?? t.myField]),
              Expanded(
                child: h.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: DlCard(
                            child: SizedBox(
                              width: double.infinity,
                              child: Text(t.noResultYet,
                                  textAlign: TextAlign.center, style: dlTs(17, 26, weight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      )
                    : ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 8), children: [
                        _ChartCard(sessions: h, threshold: thr),
                        const SizedBox(height: 14),
                        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                          Expanded(child: Text(t.allReadings, style: dlTs(15, 22, weight: FontWeight.w700))),
                          Text(
                              t.readingsSummary(digits(context, '${h.length}'),
                                  digits(context, '${h.where((x) => x.status == AdviceStatus.applyUrea).length}')),
                              style: dlTs(12, 18, color: Dl.muted)),
                        ]),
                        const SizedBox(height: 8),
                        for (final x in h) ...[
                          _RecordCard(session: x, threshold: thr),
                          const SizedBox(height: 8),
                        ],
                      ]),
              ),
              if (h.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  child: DlPrimaryButton(
                    icon: Icons.download_rounded,
                    label: t.downloadReport,
                    onTap: () => saveReport(context),
                  ),
                ),
              const DlBottomNav(current: NavTab.history),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Underline tabs, one per field.
class _FieldTabs extends StatelessWidget {
  final List<String> names;
  const _FieldTabs({required this.names});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.fromLTRB(20, 6, 20, 0),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Dl.line))),
        child: Row(children: [
          for (var i = 0; i < names.length; i++) ...[
            if (i > 0) const SizedBox(width: 22),
            Semantics(
              selected: i == 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 10),
                decoration: BoxDecoration(
                  border: i == 0 ? const Border(bottom: BorderSide(color: Dl.primary, width: 3)) : null,
                ),
                child: Text(names[i],
                    style: dlTs(15, 22,
                        weight: i == 0 ? FontWeight.w700 : FontWeight.w400,
                        color: i == 0 ? Dl.primary : Dl.muted)),
              ),
            ),
          ],
        ]),
      );
}

class _ChartCard extends StatelessWidget {
  final List<Session> sessions; // newest first
  final double threshold;
  const _ChartCard({required this.sessions, required this.threshold});

  /// The chart shows at most this many recent readings.
  static const maxPoints = 6;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pts = sessions.take(maxPoints).toList().reversed.toList();
    final today = DateTime.now();
    final last = pts.last;
    final lastIsToday = DateUtils.isSameDay(last.date, today);

    Widget legend(Widget mark, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
          mark,
          const SizedBox(width: 6),
          Text(text, style: dlTs(12, 18, color: Dl.ink2)),
        ]);
    Widget dot(Color c) => Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle));

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Dl.surface,
        borderRadius: BorderRadius.circular(Dl.rCard),
        border: Border.all(color: Dl.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Text(t.chartTitle, style: dlTs(15, 22, weight: FontWeight.w700))),
          Text(t.limitValue(num1(context, threshold)), style: dlTs(12, 18, color: Dl.muted)),
        ]),
        const SizedBox(height: 10),
        Semantics(
          label: '${t.chartTitle}: ${pts.map((p) => '${dayMonthShort(context, p.date)} ${num1(context, p.average)}').join(', ')}',
          child: SizedBox(
            height: 196,
            width: double.infinity,
            child: CustomPaint(
              painter: TrendChartPainter(
                points: pts,
                threshold: threshold,
                digits: (s) => digits(context, s),
                num1: (v) => num1(context, v),
                dateLabel: (d) => dayMonthShort(context, d),
                lastLabel: lastIsToday ? t.todayValue(num1(context, last.average)) : num1(context, last.average),
                zoneLabel: t.ureaZone,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 14, runSpacing: 4, children: [
          legend(dot(Dl.amber), t.legendBelow),
          legend(dot(Dl.leaf), t.legendOk),
          legend(Container(width: 2, height: 12, color: Dl.act), t.legendUrea),
        ]),
      ]),
    );
  }
}

/// Average LCC per reading over time, with the urea zone below the limit.
/// Also drawn into the PDF report.
class TrendChartPainter extends CustomPainter {
  final List<Session> points; // oldest first
  final double threshold;
  final String Function(String) digits;
  final String Function(double) num1;
  final String Function(DateTime) dateLabel;
  final String lastLabel;
  final String zoneLabel;
  const TrendChartPainter({
    required this.points,
    required this.threshold,
    required this.digits,
    required this.num1,
    required this.dateLabel,
    required this.lastLabel,
    required this.zoneLabel,
  });

  static const _left = 30.0, _top = 12.0, _xLabelH = 20.0;

  TextPainter _text(String s, double size, Color color, {bool bold = false}) => TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontSize: size,
            height: 1.3,
            color: color,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            fontFamily: Dl.font,
            fontFamilyFallback: Dl.fontFallback,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final right = size.width - 8;
    final bottom = size.height - _xLabelH;
    final avgs = points.map((p) => p.average).toList();
    // Y range in half steps, at least 2.5–4.5, within the LCC 2–5 scale.
    final lo = math.max(2.0, math.min(2.5, (avgs.reduce(math.min) * 2).floor() / 2));
    final hi = math.min(5.0, math.max(4.5, (avgs.reduce(math.max) * 2).ceil() / 2));
    double y(double v) => bottom - (v - lo) / (hi - lo) * (bottom - _top);

    // X by date; one point sits in the middle.
    final first = points.first.date, lastD = points.last.date;
    final span = lastD.difference(first).inHours.toDouble();
    double x(DateTime d) => span <= 0
        ? (_left + right) / 2
        : _left + d.difference(first).inHours / span * (right - _left);

    final ty = y(threshold);
    // Urea zone below the limit.
    canvas.drawRect(Rect.fromLTRB(_left, ty, right, bottom), Paint()..color = Dl.actSoft.withValues(alpha: 0.55));

    // Grid and Y labels.
    final grid = Paint()
      ..color = const Color(0xFFECEAE1)
      ..strokeWidth = 1;
    for (var v = lo; v <= hi + 0.001; v += 0.5) {
      final yy = y(v);
      if (v > lo && (v - threshold).abs() > 0.01) canvas.drawLine(Offset(_left, yy), Offset(right, yy), grid);
      final tp = _text(digits(num1(v)), 10, Dl.muted);
      tp.paint(canvas, Offset(_left - 6 - tp.width, yy - tp.height / 2));
    }
    canvas.drawLine(Offset(_left, bottom), Offset(right, bottom), Paint()
      ..color = const Color(0xFFC9C6B8)
      ..strokeWidth = 1);

    // Dashed limit line.
    final dash = Paint()
      ..color = Dl.act
      ..strokeWidth = 1.5;
    for (var xx = _left; xx < right; xx += 8) {
      canvas.drawLine(Offset(xx, ty), Offset(math.min(xx + 4, right), ty), dash);
    }
    final zl = _text(zoneLabel, 11, Dl.act, bold: true);
    if (bottom - ty > zl.height + 6) zl.paint(canvas, Offset(_left + 10, bottom - zl.height - 3));

    final pos = [for (final p in points) Offset(x(p.date), y(p.average))];

    // Area and line.
    if (pos.length > 1) {
      final line = Path()..moveTo(pos.first.dx, pos.first.dy);
      for (final o in pos.skip(1)) {
        line.lineTo(o.dx, o.dy);
      }
      final area = Path.from(line)
        ..lineTo(pos.last.dx, bottom)
        ..lineTo(pos.first.dx, bottom)
        ..close();
      canvas.drawPath(area, Paint()..color = Dl.leaf.withValues(alpha: 0.08));
      canvas.drawPath(
          line,
          Paint()
            ..color = Dl.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round);
    }

    // Urea ticks, then dots with a 2px white ring.
    for (var i = 0; i < points.length; i++) {
      final r = i == points.length - 1 ? 6.0 : 4.5;
      if (points[i].status == AdviceStatus.applyUrea) {
        canvas.drawLine(Offset(pos[i].dx, pos[i].dy + r + 2), Offset(pos[i].dx, bottom), Paint()
          ..color = Dl.act
          ..strokeWidth = 1.5);
      }
    }
    for (var i = 0; i < points.length; i++) {
      final r = i == points.length - 1 ? 6.0 : 4.5;
      canvas.drawCircle(pos[i], r + 2, Paint()..color = Colors.white);
      canvas.drawCircle(pos[i], r, Paint()..color = points[i].average < threshold ? Dl.amber : Dl.leaf);
    }

    // Highest earlier value, labelled above its dot.
    if (points.length > 1) {
      var mi = 0;
      for (var i = 1; i < points.length - 1; i++) {
        if (avgs[i] > avgs[mi]) mi = i;
      }
      if (avgs[mi] > avgs.last) {
        final tp = _text(digits(num1(avgs[mi])), 12, Dl.ink, bold: true);
        tp.paint(canvas, Offset(pos[mi].dx - tp.width / 2, pos[mi].dy - 10 - tp.height));
      }
    }

    // Latest value in a dark pill above-left of its dot, kept inside the chart.
    final lp = _text(digits(lastLabel), 12, Colors.white, bold: true);
    final pw = lp.width + 20, ph = 26.0;
    var px = pos.last.dx - pw / 2;
    px = px.clamp(_left, size.width - pw);
    var py = pos.last.dy - 12 - ph;
    if (py < 0) py = pos.last.dy + 12;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(px, py, pw, ph), const Radius.circular(8)),
        Paint()..color = Dl.ink);
    lp.paint(canvas, Offset(px + 10, py + (ph - lp.height) / 2));

    // Date labels under the axis, newest first; skip any that would overlap.
    final kept = <Rect>[];
    for (var i = points.length - 1; i >= 0; i--) {
      final tp = _text(dateLabel(points[i].date), 11, Dl.muted);
      final lx = (pos[i].dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      final r = Rect.fromLTWH(lx - 3, bottom + 4, tp.width + 6, tp.height);
      if (kept.any((k) => k.overlaps(r))) continue;
      kept.add(r);
      tp.paint(canvas, Offset(lx, bottom + 4));
    }
  }

  @override
  bool shouldRepaint(TrendChartPainter old) =>
      old.points != points || old.threshold != threshold || old.lastLabel != lastLabel;
}

/// One saved reading: date tile, average with status, mini LCC bar, urea.
class _RecordCard extends StatelessWidget {
  final Session session;
  final double threshold;
  const _RecordCard({required this.session, required this.threshold});

  // LCC panel colours used on the history cards (design).
  static const _panels = [Color(0xFF697A1A), Color(0xFF4C5C1E), Color(0xFF35411C), Color(0xFF1E2716)];
  static double _pos(double v) => ((v - 2 + 0.5) / 4).clamp(0.0, 1.0);

  void _open(BuildContext context) {
    final s = AppScope.of(context);
    final f = s.field;
    final below = session.readings.where((r) => r < threshold).length;
    final dap = f == null ? 0 : session.date.difference(f.plantingDate).inDays;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          advice: UreaAdvice(session.status, session.ureaKg, below, threshold, session.nextMeasure, dap),
          readings: session.readings,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = session;
    final urea = s.status == AdviceStatus.applyUrea;
    final ok = s.status == AdviceStatus.noUrea;
    final soft = urea ? Dl.actSoft : Dl.tint;
    final ink = urea ? Dl.actInk : Dl.primary;

    return Material(
      color: Dl.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dl.rList),
        side: const BorderSide(color: Dl.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dl.rList),
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
          child: Row(children: [
            Container(
              width: 46,
              height: 50,
              decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(Dl.rLeafCard)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(digits(context, '${s.date.day}'), style: dlTs(19, 22, weight: FontWeight.w700, color: ink)),
                Text(monthShort(context, s.date), style: dlTs(11, 14, color: ink)),
              ]),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(t.avgValue(num1(context, s.average)),
                        style: dlTs(15, 20, weight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                  ),
                  if (urea || ok) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                        decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(Dl.rBadge)),
                        child: Text(urea ? t.badgeNeedUrea : t.badgeNoUrea,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: dlTs(11, 16, weight: FontWeight.w700, color: ink)),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 8),
                LayoutBuilder(builder: (context, c) {
                  final w = c.maxWidth;
                  return SizedBox(
                    height: 14,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 4,
                        height: 6,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            for (var i = 0; i < 4; i++) ...[
                              if (i > 0) const SizedBox(width: 2),
                              Expanded(child: ColoredBox(color: _panels[i])),
                            ],
                          ]),
                        ),
                      ),
                      Positioned(
                        left: _pos(threshold) * w,
                        top: 1,
                        width: 1,
                        height: 12,
                        child: CustomPaint(painter: _VDash(Dl.act)),
                      ),
                      Positioned(
                        left: _pos(s.average) * w - 0.75,
                        top: 0,
                        width: 1.5,
                        height: 14,
                        child: DecoratedBox(
                            decoration: BoxDecoration(color: Dl.ink, borderRadius: BorderRadius.circular(1))),
                      ),
                    ]),
                  );
                }),
              ]),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text.rich(TextSpan(children: [
                TextSpan(
                    text: num2(context, urea ? s.ureaKg : 0),
                    style: dlTs(17, 22, weight: FontWeight.w700, color: urea ? Dl.ink : Dl.primary)),
                TextSpan(text: ' ${t.kgUnit}', style: dlTs(12, 22, color: Dl.muted)),
              ])),
              Text(t.ureaWord, style: dlTs(11, 16, color: Dl.muted)),
            ]),
            const SizedBox(width: 2),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9AA59E)),
          ]),
        ),
      ),
    );
  }
}

class _VDash extends CustomPainter {
  final Color color;
  _VDash(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0.5, y), Offset(0.5, math.min(y + 2, size.height)), p);
    }
  }

  @override
  bool shouldRepaint(_VDash old) => old.color != color;
}
