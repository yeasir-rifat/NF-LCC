// Help tab: how to measure, what the chart means, when to apply urea,
// contacts and sources. Same light design as History.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/lcc_presets.dart';
import '../l10n/app_localizations.dart';
import 'bottom_nav.dart';
import 'design.dart';
import 'format.dart';
import 'prep_screen.dart';
import 'speaker.dart';
import 'widgets.dart' show labColor;

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final speech = [
      t.helpHowTitle, t.helpHowBody, t.helpChartTitle, t.helpChartBody, t.helpRuleTitle, t.helpRuleBody, //
    ].join('। ');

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
                  Expanded(child: Text(t.help, style: dlTs(28, 38, weight: FontWeight.w700))),
                  DlSpeaker(text: speech),
                ]),
              ),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 20), children: [
                  _Section(
                    icon: Icons.eco_outlined,
                    title: t.helpHowTitle,
                    body: t.helpHowBody,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                            context, MaterialPageRoute(builder: (_) => const PrepScreen(readOnly: true))),
                        icon: const Icon(Icons.arrow_forward, size: 20),
                        label: Text(t.helpSeeSteps),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Dl.primary,
                          side: const BorderSide(color: Dl.primary, width: 1.5),
                          minimumSize: const Size(48, 48),
                          shape: const StadiumBorder(),
                          textStyle: dlTs(16, 22, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Section(
                    icon: Icons.palette_outlined,
                    title: t.helpChartTitle,
                    body: t.helpChartBody,
                    child: const _Chart(),
                  ),
                  const SizedBox(height: 12),
                  _Section(icon: Icons.grass_outlined, title: t.helpRuleTitle, body: t.helpRuleBody),
                  const SizedBox(height: 12),
                  _Section(icon: Icons.call_outlined, title: t.helpContactTitle, body: t.helpContacts),
                  const SizedBox(height: 12),
                  _Section(
                    icon: Icons.menu_book_outlined,
                    title: t.helpSourceTitle,
                    body: t.helpSource,
                  ),
                  const SizedBox(height: 12),
                  _Section(icon: Icons.phone_android_outlined, title: t.helpAppTitle, body: t.helpOffline),
                  if (lccPresetsArePlaceholder) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Dl.actSoft,
                        borderRadius: BorderRadius.circular(Dl.rList),
                      ),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.science_outlined, color: Dl.actInk, size: 24),
                        const SizedBox(width: 12),
                        Expanded(child: Text(t.placeholderWarning, style: dlTs(15, 23, color: Dl.actInk))),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => showLicensePage(context: context, applicationName: t.appName),
                      style: TextButton.styleFrom(foregroundColor: Dl.primary, minimumSize: const Size(48, 48)),
                      child: Text(t.licenses, style: dlTs(15, 22, weight: FontWeight.w700, color: Dl.primary)),
                    ),
                  ),
                ]),
              ),
              const DlBottomNav(current: NavTab.help),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Card with a plain icon, a bold title and text.
class _Section extends StatelessWidget {
  final IconData icon;
  final String title, body;
  final Widget? child;
  const _Section({required this.icon, required this.title, required this.body, this.child});

  @override
  Widget build(BuildContext context) => DlCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: Dl.primary, size: 24),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: dlTs(18, 26, weight: FontWeight.w700))),
          ]),
          const SizedBox(height: 8),
          Text(body, style: dlTs(16, 25, color: Dl.ink2)),
          if (child != null) ...[const SizedBox(height: 14), child!],
        ]),
      );
}

/// The four chart panels in the colours the app matches against.
class _Chart extends StatelessWidget {
  const _Chart();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final panels = lccLevels.where((l) => l.value == l.value.roundToDouble()).toList();
    return Column(children: [
      Row(children: [
        for (final p in panels) ...[
          if (p != panels.first) const SizedBox(width: 6),
          Expanded(
            child: Column(children: [
              Container(
                height: 48,
                decoration: BoxDecoration(color: labColor(p.lab), borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 4),
              Text(digits(context, p.value.toStringAsFixed(0)), style: dlTs(16, 22, weight: FontWeight.w700)),
            ]),
          ),
        ],
      ]),
      const SizedBox(height: 4),
      Row(children: [
        Expanded(child: Text(t.helpChartLight, style: dlTs(13, 18, color: Dl.act, weight: FontWeight.w700))),
        Text(t.helpChartDark, style: dlTs(13, 18, color: Dl.leaf, weight: FontWeight.w700)),
      ]),
    ]);
  }
}
