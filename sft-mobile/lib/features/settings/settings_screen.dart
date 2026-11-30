import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/tips.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/sft_api.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import '../profile/auth.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final user = ref.watch(vatsimUserProvider).value;
    final live = ref.watch(liveDataProvider).value;
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 190 + top,
            child: DottedBackdrop(
              rings: true,
              child: Stack(
                children: [
                  Positioned(
                    left: 16,
                    top: top + 8,
                    child: const BackCircleButton(onBackdrop: true),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.preferencesCaps,
                          style: AppText.eyebrow(
                            color: context.colors.tealBright,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.settingsTitle, style: AppText.display(40)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RuleHeading(l10n.networkCaption),
                Row(
                  children: [
                    for (final network in SimNetwork.values) ...[
                      Expanded(
                        child: _NetworkTicket(
                          network: network,
                          selected: settings.network == network,
                          // Only the active network's count is known.
                          pilots: settings.network == network
                              ? live?.flights.length
                              : null,
                          onTap: () => notifier.setNetwork(network),
                        ),
                      ),
                      if (network != SimNetwork.values.last)
                        const SizedBox(width: 12),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  settings.network == SimNetwork.vatsim
                      ? l10n.networkNoteVatsim
                      : l10n.networkNoteIvao,
                  style: AppText.body(
                    12,
                    color: context.colors.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 30),
                RuleHeading(l10n.timesCaption),
                _ClockChooser(
                  local: settings.localTime,
                  onChanged: notifier.setLocalTime,
                ),
                const SizedBox(height: 30),
                RuleHeading(l10n.appearanceCaption),
                _ThemeChooser(
                  selected: settings.themeMode,
                  onSelected: notifier.setThemeMode,
                ),
                const SizedBox(height: 30),
                RuleHeading(l10n.languageCaption),
                _LanguageList(
                  selected: settings.language,
                  onSelected: notifier.setLanguage,
                ),
                const SizedBox(height: 30),
                if (settings.network == SimNetwork.vatsim) ...[
                  _LinkCard(
                    icon: Icons.person_outline,
                    title: l10n.vatsimAccount,
                    subtitle: user == null
                        ? l10n.notSignedIn
                        : '${user.fullName} · ${l10n.cidValue(user.cid)}',
                    action: user == null ? l10n.signIn : null,
                    onTap: () => context.push('/profile'),
                  ),
                  const SizedBox(height: 12),
                ],
                _LinkCard(
                  icon: Icons.notifications_none,
                  title: l10n.atcAlerts,
                  subtitle: l10n.menuAlertsSub,
                  action: l10n.manage,
                  onTap: () => context.push('/notifications'),
                ),
                const SizedBox(height: 12),
                _SwitchCard(
                  icon: Icons.lightbulb_outline,
                  title: l10n.showTips,
                  subtitle: l10n.showTipsSub,
                  value: ref.watch(tipsProvider),
                  onChanged: ref.read(tipsProvider.notifier).setEnabled,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Phone setting, light or dark, as three cards with a small preview.
class _ThemeChooser extends StatelessWidget {
  final ThemeMode selected;
  final ValueChanged<ThemeMode> onSelected;

  const _ThemeChooser({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        for (final (mode, icon, label) in [
          (ThemeMode.system, Icons.smartphone, l10n.themeSystem),
          (ThemeMode.light, Icons.light_mode_outlined, l10n.themeLight),
          (ThemeMode.dark, Icons.dark_mode_outlined, l10n.themeDark),
        ]) ...[
          Expanded(
            child: _SelectableCard(
              selected: selected == mode,
              onTap: () => onSelected(mode),
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: selected == mode
                        ? context.colors.coralInk
                        : context.colors.textMuted,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    maxLines: 2,
                    style: AppText.body(14, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          if (mode != ThemeMode.dark) const SizedBox(width: 10),
        ],
      ],
    );
  }
}

/// A [_LinkCard]-style row with a switch, e.g. "Show tips".
class _SwitchCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: context.colors.tealBright, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body(15, weight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppText.body(12, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: AppColors.teal,
              activeThumbColor: context.colors.switchThumb,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Shared look for selectable cards: coral outline and a check when chosen.
class _SelectableCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;

  const _SelectableCard({
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected
          ? AppColors.coral.withValues(alpha: 0.10)
          : context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? AppColors.coral : context.colors.outline,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Padding(padding: padding, child: child),
            if (selected)
              Positioned(
                top: 10,
                right: 10,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: AppColors.coral,
                  child: Icon(Icons.check, size: 13, color: AppColors.onAccent),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// VATSIM / IVAO as boarding-pass style cards.
class _NetworkTicket extends StatelessWidget {
  final SimNetwork network;
  final bool selected;
  final int? pilots;
  final VoidCallback onTap;

  const _NetworkTicket({
    required this.network,
    required this.selected,
    required this.pilots,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => _SelectableCard(
    selected: selected,
    onTap: onTap,
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.public,
                size: 20,
                color: selected
                    ? context.colors.coralInk
                    : context.colors.textMuted,
              ),
              const SizedBox(height: 10),
              Text(
                network.label,
                style: AppText.display(
                  30,
                  color: selected
                      ? context.colors.text
                      : context.colors.textSoft,
                ),
              ),
            ],
          ),
        ),
        const TicketDivider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Text(
            pilots == null
                ? ' '
                : '${thousands(pilots!)} ${context.l10n.pilots.toLowerCase()}',
            style: AppText.mono(12, color: context.colors.tealBright),
          ),
        ),
      ],
    ),
  );
}

/// Zulu and local time side by side, showing the actual time in each.
class _ClockChooser extends StatefulWidget {
  final bool local;
  final ValueChanged<bool> onChanged;

  const _ClockChooser({required this.local, required this.onChanged});

  @override
  State<_ClockChooser> createState() => _ClockChooserState();
}

class _ClockChooserState extends State<_ClockChooser> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 10), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final l10n = context.l10n;
    return Row(
      children: [
        for (final local in [false, true]) ...[
          Expanded(
            child: _SelectableCard(
              selected: widget.local == local,
              onTap: () => widget.onChanged(local),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (local ? l10n.localTime : l10n.zuluUtc).toUpperCase(),
                    style: AppText.eyebrow(
                      color: widget.local == local
                          ? context.colors.coralSoft
                          : context.colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.display,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.colors.displayEdge),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        TimeFormatter(local).time(now),
                        style: AppText.mono(
                          24,
                          color: context.colors.displayText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!local) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

/// Languages as selectable rows inside one card: code badge, native name,
/// and a check on the chosen one.
class _LanguageList extends StatelessWidget {
  final AppLanguage? selected;
  final ValueChanged<AppLanguage?> onSelected;

  const _LanguageList({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final options = <(AppLanguage?, String, String)>[
      (
        null,
        context.l10n.languageSystem,
        Localizations.localeOf(context).languageCode.toUpperCase(),
      ),
      for (final l in AppLanguage.values)
        (l, l.nativeName, l.name.toUpperCase()),
    ];
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, (value, name, code)) in options.indexed)
            _LanguageRow(
              name: name,
              code: code,
              isPhone: value == null,
              selected: selected == value,
              divider: i < options.length - 1,
              onTap: () => onSelected(value),
            ),
        ],
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  final String name;
  final String code;
  final bool isPhone;
  final bool selected;
  final bool divider;
  final VoidCallback onTap;

  const _LanguageRow({
    required this.name,
    required this.code,
    required this.isPhone,
    required this.selected,
    required this.divider,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.coral.withValues(alpha: 0.10) : null,
          border: divider
              ? Border(bottom: BorderSide(color: context.colors.hairline))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.coral : context.colors.display,
                borderRadius: BorderRadius.circular(8),
                border: selected
                    ? null
                    : Border.all(color: context.colors.displayEdge),
              ),
              child: isPhone
                  ? Icon(
                      Icons.smartphone,
                      size: 16,
                      color: selected
                          ? AppColors.onAccent
                          : context.colors.displayMuted,
                    )
                  : Text(
                      code,
                      style: AppText.mono(
                        12,
                        weight: FontWeight.w700,
                        color: selected
                            ? AppColors.onAccent
                            : context.colors.displayBody,
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                isPhone ? '$name · $code' : name,
                style: AppText.body(
                  15,
                  weight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? context.colors.text
                      : context.colors.textSoft,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.coral : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.coral : context.colors.dash,
                  width: 2,
                ),
              ),
              child: selected
                  ? Icon(Icons.check, size: 14, color: AppColors.onAccent)
                  : null,
            ),
          ],
        ),
      ),
    ),
  );
}

class _LinkCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? action;
  final VoidCallback onTap;

  const _LinkCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: context.colors.tealBright, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body(15, weight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(12, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            if (action != null)
              Text(
                action!,
                style: AppText.body(
                  14,
                  weight: FontWeight.w600,
                  color: context.colors.tealBright,
                ),
              ),
            Icon(
              Icons.chevron_right,
              color: context.colors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    ),
  );
}
