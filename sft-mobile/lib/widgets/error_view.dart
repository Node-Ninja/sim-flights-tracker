import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../data/sft_api.dart';
import 'common.dart';
import 'decor.dart';

/// What went wrong, for the error screens: an icon, a title and a short
/// mono code like a radio readout ("NET-OFFLINE").
({IconData icon, String title, String code}) errorFace(
  BuildContext context,
  Object error,
) {
  final l10n = context.l10n;
  return switch (error) {
    ApiException(kind: ApiErrorKind.offline) => (
      icon: Icons.wifi_off,
      title: l10n.errTitleOffline,
      code: 'NET-OFFLINE',
    ),
    ApiException(kind: ApiErrorKind.timeout) => (
      icon: Icons.hourglass_bottom,
      title: l10n.errTitleTimeout,
      code: 'NET-TIMEOUT',
    ),
    ApiException(kind: ApiErrorKind.server, :final statusCode) => (
      icon: Icons.cloud_off,
      title: l10n.errTitleServer,
      code: 'SRV-${statusCode ?? 500}',
    ),
    ApiException(kind: ApiErrorKind.refused) => (
      icon: Icons.gpp_maybe_outlined,
      title: l10n.errTitleServer,
      code: 'SRV-REFUSED',
    ),
    _ => (icon: Icons.error_outline, title: l10n.errTitleGeneric, code: 'ERR'),
  };
}

/// A full-page error in the style of the Synapse app: a radar-ringed badge
/// with the icon in a tilted square, a title and message, a coral primary
/// button, an optional teal text button and a mono code, all over the
/// dotted backdrop.
class ErrorView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final String? code;

  /// Shows the back button at the top.
  final bool showBack;

  const ErrorView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    this.primaryIcon,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.code,
    this.showBack = true,
  });

  /// The page for a failed load of [error], with Try again.
  factory ErrorView.forError(
    BuildContext context,
    Object error, {
    required VoidCallback onRetry,
    String? secondaryLabel,
    VoidCallback? onSecondary,
  }) {
    final face = errorFace(context, error);
    return ErrorView(
      icon: face.icon,
      title: face.title,
      message: describeError(context, error),
      primaryLabel: context.l10n.tryAgain,
      primaryIcon: Icons.refresh,
      onPrimary: onRetry,
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary,
      code: face.code,
    );
  }

  @override
  Widget build(BuildContext context) => DottedBackdrop(
    arcs: false,
    child: SafeArea(
      // Fills the screen, and scrolls when the screen is too short.
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 64,
                    child: showBack
                        ? const Align(
                            alignment: Alignment.centerLeft,
                            child: BackCircleButton(onBackdrop: true),
                          )
                        : null,
                  ),
                  const SizedBox(height: 28),
                  Center(child: ErrorBadge(icon: icon)),
                  const SizedBox(height: 30),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppText.display(30, height: 1.1),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: AppText.body(
                          15,
                          color: context.colors.textMuted,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 24),
                  PrimaryPillButton(
                    label: primaryLabel,
                    icon: primaryIcon,
                    onPressed: onPrimary,
                  ),
                  if (secondaryLabel != null) ...[
                    const SizedBox(height: 4),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: context.colors.tealBright,
                        minimumSize: const Size.fromHeight(48),
                        textStyle: AppText.body(15, weight: FontWeight.w600),
                      ),
                      onPressed: onSecondary,
                      child: Text(secondaryLabel!),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (code != null)
                    Text(
                      code!,
                      textAlign: TextAlign.center,
                      style: AppText.mono(
                        12,
                        color: context.colors.textMuted,
                        letterSpacing: 1.6,
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// An error for one part of a screen. Full layout (badge, title, message,
/// coral Try again, code) where there's room, otherwise a compact card, so
/// it fits a short block on Home as well as a whole tab.
class ErrorPanel extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;

  const ErrorPanel({super.key, required this.error, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final face = errorFace(context, error);
    final message = describeError(context, error);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight || constraints.maxHeight < 420) {
          return _CompactError(
            icon: face.icon,
            title: face.title,
            message: message,
            onRetry: onRetry,
          );
        }
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ErrorBadge(icon: face.icon, size: 150),
                const SizedBox(height: 24),
                Text(
                  face.title,
                  textAlign: TextAlign.center,
                  style: AppText.display(24, height: 1.15),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      14,
                      color: context.colors.textMuted,
                      height: 1.45,
                    ),
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 22),
                  PrimaryPillButton(
                    label: context.l10n.tryAgain,
                    icon: Icons.refresh,
                    onPressed: onRetry,
                    expand: false,
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  face.code,
                  style: AppText.mono(
                    11,
                    color: context.colors.textMuted,
                    letterSpacing: 1.6,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The Synapse inline error card: tinted icon tile, title, message and a
/// quiet Try again, so one failed block doesn't shout over the screen.
class _CompactError extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _CompactError({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 24, color: context.colors.tealBright),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.body(15, weight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.body(13, color: context.colors.textMuted),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 10),
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: context.colors.background,
                  foregroundColor: context.colors.text,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: AppText.body(14, weight: FontWeight.w700),
                ),
                onPressed: onRetry,
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// The coral stadium button used for an error's main action.
class PrimaryPillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;

  const PrimaryPillButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    width: expand ? double.infinity : null,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.coral,
        foregroundColor: AppColors.onAccent,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 28),
        textStyle: AppText.body(16, weight: FontWeight.w700),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    ),
  );
}

/// A radar scope: dashed outer ring with tick marks, a teal-tinted disc and
/// the icon in a tilted rounded square.
class ErrorBadge extends StatelessWidget {
  final IconData icon;
  final double size;

  const ErrorBadge({super.key, required this.icon, this.size = 184});

  @override
  Widget build(BuildContext context) {
    final scale = size / 184;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _ScopePainter(context.colors.tealBright),
        child: Center(
          child: Container(
            width: 136 * scale,
            height: 136 * scale,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Transform.rotate(
              angle: -6 * math.pi / 180,
              child: Container(
                width: 84 * scale,
                height: 84 * scale,
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(28 * scale),
                  border: Border.all(
                    color: context.colors.tealBright,
                    width: 2,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 40 * scale,
                  color: context.colors.tealBright,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScopePainter extends CustomPainter {
  final Color tickColor;

  _ScopePainter(this.tickColor);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 1;
    final ring = Paint()
      ..color = AppColors.teal.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const dashes = 72;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        i * 2 * math.pi / dashes,
        math.pi / dashes,
        false,
        ring,
      );
    }
    // Compass ticks at the four points, like a scope's bezel.
    final tick = Paint()
      ..color = tickColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.5;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(center + dir * (r - 8), center + dir * (r + 1), tick);
    }
  }

  @override
  bool shouldRepaint(_ScopePainter old) => old.tickColor != tickColor;
}

/// A search with no results, in the error screens' compact card style but
/// without an action, sitting inline at the top of the list it replaces.
class NoMatchesCard extends StatelessWidget {
  final String message;

  const NoMatchesCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.outline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.search_off,
                  size: 24,
                  color: context.colors.tealBright,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.noMatchesTitle,
                textAlign: TextAlign.center,
                style: AppText.body(15, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppText.body(13, color: context.colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
