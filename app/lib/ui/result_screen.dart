import 'package:flutter/material.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets.dart';

class ResultScreen extends StatelessWidget {
  final UreaAdvice advice;

  /// Readings to show; defaults to the latest session (right after a scan).
  final List<double>? readings;
  const ResultScreen({super.key, required this.advice, this.readings});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = AppScope.of(context);
    final a = advice;
    final (icon, color, title) = switch (a.status) {
      AdviceStatus.applyUrea => (Icons.agriculture, AppColors.lime, t.applyUrea),
      AdviceStatus.noUrea => (Icons.check_circle, AppColors.limeDeep, t.noUrea),
      AdviceStatus.tooEarly => (Icons.schedule, AppColors.gold, t.tooEarly),
      AdviceStatus.stopBooting => (Icons.flag, AppColors.gold, t.stopBooting),
    };
    final readings = this.readings ??
        (s.history.isNotEmpty &&
            (a.status == AdviceStatus.applyUrea || a.status == AdviceStatus.noUrea)
            ? s.history.first.readings
            : const <double>[]);
    final avg = readings.isEmpty ? null : readings.reduce((x, y) => x + y) / readings.length;

    return AppPage(
      title: t.resultTitle,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Icon(icon, size: 72, color: color),
              const SizedBox(height: 12),
              Text(title,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: color)),
              if (a.status == AdviceStatus.applyUrea) ...[
                const SizedBox(height: 8),
                Text(t.ureaAmount(num2(context, a.ureaKg)),
                    style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
              ],
              if (readings.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(t.belowCount(digits(context, '${a.belowCount}'), num1(context, a.threshold)),
                    style: const TextStyle(fontSize: 18)),
              ],
              if (a.nextMeasure != null) ...[
                const SizedBox(height: 12),
                Text(t.nextMeasure(date(context, a.nextMeasure!)),
                    style: const TextStyle(fontSize: 18, color: AppColors.gold)),
              ],
            ]),
          ),
        ),
        if (avg != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t.averageLcc}: ${num1(context, avg)}', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 10),
                LccScale(highlight: avg),
              ]),
            ),
          ),
        ],
        const SizedBox(height: 12),
        const PlaceholderBanner(),
      ]),
      bottom: FilledButton(
        onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        child: Text(t.done),
      ),
    );
  }
}
