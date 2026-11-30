import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Dotted "radar screen" texture with optional dashed route arcs, the
/// background used behind headers and the map.
class DottedBackdrop extends StatelessWidget {
  final Widget? child;
  final bool arcs;
  final bool rings;

  const DottedBackdrop({
    super.key,
    this.child,
    this.arcs = true,
    this.rings = false,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BackdropPainter(arcs: arcs, rings: rings, colors: context.colors),
    child: child,
  );
}

class _BackdropPainter extends CustomPainter {
  final AppPalette colors;
  final bool arcs;
  final bool rings;

  _BackdropPainter({
    required this.arcs,
    required this.rings,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.backdrop);
    final dot = Paint()..color = colors.dot;
    for (var y = 1.0; y < size.height; y += 11) {
      for (var x = 1.0; x < size.width; x += 11) {
        canvas.drawCircle(Offset(x, y), 0.9, dot);
      }
    }
    if (rings) {
      final center = Offset(size.width * 0.77, size.height * 0.37);
      for (final (r, c) in [
        (70.0, colors.ring1),
        (130.0, colors.ring2),
        (190.0, colors.ring3),
      ]) {
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = c,
        );
      }
    }
    if (arcs) {
      _dashedQuad(
        canvas,
        Offset(-20, size.height * 0.82),
        Offset(size.width * 0.4, size.height * 0.15),
        Offset(size.width + 20, size.height * 0.3),
        AppColors.coral.withValues(alpha: 0.8),
      );
      _dashedQuad(
        canvas,
        Offset(size.width * 0.1, size.height),
        Offset(size.width * 0.56, size.height * 0.45),
        Offset(size.width + 20, size.height * 0.65),
        AppColors.teal.withValues(alpha: 0.7),
      );
    }
  }

  void _dashedQuad(Canvas canvas, Offset a, Offset c, Offset b, Color color) {
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 8) {
        canvas.drawPath(metric.extractPath(d, d + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) =>
      old.arcs != arcs || old.rings != rings || old.colors != colors;
}

/// Perforated tear line with notches cut into both edges of a ticket card.
class TicketDivider extends StatelessWidget {
  /// Whatever the card sits on: the page background unless given.
  final Color? notchColor;

  const TicketDivider({super.key, this.notchColor});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 12,
    child: CustomPaint(
      painter: _TicketPainter(
        notchColor ?? context.colors.background,
        context.colors,
      ),
      size: const Size(double.infinity, 12),
    ),
  );
}

class _TicketPainter extends CustomPainter {
  final AppPalette colors;
  final Color notch;

  _TicketPainter(this.notch, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = notch;
    canvas.drawCircle(Offset(0, size.height / 2), 6, fill);
    canvas.drawCircle(Offset(size.width, size.height / 2), 6, fill);
    final dash = Paint()
      ..color = colors.dash
      ..strokeWidth = 1;
    for (var x = 14.0; x < size.width - 14; x += 7) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(math.min(x + 3.5, size.width - 14), size.height / 2),
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TicketPainter old) =>
      old.notch != notch || old.colors != colors;
}

/// A dotted line from departure to arrival with a plane at [progress].
class RouteLine extends StatelessWidget {
  final double? progress;
  final bool arc;
  final double height;

  const RouteLine({
    super.key,
    this.progress,
    this.arc = false,
    this.height = 16,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final p = progress?.clamp(0.0, 1.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _RoutePainter(arc: arc, colors: context.colors),
              ),
            ),
            if (p != null && !arc)
              Positioned(
                left: (width - 14) * p,
                top: (height - 14) / 2,
                child: Transform.rotate(
                  angle: math.pi / 2,
                  child: const Icon(
                    Icons.flight,
                    size: 14,
                    color: AppColors.coral,
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _RoutePainter extends CustomPainter {
  final AppPalette colors;
  final bool arc;

  _RoutePainter({required this.arc, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colors.routeDot
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final path = Path();
    if (arc) {
      path
        ..moveTo(2, size.height - 3)
        ..quadraticBezierTo(
          size.width / 2,
          -size.height * 0.9,
          size.width - 2,
          size.height - 3,
        );
    } else {
      path
        ..moveTo(0, size.height / 2)
        ..lineTo(size.width, size.height / 2);
    }
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 5) {
        final pos = metric.getTangentForOffset(d)!.position;
        canvas.drawCircle(pos, 0.9, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) =>
      old.arc != arc || old.colors != colors;
}

/// Recessed "radio display" for a frequency.
class FrequencyDisplay extends StatelessWidget {
  final String frequency;
  final double size;

  const FrequencyDisplay(this.frequency, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: context.colors.display,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: context.colors.displayEdge),
    ),
    child: Text(
      frequency,
      style: AppText.mono(
        size,
        color: context.colors.displayText,
        letterSpacing: 0.5,
      ),
    ),
  );
}
