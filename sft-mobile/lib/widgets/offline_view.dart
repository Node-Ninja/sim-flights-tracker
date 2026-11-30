import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity.dart';
import '../core/l10n.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../data/live_data_provider.dart';
import 'error_view.dart';

/// Covers the whole app while the device has no network, like the old app's
/// "lost connection" page, and steps aside by itself when it's back.
class OfflineGate extends ConsumerWidget {
  final Widget child;

  const OfflineGate({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Back online: fetch fresh live data straight away.
    ref.listen(onlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        ref.invalidate(liveDataProvider);
      }
    });
    final offline = ref.watch(onlineProvider).value == false;
    return Stack(
      children: [
        // Keeps the app (and its state) alive underneath.
        ExcludeFocus(
          excluding: offline,
          child: TickerMode(enabled: !offline, child: child),
        ),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !offline,
            child: AnimatedOpacity(
              opacity: offline ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: offline ? const _OfflinePage() : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

class _OfflinePage extends StatefulWidget {
  const _OfflinePage();

  @override
  State<_OfflinePage> createState() => _OfflinePageState();
}

class _OfflinePageState extends State<_OfflinePage> {
  bool _checking = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    // The gate listens for changes; this just makes "Try again" feel alive
    // when nothing has changed yet.
    await Connectivity().checkConnectivity();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: context.colors.background,
      child: Stack(
        children: [
          ErrorView(
            icon: Icons.wifi_off,
            title: l10n.errTitleOffline,
            message: l10n.offlineMessage,
            primaryLabel: l10n.tryAgain,
            primaryIcon: Icons.refresh,
            onPrimary: _checking ? null : _check,
            code: 'NET-OFFLINE',
            showBack: false,
          ),
          // A quiet status pill under the badge's spot at the top.
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.paddingOf(context).top + 24,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: context.colors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: context.colors.tealBright,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.waitingForConnection,
                      style: AppText.body(12, color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
