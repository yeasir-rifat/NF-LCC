import 'package:flutter/material.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'field_setup_screen.dart';
import 'format.dart';
import 'help_screen.dart';
import 'history_screen.dart';
import 'prep_screen.dart';
import 'result_screen.dart';
import 'theme.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final f = s.field;
    final last = s.history.isEmpty ? null : s.history.first;

    return AppPage(
      title: t.appName,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(t.tagline, style: const TextStyle(fontSize: 22, color: AppColors.gold)),
        const SizedBox(height: 12),
        const PlaceholderBanner(),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const Icon(Icons.grass, size: 36, color: AppColors.lime),
            title: Text(t.myField, style: const TextStyle(fontSize: 18)),
            subtitle: Text(f == null
                ? t.noFieldYet
                : '${f.season == Season.aman ? t.aman : t.boro} · '
                    '${f.method == Method.transplanted ? t.transplanted : t.directSeeded} · '
                    '${num2(context, f.areaDecimal)} ${isBn(context) ? 'শতাংশ' : 'decimal'}'),
            trailing: const Icon(Icons.edit),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const FieldSetupScreen())),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.lastResult, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              if (last == null)
                Text(t.noResultYet)
              else ...[
                Text(
                  '${t.averageLcc}: ${num1(context, last.average)} · ${date(context, last.date)}',
                ),
                const SizedBox(height: 4),
                Text(
                  last.status == AdviceStatus.applyUrea
                      ? '${t.applyUrea} · ${num2(context, last.ureaKg)} ${isBn(context) ? 'কেজি' : 'kg'}'
                      : t.noUrea,
                  style: const TextStyle(fontSize: 18, color: AppColors.lime),
                ),
                if (last.nextMeasure != null)
                  Text(t.nextMeasure(date(context, last.nextMeasure!))),
              ],
              const SizedBox(height: 16),
              Text(t.lccScale),
              const SizedBox(height: 8),
              LccScale(highlight: last?.average),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.history),
              label: Text(t.history),
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.help_outline),
              label: Text(t.help),
              onPressed: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen())),
            ),
          ),
        ]),
      ]),
      bottom: FilledButton.icon(
        icon: const Icon(Icons.center_focus_strong, size: 28),
        label: Text(f == null ? t.setUpField : t.startScan),
        onPressed: () {
          if (f == null) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const FieldSetupScreen()));
            return;
          }
          final early = advise(f, const [], DateTime.now());
          if (early.status == AdviceStatus.tooEarly || early.status == AdviceStatus.stopBooting) {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => ResultScreen(advice: early)));
            return;
          }
          s.startSession();
          Navigator.push(context, MaterialPageRoute(builder: (_) => const PrepScreen()));
        },
      ),
    );
  }
}
