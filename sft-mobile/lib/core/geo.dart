import 'dart:math' as math;

const _earthRadiusNm = 3440.065;

/// Great-circle distance in nautical miles.
double distanceNm(double lat1, double lon1, double lat2, double lon2) {
  final dLat = _rad(lat2 - lat1);
  final dLon = _rad(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * _earthRadiusNm * math.asin(math.min(1, math.sqrt(a)));
}

double _rad(double deg) => deg * math.pi / 180;

/// Converts Web Mercator (EPSG:3857) metres, as used in the bundled FIR file,
/// to latitude and longitude.
(double lat, double lon) fromWebMercator(double x, double y) {
  const originShift = math.pi * 6378137;
  final lon = (x / originShift) * 180;
  var lat = (y / originShift) * 180;
  lat =
      180 /
      math.pi *
      (2 * math.atan(math.exp(lat * math.pi / 180)) - math.pi / 2);
  return (lat, lon);
}

/// Mean of a set of points on the sphere.
(double lat, double lon) centerOf(List<(double, double)> points) {
  if (points.length == 1) return points.first;
  var x = 0.0, y = 0.0, z = 0.0;
  for (final (lat, lon) in points) {
    final la = _rad(lat), lo = _rad(lon);
    x += math.cos(la) * math.cos(lo);
    y += math.cos(la) * math.sin(lo);
    z += math.sin(la);
  }
  final n = points.length;
  x /= n;
  y /= n;
  z /= n;
  final lon = math.atan2(y, x);
  final lat = math.atan2(z, math.sqrt(x * x + y * y));
  return (lat * 180 / math.pi, lon * 180 / math.pi);
}

/// Whether a point falls inside [ring], a closed list of (lat, lon).
bool pointInRing(double lat, double lon, List<(double, double)> ring) {
  var inside = false;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final (latI, lonI) = ring[i];
    final (latJ, lonJ) = ring[j];
    if ((latI > lat) != (latJ > lat) &&
        lon < (lonJ - lonI) * (lat - latI) / (latJ - latI) + lonI) {
      inside = !inside;
    }
  }
  return inside;
}
