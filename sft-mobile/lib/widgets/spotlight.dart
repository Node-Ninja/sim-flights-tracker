import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// One highlighted spot: the widget behind [key] and what tapping it does.
class SpotlightTarget {
  final GlobalKey key;
  final String label;

  /// Put the label under the spot rather than above it.
  final bool below;

  /// Line the label up with the spot's right edge.
  final bool alignEnd;

  const SpotlightTarget(
    this.key,
    this.label, {
    this.below = false,
    this.alignEnd = false,
  });
}

/// Dims the screen except for [targets], labels each, and explains them in
/// a short card with a "Got it" button. Tapping anywhere also closes it.
Future<void> showSpotlight(
  BuildContext context, {
  required List<SpotlightTarget> targets,
  required String title,
  required String message,
}) async {
  // Measured from the navigator the dialog opens in, which on tablets starts
  // beside the navigation rail rather than at the screen's edge.
  final overlay = Navigator.of(
    context,
    rootNavigator: true,
  ).context.findRenderObject();
  final spots = <(Rect, SpotlightTarget)>[];
  for (final t in targets) {
    final box = t.key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) continue;
    final rect = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    spots.add((rect.inflate(6), t));
  }
  if (spots.isEmpty) return;

  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 350),
    // A Material underneath so the texts get proper styles (no yellow
    // debug underlines).
    pageBuilder: (context, _, _) => Material(
      type: MaterialType.transparency,
      child: _Spotlight(spots: spots, title: title, message: message),
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

class _Spotlight extends StatelessWidget {
  final List<(Rect, SpotlightTarget)> spots;
  final String title;
  final String message;

  const _Spotlight({
    required this.spots,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final lowest = spots.map((s) => s.$1.bottom).reduce(math.max);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ScrimPainter([for (final s in spots) s.$1]),
                ),
              ),
              for (final (rect, target) in spots)
                Positioned(
                  left: target.alignEnd ? null : rect.left,
                  right: target.alignEnd ? size.width - rect.right : null,
                  top: target.below ? rect.bottom + 8 : null,
                  bottom: target.below ? null : size.height - rect.top + 8,
                  child: _Label(target.label, up: !target.below),
                ),
              Positioned(
                left: 20,
                right: 20,
                top: math.min(lowest + 64, size.height - 240),
                child: _Card(title: title, message: message),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final bool up;

  const _Label(this.text, {required this.up});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.teal,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          up ? Icons.arrow_downward : Icons.arrow_upward,
          size: 14,
          color: AppColors.onAccent,
        ),
        const SizedBox(width: 6),
        Text(
          text.toUpperCase(),
          style: AppText.mono(
            11,
            weight: FontWeight.w700,
            color: AppColors.onAccent,
            letterSpacing: 1.2,
          ),
        ),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  final String title;
  final String message;

  const _Card({required this.title, required this.message});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: context.colors.outline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppText.display(24)),
        const SizedBox(height: 8),
        Text(
          message,
          style: AppText.body(14, color: context.colors.textSoft, height: 1.45),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: AppColors.onAccent,
              padding: const EdgeInsets.symmetric(horizontal: 22),
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.gotIt),
          ),
        ),
      ],
    ),
  );
}

/// The navy scrim with a rounded, teal-edged window over each spot.
class _ScrimPainter extends CustomPainter {
  final List<Rect> holes;

  _ScrimPainter(this.holes);

  @override
  void paint(Canvas canvas, Size size) {
    final rrects = [
      for (final r in holes)
        RRect.fromRectAndRadius(r, const Radius.circular(14)),
    ];
    var path = Path()..addRect(Offset.zero & size);
    for (final r in rrects) {
      path = Path.combine(PathOperation.difference, path, Path()..addRRect(r));
    }
    canvas.drawPath(
      path,
      Paint()..color = AppColors.scrim.withValues(alpha: 0.82),
    );
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppPalette.dark.tealBright;
    for (final r in rrects) {
      canvas.drawRRect(r, edge);
    }
  }

  @override
  bool shouldRepaint(_ScrimPainter old) => old.holes != holes;
}
