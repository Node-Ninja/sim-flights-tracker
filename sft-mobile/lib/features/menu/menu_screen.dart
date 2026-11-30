import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/sft_api.dart';
import '../../widgets/notice_banner.dart';
import '../../core/analytics.dart';
import '../../widgets/common.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import '../support/donations.dart';
import 'tablet_menu.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (context.isTablet) return const TabletMenuScreen();
    final top = MediaQuery.paddingOf(context).top;
    final network = ref.watch(networkProvider);
    // Icons, not just words, so the menu is usable even in a language you
    // can't read (e.g. after picking the wrong one in Settings).
    final items = <(IconData, String, String, VoidCallback)>[
      // The profile and sign-in are VATSIM accounts only.
      if (network == SimNetwork.vatsim)
        (
          Icons.person_outline,
          context.l10n.menuProfile,
          context.l10n.menuProfileSub,
          () => context.push('/profile'),
        ),
      (
        Icons.insights,
        context.l10n.menuStats,
        context.l10n.menuStatsSub,
        () => context.push('/stats'),
      ),
      (
        Icons.local_airport_outlined,
        context.l10n.menuAirports,
        context.l10n.menuAirportsSub,
        () => context.push('/airports'),
      ),
      (
        Icons.notifications_none,
        context.l10n.menuAlerts,
        context.l10n.menuAlertsSub,
        () => context.push('/notifications'),
      ),
      (
        Icons.event_outlined,
        context.l10n.menuEvents,
        context.l10n.menuEventsSub,
        () => context.push('/events'),
      ),
      (
        Icons.settings_outlined,
        context.l10n.menuSettings,
        context.l10n.menuSettingsSub,
        () => context.push('/settings'),
      ),
      (
        Icons.lightbulb_outline,
        context.l10n.menuFeature,
        context.l10n.menuFeatureSub,
        () => context.push('/feature-request'),
      ),
      (
        Icons.info_outline,
        context.l10n.menuAbout,
        context.l10n.menuAboutSub(network.label),
        () => context.push('/about'),
      ),
    ];

    return Stack(
      children: [
        Positioned(
          right: -90,
          top: -30,
          child: Opacity(
            opacity: 0.18,
            child: SizedBox(
              width: 260,
              height: 260,
              child: CustomPaint(painter: _LogoArc()),
            ),
          ),
        ),
        ListView(
          padding: EdgeInsets.fromLTRB(20, top + 16, 20, 120),
          children: [
            ScreenHeader(
              eyebrow: context.l10n.appNameCaps,
              title: context.l10n.menuTitle,
            ),
            const NoticeCard(padding: EdgeInsets.only(top: 12, bottom: 4)),
            const SizedBox(height: 10),
            for (final (i, (icon, title, subtitle, onTap)) in items.indexed)
              InkWell(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: i < items.length - 1
                        ? Border(
                            bottom: BorderSide(color: context.colors.hairline),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(
                            icon,
                            color: context.colors.coralInk,
                            size: 24,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppText.body(16, weight: FontWeight.w600),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              subtitle,
                              style: AppText.body(
                                12,
                                color: context.colors.textMuted,
                              ),
                            ),
                          ],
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
            if (donationsEnabled) ...[
              const SizedBox(height: 12),
              _CoffeeCard(
                onTap: () {
                  logDonateButtonClick();
                  context.push('/support');
                },
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _CoffeeCard extends StatelessWidget {
  final VoidCallback onTap;

  const _CoffeeCard({required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: CustomPaint(
      painter: _DashedBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(
              Icons.coffee_outlined,
              color: context.colors.coralInk,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: context.l10n.enjoyingSft,
                      style: AppText.body(14),
                    ),
                    TextSpan(
                      text: context.l10n.buyMeCoffee,
                      style: AppText.body(14, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: context.colors.coralSoft,
              size: 20,
            ),
          ],
        ),
      ),
    ),
  );
}

class _DashedBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16)),
      );
    final paint = Paint()
      ..color = AppColors.coral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LogoArc extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(
      (Offset.zero & size).deflate(8),
      2.2,
      5.0,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..color = AppColors.coral,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
