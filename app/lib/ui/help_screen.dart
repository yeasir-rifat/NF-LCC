import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';
import 'widgets.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    Widget card(IconData icon, String text) => Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: Icon(icon, color: AppColors.lime, size: 30),
            title: Text(text, style: const TextStyle(fontSize: 17, height: 1.4)),
          ),
        );
    return AppPage(
      title: t.help,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        card(Icons.eco, t.prepLeaf),
        card(Icons.wb_shade, t.prepShade),
        card(Icons.grid_view, t.prepTen),
        card(Icons.call, t.helpContacts),
        card(Icons.menu_book, t.helpSource),
        const SizedBox(height: 8),
        const PlaceholderBanner(),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => showLicensePage(context: context, applicationName: t.appName),
          child: Text(t.licenses),
        ),
      ]),
    );
  }
}
