import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'design.dart';
import 'field_setup_screen.dart';
import 'help_screen.dart';
import 'history_screen.dart';

enum NavTab { home, field, history, help }

/// Bottom navigation shared by the main screens. Home is the root route;
/// History and Help sit one level above it, so switching tabs never stacks.
class DlBottomNav extends StatelessWidget {
  final NavTab current;
  const DlBottomNav({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    void go(NavTab tab) {
      if (tab == current && tab != NavTab.field) return;
      final nav = Navigator.of(context);
      if (tab == NavTab.field) {
        nav.push(MaterialPageRoute(builder: (_) => const FieldSetupScreen()));
        return;
      }
      nav.popUntil((r) => r.isFirst);
      if (tab == NavTab.history) nav.push(MaterialPageRoute(builder: (_) => const HistoryScreen()));
      if (tab == NavTab.help) nav.push(MaterialPageRoute(builder: (_) => const HelpScreen()));
    }
    return Container(
      decoration: const BoxDecoration(
        color: Dl.surface,
        border: Border(top: BorderSide(color: Dl.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
          child: Row(children: [
            _NavItem(
                icon: const Icon(Icons.home_outlined),
                label: t.home,
                active: current == NavTab.home,
                onTap: () => go(NavTab.home)),
            _NavItem(
                icon: const FieldIcon(),
                label: t.fieldNav,
                active: current == NavTab.field,
                onTap: () => go(NavTab.field)),
            _NavItem(
                icon: const Icon(Icons.history),
                label: t.history,
                active: current == NavTab.history,
                onTap: () => go(NavTab.history)),
            _NavItem(
                icon: const Icon(Icons.help_outline),
                label: t.help,
                active: current == NavTab.help,
                onTap: () => go(NavTab.help)),
          ]),
        ),
      ),
    );
  }
}

/// Bottom navigation item: no pill or background, only the colour changes.
class _NavItem extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;
  const _NavItem({required this.icon, required this.label, this.active = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = active ? Dl.primary : Dl.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: IconTheme(data: IconThemeData(color: color, size: 24), child: icon),
              ),
              const SizedBox(height: 2),
              Text(label,
                  style: dlTs(13, 18, weight: active ? FontWeight.w700 : FontWeight.w400, color: color)),
            ]),
          ),
        ),
      ),
    );
  }
}
