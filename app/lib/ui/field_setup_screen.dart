import 'package:flutter/material.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'format.dart';
import 'widgets.dart';

class FieldSetupScreen extends StatefulWidget {
  const FieldSetupScreen({super.key});

  @override
  State<FieldSetupScreen> createState() => _FieldSetupScreenState();
}

class _FieldSetupScreenState extends State<FieldSetupScreen> {
  Season season = Season.boro;
  Method method = Method.transplanted;
  DateTime planting = DateTime.now();
  final area = TextEditingController(text: '33');
  bool _loaded = false;
  bool _editing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final f = AppScope.of(context).field;
    if (f != null) {
      _editing = true;
      season = f.season;
      method = f.method;
      planting = f.plantingDate;
      final a = f.areaDecimal;
      area.text = a == a.roundToDouble() ? a.toStringAsFixed(0) : a.toString();
    }
  }

  @override
  void dispose() {
    area.dispose();
    super.dispose();
  }

  Widget _choice<T>(String title, T value, T group, ValueChanged<T> onTap, IconData icon) {
    final selected = value == group;
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
              color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent,
              width: 3),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => setState(() => onTap(value)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            child: Column(children: [
              Icon(icon, size: 36),
              const SizedBox(height: 6),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final parsed = double.tryParse(area.text.trim());
    return AppPage(
      title: _editing ? t.editField : t.setUpField,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(t.season, style: const TextStyle(fontSize: 18)),
        Row(children: [
          _choice(t.aman, Season.aman, season, (v) => season = v, Icons.cloud_outlined),
          _choice(t.boro, Season.boro, season, (v) => season = v, Icons.wb_sunny_outlined),
        ]),
        const SizedBox(height: 12),
        Text(t.method, style: const TextStyle(fontSize: 18)),
        Row(children: [
          _choice(t.transplanted, Method.transplanted, method, (v) => method = v, Icons.grass),
          _choice(t.directSeeded, Method.directSeeded, method, (v) => method = v, Icons.grain),
        ]),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.event),
            title: Text(method == Method.transplanted
                ? t.plantingDateTransplanted
                : t.plantingDateDirect),
            subtitle: Text(date(context, planting), style: const TextStyle(fontSize: 18)),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: planting,
                firstDate: DateTime.now().subtract(const Duration(days: 200)),
                lastDate: DateTime.now(),
              );
              if (d != null) setState(() => planting = d);
            },
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: area,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 20),
          decoration: InputDecoration(
            labelText: t.area,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ]),
      bottom: FilledButton(
        onPressed: parsed == null || parsed <= 0
            ? null
            : () {
                // Read the text at press time, not from the last build.
                final value = double.tryParse(area.text.trim());
                if (value == null || value <= 0) return;
                AppScope.of(context).saveField(FieldInfo(
                  season: season,
                  method: method,
                  plantingDate: planting,
                  areaDecimal: value,
                ));
                Navigator.pop(context);
              },
        child: Text(t.save),
      ),
    );
  }
}
