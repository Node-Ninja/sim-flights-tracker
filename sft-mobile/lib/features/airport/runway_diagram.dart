import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/airport.dart';

/// Longest first, closed runways last.
List<Runway> sortRunways(List<Runway> runways) => [...runways]
  ..sort((a, b) {
    if (a.closed != b.closed) return a.closed ? 1 : -1;
    return b.lengthFeet.compareTo(a.lengthFeet);
  });

/// A runway's two ends on the diagram.
class RunwayLine {
  final Runway runway;
  final Offset low;
  final Offset high;

  const RunwayLine(this.runway, this.low, this.high);

  /// Distance from [point] to the runway's centreline.
  double distanceTo(Offset point) => _segmentDistance(point, low, high);
}

/// One runway end's name, placed clear of the other names.
class RunwayLabel {
  final Runway runway;
  final String text;
  final Rect rect;

  const RunwayLabel(this.runway, this.text, this.rect);
}

/// Where everything goes on a diagram of [size]. North is always up, so each
/// runway points along its real compass direction, and lengths and gaps are
/// to scale.
class RunwayLayout {
  final Size size;
  final List<RunwayLine> lines;
  final List<RunwayLabel> labels;
  final double strokeWidth;

  /// The size of one end's name on the diagram.
  static const labelSize = Size(34, 18);
  static const _pad = 30.0;

  RunwayLayout._(this.size, this.lines, this.labels, this.strokeWidth);

  /// East-west and north-south extent of [runways], in the same units, for
  /// sizing the diagram to their shape.
  static Size extent(List<Runway> runways) {
    final points = _flat(runways).expand((e) => [e.$2, e.$3]).toList();
    final xs = points.map((p) => p.dx), ys = points.map((p) => p.dy);
    return Size(
      xs.reduce(math.max) - xs.reduce(math.min),
      ys.reduce(math.max) - ys.reduce(math.min),
    );
  }

  /// A height that suits the airport's shape at [width]: a single east-west
  /// runway needs little, a spread-out airport gets a square.
  static double heightFor(List<Runway> runways, double width) {
    final e = extent(runways);
    final inner = width - _pad * 2;
    final wanted = e.width <= 0
        ? width
        : inner * (e.height / e.width) + _pad * 2;
    return wanted.clamp(190.0, math.min(width, 420.0));
  }

  factory RunwayLayout(List<Runway> runways, Size size) {
    final flat = _flat(runways);
    final points = flat.expand((e) => [e.$2, e.$3]).toList();
    final xs = points.map((p) => p.dx), ys = points.map((p) => p.dy);
    final minX = xs.reduce(math.min), maxX = xs.reduce(math.max);
    final minY = ys.reduce(math.min), maxY = ys.reduce(math.max);
    final scale = math.min(
      (size.width - _pad * 2) / math.max(maxX - minX, 1e-6),
      (size.height - _pad * 2) / math.max(maxY - minY, 1e-6),
    );
    final origin = Offset(
      (size.width - (maxX - minX) * scale) / 2,
      (size.height - (maxY - minY) * scale) / 2,
    );
    Offset place(Offset p) => (p - Offset(minX, minY)) * scale + origin;

    final lines = [
      for (final (r, low, high) in flat) RunwayLine(r, place(low), place(high)),
    ];
    final strokeWidth = switch (lines.length) {
      <= 2 => 15.0,
      <= 4 => 12.0,
      _ => 9.0,
    };
    return RunwayLayout._(
      size,
      lines,
      _placeLabels(lines, size, strokeWidth),
      strokeWidth,
    );
  }

  /// The runway drawn under [point], if there's one within a finger's reach.
  Runway? hitTest(Offset point) {
    RunwayLine? best;
    var bestDistance = 24.0;
    for (final line in lines) {
      final d = line.distanceTo(point);
      if (d < bestDistance) {
        best = line;
        bestDistance = d;
      }
    }
    return best?.runway;
  }

  /// A flat projection around the airport, with longitude scaled by latitude
  /// so that angles stay true. Screen y grows southwards.
  static List<(Runway, Offset, Offset)> _flat(List<Runway> runways) {
    final k = math.cos(runways.first.lowLat! * math.pi / 180);
    Offset raw(double lat, double lon) => Offset(lon * k, -lat);
    return [
      for (final r in runways)
        (r, raw(r.lowLat!, r.lowLon!), raw(r.highLat!, r.highLon!)),
    ];
  }

  /// Puts each end's name just beyond the end if it fits, trying further out
  /// and to either side when something's in the way. A name that can't be
  /// placed clear is left off: it's still in the list, and shows when its
  /// runway is selected.
  static List<RunwayLabel> _placeLabels(
    List<RunwayLine> lines,
    Size size,
    double strokeWidth,
  ) {
    final bounds = (Offset.zero & size).deflate(2);
    final placed = <RunwayLabel>[];
    final open = lines.where((l) => !l.runway.closed).toList();
    for (final line in open) {
      for (final (text, end, other) in [
        (line.runway.lowEnd, line.low, line.high),
        (line.runway.highEnd, line.high, line.low),
      ]) {
        if (text.isEmpty) continue;
        final delta = end - other;
        final length = delta.distance;
        if (length <= 0) continue;
        final dir = delta / length;
        final side = Offset(-dir.dy, dir.dx);

        Rect? best;
        var bestScore = double.infinity;
        for (final out in const [19.0, 26.0, 34.0, 44.0, 8.0]) {
          for (final across in const [
            0.0,
            16.0,
            -16.0,
            26.0,
            -26.0,
            36.0,
            -36.0,
          ]) {
            final centre = end + dir * out + side * across;
            final rect = Rect.fromCenter(
              center: centre,
              width: labelSize.width,
              height: labelSize.height,
            );
            if (rect.left < bounds.left ||
                rect.right > bounds.right ||
                rect.top < bounds.top ||
                rect.bottom > bounds.bottom ||
                placed.any((l) => l.rect.overlaps(rect))) {
              continue;
            }
            var score = out + across.abs();
            for (final l in open) {
              final touch = _segmentRectDistance(l.low, l.high, rect);
              if (touch < strokeWidth / 2) score += 100;
            }
            if (score < bestScore) {
              bestScore = score;
              best = rect;
            }
          }
        }
        if (best != null) placed.add(RunwayLabel(line.runway, text, best));
      }
    }
    return placed;
  }
}

double _segmentDistance(Offset p, Offset a, Offset b) {
  final ab = b - a;
  final squared = ab.distanceSquared;
  if (squared == 0) return (p - a).distance;
  final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / squared).clamp(
    0.0,
    1.0,
  );
  return (p - (a + ab * t)).distance;
}

/// Roughly how close a segment comes to a rectangle, sampling along it.
double _segmentRectDistance(Offset a, Offset b, Rect rect) {
  final steps = math.max(1, ((b - a).distance / 4).ceil());
  var best = double.infinity;
  for (var i = 0; i <= steps; i++) {
    final p = Offset.lerp(a, b, i / steps)!;
    final dx = math.max(math.max(rect.left - p.dx, 0.0), p.dx - rect.right);
    final dy = math.max(math.max(rect.top - p.dy, 0.0), p.dy - rect.bottom);
    best = math.min(best, math.sqrt(dx * dx + dy * dy));
  }
  return best;
}

/// The Runways section: the airport's runways to scale and facing their real
/// directions, and a list. Tapping a runway in either highlights it in both.
class RunwaySection extends StatefulWidget {
  final List<Runway> runways;

  const RunwaySection({super.key, required this.runways});

  @override
  State<RunwaySection> createState() => _RunwaySectionState();
}

class _RunwaySectionState extends State<RunwaySection> {
  /// By name, as a refresh of the airport brings new [Runway] objects.
  String? _selected;

  void _toggle(Runway runway) =>
      setState(() => _selected = _selected == runway.name ? null : runway.name);

  @override
  Widget build(BuildContext context) {
    final sorted = sortRunways(widget.runways);
    final drawable = sorted.where((r) => r.hasCoordinates).toList();
    final longest = sorted.map((r) => r.lengthFeet).fold(0, math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (drawable.isNotEmpty) ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final size = Size(width, RunwayLayout.heightFor(drawable, width));
              final layout = RunwayLayout(drawable, size);
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) {
                    final hit = layout.hitTest(d.localPosition);
                    if (hit != null) {
                      _toggle(hit);
                    } else if (_selected != null) {
                      setState(() => _selected = null);
                    }
                  },
                  child: CustomPaint(
                    size: size,
                    painter: _RunwayPainter(layout, _selected, context.colors),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
        for (final r in sorted)
          _RunwayRow(
            runway: r,
            longest: longest,
            selected: _selected == r.name,
            onTap: r.hasCoordinates ? () => _toggle(r) : null,
          ),
      ],
    );
  }
}

class _RunwayRow extends StatelessWidget {
  final Runway runway;
  final int longest;
  final bool selected;
  final VoidCallback? onTap;

  const _RunwayRow({
    required this.runway,
    required this.longest,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = longest <= 0 ? 0.0 : runway.lengthFeet / longest;
    final detail = [
      if (runway.lengthFeet > 0) '${thousands(runway.lengthFeet)} ft',
      if (runway.surface.isNotEmpty) runway.surface,
      if (runway.closed) context.l10n.runwayClosed,
    ].join(' · ');
    return Material(
      color: selected
          ? AppColors.coral.withValues(alpha: 0.14)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    runway.name,
                    style: AppText.mono(
                      14,
                      weight: FontWeight.w700,
                      color: runway.closed
                          ? context.colors.textMuted
                          : context.colors.coralInk,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      detail,
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.mono(12, color: context.colors.textMuted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Length against the airport's longest runway.
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: fraction.clamp(0.0, 1.0),
                  minHeight: 3,
                  backgroundColor: context.colors.hairline,
                  color: runway.closed ? context.colors.dash : AppColors.teal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RunwayPainter extends CustomPainter {
  final AppPalette colors;
  final RunwayLayout layout;
  final String? selected;

  _RunwayPainter(this.layout, this.selected, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.backdrop);
    final dot = Paint()..color = colors.hairline;
    for (var y = 1.0; y < size.height; y += 10) {
      for (var x = 1.0; x < size.width; x += 10) {
        canvas.drawCircle(Offset(x, y), 0.8, dot);
      }
    }

    // Closed runways underneath, then open ones, then the selected on top.
    final order = [...layout.lines]
      ..sort((a, b) => _rank(a.runway).compareTo(_rank(b.runway)));
    for (final line in order) {
      _runway(canvas, line);
    }

    final chosen = layout.lines.where((l) => l.runway.name == selected);
    if (chosen.isEmpty) {
      for (final label in layout.labels) {
        _label(canvas, label.text, label.rect, colors.coralInk);
      }
    } else {
      _selectedLabels(canvas, chosen.first, size);
    }
    _north(canvas);
  }

  int _rank(Runway r) {
    if (r.name == selected) return 2;
    return r.closed ? 0 : 1;
  }

  void _runway(Canvas canvas, RunwayLine line) {
    final isSelected = line.runway.name == selected;
    final dimmed = selected != null && !isSelected;
    final closed = line.runway.closed;
    final width = layout.strokeWidth;
    final a = line.low, b = line.high;
    final length = (b - a).distance;
    if (length <= 0) return;
    final dir = (b - a) / length;
    final side = Offset(-dir.dy, dir.dx);

    final surface = isSelected
        ? colors.runwaySelected
        : (closed
              ? colors.outline
              : colors.runway.withValues(alpha: dimmed ? 0.45 : 1));
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = surface
        ..strokeWidth = width,
    );
    if (closed) return;

    final marking = colors.runwayMarking.withValues(alpha: dimmed ? 0.3 : 1);
    final dash = Paint()
      ..color = marking
      ..strokeWidth = 1.2;
    const inset = 10.0;
    for (var d = inset + 4; d < length - inset - 4; d += 15) {
      canvas.drawLine(
        a + dir * d,
        a + dir * math.min(d + 8, length - inset - 4),
        dash,
      );
    }
    // Threshold bars across both ends.
    final bar = Paint()
      ..color = marking
      ..strokeWidth = 2;
    for (final (end, way) in [(a, dir), (b, -dir)]) {
      final at = end + way * 3;
      canvas.drawLine(
        at + side * (width / 2 - 1.5),
        at - side * (width / 2 - 1.5),
        bar,
      );
    }
  }

  void _selectedLabels(Canvas canvas, RunwayLine line, Size size) {
    final delta = line.high - line.low;
    final length = delta.distance;
    if (length <= 0) return;
    final dir = delta / length;
    final bounds = (Offset.zero & size).deflate(2);
    for (final (text, end, way) in [
      (line.runway.lowEnd, line.low, -dir),
      (line.runway.highEnd, line.high, dir),
    ]) {
      if (text.isEmpty) continue;
      var rect = Rect.fromCenter(
        center: end + way * 19,
        width: RunwayLayout.labelSize.width,
        height: RunwayLayout.labelSize.height,
      );
      rect = rect.shift(
        Offset(
          rect.left < bounds.left
              ? bounds.left - rect.left
              : (rect.right > bounds.right ? bounds.right - rect.right : 0),
          rect.top < bounds.top
              ? bounds.top - rect.top
              : (rect.bottom > bounds.bottom ? bounds.bottom - rect.bottom : 0),
        ),
      );
      _label(canvas, text, rect, colors.coralSoft);
    }
  }

  void _label(Canvas canvas, String text, Rect rect, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(5)),
      Paint()..color = colors.backdrop.withValues(alpha: 0.86),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: AppText.mono(12, weight: FontWeight.w700, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, rect.center - Offset(tp.width / 2, tp.height / 2));
  }

  /// North is always up; this says so.
  void _north(Canvas canvas) {
    const tip = Offset(16, 10);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(tip.dx + 4, tip.dy + 10)
        ..lineTo(tip.dx - 4, tip.dy + 10)
        ..close(),
      Paint()..color = colors.textMuted,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: 'N',
        style: AppText.mono(
          10,
          weight: FontWeight.w700,
          color: colors.textMuted,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(tip.dx - tp.width / 2, tip.dy + 11));
  }

  @override
  bool shouldRepaint(covariant _RunwayPainter old) =>
      old.layout.size != layout.size ||
      old.selected != selected ||
      old.colors != colors ||
      old.layout.lines.length != layout.lines.length;
}
