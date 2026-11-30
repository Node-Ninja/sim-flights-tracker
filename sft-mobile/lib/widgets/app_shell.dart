import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/analytics.dart';
import '../core/l10n.dart';
import '../core/layout.dart';
import '../core/notice.dart';
import 'notice_banner.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// The five tabs from the original app: Home, Control, Flights, Map, Menu,
/// in a floating pill bar.
///
/// The shell has a sixth branch, Events, that only the tablet rail goes to:
/// phones push the Events page from Home and the menu.
const _tabPaths = ['/home', '/control', '/flights', '/map', '/menu'];
const _tabBranches = [0, 1, 2, 3, 5];

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell shell;

  const AppShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final l10n = context.l10n;
    final tabs = [
      (Icons.home_outlined, l10n.tabHome),
      (Icons.radar, l10n.tabControl),
      (Icons.flight, l10n.tabFlights),
      (Icons.map_outlined, l10n.tabMap),
      (Icons.menu, l10n.tabMenu),
    ];
    final tablet = context.isTablet;
    return Scaffold(
      extendBody: !tablet,
      // An outage notice sits above every tab but the Map (which shows it
      // as a pill under its search bar); the strip takes the status-bar
      // inset, so the tab below doesn't add it again.
      body: switch (ref.watch(noticeProvider)) {
        Notice(isOutage: true) when shell.currentIndex != 3 => Column(
          children: [
            const NoticeStrip(),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: shell,
              ),
            ),
          ],
        ),
        _ => shell,
      },
      // Tablets have the navigation rail instead, beside the whole navigator.
      bottomNavigationBar: tablet
          ? null
          : Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, bottomInset + 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.colors.outline),
                  boxShadow: [
                    BoxShadow(
                      color: context.colors.isLight
                          ? context.colors.shadow
                          : context.colors.background.withValues(alpha: 0.9),
                      blurRadius: 30,
                      offset: const Offset(0, -10),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 68,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final (i, (icon, label)) in tabs.indexed)
                        _NavItem(
                          icon: icon,
                          label: label,
                          selected: shell.currentIndex == _tabBranches[i],
                          onTap: () {
                            final branch = _tabBranches[i];
                            if (branch != shell.currentIndex) {
                              logScreen(_tabPaths[i]);
                            }
                            shell.goBranch(
                              branch,
                              initialLocation: branch == shell.currentIndex,
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? context.colors.tealBright
        : context.colors.textMuted;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 64,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.teal.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: AppText.body(
                      11,
                      weight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
