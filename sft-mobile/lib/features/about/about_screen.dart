import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import '../../core/l10n.dart';

final packageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

Future<void> openLink(BuildContext context, String url) async {
  final ok = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.couldntOpen(url))));
  }
}

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(packageInfoProvider).value;
    final top = MediaQuery.paddingOf(context).top;
    final links = [
      (
        context.l10n.privacyPolicy,
        'https://www.simflightstracker.com/privacy.html',
      ),
      ('VATSIM', 'https://vatsim.net/'),
      ('IVAO', 'https://www.ivao.aero/'),
      ('GitHub', 'https://github.com/Node-Ninja/sim-flights-tracker'),
    ];

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 260 + top,
            child: DottedBackdrop(
              rings: true,
              child: Stack(
                children: [
                  Positioned(
                    left: 16,
                    top: top + 8,
                    child: const BackCircleButton(onBackdrop: true),
                  ),
                  Center(
                    child: Image.asset(
                      context.colors.logoAsset,
                      width: 120,
                      height: 120,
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
                Text(
                  context.l10n.appNameCaps,
                  style: AppText.eyebrow(color: context.colors.tealBright),
                ),
                const SizedBox(height: 4),
                Text(context.l10n.aboutTitle, style: AppText.display(40)),
                const SizedBox(height: 14),
                Text(
                  context.l10n.aboutBody1,
                  style: AppText.body(
                    15,
                    color: context.colors.textSoft,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.l10n.aboutBody2,
                  style: AppText.body(
                    13,
                    color: context.colors.textMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                for (final (label, url) in links)
                  InkWell(
                    onTap: () => openLink(context, url),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: context.colors.hairline),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              style: AppText.body(15, weight: FontWeight.w600),
                            ),
                          ),
                          Icon(
                            Icons.open_in_new,
                            size: 18,
                            color: context.colors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 26),
                Center(
                  child: Text(
                    info == null
                        ? ''
                        : context.l10n.versionBuild(
                            info.buildNumber,
                            info.version,
                          ),
                    style: AppText.mono(12, color: context.colors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
