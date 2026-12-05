import 'package:flutter/material.dart';

import '../core/urea_advice.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final h = AppScope.of(context).history;
    return AppPage(
      title: t.history,
      body: h.isEmpty
          ? Center(child: Text(t.noResultYet))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: h.length,
              itemBuilder: (context, i) {
                final s = h[i];
                final urea = s.status == AdviceStatus.applyUrea;
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: Icon(urea ? Icons.agriculture : Icons.check_circle,
                        color: urea ? AppColors.lime : AppColors.limeDeep, size: 32),
                    title: Text(date(context, s.date), style: const TextStyle(fontSize: 18)),
                    subtitle: Text(
                      '${t.averageLcc}: ${num1(context, s.average)}\n'
                      '${urea ? t.ureaAmount(num2(context, s.ureaKg)) : t.noUrea}',
                    ),
                  ),
                );
              },
            ),
    );
  }
}
