import 'dart:isolate';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart' as vmt;
import 'package:vector_tile/vector_tile.dart';

import '../../data/models/airport.dart';
import '../../data/models/live.dart';

/// Boundaries show from this zoom, matching the style's dashed outline layer.
const airportBoundaryMinZoom = 11.0;

/// The zoom the outlines are read at: detailed enough to sit on the style's
/// own outline, coarse enough that most airports fit in a few tiles.
const _tileZoom = 12;

/// How far an airport's reference point can be from its polygon, as a share
/// of a tile (about 1.5 km at mid latitudes).
const _reachInTiles = 0.15;

typedef _World = (double, double);

const _atcOrder = [
  Facility.tower,
  Facility.ground,
  Facility.delivery,
  Facility.approach,
  Facility.departure,
];

/// The tower, ground, delivery, approach and departure controllers online at
/// [icao], in that order.
List<ControllerSummary> controllersAtAirport(
  String icao,
  List<ControllerSummary> controllers,
) => [
  for (final f in _atcOrder)
    for (final c in controllers)
      if (c.facility == f && (c.prefix == icao || 'K${c.prefix}' == icao)) c,
];

/// Positions online at each airport, keyed by the airport's index ident. US
/// callsigns drop the K: ORD_TWR is KORD.
Map<String, List<Facility>> atcOnlineByAirport(
  List<ControllerSummary> controllers,
  Map<String, AirportRef>? airports,
) {
  if (airports == null) return const {};
  final online = <String, Set<Facility>>{};
  for (final c in controllers) {
    if (!_atcOrder.contains(c.facility)) continue;
    final airport = airports[c.prefix] ?? airports['K${c.prefix}'];
    if (airport != null) (online[airport.ident] ??= {}).add(c.facility);
  }
  return {
    for (final e in online.entries)
      e.key: [
        for (final f in _atcOrder)
          if (e.value.contains(f)) f,
      ],
  };
}

/// An airport's boundary, read from the map's own vector tiles.
///
/// Drawn here rather than by the style: tiles cut a polygon at their edges,
/// and a style's outline follows those cuts, which shows as a grid of squares
/// when zoomed in close.
class AirportBoundary {
  /// Empty for an airfield the tiles have no code for: it's outlined, but has
  /// no chip or sheet.
  final String icao;
  final String name;

  /// Tiles cut a polygon at their edges. [id] is the same for two airports
  /// sharing a polygon, such as a heliport on an airfield.
  final String id;

  /// The real perimeter, without the cuts along tile edges.
  final List<List<LatLng>> outlines;

  /// Its northernmost point, where its chip sits.
  final LatLng top;
  final double _area;
  final List<List<List<_World>>> _rings;
  final Set<String> _pieceIds;

  AirportBoundary._({
    required this.icao,
    required this.name,
    required this.id,
    required this.outlines,
    required this.top,
    required this._rings,
    required this._area,
    required this._pieceIds,
  });

  bool contains(LatLng point) {
    final p = _toWorld(point);
    return _rings.any((rings) => _inRings(p, rings));
  }

  /// The boundary under [point], the smallest when they overlap.
  static AirportBoundary? at(LatLng point, Iterable<AirportBoundary> all) => all
      .where((b) => b.icao.isNotEmpty && b.contains(point))
      .sorted((a, b) => a._area.compareTo(b._area))
      .firstOrNull;
}

/// Reads airport polygons and their labels out of the vector tiles.
class AirportBoundaryLoader {
  final vmt.VectorTileProvider _provider;
  final Map<(int, int), Future<_TileAerodromes>> _tiles = {};
  final Map<String, Future<AirportBoundary?>> _boundaries = {};

  AirportBoundaryLoader(this._provider);

  /// Every airport within [bounds], labelled or not. Empty when it would take too
  /// many tiles to find out.
  Future<List<AirportBoundary>> within(LatLngBounds bounds) async {
    final n = 1 << _tileZoom;
    final (west, north) = _toWorld(bounds.northWest);
    final (east, south) = _toWorld(bounds.southEast);
    final tiles = [
      for (var y = (north * n).floor(); y <= (south * n).floor(); y++)
        for (var x = (west * n).floor(); x <= (east * n).floor(); x++) (x, y),
    ];
    if (tiles.length > 25) return const [];
    final loaded = await Future.wait(tiles.map(_tileOrEmpty));
    final found = await Future.wait([
      for (final tile in loaded)
        for (final label in tile.labels)
          _boundary(label.icao, label.name, label.at),
    ]);
    final boundaries = found.nonNulls.toList();
    final claimed = {for (final b in boundaries) ...b._pieceIds};
    for (final tile in loaded) {
      for (final piece in tile.pieces) {
        if (claimed.contains(piece.id)) continue;
        final key = '#${piece.id}';
        final boundary = await (_boundaries[key] ??= _stitch('', '', piece)
            .catchError((_) {
              _boundaries.remove(key);
              return null;
            }));
        if (boundary == null) continue;
        boundaries.add(boundary);
        claimed.addAll(boundary._pieceIds);
      }
    }
    return boundaries;
  }

  /// The boundary of the airport at [at], or null if its tiles have none.
  Future<AirportBoundary?> boundaryAt(String icao, String name, LatLng at) =>
      _boundary(icao, name, _toWorld(at));

  Future<AirportBoundary?> _boundary(String icao, String name, _World at) =>
      _boundaries[icao] ??= _load(icao, name, at).catchError((_) {
        // A failed tile isn't remembered: the next look tries again.
        _boundaries.remove(icao);
        return null;
      });

  Future<_TileAerodromes> _tile((int, int) tile) => _tiles[tile] ??= _provider
      .provide(vmt.TileIdentity(_tileZoom, tile.$1, tile.$2))
      .then((bytes) => _parseTileInBackground(bytes, tile.$1, tile.$2))
      .catchError((Object e) {
        _tiles.remove(tile);
        throw e;
      });

  Future<_TileAerodromes> _tileOrEmpty((int, int) tile) =>
      _tile(tile).catchError((_) => const _TileAerodromes([], []));

  Future<AirportBoundary?> _load(String icao, String name, _World at) async {
    final n = 1 << _tileZoom;
    final start = await _tile(((at.$1 * n).floor(), (at.$2 * n).floor()));
    final first =
        start.pieces.firstWhereOrNull((p) => _inRings(at, p.rings)) ??
        start.pieces
            .where((p) => p.distanceTo(at) < _reachInTiles / n)
            .sorted((a, b) => a.distanceTo(at).compareTo(b.distanceTo(at)))
            .firstOrNull;
    return first == null ? null : _stitch(icao, name, first);
  }

  Future<AirportBoundary?> _stitch(
    String icao,
    String name,
    _Piece first,
  ) async {
    final n = 1 << _tileZoom;
    // Walk across tile edges to collect the rest of the polygon.
    final pieces = {first.id: first};
    final queue = [first];
    while (queue.isNotEmpty && pieces.length < 16) {
      final piece = queue.removeLast();
      for (final next in piece.neighbours(n)) {
        final tile = await _tileOrEmpty(next);
        for (final other in tile.pieces) {
          if (!pieces.containsKey(other.id) && other.overlaps(piece)) {
            pieces[other.id] = other;
            queue.add(other);
          }
        }
      }
    }

    final rings = <List<List<_World>>>[];
    final outlines = <List<LatLng>>[];
    _World? top;
    var area = 0.0;
    for (final piece in pieces.values) {
      final (l, t, r, b) = piece.tileBox(n);
      final clipped = [
        for (final ring in piece.rings)
          if (clipRing(ring, l, t, r, b) case final c when c.length >= 3) c,
      ];
      if (clipped.isEmpty) continue;
      rings.add(clipped);
      for (final ring in clipped) {
        outlines.addAll(
          outlineRuns(
            ring,
            l,
            t,
            r,
            b,
          ).map((run) => run.map(_toLatLng).toList(growable: false)),
        );
      }
      for (final p in clipped.first) {
        if (top == null || p.$2 < top.$2) top = p;
      }
      area += (piece.maxX - piece.minX) * (piece.maxY - piece.minY);
    }
    if (rings.isEmpty) return null;
    return AirportBoundary._(
      icao: icao,
      name: name,
      id: (pieces.keys.toList()..sort()).first,
      outlines: outlines,
      top: _toLatLng(top!),
      rings: rings,
      area: area,
      pieceIds: pieces.keys.toSet(),
    );
  }
}

class _Label {
  final String icao;
  final String name;
  final _World at;

  const _Label(this.icao, this.name, this.at);
}

/// One polygon of one tile, in world coordinates (0 to 1 across the map).
/// Its rings still run into the tile's buffer, past the tile's edges.
class _Piece {
  final String id;
  final int x, y;
  final List<List<_World>> rings;
  final double minX, minY, maxX, maxY;

  _Piece(this.id, this.x, this.y, this.rings)
    : minX = rings.first.map((p) => p.$1).min,
      minY = rings.first.map((p) => p.$2).min,
      maxX = rings.first.map((p) => p.$1).max,
      maxY = rings.first.map((p) => p.$2).max;

  (double, double, double, double) tileBox(int n) =>
      (x / n, y / n, (x + 1) / n, (y + 1) / n);

  bool overlaps(_Piece o) =>
      minX <= o.maxX && maxX >= o.minX && minY <= o.maxY && maxY >= o.minY;

  double distanceTo(_World p) {
    final dx = math.max(math.max(minX - p.$1, p.$1 - maxX), 0.0);
    final dy = math.max(math.max(minY - p.$2, p.$2 - maxY), 0.0);
    return math.sqrt(dx * dx + dy * dy);
  }

  /// The tiles this piece runs into, going by its buffer.
  Iterable<(int, int)> neighbours(int n) sync* {
    final (l, t, r, b) = tileBox(n);
    final dxs = [if (minX < l) -1, 0, if (maxX > r) 1];
    final dys = [if (minY < t) -1, 0, if (maxY > b) 1];
    for (final dy in dys) {
      for (final dx in dxs) {
        final nx = x + dx, ny = y + dy;
        if ((dx != 0 || dy != 0) && nx >= 0 && nx < n && ny >= 0 && ny < n) {
          yield (nx, ny);
        }
      }
    }
  }
}

class _TileAerodromes {
  final List<_Piece> pieces;
  final List<_Label> labels;

  const _TileAerodromes(this.pieces, this.labels);
}

// Out here so that the isolate's closure doesn't capture the loader.
Future<_TileAerodromes> _parseTileInBackground(Uint8List bytes, int x, int y) =>
    Isolate.run(() => _parseTile(bytes, x, y));

_TileAerodromes _parseTile(Uint8List bytes, int x, int y) {
  final tile = VectorTile.fromBytes(bytes: bytes);
  final n = 1 << _tileZoom;
  final pieces = <_Piece>[];
  final labels = <_Label>[];
  for (final layer in tile.layers) {
    final extent = layer.extent;
    _World world(List<int> p) =>
        ((x + p[0] / extent) / n, (y + p[1] / extent) / n);
    if (layer.name == 'aeroway') {
      var index = 0;
      for (final feature in layer.features) {
        if (feature.type != VectorTileGeomType.POLYGON ||
            feature.decodeProperties()['class']?.stringValue != 'aerodrome') {
          continue;
        }
        for (final polygon in feature.decodePolygon()) {
          pieces.add(
            _Piece('$x/$y/${index++}', x, y, [
              for (final ring in polygon) ring.map(world).toList(),
            ]),
          );
        }
      }
    } else if (layer.name == 'aerodrome_label') {
      for (final feature in layer.features) {
        final props = feature.decodeProperties();
        final icao = props['icao']?.stringValue;
        if (icao == null || icao.isEmpty) continue;
        final point = feature.decodePoint().firstOrNull;
        // Labels in the buffer belong to the next tile.
        if (point == null ||
            point[0] < 0 ||
            point[0] >= extent ||
            point[1] < 0 ||
            point[1] >= extent) {
          continue;
        }
        final name =
            props['name:latin']?.stringValue ??
            props['name']?.stringValue ??
            icao;
        labels.add(_Label(icao.toUpperCase(), name, world(point)));
      }
    }
  }
  return _TileAerodromes(pieces, labels);
}

/// Cuts [ring] to the box (Sutherland-Hodgman, the box being convex).
@visibleForTesting
List<(double, double)> clipRing(
  List<(double, double)> ring,
  double left,
  double top,
  double right,
  double bottom,
) {
  List<_World> cut(
    List<_World> points,
    bool Function(_World) inside,
    _World Function(_World, _World) cross,
  ) {
    final out = <_World>[];
    for (var i = 0; i < points.length; i++) {
      final a = points[i];
      final b = points[(i + 1) % points.length];
      if (inside(a)) out.add(a);
      if (inside(a) != inside(b)) out.add(cross(a, b));
    }
    return out;
  }

  _World atX(_World a, _World b, double x) =>
      (x, a.$2 + (b.$2 - a.$2) * (x - a.$1) / (b.$1 - a.$1));
  _World atY(_World a, _World b, double y) =>
      (a.$1 + (b.$1 - a.$1) * (y - a.$2) / (b.$2 - a.$2), y);

  var points = _open(ring);
  points = cut(points, (p) => p.$1 >= left, (a, b) => atX(a, b, left));
  points = cut(points, (p) => p.$1 <= right, (a, b) => atX(a, b, right));
  points = cut(points, (p) => p.$2 >= top, (a, b) => atY(a, b, top));
  points = cut(points, (p) => p.$2 <= bottom, (a, b) => atY(a, b, bottom));
  return points;
}

/// The parts of a clipped [ring]'s perimeter that aren't cuts along the box.
@visibleForTesting
List<List<(double, double)>> outlineRuns(
  List<(double, double)> ring,
  double left,
  double top,
  double right,
  double bottom,
) {
  final eps = (right - left) * 1e-6;
  bool same(double a, double b) => (a - b).abs() < eps;
  bool isCut(_World a, _World b) =>
      (same(a.$1, left) && same(b.$1, left)) ||
      (same(a.$1, right) && same(b.$1, right)) ||
      (same(a.$2, top) && same(b.$2, top)) ||
      (same(a.$2, bottom) && same(b.$2, bottom));

  final count = ring.length;
  bool cutAfter(int i) => isCut(ring[i % count], ring[(i + 1) % count]);
  // Start right after a cut, so that no run is split at the ring's seam.
  var start = 0;
  for (var i = 0; i < count; i++) {
    if (cutAfter(i)) {
      start = i + 1;
      break;
    }
  }
  final runs = <List<_World>>[];
  var run = <_World>[ring[start % count]];
  for (var i = start; i < start + count; i++) {
    if (cutAfter(i)) {
      if (run.length > 1) runs.add(run);
      run = [ring[(i + 1) % count]];
    } else {
      run.add(ring[(i + 1) % count]);
    }
  }
  if (run.length > 1) runs.add(run);
  return runs;
}

List<_World> _open(List<_World> ring) =>
    ring.length > 1 && ring.first == ring.last
    ? ring.sublist(0, ring.length - 1)
    : ring;

bool _inRings(_World p, List<List<_World>> rings) {
  var inside = false;
  for (final ring in rings) {
    for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
      final a = ring[i], b = ring[j];
      if ((a.$2 > p.$2) != (b.$2 > p.$2) &&
          p.$1 < (b.$1 - a.$1) * (p.$2 - a.$2) / (b.$2 - a.$2) + a.$1) {
        inside = !inside;
      }
    }
  }
  return inside;
}

_World _toWorld(LatLng p) {
  final lat = p.latitude.clamp(-85.05, 85.05) * math.pi / 180;
  return (
    (p.longitude + 180) / 360,
    (1 - math.log(math.tan(lat) + 1 / math.cos(lat)) / math.pi) / 2,
  );
}

LatLng _toLatLng(_World p) {
  final y = math.pi * (1 - 2 * p.$2);
  final lat = math.atan((math.exp(y) - math.exp(-y)) / 2);
  return LatLng(lat * 180 / math.pi, p.$1 * 360 - 180);
}
