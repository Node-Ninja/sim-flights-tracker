import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/sft_api.dart';
import '../about/about_screen.dart';
import '../airport/airport_screens.dart';
import '../feedback/feature_request_screen.dart';
import '../notifications/alerts_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/tablet_settings.dart';
import '../stats/stats_screen.dart';
import '../support/donations.dart';
import '../support/support_screen.dart';
import '../tablet/tablet_widgets.dart';

enum _Pane {
  profile,
  alerts,
  settings,
  stats,
  airports,
  feature,
  support,
  about,
}

/// The tablet's Menu: the list beside whichever page is open, Settings first.
class TabletMenuScreen extends ConsumerStatefulWidget {
  const TabletMenuScreen({super.key});

  @override
  ConsumerState<TabletMenuScreen> createState() => _TabletMenuScreenState();
}

class _TabletMenuScreenState extends ConsumerState<TabletMenuScreen> {
  _Pane _pane = _Pane.settings;

  Widget _content() => switch (_pane) {
    _Pane.profile => const ProfileScreen(),
    _Pane.alerts => const AlertsScreen(),
    _Pane.settings => const TabletSettingsPane(),
    _Pane.stats => const StatsScreen(),
    _Pane.airports => const AirportSearchScreen(),
    _Pane.feature => const FeatureRequestScreen(),
    _Pane.support => const SupportScreen(),
    _Pane.about => const AboutScreen(),
  };

  Widget _item(_Pane pane, String title, String? subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: SelectableRow(
      selected: _pane == pane,
      onTap: () {
        if (pane == _Pane.support && _pane != pane) logDonateButtonClick();
        setState(() => _pane = pane);
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.body(14, weight: FontWeight.w600)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(12, color: context.colors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          Icon(Icons.chevron_right, size: 18, color: context.colors.textMuted),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final network = ref.watch(networkProvider);
    final top = MediaQuery.paddingOf(context).top;
    // The profile and sign-in are VATSIM accounts only.
    if (network != SimNetwork.vatsim && _pane == _Pane.profile) {
      _pane = _Pane.settings;
    }
    Widget heading(String text) =>
        PanelHeading(text, padding: const EdgeInsets.fromLTRB(6, 12, 6, 6));

    return Material(
      color: context.colors.background,
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: constraints.maxWidth >= tabletWideContent ? 340 : 280,
              child: ColoredBox(
                color: context.colors.backdrop,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(12, top + 14, 12, 20),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: PaneTitle(
                        eyebrow: l10n.appNameCaps,
                        title: l10n.menuTitle,
                      ),
                    ),
                    heading(l10n.menuGroupYou),
                    if (network == SimNetwork.vatsim)
                      _item(
                        _Pane.profile,
                        l10n.menuProfile,
                        l10n.menuProfileSub,
                      ),
                    _item(_Pane.alerts, l10n.menuAlerts, l10n.menuAlertsSub),
                    heading(l10n.menuGroupApp),
                    _item(
                      _Pane.settings,
                      l10n.menuSettings,
                      l10n.menuSettingsSub,
                    ),
                    _item(_Pane.stats, l10n.menuStats, l10n.menuStatsSub),
                    _item(
                      _Pane.airports,
                      l10n.menuAirports,
                      l10n.menuAirportsSub,
                    ),
                    heading(l10n.menuGroupMore),
                    _item(_Pane.feature, l10n.menuFeature, null),
                    if (donationsEnabled)
                      _item(_Pane.support, l10n.menuSupport, null),
                    _item(
                      _Pane.about,
                      l10n.menuAbout,
                      l10n.menuAboutSub(network.label),
                    ),
                  ],
                ),
              ),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: context.colors.hairline,
            ),
            Expanded(
              child: EmbeddedPane(
                child: KeyedSubtree(key: ValueKey(_pane), child: _content()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
