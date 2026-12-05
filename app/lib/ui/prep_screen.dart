import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'scan_screen.dart';
import 'theme.dart';
import 'widgets.dart';

class PrepScreen extends StatelessWidget {
  const PrepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget step(IconData icon, String text) => Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: Icon(icon, size: 34, color: AppColors.lime),
            title: Text(text, style: const TextStyle(fontSize: 18, height: 1.4)),
          ),
        );
    return AppPage(
      title: t.prepTitle,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        step(Icons.eco, t.prepLeaf),
        step(Icons.wb_shade, t.prepShade),
        step(Icons.health_and_safety_outlined, t.prepHealthy),
        step(Icons.grid_view, t.prepTen),
      ]),
      bottom: FilledButton(
        onPressed: () => Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const ScanScreen())),
        child: Text(t.iUnderstand),
      ),
    );
  }
}
