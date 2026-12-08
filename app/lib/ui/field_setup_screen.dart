import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'design.dart';
import 'format.dart';
import 'speaker.dart';

/// Field details form (design: Field.dc.html).
class FieldSetupScreen extends StatefulWidget {
  const FieldSetupScreen({super.key});

  @override
  State<FieldSetupScreen> createState() => _FieldSetupScreenState();
}

class _FieldSetupScreenState extends State<FieldSetupScreen> {
  Season season = Season.boro;
  Method method = Method.transplanted;
  DateTime planting = DateTime.now();
  AreaUnit unit = AreaUnit.decimal;
  final name = TextEditingController();
  final area = TextEditingController();
  final variety = TextEditingController();
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final f = AppScope.of(context).field;
    var a = 33.0;
    if (f != null) {
      season = f.season;
      method = f.method;
      planting = f.plantingDate;
      unit = f.areaUnit;
      a = f.areaInUnit;
      name.text = f.name ?? '';
      variety.text = f.variety ?? '';
    }
    area.text = num2(context, a);
  }

  @override
  void dispose() {
    name.dispose();
    area.dispose();
    variety.dispose();
    super.dispose();
  }

  void _setUnit(AreaUnit u) {
    // Keep the same land when the unit changes.
    final v = parseNumber(area.text);
    setState(() {
      if (v != null) area.text = num2(context, v * unit.decimals / u.decimals);
      unit = u;
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: planting,
      firstDate: DateTime.now().subtract(const Duration(days: 200)),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => planting = d);
  }

  void _save() {
    final v = parseNumber(area.text);
    if (v == null || v <= 0) return;
    String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final old = AppScope.of(context).field;
    AppScope.of(context).saveField(FieldInfo(
      season: season,
      method: method,
      plantingDate: planting,
      areaDecimal: v * unit.decimals,
      areaUnit: unit,
      name: text(name),
      variety: text(variety),
      bootingDate: old?.bootingDate,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final parsed = parseNumber(area.text);
    final today = DateTime.now();
    final ago = DateTime(today.year, today.month, today.day)
        .difference(DateTime(planting.year, planting.month, planting.day))
        .inDays;

    return Theme(
      data: dlccLightTheme(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: Scaffold(
          backgroundColor: Dl.ground,
          body: SafeArea(
            child: Column(children: [
              DlHeader(
                title: t.fieldInfo,
                backLabel: t.back,
                actions: [DlSpeaker(text: t.fieldSpeech)],
              ),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
                  _Label(t.fieldName),
                  _Input(key: const Key('fieldName'), controller: name, hint: t.fieldNameHint),
                  const _Gap(),
                  _Label(t.season),
                  Row(children: [
                    _Choice(
                        title: t.aman,
                        selected: season == Season.aman,
                        onTap: () => setState(() => season = Season.aman)),
                    const SizedBox(width: 10),
                    _Choice(
                        title: t.boro,
                        selected: season == Season.boro,
                        onTap: () => setState(() => season = Season.boro)),
                  ]),
                  const _Gap(),
                  _Label(t.method),
                  Row(children: [
                    _Choice(
                        title: t.transplanted,
                        subtitle: t.transplantedHint,
                        selected: method == Method.transplanted,
                        onTap: () => setState(() => method = Method.transplanted)),
                    const SizedBox(width: 10),
                    _Choice(
                        title: t.directSeededShort,
                        subtitle: t.directSeededHint,
                        selected: method == Method.directSeeded,
                        onTap: () => setState(() => method = Method.directSeeded)),
                  ]),
                  const _Gap(),
                  _Label(method == Method.transplanted
                      ? t.plantingDateTransplanted
                      : t.plantingDateDirect),
                  _Box(
                    onTap: _pickDate,
                    child: Row(children: [
                      const Icon(Icons.calendar_today_outlined, color: Dl.leaf, size: 22),
                      const SizedBox(width: 12),
                      Expanded(child: Text(date(context, planting), style: dlTs(17, 24))),
                      Text(ago <= 0 ? t.tlToday : t.daysAgo(digits(context, '$ago')),
                          style: dlTs(14, 20, weight: FontWeight.w700, color: Dl.primary)),
                    ]),
                  ),
                  const _Gap(),
                  _Label(t.fieldArea),
                  Row(children: [
                    SizedBox(
                      width: 96,
                      child: _Input(
                        key: const Key('fieldArea'),
                        controller: area,
                        center: true,
                        style: dlTs(21, 28, weight: FontWeight.w700),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _UnitSwitch(value: unit, onChanged: _setUnit)),
                  ]),
                  const _Gap(),
                  _Label(t.variety, optional: t.optional),
                  _Input(key: const Key('fieldVariety'), controller: variety, hint: t.varietyHint),
                ]),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: Dl.ground,
                  border: Border(top: BorderSide(color: Dl.line)),
                ),
                child: DlPrimaryButton(
                  label: t.saveField,
                  onTap: parsed == null || parsed <= 0 ? null : _save,
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap();
  @override
  Widget build(BuildContext context) => const SizedBox(height: 18);
}

class _Label extends StatelessWidget {
  final String text;
  final String? optional;
  const _Label(this.text, {this.optional});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text.rich(TextSpan(
          style: dlTs(15, 22, weight: FontWeight.w700),
          children: [
            TextSpan(text: text),
            if (optional != null)
              TextSpan(
                  text: ' $optional',
                  style: const TextStyle(fontWeight: FontWeight.w400, color: Dl.muted)),
          ],
        )),
      );
}

/// White 56px field with a hairline border, radius 14.
class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  final bool center;
  final TextStyle? style;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  const _Input(
      {super.key,
      required this.controller,
      this.hint,
      this.center = false,
      this.style,
      this.keyboardType,
      this.onChanged});

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dl.rList), borderSide: BorderSide(color: c, width: w));
    return SizedBox(
      height: 56,
      child: TextField(
        controller: controller,
        textAlign: center ? TextAlign.center : TextAlign.start,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: style ?? dlTs(17, 24),
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: dlTs(17, 24, color: Dl.muted),
          filled: true,
          fillColor: Dl.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          enabledBorder: border(Dl.line, 1.5),
          focusedBorder: border(Dl.primary, 2),
        ),
      ),
    );
  }
}

/// Tappable 56px box styled like [_Input].
class _Box extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _Box({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Dl.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dl.rList),
          side: const BorderSide(color: Dl.line, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Dl.rList),
          onTap: onTap,
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: child,
          ),
        ),
      );
}

/// Choice card: tinted with a 2px primary border when selected, no checkmark.
class _Choice extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _Choice({required this.title, this.subtitle, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Dl.primary : Dl.ink;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? Dl.tint : Dl.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dl.rChoice),
            side: BorderSide(color: selected ? Dl.primary : Dl.line, width: selected ? 2 : 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(Dl.rChoice),
            onTap: onTap,
            child: SizedBox(
              height: subtitle == null ? 64 : 76,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(title,
                        textAlign: TextAlign.center,
                        style: dlTs(17, 24, weight: FontWeight.w700, color: fg)),
                    if (subtitle != null)
                      Text(subtitle!,
                          textAlign: TextAlign.center,
                          style: dlTs(13, 18, color: selected ? Dl.primary : Dl.muted)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented unit switch: শতাংশ | বিঘা | কাঠা | একর.
class _UnitSwitch extends StatelessWidget {
  final AreaUnit value;
  final ValueChanged<AreaUnit> onChanged;
  const _UnitSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Dl.track, borderRadius: BorderRadius.circular(Dl.rList)),
      child: Row(children: [
        for (final u in AreaUnit.values) ...[
          if (u != AreaUnit.values.first) const SizedBox(width: 2),
          Expanded(
            child: Semantics(
              selected: u == value,
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(u),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: u == value ? Dl.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(Dl.rLeafCard),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(areaUnitLabel(t, u),
                        style: dlTs(14, 20,
                            weight: u == value ? FontWeight.w700 : FontWeight.w400,
                            color: u == value ? Dl.ink : Dl.ink2)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}
