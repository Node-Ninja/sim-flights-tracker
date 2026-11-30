import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/analytics.dart';
import '../core/l10n.dart';
import '../core/layout.dart';
import '../core/settings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../data/live_data_provider.dart';
import 'router.dart';

const railWidth = 88.0;

/// Puts the navigation rail beside the whole navigator on tablets, so it stays
/// put while pages are pushed and sheets open beside it. Phones get the
/// navigator as it is, with the bottom bar in the shell.
class TabletFrame extends StatelessWidget {
  final Widget child;

  const TabletFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!context.isTablet) return child;
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        const _NavigationRail(),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeLeft: true,
            // A boundary, because each route blocks the semantics of whatever
            // painted before it, which would otherwise hide the rail from
            // screen readers and everything else that reads the tree.
            child: Semantics(container: true, child: child),
          ),
        ),
      ],
    );
  }
}

/// Which rail item a location belongs to. Pages that open from anywhere (a
/// flight, an airport) leave the highlight where it was.
int? railIndexFor(String path) => switch (path) {
  '/home' => 0,
  '/control' => 1,
  '/flights' => 2,
  '/map' || '/map/world' => 3,
  '/schedule' || '/events' => 4,
  '/menu' ||
  '/settings' ||
  '/stats' ||
  '/notifications' ||
  '/feature-request' ||
  '/about' ||
  '/support' ||
  '/airports' => 5,
  _ when path.startsWith('/profile') => 5,
  _ => null,
};

class _NavigationRail extends ConsumerStatefulWidget {
  const _NavigationRail();

  @override
  ConsumerState<_NavigationRail> createState() => _NavigationRailState();
}

class _NavigationRailState extends ConsumerState<_NavigationRail> {
  late final Timer _clock;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) setState(() {});
    });
    appRouter.routerDelegate.addListener(_onLocation);
    _onLocation();
  }

  @override
  void dispose() {
    _clock.cancel();
    appRouter.routerDelegate.removeListener(_onLocation);
    super.dispose();
  }

  void _onLocation() {
    final path = appRouter.routerDelegate.currentConfiguration.uri.path;
    final index = railIndexFor(path);
    if (index != null && index != _index && mounted) {
      setState(() => _index = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final items = [
      (Icons.home_outlined, l10n.tabHome, '/home'),
      (Icons.radar, l10n.tabControl, '/control'),
      (Icons.flight, l10n.tabFlights, '/flights'),
      (Icons.map_outlined, l10n.tabMap, '/map'),
      (Icons.event_outlined, l10n.tabEvents, '/schedule'),
      (Icons.menu, l10n.tabMenu, '/menu'),
    ];
    return Material(
      color: context.colors.backdrop,
      child: Container(
        width: railWidth,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: context.colors.hairline)),
        ),
        padding: EdgeInsets.only(top: top + 16, bottom: bottom + 14),
        child: Column(
          children: [
            Image.asset(context.colors.logoAsset, width: 36, height: 36),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  spacing: 6,
                  children: [
                    for (final (i, (icon, label, path)) in items.indexed)
                      _RailItem(
                        icon: icon,
                        label: label,
                        selected: _index == i,
                        onTap: () {
                          if (i != _index) logScreen(path);
                          appRouter.go(path);
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ref.watch(timeFormatterProvider).time(DateTime.now()),
              style: AppText.mono(
                13,
                weight: FontWeight.w700,
                color: context.colors.textSoft,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                ref.watch(networkProvider).label,
                style: AppText.body(
                  10,
                  weight: FontWeight.w700,
                  color: AppColors.onAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RailItem({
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
          width: 68,
          padding: const EdgeInsets.symmetric(vertical: 9),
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
                      weight: selected ? FontWeight.w600 : FontWeight.w400,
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
