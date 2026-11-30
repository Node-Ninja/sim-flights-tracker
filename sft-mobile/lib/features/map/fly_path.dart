import 'dart:math' as math;

/// A camera path between two views: it pulls back far enough to take in both
/// ends, glides across, and settles on the destination.
class FlyPath {
  final double fromZoom;
  final double toZoom;
  final double lowestZoom;
  final double _fromX, _fromY, _toX, _toY;

  /// How far the zoom drops below a straight line between the two ends.
  final double dip;

  FlyPath._(
    this._fromX,
    this._fromY,
    this.fromZoom,
    this._toX,
    this._toY,
    this.toZoom,
    this.lowestZoom,
    this.dip,
  );

  factory FlyPath({
    required double fromLat,
    required double fromLon,
    required double fromZoom,
    required double toLat,
    required double toLon,
    required double toZoom,
    double lowestZoom = 2,
  }) {
    final fromX = _x(fromLon), fromY = _y(fromLat), toY = _y(toLat);
    var toX = _x(toLon);
    // The short way round, across the date line if that's closer.
    if (toX - fromX > 0.5) toX -= 1;
    if (toX - fromX < -0.5) toX += 1;

    final distance = math.sqrt(
      math.pow(toX - fromX, 2) + math.pow(toY - fromY, 2),
    );
    // The zoom at which both ends fit on a phone screen, about 300 points
    // across, given a world 256 points wide at zoom 0.
    final fitZoom = distance <= 0
        ? double.infinity
        : math.log(300 / (256 * distance)) / math.ln2;
    final middle = (fromZoom + toZoom) / 2;
    final peak = math.max(fitZoom, lowestZoom);
    return FlyPath._(
      fromX,
      fromY,
      fromZoom,
      toX,
      toY,
      toZoom,
      lowestZoom,
      math.max(0, middle - peak),
    );
  }

  /// Longer flights take longer, within limits.
  Duration get duration =>
      Duration(milliseconds: 1200 + (dip.clamp(0, 8) * 200).round());

  /// The camera at [t], from 0 (start) to 1 (destination).
  ({double lat, double lon, double zoom}) at(double t) {
    final x = _fromX + (_toX - _fromX) * t;
    final y = _fromY + (_toY - _fromY) * t;
    final zoom = fromZoom + (toZoom - fromZoom) * t - dip * 4 * t * (1 - t);
    return (lat: _lat(y), lon: _lon(x), zoom: math.max(zoom, lowestZoom));
  }

  // Web Mercator, as fractions of the world's width, so a straight line here
  // is a straight line on the map.
  static double _x(double lon) => (lon + 180) / 360;

  static double _y(double lat) {
    final s = math.sin(lat * math.pi / 180);
    return 0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi);
  }

  static double _lon(double x) {
    final wrapped = x - x.floorToDouble();
    return wrapped * 360 - 180;
  }

  static double _lat(double y) =>
      90 - 360 * math.atan(math.exp((y - 0.5) * 2 * math.pi)) / math.pi;
}
