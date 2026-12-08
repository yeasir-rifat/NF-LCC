import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'design.dart';
import 'format.dart';
import 'speaker.dart';

/// Urea advice after a reading (design: Result.dc.html and ResultOk.dc.html).
/// Also shown for "too early" and "booting", which have no readings.
class ResultScreen extends StatelessWidget {
  final UreaAdvice advice;

  /// Readings to show; defaults to the latest session (right after a scan).
  final List<double>? readings;

  /// Day of the reading; defaults to the latest session, or today.
  final DateTime? date;
  const ResultScreen({super.key, required this.advice, this.readings, this.date});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final a = advice;
    final f = s.field;
    final measured = a.status == AdviceStatus.applyUrea || a.status == AdviceStatus.noUrea;
    final latest = measured && this.readings == null && s.history.isNotEmpty ? s.history.first : null;
    final readings = this.readings ?? latest?.readings ?? const <double>[];
    final day = date ?? latest?.date ?? DateTime.now();
    final today = DateTime(day.year, day.month, day.day);
    final next = a.nextMeasure;
    final nextDays = next == null ? null : DateTime(next.year, next.month, next.day).difference(today).inDays;

    final speech = switch (a.status) {
      AdviceStatus.applyUrea => t.resultSpeechUrea(num2(context, a.ureaKg), digits(context, '${a.belowCount}'),
          next == null ? '' : dayMonth(context, next)),
      AdviceStatus.noUrea =>
        t.resultSpeechOk(digits(context, '${a.belowCount}'), next == null ? '' : dayMonth(context, next)),
      AdviceStatus.tooEarly => '${t.tooEarly}। ${next == null ? '' : t.readingStartsOn(dayMonth(context, next))}',
      AdviceStatus.stopBooting => '${t.stopBooting}। ${t.resultBootingSub}',
    };

    return Theme(
      data: dlccLightTheme(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: Dl.ground,
          body: SafeArea(
            child: Column(children: [
              _Header(
                subtitle: [dayMonth(context, day), if (f != null) f.name ?? t.myField].join(' · '),
                speech: speech,
              ),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 8), children: [
                  _Hero(advice: a, field: f, readings: readings),
                  if (measured && readings.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _ReadingsCard(advice: a, readings: readings, next: next, nextDays: nextDays),
                  ],
                  if (measured) ...[
                    const SizedBox(height: 12),
                    _StepsCard(urea: a.status == AdviceStatus.applyUrea, nextDays: nextDays),
                  ],
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                child: DlPrimaryButton(
                  label: t.done,
                  onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String subtitle;
  final String speech;
  const _Header({required this.subtitle, required this.speech});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 8, 4),
      child: Row(children: [
        IconButton(
          tooltip: t.back,
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: Dl.ink, size: 24),
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
        const SizedBox(width: 4),
        Text(t.resultTitle, style: dlTs(21, 30, weight: FontWeight.w700)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(subtitle,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: dlTs(13, 18, color: Dl.muted)),
        ),
        DlSpeaker(text: speech),
      ]),
    );
  }
}

/// Colours of the big advice card for each state.
class _HeroStyle {
  final List<Color> gradient;
  final Color border, text, strong, label, badge;
  const _HeroStyle(this.gradient, this.border, this.text, this.strong, this.label, this.badge);

  static const urea = _HeroStyle([Color(0xFFFDF1DC), Color(0xFFF8DFB2)], Color(0xFFF0D29E), Dl.actInk,
      Color(0xFF4A2A03), Color(0xFF8A5A1E), Dl.act);
  static const ok = _HeroStyle([Color(0xFFEEF5E4), Color(0xFFD6E8C2)], Color(0xFFC4DBA9), Dl.primary, Dl.ink,
      Color(0xFF4E6B3E), Dl.primary);
  static const waiting =
      _HeroStyle([Color(0xFFFAF9F4), Color(0xFFECEAE0)], Dl.line, Dl.ink2, Dl.ink, Dl.muted, Dl.ink2);
}

class _Hero extends StatelessWidget {
  final UreaAdvice advice;
  final FieldInfo? field;
  final List<double> readings;
  const _Hero({required this.advice, required this.field, required this.readings});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final a = advice;
    final f = field;
    final urea = a.status == AdviceStatus.applyUrea;
    final ok = a.status == AdviceStatus.noUrea;
    final st = urea ? _HeroStyle.urea : (ok ? _HeroStyle.ok : _HeroStyle.waiting);
    final next = a.nextMeasure;

    final (title, sub, badge) = switch (a.status) {
      AdviceStatus.applyUrea => (t.resultNeedUrea, t.resultNeedUreaSub, t.badgeToday),
      AdviceStatus.noUrea => (t.noUrea, t.resultOkSub, t.badgeOk),
      AdviceStatus.tooEarly => (
          t.tooEarly,
          next == null ? '' : '${t.readingStartsOn(dayMonth(context, next))} · ${t.inDays(digits(context, '${_daysFromToday(next)}'))}',
          null
        ),
      AdviceStatus.stopBooting => (t.stopBooting, t.resultBootingSub, null),
    };

    final avg = readings.isEmpty ? null : readings.reduce((x, y) => x + y) / readings.length;
    final stats = <(String, String)>[
      if (f != null) (t.statArea, '${num2(context, f.areaInUnit)} ${areaUnitLabel(t, f.areaUnit).toLowerCase()}'),
      if (urea && f != null)
        (t.statPerDecimal, t.gramsValue(digits(context, '${(ureaKgPer33Decimal[f.season]! * 1000 / 33).round()}'))),
      if (ok && avg != null) (t.averageLcc, num1(context, avg)),
      (t.statRule, 'BRRI/DAE'),
    ];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(-0.35, -1),
          end: const Alignment(0.35, 1),
          colors: st.gradient,
        ),
        borderRadius: BorderRadius.circular(Dl.rCard),
        border: Border.all(color: st.border),
      ),
      child: Stack(children: [
        Positioned(
          right: -30,
          top: -30,
          child: Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x59FFFFFF)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: dlTs(24, 32, weight: FontWeight.w700, color: st.strong)),
                  if (sub.isNotEmpty) Text(sub, style: dlTs(14, 20, color: st.text)),
                ]),
              ),
              if (badge != null) ...[
                const SizedBox(width: 12),
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: st.badge, borderRadius: BorderRadius.circular(Dl.rBadge)),
                  child: Text(badge, style: dlTs(12, 18, weight: FontWeight.w700, color: Colors.white)),
                ),
              ],
            ]),
            if (urea || ok) ...[
              Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 12),
                child: CustomPaint(
                  size: const Size(double.infinity, 1.5),
                  painter: _HDash(st.badge.withValues(alpha: 0.3)),
                ),
              ),
              Row(children: [
                Text(num2(context, urea ? a.ureaKg : 0),
                    style: dlTs(60, 62, weight: FontWeight.w700, color: st.strong).copyWith(letterSpacing: -1)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.kgUnit, style: dlTs(20, 26, weight: FontWeight.w700, color: st.strong)),
                    Text(urea ? t.ureaNeededLine : t.ureaNotNeededLine, style: dlTs(16, 22, color: st.text)),
                  ]),
                ),
              ]),
            ],
            if (urea || ok) ...[
              const SizedBox(height: 14),
              Row(children: [
                for (var i = 0; i < stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                      decoration: BoxDecoration(
                        color: const Color(0x99FFFFFF),
                        borderRadius: BorderRadius.circular(Dl.rLeafCard),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(stats[i].$1,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: dlTs(11, 16, color: st.label)),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(stats[i].$2,
                              maxLines: 1, style: dlTs(15, 22, weight: FontWeight.w700, color: st.strong)),
                        ),
                      ]),
                    ),
                  ),
                ],
              ]),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// "7/10 leaves below limit", the ten leaves, average and next reading.
class _ReadingsCard extends StatelessWidget {
  final UreaAdvice advice;
  final List<double> readings;
  final DateTime? next;
  final int? nextDays;
  const _ReadingsCard({required this.advice, required this.readings, required this.next, required this.nextDays});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final a = advice;
    final avg = readings.reduce((x, y) => x + y) / readings.length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Dl.surface,
        borderRadius: BorderRadius.circular(Dl.rList),
        border: Border.all(color: Dl.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: digits(context, '${a.belowCount}'), style: dlTs(24, 28, weight: FontWeight.w700)),
            TextSpan(
                text: '/${digits(context, '${readings.length}')}', style: dlTs(14, 28, color: Dl.muted)),
          ])),
          const SizedBox(width: 8),
          Expanded(child: Text(t.leavesBelowLimit, style: dlTs(14, 20, color: Dl.ink2))),
          Text(t.ureaFromCount(digits(context, '$minBelow')), style: dlTs(12, 16, color: Dl.muted)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          for (var i = 0; i < readings.length; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: Container(
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: readings[i] < a.threshold ? Dl.amber : Dl.leaf,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(digits(context, '${i + 1}'),
                    style: dlTs(11, 14,
                        weight: FontWeight.w700,
                        color: readings[i] < a.threshold ? const Color(0xFF4A2A03) : Colors.white)),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 12),
        const Divider(height: 1, thickness: 1, color: Color(0xFFEFEDE4)),
        const SizedBox(height: 12),
        // Fixed-height divider: the mini bar's LayoutBuilder can't report an intrinsic height.
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.averageLcc, style: dlTs(12, 16, color: Dl.muted)),
                const SizedBox(height: 6),
                Text(num1(context, avg), style: dlTs(22, 26, weight: FontWeight.w700)),
                const SizedBox(height: 6),
                LccMiniBar(value: avg, threshold: a.threshold),
              ]),
            ),
            if (next != null) ...[
              const SizedBox(width: 12),
              const SizedBox(width: 1, height: 70, child: ColoredBox(color: Dl.line)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.nextReadingLabel, style: dlTs(12, 16, color: Dl.muted)),
                  const SizedBox(height: 6),
                  Text(dayMonth(context, next!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: dlTs(18, 26, weight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  if (nextDays != null && nextDays! > 0)
                    Row(children: [
                      const Icon(Icons.calendar_today_outlined, size: 14, color: Dl.primary),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(t.inDays(digits(context, '$nextDays')),
                            style: dlTs(12, 16, weight: FontWeight.w700, color: Dl.primary)),
                      ),
                    ]),
                ]),
              ),
            ],
          ]),
      ]),
    );
  }
}

/// "What to do now" list and the test-version note.
class _StepsCard extends StatelessWidget {
  final bool urea;
  final int? nextDays;
  const _StepsCard({required this.urea, required this.nextDays});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final days = digits(context, '${nextDays ?? (urea ? intervalDays : recheckDays)}');
    final steps = urea
        ? [t.stepWeed, t.stepSpread, t.stepRain, t.stepRemeasure(days)]
        : [t.stepNoUrea, t.stepCare, t.stepRemeasure(days)];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Dl.surface,
        borderRadius: BorderRadius.circular(Dl.rList),
        border: Border.all(color: Dl.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.task_alt, size: 18, color: Dl.primary),
          const SizedBox(width: 6),
          Text(t.whatToDo, style: dlTs(15, 22, weight: FontWeight.w700)),
        ]),
        for (final step in steps)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(children: [
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: const BoxDecoration(color: Dl.ink2, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(step, style: dlTs(14, 20))),
            ]),
          ),
        const SizedBox(height: 10),
        Text(t.resultTrialNote, style: dlTs(11, 16, color: Dl.act)),
      ]),
    );
  }
}

int _daysFromToday(DateTime d) {
  final now = DateTime.now();
  return DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
}

class _HDash extends CustomPainter {
  final Color color;
  _HDash(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = size.height;
    final y = size.height / 2;
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, y), Offset(x + 4 > size.width ? size.width : x + 4, y), p);
    }
  }

  @override
  bool shouldRepaint(_HDash old) => old.color != color;
}
