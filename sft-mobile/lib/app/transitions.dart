import 'package:flutter/material.dart';

/// Pushed pages slide in from the right over the old one, which drifts a
/// little to the left and dims, so going deeper reads as moving forward.
class SlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const SlidePageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 320);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final incoming = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    // When another page is pushed over this one: drift left and dim.
    return SlideTransition(
      position: Tween(
        begin: Offset.zero,
        end: const Offset(-0.25, 0),
      ).animate(outgoing),
      child: AnimatedBuilder(
        animation: outgoing,
        builder: (context, child) => Stack(
          fit: StackFit.passthrough,
          children: [
            child!,
            if (outgoing.value > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(
                      alpha: 0.35 * outgoing.value,
                    ),
                  ),
                ),
              ),
          ],
        ),
        // Arriving: slide in from the right edge, with a soft shadow on
        // its leading edge.
        child: SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(incoming),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 24,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The tab pages, kept alive like an IndexedStack, but switching with a
/// quick fade-through: the old tab fades out, then the new one fades in
/// while settling up from slightly smaller.
class FadeThroughTabs extends StatefulWidget {
  final int index;
  final List<Widget> children;

  const FadeThroughTabs({
    super.key,
    required this.index,
    required this.children,
  });

  @override
  State<FadeThroughTabs> createState() => _FadeThroughTabsState();
}

class _FadeThroughTabsState extends State<FadeThroughTabs>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  int? _previous;

  @override
  void didUpdateWidget(FadeThroughTabs old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _previous = old.index;
      _controller.forward(from: 0).whenCompleteOrCancel(() {
        if (mounted) setState(() => _previous = null);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final t = _controller.value;
      // Old tab out over the first third, new tab in over the rest.
      final out = 1 - Curves.easeOut.transform((t * 3).clamp(0.0, 1.0));
      final inT = Curves.easeOutCubic.transform(
        ((t - 0.2) / 0.8).clamp(0.0, 1.0),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          for (final (i, child) in widget.children.indexed)
            _tab(
              child,
              active: i == widget.index,
              leaving: i == _previous,
              opacity: i == widget.index ? inT : out,
              scale: i == widget.index ? 0.96 + 0.04 * inT : 1,
            ),
        ],
      );
    },
  );

  Widget _tab(
    Widget child, {
    required bool active,
    required bool leaving,
    required double opacity,
    required double scale,
  }) => Offstage(
    offstage: !active && !leaving,
    child: TickerMode(
      enabled: active,
      child: IgnorePointer(
        ignoring: !active,
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        ),
      ),
    ),
  );
}
