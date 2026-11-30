import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/tips.dart';
import '../../data/sft_api.dart';
import '../tablet/tablet_widgets.dart';

/// Settings as rows beside the tablet's menu.
class TabletSettingsPane extends ConsumerWidget {
  const TabletSettingsPane({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: EdgeInsets.fromLTRB(28, top + 18, 28, bottom + 24),
          children: [
            Text(l10n.settingsTitle, style: AppText.display(32)),
            const SizedBox(height: 16),
            PanelHeading(l10n.appearanceCaption),
            _Row(
              title: l10n.themeLabel,
              subtitle: l10n.themeLabelSub,
              control: SegmentChoice<ThemeMode>(
                options: [
                  (ThemeMode.system, l10n.themeSystemTablet),
                  (ThemeMode.light, l10n.themeLight),
                  (ThemeMode.dark, l10n.themeDark),
                ],
                selected: settings.themeMode,
                onChanged: notifier.setThemeMode,
              ),
            ),
            _Row(
              title: l10n.mapStyleLabel,
              subtitle: l10n.mapStyleSub,
              control: SegmentChoice<bool>(
                options: [
                  (false, l10n.mapStyleMatch),
                  (true, l10n.mapStyleDark),
                ],
                selected: settings.mapAlwaysDark,
                onChanged: notifier.setMapAlwaysDark,
              ),
            ),
            const SizedBox(height: 18),
            PanelHeading(l10n.dataCaption),
            _Row(
              title: l10n.networkCaption,
              subtitle: settings.network == SimNetwork.vatsim
                  ? l10n.networkNoteVatsim
                  : l10n.networkNoteIvao,
              control: SegmentChoice<SimNetwork>(
                options: [
                  for (final network in SimNetwork.values)
                    (network, network.label),
                ],
                selected: settings.network,
                onChanged: notifier.setNetwork,
              ),
            ),
            _Row(
              title: l10n.timesCaption,
              subtitle: l10n.timesSub,
              control: SegmentChoice<bool>(
                options: [(false, l10n.zuluUtc), (true, l10n.localTime)],
                selected: settings.localTime,
                onChanged: notifier.setLocalTime,
              ),
            ),
            _Row(
              title: l10n.languageCaption,
              subtitle: l10n.languageSub,
              control: _LanguagePicker(
                selected: settings.language,
                onChanged: notifier.setLanguage,
              ),
            ),
            _Row(
              title: l10n.showTips,
              subtitle: l10n.showTipsSub,
              control: Align(
                alignment: Alignment.centerRight,
                child: Switch(
                  value: ref.watch(tipsProvider),
                  onChanged: ref.read(tipsProvider.notifier).setEnabled,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget control;

  const _Row({
    required this.title,
    required this.subtitle,
    required this.control,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.hairline)),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.body(15, weight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: AppText.body(12, color: context.colors.textMuted),
            ),
          ],
        );
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [text, control],
          );
        }
        return Row(
          children: [
            Expanded(child: text),
            const SizedBox(width: 24),
            SizedBox(width: 320, child: control),
          ],
        );
      },
    ),
  );
}

class _LanguagePicker extends StatelessWidget {
  final AppLanguage? selected;
  final ValueChanged<AppLanguage?> onChanged;

  const _LanguagePicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
    height: 46,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      border: Border.all(color: context.colors.outline),
      borderRadius: BorderRadius.circular(12),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<AppLanguage?>(
        isExpanded: true,
        value: selected,
        dropdownColor: context.colors.surface,
        style: AppText.body(14, color: context.colors.text),
        onChanged: onChanged,
        items: [
          DropdownMenuItem(
            value: null,
            child: Text(context.l10n.languageDevice),
          ),
          for (final language in AppLanguage.values)
            DropdownMenuItem(value: language, child: Text(language.nativeName)),
        ],
      ),
    ),
  );
}
