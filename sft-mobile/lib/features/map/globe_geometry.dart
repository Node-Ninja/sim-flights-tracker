import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A closed ring on the sphere as unit vectors (x, y, z per point), turned
/// so that what it encloses lies on its left, seen from outside the globe.
class SphereRing {
  final Float64List xyz;

  /// Per edge (point i to i + 1), whether it's a real coastline. Natural
  /// Earth cuts land at the antimeridian and runs Antarctica along the pole;
  /// those edges are filled but not stroked.
  final Uint8List? coast;

  const SphereRing(this.xyz, [this.coast]);

  int get length => xyz.length ~/ 3;

  /// Builds a ring from (lat, lon) degree pairs, turning it if needed.
  factory SphereRing.fromLatLon(List<(double, double)> points) {
    final open = points.length > 1 && points.first == points.last
        ? points.sublist(0, points.length - 1)
        : points;
    final ordered = enclosesOnRight(open) ? open.reversed.toList() : open;
    final xyz = Float64List(ordered.length * 3);
    final coast = Uint8List(ordered.length);
    for (var i = 0; i < ordered.length; i++) {
      final (lat, lon) = ordered[i];
      final la = lat * math.pi / 180, lo = lon * math.pi / 180;
      xyz[i * 3] = math.cos(la) * math.cos(lo);
      xyz[i * 3 + 1] = math.cos(la) * math.sin(lo);
      xyz[i * 3 + 2] = math.sin(la);
      final (lat2, lon2) = ordered[(i + 1) % ordered.length];
      final cut =
          (lon.abs() >= 179.9 && lon2.abs() >= 179.9) ||
          (lat <= -89.9 && lat2 <= -89.9);
      coast[i] = cut ? 0 : 1;
    }
    return SphereRing(xyz, coast);
  }

  /// Whether the smaller of the two areas [points] splits the sphere into
  /// lies on its right, from the signed spherical area (the formula Turf and
  /// d3 use), which copes with the antimeridian and rings around a pole.
  static bool enclosesOnRight(List<(double, double)> points) {
    var sum = 0.0;
    for (var i = 0; i < points.length; i++) {
      final (lat1, lon1) = points[i];
      final (lat2, lon2) = points[(i + 1) % points.length];
      var dLon = lon2 - lon1;
      if (dLon > 180) dLon -= 360;
      if (dLon < -180) dLon += 360;
      sum +=
          dLon *
          math.pi /
          180 *
          (2 + math.sin(lat1 * math.pi / 180) + math.sin(lat2 * math.pi / 180));
    }
    // Half the sum is the area on the right, up to a whole sphere (4π).
    var right = sum / 2;
    if (right < 0) right += 4 * math.pi;
    return right < 2 * math.pi;
  }
}

/// The bundled Natural Earth 1:110m land, and the lakes cut out of it.
class LandShapes {
  final List<SphereRing> land;
  final List<SphereRing> holes;

  const LandShapes(this.land, this.holes);
}

final landShapesProvider = FutureProvider<LandShapes>((ref) async {
  final raw = await rootBundle.loadString('assets/data/land_110m.json');
  return Isolate.run(() => parseLand(raw), debugName: 'parseLand');
});

LandShapes parseLand(String raw) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  List<SphereRing> rings(Object? list) => [
    for (final flat in (list as List? ?? const []).cast<List>())
      SphereRing.fromLatLon([
        for (var i = 0; i + 1 < flat.length; i += 2)
          ((flat[i + 1] as num).toDouble(), (flat[i] as num).toDouble()),
      ]),
  ];
  return LandShapes(rings(json['land']), rings(json['holes']));
}

/// An orthographic view of the globe: the point [lat], [lon] faces the
/// viewer, at [radius] pixels around [center].
class GlobeView {
  final double lat;
  final double lon;
  final double radius;
  final Offset center;

  // The view's basis: towards the viewer, east and north on the screen.
  final double _fx, _fy, _fz, _ex, _ey, _nx, _ny, _nz;

  factory GlobeView({
    required double lat,
    required double lon,
    required double radius,
    required Offset center,
  }) {
    final la = lat * math.pi / 180, lo = lon * math.pi / 180;
    final sinLa = math.sin(la), cosLa = math.cos(la);
    final sinLo = math.sin(lo), cosLo = math.cos(lo);
    return GlobeView._(
      lat,
      lon,
      radius,
      center,
      cosLa * cosLo,
      cosLa * sinLo,
      sinLa,
      -sinLo,
      cosLo,
      -sinLa * cosLo,
      -sinLa * sinLo,
      cosLa,
    );
  }

  const GlobeView._(
    this.lat,
    this.lon,
    this.radius,
    this.center,
    this._fx,
    this._fy,
    this._fz,
    this._ex,
    this._ey,
    this._nx,
    this._ny,
    this._nz,
  );

  /// How far the unit vector faces the viewer: above zero is the near side.
  double depth(double x, double y, double z) => x * _fx + y * _fy + z * _fz;

  Offset _screen(double x, double y, double z) => Offset(
    center.dx + radius * (x * _ex + y * _ey),
    center.dy - radius * (x * _nx + y * _ny + z * _nz),
  );

  /// The screen position of a point on the near side, or null.
  Offset? project(double lat, double lon) {
    final (x, y, z) = unitVector(lat, lon);
    if (depth(x, y, z) <= 0) return null;
    return _screen(x, y, z);
  }

  /// The point on the near side under [point], or null off the globe.
  (double lat, double lon)? unproject(Offset point) {
    final sx = (point.dx - center.dx) / radius;
    final sy = (center.dy - point.dy) / radius;
    final r2 = sx * sx + sy * sy;
    if (r2 > 1) return null;
    final d = math.sqrt(1 - r2);
    final x = d * _fx + sx * _ex + sy * _nx;
    final y = d * _fy + sx * _ey + sy * _ny;
    final z = d * _fz + sy * _nz;
    return (
      math.asin(z.clamp(-1.0, 1.0)) * 180 / math.pi,
      math.atan2(y, x) * 180 / math.pi,
    );
  }

  /// Where the arc from a to b crosses the horizon, on the rim.
  Offset _horizon(Float64List p, int a, int b, double da, double db) {
    // The mix of a and b with zero depth; one of them is on each side.
    final wa = db.abs(), wb = da.abs();
    final x = wa * p[a] + wb * p[b];
    final y = wa * p[a + 1] + wb * p[b + 1];
    final z = wa * p[a + 2] + wb * p[b + 2];
    final sx = x * _ex + y * _ey;
    final sy = x * _nx + y * _ny + z * _nz;
    final len = math.sqrt(sx * sx + sy * sy);
    if (len == 0) return center;
    return Offset(center.dx + radius * sx / len, center.dy - radius * sy / len);
  }

  double _rimAngle(Offset p) => math.atan2(center.dy - p.dy, p.dx - center.dx);

  /// Adds the near-side part of [ring] to [fill], closing it along the rim,
  /// and its coastline edges to [stroke].
  void addRing(SphereRing ring, Path fill, [Path? stroke]) {
    final p = ring.xyz;
    final n = ring.length;
    if (n < 3) return;
    final d = Float64List(n);
    var visible = 0;
    for (var i = 0; i < n; i++) {
      d[i] = depth(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]);
      if (d[i] > 0) visible++;
    }
    if (visible == 0) return;
    final coast = ring.coast;
    if (visible == n) {
      for (var i = 0; i < n; i++) {
        final s = _screen(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]);
        i == 0 ? fill.moveTo(s.dx, s.dy) : fill.lineTo(s.dx, s.dy);
      }
      fill.close();
      if (stroke != null) _strokeAll(ring, stroke);
      return;
    }

    // Start just after the ring comes round onto the near side.
    var k = 0;
    while (!(d[k] > 0 && d[(k - 1 + n) % n] <= 0)) {
      k++;
    }
    final fragments = <List<Offset>>[];
    var current = <Offset>[
      _horizon(p, ((k - 1 + n) % n) * 3, k * 3, d[(k - 1 + n) % n], d[k]),
      _screen(p[k * 3], p[k * 3 + 1], p[k * 3 + 2]),
    ];
    var penDown = false;
    void strokeEdge(Offset a, Offset b, int edge) {
      if (stroke == null) return;
      if (coast != null && coast[edge] == 0) {
        penDown = false;
        return;
      }
      if (!penDown) stroke.moveTo(a.dx, a.dy);
      stroke.lineTo(b.dx, b.dy);
      penDown = true;
    }

    strokeEdge(current[0], current[1], (k - 1 + n) % n);
    for (var step = 1; step < n; step++) {
      final i = (k + step) % n;
      final prev = (i - 1 + n) % n;
      if (d[prev] > 0 && d[i] > 0) {
        final s = _screen(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]);
        strokeEdge(current.last, s, prev);
        current.add(s);
      } else if (d[prev] > 0) {
        final h = _horizon(p, prev * 3, i * 3, d[prev], d[i]);
        strokeEdge(current.last, h, prev);
        current.add(h);
        fragments.add(current);
        penDown = false;
      } else if (d[i] > 0) {
        final h = _horizon(p, prev * 3, i * 3, d[prev], d[i]);
        final s = _screen(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]);
        current = [h, s];
        strokeEdge(h, s, prev);
      }
    }
    _joinAlongRim(fragments, fill);
  }

  void _strokeAll(SphereRing ring, Path stroke) {
    final p = ring.xyz;
    final n = ring.length;
    var penDown = false;
    for (var i = 0; i < n; i++) {
      if (ring.coast != null && ring.coast![i] == 0) {
        penDown = false;
        continue;
      }
      final j = (i + 1) % n;
      if (!penDown) {
        final a = _screen(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]);
        stroke.moveTo(a.dx, a.dy);
      }
      final b = _screen(p[j * 3], p[j * 3 + 1], p[j * 3 + 2]);
      stroke.lineTo(b.dx, b.dy);
      penDown = true;
    }
  }

  /// Closes near-side pieces of a ring: from where each leaves the rim, go
  /// anticlockwise (what it encloses is on its left) to the next one coming
  /// back on.
  void _joinAlongRim(List<List<Offset>> fragments, Path fill) {
    if (fragments.isEmpty) return;
    final entry = [for (final f in fragments) _rimAngle(f.first)];
    final used = List.filled(fragments.length, false);
    for (var start = 0; start < fragments.length; start++) {
      if (used[start]) continue;
      var at = start;
      fill.moveTo(fragments[at].first.dx, fragments[at].first.dy);
      for (var guard = 0; guard <= fragments.length; guard++) {
        used[at] = true;
        for (final s in fragments[at].skip(1)) {
          fill.lineTo(s.dx, s.dy);
        }
        final exit = _rimAngle(fragments[at].last);
        var next = start;
        var best = double.infinity;
        for (var j = 0; j < fragments.length; j++) {
          if (used[j] && j != start) continue;
          var delta = (entry[j] - exit) % (2 * math.pi);
          if (delta <= 1e-9) delta += 2 * math.pi;
          if (delta < best) {
            best = delta;
            next = j;
          }
        }
        _arc(fill, exit, best);
        if (next == start) break;
        at = next;
      }
      fill.close();
    }
  }

  /// Lines along the rim from [from] radians, [sweep] anticlockwise.
  void _arc(Path path, double from, double sweep) {
    final steps = math.max(1, (sweep / 0.05).ceil());
    for (var s = 1; s <= steps; s++) {
      final a = from + sweep * s / steps;
      path.lineTo(
        center.dx + radius * math.cos(a),
        center.dy - radius * math.sin(a),
      );
    }
  }

  /// The near-side part of an open line of (lat, lon) points.
  void addLine(List<(double, double)> points, Path path) {
    (double, double, double)? prev;
    var prevDepth = 0.0;
    for (final (lat, lon) in points) {
      final v = unitVector(lat, lon);
      final dv = depth(v.$1, v.$2, v.$3);
      if (prev != null) {
        final both = Float64List.fromList([
          prev.$1,
          prev.$2,
          prev.$3,
          v.$1,
          v.$2,
          v.$3,
        ]);
        if (prevDepth > 0 && dv > 0) {
          final s = _screen(v.$1, v.$2, v.$3);
          path.lineTo(s.dx, s.dy);
        } else if (prevDepth > 0) {
          final h = _horizon(both, 0, 3, prevDepth, dv);
          path.lineTo(h.dx, h.dy);
        } else if (dv > 0) {
          final h = _horizon(both, 0, 3, prevDepth, dv);
          final s = _screen(v.$1, v.$2, v.$3);
          path
            ..moveTo(h.dx, h.dy)
            ..lineTo(s.dx, s.dy);
        }
      } else if (dv > 0) {
        final s = _screen(v.$1, v.$2, v.$3);
        path.moveTo(s.dx, s.dy);
      }
      prev = v;
      prevDepth = dv;
    }
  }

  /// The night side: the half of the globe facing away from the sun at
  /// [sunLat], [sunLon], as seen from here.
  Path night(double sunLat, double sunLon) {
    final path = Path();
    final (sx, sy, sz) = unitVector(sunLat, sunLon);
    // The point opposite the sun, in the middle of the night side.
    final (ax, ay, az) = (-sx, -sy, -sz);
    final facing = depth(ax, ay, az);
    if (facing > 0.9995) {
      return path..addOval(Rect.fromCircle(center: center, radius: radius));
    }
    if (facing < -0.9995) return path;
    // Two directions across the night side, so u × w points at its middle.
    var (ux, uy, uz) = az.abs() < 0.9 ? (-ay, ax, 0.0) : (0.0, -az, ay);
    final ul = math.sqrt(ux * ux + uy * uy + uz * uz);
    ux /= ul;
    uy /= ul;
    uz /= ul;
    final wx = ay * uz - az * uy;
    final wy = az * ux - ax * uz;
    final wz = ax * uy - ay * ux;
    const steps = 180;
    final xyz = Float64List(steps * 3);
    for (var i = 0; i < steps; i++) {
      final t = 2 * math.pi * i / steps;
      final c = math.cos(t), s = math.sin(t);
      xyz[i * 3] = c * ux + s * wx;
      xyz[i * 3 + 1] = c * uy + s * wy;
      xyz[i * 3 + 2] = c * uz + s * wz;
    }
    addRing(SphereRing(xyz), path);
    return path;
  }
}

(double, double, double) unitVector(double lat, double lon) {
  final la = lat * math.pi / 180, lo = lon * math.pi / 180;
  final c = math.cos(la);
  return (c * math.cos(lo), c * math.sin(lo), math.sin(la));
}

/// Where the sun is overhead at [time], as (lat, lon) in degrees, from the
/// low-precision formulas in the Astronomical Almanac (good to about 0.01°).
(double lat, double lon) subsolarPoint(DateTime time) {
  final days =
      time.toUtc().millisecondsSinceEpoch / 86400000.0 + 2440587.5 - 2451545.0;
  double rad(double deg) => deg * math.pi / 180;
  final meanLon = 280.460 + 0.9856474 * days;
  final anomaly = rad(357.528 + 0.9856003 * days);
  final eclipticLon = rad(
    meanLon + 1.915 * math.sin(anomaly) + 0.020 * math.sin(2 * anomaly),
  );
  final obliquity = rad(23.439 - 0.0000004 * days);
  final declination = math.asin(math.sin(obliquity) * math.sin(eclipticLon));
  final rightAscension = math.atan2(
    math.cos(obliquity) * math.sin(eclipticLon),
    math.cos(eclipticLon),
  );
  final siderealDeg = 280.46061837 + 360.98564736629 * days;
  var lon = rightAscension * 180 / math.pi - siderealDeg;
  lon = (lon + 180) % 360 - 180;
  return (declination * 180 / math.pi, lon);
}
