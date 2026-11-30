import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import '../../widgets/error_view.dart';

/// The thank-you after a donation: a plane takes off along a dashed arc, a
/// badge pops in and a first-class boarding pass slides up with the coffee
/// that was bought on its stub.
class ThanksView extends StatefulWidget {
  /// The bought product, e.g. "Large coffee", and its price, when known.
  final String? item;
  final String? price;
  final VoidCallback onDone;

  const ThanksView({super.key, this.item, this.price, required this.onDone});

  @override
  State<ThanksView> createState() => _ThanksViewState();
}

class _ThanksViewState extends State<ThanksView>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _interval(double begin, double end, [Curve? curve]) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(begin, end, curve: curve ?? Curves.easeOutCubic),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final flight = _interval(0, 0.7, Curves.easeInOutCubic);
    final badge = _interval(0.15, 0.45, Curves.easeOutBack);
    final text = _interval(0.3, 0.6);
    final pass = _interval(0.45, 0.85);
    final button = _interval(0.7, 1);

    return DottedBackdrop(
      rings: true,
      // The take-off path is the only arc here.
      arcs: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: BackCircleButton(onBackdrop: true),
          ),
          SizedBox(
            height: 210,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: flight,
                    builder: (_, _) =>
                        CustomPaint(painter: _TakeOffPainter(flight.value)),
                  ),
                ),
                ScaleTransition(
                  scale: badge,
                  child: const ErrorBadge(
                    icon: Icons.volunteer_activism,
                    size: 170,
                  ),
                ),
              ],
            ),
          ),
          FadeTransition(
            opacity: text,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(text),
              child: Column(
                children: [
                  Text(
                    l10n.tipJarCaps,
                    style: AppText.eyebrow(color: context.colors.tealBright),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.thankYouCaptain,
                    textAlign: TextAlign.center,
                    style: AppText.display(40, height: 1.05),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.supportThanksBody,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      15,
                      color: context.colors.textSoft,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          FadeTransition(
            opacity: pass,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.25),
                end: Offset.zero,
              ).animate(pass),
              child: _BoardingPass(item: widget.item, price: widget.price),
            ),
          ),
          const SizedBox(height: 26),
          FadeTransition(
            opacity: button,
            child: PrimaryPillButton(
              label: l10n.backToTheSkies,
              icon: Icons.flight_takeoff,
              onPressed: widget.onDone,
            ),
          ),
        ],
      ),
    );
  }
}

/// A dashed climb-out from the bottom left, with the plane riding it.
class _TakeOffPainter extends CustomPainter {
  final double t;

  _TakeOffPainter(this.t);

  Offset _at(Size s, double t) {
    final p0 = Offset(-20, s.height * 0.95);
    final p1 = Offset(s.width * 0.45, s.height * 0.9);
    final p2 = Offset(s.width + 30, s.height * 0.05);
    final u = 1 - t;
    return p0 * (u * u) + p1 * (2 * u * t) + p2 * (t * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final dash = Paint()
      ..color = AppColors.coral.withValues(alpha: 0.85)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const steps = 90;
    for (var i = 0; i < steps * t; i += 2) {
      canvas.drawLine(
        _at(size, i / steps),
        _at(size, math.min((i + 1) / steps, t)),
        dash,
      );
    }
    // The plane, pointing along the path.
    final pos = _at(size, t);
    final ahead = _at(size, math.min(1, t + 0.01));
    final angle = math.atan2(ahead.dy - pos.dy, ahead.dx - pos.dx);
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle + math.pi / 2);
    final icon = Icons.flight;
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 30,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: AppColors.coral,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TakeOffPainter old) => old.t != t;
}

class _BoardingPass extends StatelessWidget {
  final String? item;
  final String? price;

  const _BoardingPass({this.item, this.price});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = DateFormat('d MMM').format(DateTime.now()).toUpperCase();
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.outline),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow,
            blurRadius: 30,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            decoration: const BoxDecoration(
              color: AppColors.teal,
              borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
            ),
            child: Row(
              children: [
                Icon(Icons.flight, size: 18, color: AppColors.onAccent),
                const SizedBox(width: 8),
                Text(
                  l10n.boardingPassCaps,
                  style: AppText.mono(
                    12,
                    weight: FontWeight.w700,
                    color: AppColors.onAccent,
                    letterSpacing: 1.8,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.firstClassCaps,
                  style: AppText.mono(
                    12,
                    weight: FontWeight.w700,
                    color: AppColors.onAccent,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Code('YOU', l10n.passFrom),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 26),
                    child: Row(
                      children: [
                        const Expanded(child: _DottedLine()),
                        Transform.rotate(
                          angle: math.pi / 2,
                          child: const Icon(
                            Icons.flight,
                            size: 18,
                            color: AppColors.coral,
                          ),
                        ),
                        const Expanded(child: _DottedLine()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _Code('SFT', l10n.passTo, end: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
            child: Row(
              children: [
                Expanded(
                  child: Readout(l10n.passFlight, 'SFT 601', mono: true),
                ),
                Expanded(child: Readout(l10n.passDate, today, mono: true)),
                Expanded(child: Readout(l10n.passSeat, '1A', mono: true)),
                Expanded(child: Readout(l10n.passGate, '∞', mono: true)),
              ],
            ),
          ),
          const TicketDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item ?? l10n.passCoffee,
                        style: AppText.body(15, weight: FontWeight.w600),
                      ),
                      if (price != null)
                        Text(
                          price!,
                          style: AppText.mono(
                            13,
                            color: context.colors.tealBright,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 120,
                  height: 40,
                  child: CustomPaint(
                    painter: _BarcodePainter(context.colors.textSoft),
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

class _Code extends StatelessWidget {
  final String code;
  final String label;
  final bool end;

  const _Code(this.code, this.label, {this.end = false});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppText.mono(
          10,
          color: context.colors.textMuted,
          letterSpacing: 1.4,
        ),
      ),
      const SizedBox(height: 2),
      Text(code, style: AppText.display(42)),
    ],
  );
}

class _DottedLine extends StatelessWidget {
  const _DottedLine();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < (c.maxWidth / 7).floor(); i++)
          Container(width: 3, height: 1.5, color: context.colors.dash),
      ],
    ),
  );
}

/// A decorative barcode: fixed stripes so it looks the same every time.
class _BarcodePainter extends CustomPainter {
  final Color color;

  const _BarcodePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final rnd = math.Random(601);
    var x = 0.0;
    while (x < size.width) {
      final w = 1.0 + rnd.nextInt(3);
      if (rnd.nextBool()) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      }
      x += w + 1;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.color != color;
}
