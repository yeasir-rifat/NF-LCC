import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'bottom_nav.dart';
import 'design.dart';
import 'field_setup_screen.dart';
import 'format.dart';
import 'prep_screen.dart';
import 'result_screen.dart';

/// Rough booting (থোড়) day after planting, used only to scale the season
/// timeline when the farmer has not entered a booting date.
const Map<Season, int> _approxBootingDay = {Season.aman: 60, Season.boro: 75};

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

const _ts = dlTs;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Ticks the clock every second. Tests and the screenshot tool turn it off
  /// so `pumpAndSettle` can settle.
  static bool liveClock = true;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final f = s.field;
    final last = s.history.isEmpty ? null : s.history.first;

    return Theme(
      data: dlccLightTheme(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: Dl.ground,
          body: SafeArea(
            bottom: false,
            child: Column(children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  children: [
                    const _TopBar(),
                    const SizedBox(height: 10),
                    const _Clock(),
                    const SizedBox(height: 12),
                    _FieldCard(field: f, sessions: s.history),
                    const SizedBox(height: 10),
                    _LastReadingCard(field: f, last: last),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: DlPrimaryButton(
                  icon: Icons.photo_camera_outlined,
                  label: f == null ? t.setUpField : t.start,
                  onTap: () => _start(context, s),
                ),
              ),
              const DlBottomNav(current: NavTab.home),
            ]),
          ),
        ),
      ),
    );
  }

  void _start(BuildContext context, AppState s) {
    final f = s.field;
    if (f == null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const FieldSetupScreen()));
      return;
    }
    // Too early or already booting: explain instead of opening the camera.
    // (advise() needs the ten readings, so it cannot be asked here.)
    final gate = measureGate(f, DateTime.now());
    if (gate != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => ResultScreen(advice: gate)));
      return;
    }
    s.startSession();
    Navigator.push(context, MaterialPageRoute(builder: (_) => const PrepScreen()));
  }
}

/// "DLCC" heavier than Lato Bold (no heavier face is bundled): sharp
/// same-colour shadows a little to each side thicken the strokes.
class _AppName extends StatelessWidget {
  const _AppName();

  @override
  Widget build(BuildContext context) => Text('DLCC',
      style: _ts(22, 28, weight: FontWeight.w700).copyWith(letterSpacing: 0.8, color: Dl.ink, shadows: const [
        Shadow(color: Dl.ink, offset: Offset(0.45, 0)),
        Shadow(color: Dl.ink, offset: Offset(-0.45, 0)),
        Shadow(color: Dl.ink, offset: Offset(0, 0.35)),
      ]));
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) => Row(children: [
        const DlLogo(),
        const SizedBox(width: 10),
        const _AppName(),
        const Spacer(),
        const _LanguageSwitch(),
      ]);
}

/// `বাংলা | EN` segmented switch.
class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    Widget seg(String label, bool active) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? Dl.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(label, style: _ts(14, 20, weight: FontWeight.w700, color: active ? Dl.ink : Dl.muted)),
        );
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).language,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: s.toggleLocale,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: Dl.track, borderRadius: BorderRadius.circular(999)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            seg('বাংলা', s.isBangla),
            seg('EN', !s.isBangla),
          ]),
        ),
      ),
    );
  }
}

/// Today's date and a live clock.
class _Clock extends StatefulWidget {
  const _Clock();

  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (HomeScreen.liveClock) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _now = DateTime.now()));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(weekdayDate(context, _now), style: _ts(14, 20, color: Dl.muted)),
        Text(clock(context, _now),
            style: _ts(26, 32, weight: FontWeight.w700).copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
      ]);
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        decoration: BoxDecoration(color: Dl.ground, borderRadius: BorderRadius.circular(Dl.rBadge)),
        child: Text(text, style: _ts(13, 20, color: Dl.ink2)),
      );
}

class _SmallButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SmallButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Dl.tint,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Text(label, style: _ts(14, 20, weight: FontWeight.w700, color: Dl.primary)),
          ),
        ),
      );
}

class _FieldCard extends StatelessWidget {
  final FieldInfo? field;
  final List<Session> sessions;
  const _FieldCard({required this.field, required this.sessions});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final f = field;
    void edit() => Navigator.push(context, MaterialPageRoute(builder: (_) => const FieldSetupScreen()));

    if (f == null) {
      return DlCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.myField, style: _ts(19, 26, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(t.noFieldYet, style: _ts(13, 20, color: Dl.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          _SmallButton(label: t.addField, onTap: edit),
        ]),
      );
    }

    final transplanted = f.method == Method.transplanted;
    final today = _day(DateTime.now());
    final planted = _day(f.plantingDate);
    final dap = today.difference(planted).inDays;
    final measured = sessions.where((x) => !_day(x.date).isBefore(planted)).length;

    return DlCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.name ?? t.myField, style: _ts(19, 26, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Wrap(spacing: 4, runSpacing: 4, children: [
                _Tag(f.season == Season.aman ? t.aman : t.boro),
                _Tag(transplanted ? t.transplanted : t.directSeeded),
                _Tag('${num2(context, f.areaInUnit)} ${areaUnitLabel(t, f.areaUnit).toLowerCase()}'),
              ]),
            ]),
          ),
          const SizedBox(width: 8),
          _SmallButton(label: t.change, onTap: edit),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(
            child: Text.rich(TextSpan(
              style: _ts(13, 18, color: Dl.muted),
              children: [
                TextSpan(text: '${transplanted ? t.daysAfterTransplant : t.daysAfterSowing} '),
                TextSpan(
                    text: t.daysCount(digits(context, '${dap < 0 ? 0 : dap}')),
                    style: const TextStyle(fontSize: 17, color: Dl.ink, fontWeight: FontWeight.w700)),
              ],
            )),
          ),
          Text(t.measuredTimes(digits(context, '$measured')),
              style: _ts(13, 18, weight: FontWeight.w700, color: Dl.primary)),
        ]),
        const SizedBox(height: 4),
        _SeasonTimeline(field: f, today: today),
      ]),
    );
  }
}

/// Planting → start of readings → today → booting, as a thin track.
class _SeasonTimeline extends StatelessWidget {
  final FieldInfo field;
  final DateTime today;
  const _SeasonTimeline({required this.field, required this.today});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final planted = _day(field.plantingDate);
    final start = firstMeasureDate(field);
    var booting = field.bootingDate == null
        ? planted.add(Duration(days: _approxBootingDay[field.season]! + (field.method == Method.directSeeded ? 10 : 0)))
        : _day(field.bootingDate!);
    if (!booting.isAfter(start)) booting = start.add(const Duration(days: 30));
    final span = booting.difference(planted).inDays.toDouble();
    double at(DateTime d) => (d.difference(planted).inDays / span).clamp(0.0, 1.0);
    final pStart = at(start), pToday = at(today);

    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      Widget bar(double from, double to, Color color) => Positioned(
            left: from * w,
            width: ((to - from) * w).clamp(0.0, w),
            top: 8,
            height: 6,
            child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
          );
      final labelStyle = _ts(12, 16, color: Dl.muted);
      Widget label(double p, String text, {TextStyle? style, bool center = true}) => Positioned(
            left: p * w,
            top: 0,
            child: FractionalTranslation(
              translation: Offset(center ? -0.5 : 0, 0),
              child: Text(text, style: style ?? labelStyle),
            ),
          );

      return Column(children: [
        SizedBox(
          height: 22,
          child: Stack(clipBehavior: Clip.none, children: [
            bar(0, 1, Dl.track),
            bar(pStart, 1, Dl.leafSoft),
            if (pToday > pStart) bar(pStart, pToday, Dl.leaf),
            Positioned(
              left: pStart * w - 1,
              top: 4,
              width: 2,
              height: 14,
              child: const ColoredBox(color: Dl.leaf),
            ),
            Positioned(
              left: pToday * w - 10,
              top: 1,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Dl.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Dl.surface, width: 3),
                ),
              ),
            ),
          ]),
        ),
        SizedBox(
          height: 16,
          child: Stack(clipBehavior: Clip.none, children: [
            if (pToday > 0.14)
              Positioned(
                  left: 0,
                  top: 0,
                  child: Text(field.method == Method.transplanted ? t.tlTransplant : t.tlSowing, style: labelStyle)),
            if ((pToday - pStart).abs() > 0.16) label(pStart, t.tlStart),
            label(pToday, t.tlToday, style: _ts(12, 16, weight: FontWeight.w700, color: Dl.primary)),
            if (pToday < 0.86) Positioned(right: 0, top: 0, child: Text(t.tlBooting, style: labelStyle)),
          ]),
        ),
      ]);
    });
  }
}

class _LastReadingCard extends StatelessWidget {
  final FieldInfo? field;
  final Session? last;
  const _LastReadingCard({required this.field, required this.last});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final f = field;
    final today = _day(DateTime.now());
    final thr = f == null ? 3.5 : threshold[f.method]!;

    // When to measure next.
    Widget? next;
    final DateTime? nextDate = last?.nextMeasure ?? (f == null ? null : firstMeasureDate(f));
    if (nextDate != null) {
      final due = !_day(nextDate).isAfter(today);
      final title = due
          ? t.nextReadingToday
          : (last == null
              ? t.readingStartsOn(dayMonth(context, nextDate))
              : t.nextReadingOn(dayMonth(context, nextDate)));
      next = _NextReadingBox(title: title, hint: due ? t.bestTimeHint : null);
    }

    final l = last;
    if (l == null) {
      return DlCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.lastResult, style: _ts(14, 20, weight: FontWeight.w700, color: Dl.muted)),
          const SizedBox(height: 6),
          Text(t.noResultYet, style: _ts(17, 26, weight: FontWeight.w700)),
          if (next != null) ...[const SizedBox(height: 14), next],
        ]),
      );
    }

    final need = l.status == AdviceStatus.applyUrea;
    final below = l.readings.where((r) => r < thr).length;
    return DlCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(t.lastReadingOn(dayMonth(context, l.date)),
                style: _ts(14, 20, weight: FontWeight.w700, color: Dl.muted)),
          ),
          _StatusBadge(need: need),
        ]),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.averageLcc, style: _ts(13, 18, color: Dl.muted)),
              Text(num1(context, l.average), style: _ts(36, 40, weight: FontWeight.w700)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(t.belowLimit, style: _ts(13, 18, color: Dl.muted)),
            Text(t.belowOfTen(digits(context, '$below')), style: _ts(21, 28, weight: FontWeight.w700)),
          ]),
        ]),
        const SizedBox(height: 8),
        _LccBar(value: l.average, threshold: thr),
        const SizedBox(height: 10),
        Row(children: [
          for (var i = 0; i < l.readings.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: l.readings[i] < thr ? Dl.amber : Dl.leaf,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ]),
        if (next != null) ...[const SizedBox(height: 12), next],
      ]),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool need;
  const _StatusBadge({required this.need});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final fg = need ? Dl.actInk : Dl.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: need ? Dl.actSoft : Dl.tint, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (!need) ...[Icon(Icons.check_rounded, size: 16, color: fg), const SizedBox(width: 4)],
        Text(need ? t.badgeNeedUrea : t.badgeNoUrea, style: _ts(13, 18, weight: FontWeight.w700, color: fg)),
      ]),
    );
  }
}

/// 4-panel LCC scale (2, 3, 4, 5) with the threshold and a thin value marker.
/// Half values sit between two panels: position = (v - 2 + 0.5) / 4.
class _LccBar extends StatelessWidget {
  final double value;
  final double threshold;
  const _LccBar({required this.value, required this.threshold});

  static double pos(double v) => ((v - 2 + 0.5) / 4).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final pt = pos(threshold) * w, pv = pos(value) * w;
      return Column(children: [
        SizedBox(
          height: 38,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: pt,
              top: 0,
              child: FractionalTranslation(
                translation: const Offset(-0.5, 0),
                child: Text(t.limitValue(num1(context, threshold)),
                    style: _ts(11, 14, weight: FontWeight.w700, color: Dl.act)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 20,
              height: 12,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(child: ColoredBox(color: Dl.brandStrips[i])),
                  ],
                ]),
              ),
            ),
            Positioned(
              left: pt,
              top: 15,
              height: 22,
              width: 1,
              child: const CustomPaint(painter: _DashPainter(Dl.act)),
            ),
            Positioned(
              left: pv - 0.75,
              top: 16,
              width: 1.5,
              height: 20,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Dl.ink, borderRadius: BorderRadius.circular(1)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 2),
        Row(children: [
          for (final v in const [2, 3, 4, 5])
            Expanded(
              child: Text(digits(context, '$v'), textAlign: TextAlign.center, style: _ts(12, 16, color: Dl.muted)),
            ),
        ]),
      ]);
    });
  }
}

class _DashPainter extends CustomPainter {
  final Color color;
  const _DashPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 5) {
      canvas.drawLine(Offset(0.5, y), Offset(0.5, (y + 3).clamp(0, size.height)), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

class _NextReadingBox extends StatelessWidget {
  final String title;
  final String? hint;
  const _NextReadingBox({required this.title, this.hint});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Dl.limeSoft,
          border: Border.all(color: Dl.lime),
          borderRadius: BorderRadius.circular(Dl.rList),
        ),
        child: Row(children: [
          const Icon(Icons.calendar_today_outlined, color: Dl.leaf, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: _ts(15, 21, weight: FontWeight.w700)),
              if (hint != null) Text(hint!, style: _ts(13, 18, color: Dl.ink2)),
            ]),
          ),
        ]),
      );
}
