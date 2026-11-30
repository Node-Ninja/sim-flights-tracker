import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/live.dart';
import 'aircraft_category.dart';

/// Loads the plane icon once as a GPU image for [AircraftLayer].
Future<ui.Image> loadPlaneImage() async {
  final data = await rootBundle.load('assets/images/plane_icon_orange.png');
  final codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(),
    targetWidth: 96,
  );
  return (await codec.getNextFrame()).image;
}

/// Draws every aircraft in a single paint pass, skipping those outside the
/// visible area. Thousands of separate marker widgets are what made the map
/// stutter; one painter does the same work in a fraction of the time.
class AircraftLayer extends StatelessWidget {
  final List<FlightSummary> flights;
  final String? selected;

  /// The signed-in pilot's own flight, drawn in the text colour with a coral halo and ring.
  final String? mine;

  /// In event mode, the event's flights; everything else is greyed out.
  final Set<String>? event;

  /// With the map filter's "fade other traffic", the flights that match;
  /// the rest are drawn as faint, smaller planes.
  final Set<String>? matching;
  final ui.Image image;
  final Map<AircraftCategory, ui.Image> silhouettes;
  final double size;

  /// Source of the current camera, read at paint time.
  final MapController controller;

  /// Ticks on every map movement so the layer repaints without a rebuild.
  final Listenable repaint;

  const AircraftLayer({
    super.key,
    required this.controller,
    required this.repaint,
    required this.flights,
    required this.selected,
    this.mine,
    this.event,
    this.matching,
    required this.image,
    required this.silhouettes,
    required this.size,
  });

  /// How far the halo around the pilot's own plane reaches, for planes of
  /// [size].
  static double myHaloRadius(double size) => math.max(size + 10, 22.0) * 0.9;

  /// The flight drawn under [point] (a position within the map widget), if
  /// any, preferring the closest one.
  static FlightSummary? hitTest(
    MapCamera camera,
    List<FlightSummary> flights,
    Offset point,
    double size,
  ) {
    final radius = math.max(size * 0.75, 18);
    FlightSummary? best;
    var bestDistance = double.infinity;
    for (final f in flights) {
      final offset = camera.getOffsetFromOrigin(
        LatLng(f.latitude, f.longitude),
      );
      final d = (offset - point).distance;
      if (d < radius && d < bestDistance) {
        best = f;
        bestDistance = d;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    return MobileLayerTransformer(
      child: IgnorePointer(
        child: CustomPaint(
          size: Size.infinite,
          painter: _AircraftPainter(
            controller: controller,
            repaint: repaint,
            flights: flights,
            selected: selected,
            mine: mine,
            event: event,
            matching: matching,
            image: image,
            silhouettes: silhouettes,
            size: size,
            ownColor: context.colors.text,
          ),
        ),
      ),
    );
  }
}

class _AircraftPainter extends CustomPainter {
  final MapController controller;
  final List<FlightSummary> flights;
  final String? selected;
  final String? mine;
  final Set<String>? event;

  /// With the map filter's "fade other traffic", the flights that match;
  /// the rest are drawn as faint, smaller planes.
  final Set<String>? matching;
  final ui.Image image;
  final Map<AircraftCategory, ui.Image> silhouettes;
  final double size;
  final Color ownColor;

  _AircraftPainter({
    required this.controller,
    required Listenable repaint,
    required this.flights,
    required this.selected,
    required this.mine,
    required this.event,
    required this.matching,
    required this.image,
    required this.silhouettes,
    required this.size,
    required this.ownColor,
  }) : super(repaint: repaint);

  // Type → category lookups, memoised across frames.
  static final _categories = <String, AircraftCategory?>{};

  ui.Image _imageFor(FlightSummary f) {
    final type = f.aircraftType;
    if (type == null) return image;
    final category = _categories.putIfAbsent(
      type,
      () => AircraftCategory.fromType(type),
    );
    return (category == null ? null : silhouettes[category]) ?? image;
  }

  @override
  void paint(Canvas canvas, Size canvasSize) {
    // Read the camera now rather than at build time: the map moves far more
    // often than this widget rebuilds.
    final camera = controller.camera;
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final cull = (Offset.zero & canvasSize).inflate(size);
    FlightSummary? chosen;
    FlightSummary? own;
    final lit = <(FlightSummary, Offset)>[];
    final grey = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = const ColorFilter.mode(
        Color(0x8C4A5476),
        BlendMode.srcIn,
      );
    final faint = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = const ColorFilter.mode(
        Color(0x4D8A93AD),
        BlendMode.srcIn,
      );

    for (final f in flights) {
      if (f.callsign == mine) {
        own = f;
        continue;
      }
      if (f.callsign == selected) {
        chosen = f;
        continue;
      }
      final o = camera.getOffsetFromOrigin(LatLng(f.latitude, f.longitude));
      if (!cull.contains(o)) continue;
      if (matching != null && !matching!.contains(f.callsign)) {
        _draw(canvas, _imageFor(f), o, f.heading, size * 0.7, faint);
      } else if (event != null && !event!.contains(f.callsign)) {
        _draw(canvas, _imageFor(f), o, f.heading, size, grey);
      } else {
        lit.add((f, o));
      }
    }
    // Event traffic (or, outside event mode, all of it) above the grey.
    for (final (f, o) in lit) {
      _draw(canvas, _imageFor(f), o, f.heading, size, paint);
    }

    // The selected aircraft on top, larger, with a halo.
    if (chosen != null) {
      final o = camera.getOffsetFromOrigin(
        LatLng(chosen.latitude, chosen.longitude),
      );
      canvas.drawCircle(o, size, Paint()..color = const Color(0x382A9D8F));
      _draw(canvas, _imageFor(chosen), o, chosen.heading, size + 10, paint);
    }

    // The pilot's own aircraft above everything, text coloured, in a coral ring.
    if (own != null) {
      final o = camera.getOffsetFromOrigin(LatLng(own.latitude, own.longitude));
      final s = math.max(size + 10, 22.0);
      canvas.drawCircle(
        o,
        AircraftLayer.myHaloRadius(size),
        Paint()..color = const Color(0x40E76F51),
      );
      canvas.drawCircle(
        o,
        s * 0.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppColors.coral,
      );
      _draw(
        canvas,
        _imageFor(own),
        o,
        own.heading,
        s,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(ownColor, BlendMode.srcIn),
      );
    }
  }

  void _draw(
    Canvas canvas,
    ui.Image img,
    Offset at,
    int heading,
    double s,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(heading * math.pi / 180);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: s, height: s),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AircraftPainter old) =>
      old.flights != flights ||
      old.selected != selected ||
      old.mine != mine ||
      old.event != event ||
      old.matching != matching ||
      old.size != size ||
      old.ownColor != ownColor ||
      old.image != image ||
      old.silhouettes != silhouettes;
}
