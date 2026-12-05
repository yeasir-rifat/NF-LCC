import 'package:flutter/material.dart';

import '../core/color.dart';
import '../core/lcc_presets.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'format.dart';
import 'theme.dart';

/// `বাংলা | EN` switch shown at the top of every screen.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    Widget chip(String label, bool active) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? AppColors.lime : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(label,
              style: TextStyle(
                fontFamily: label == 'EN' ? 'Inter' : 'Kalpurush',
                fontWeight: FontWeight.w600,
                color: active ? AppColors.bgTop : AppColors.text,
              )),
        );
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).language,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: s.toggleLocale,
        child: Container(
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            chip('বাংলা', s.isBangla),
            chip('EN', !s.isBangla),
          ]),
        ),
      ),
    );
  }
}

/// Scaffold with gradient background and the language switch in the app bar.
class AppPage extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? bottom;
  const AppPage({super.key, required this.title, required this.body, this.bottom});

  @override
  Widget build(BuildContext context) => GradientBackground(
        child: Scaffold(
          appBar: AppBar(title: Text(title), actions: const [LanguageToggle()]),
          body: SafeArea(child: body),
          bottomNavigationBar: bottom == null
              ? null
              : SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: bottom)),
        ),
      );
}

Color labColor(Lab lab) {
  final c = labToSrgb8(lab);
  return Color.fromARGB(255, c[0], c[1], c[2]);
}

/// Horizontal LCC 2..5 scale; [highlight] marks a value.
class LccScale extends StatelessWidget {
  final double? highlight;
  const LccScale({super.key, this.highlight});

  @override
  Widget build(BuildContext context) {
    final main = lccLevels.where((l) => l.value == l.value.roundToDouble()).toList();
    // Mark only the panel nearest to the value (ties, e.g. 3.5, mark both).
    final nearest = highlight == null
        ? double.infinity
        : main.map((l) => (l.value - highlight!).abs()).reduce((a, b) => a < b ? a : b);
    return Row(children: [
      for (final lv in main)
        Expanded(
          child: Column(children: [
            Container(
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: labColor(lv.lab),
                borderRadius: BorderRadius.circular(10),
                border: highlight != null && ((highlight! - lv.value).abs() - nearest).abs() < 1e-9
                    ? Border.all(color: AppColors.lime, width: 3)
                    : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(num1(context, lv.value), style: const TextStyle(fontSize: 16)),
          ]),
        ),
    ]);
  }
}

class PlaceholderBanner extends StatelessWidget {
  const PlaceholderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!lccPresetsArePlaceholder) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Row(children: [
        const Icon(Icons.science_outlined, color: AppColors.gold),
        const SizedBox(width: 10),
        Expanded(child: Text(AppLocalizations.of(context).placeholderWarning)),
      ]),
    );
  }
}
