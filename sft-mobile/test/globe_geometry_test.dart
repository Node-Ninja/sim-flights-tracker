import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/features/map/globe_geometry.dart';

void main() {
  final land = parseLand(File('assets/data/land_110m.json').readAsStringSync());

  GlobeView view(double lat, double lon) => GlobeView(
    lat: lat,
    lon: lon,
    radius: 500,
    center: const Offset(600, 600),
  );

  Path landPath(GlobeView v) {
    final path = Path();
    for (final ring in land.land) {
      v.addRing(ring, path);
    }
    return path;
  }

  bool isLand(GlobeView v, Path path, double lat, double lon) {
    final p = v.project(lat, lon);
    expect(p, isNotNull, reason: '$lat, $lon should face the viewer');
    return path.contains(p!);
  }

  test('the sun is over the tropics at the solstices and the equator at '
      'the equinoxes', () {
    expect(
      subsolarPoint(DateTime.utc(2024, 6, 20, 20, 51)).$1,
      closeTo(23.44, 0.05),
    );
    expect(
      subsolarPoint(DateTime.utc(2024, 12, 21, 9, 21)).$1,
      closeTo(-23.44, 0.05),
    );
    expect(subsolarPoint(DateTime.utc(2024, 3, 20, 3, 6)).$1, closeTo(0, 0.05));
    // At noon UTC the sun is near Greenwich, off by the equation of time.
    expect(subsolarPoint(DateTime.utc(2024, 4, 15, 12)).$2, closeTo(0, 1));
    expect(subsolarPoint(DateTime.utc(2024, 4, 15, 18)).$2, closeTo(-90, 1));
  });

  test('rings are turned so what they enclose is on their left', () {
    final ccw = [(0.0, 0.0), (0.0, 10.0), (10.0, 10.0), (10.0, 0.0)];
    expect(SphereRing.enclosesOnRight(ccw), isFalse);
    expect(SphereRing.enclosesOnRight(ccw.reversed.toList()), isTrue);
    // Round the south pole going east, the cap is on the right.
    expect(
      SphereRing.enclosesOnRight([
        for (var lon = -180.0; lon < 180; lon += 10) (-70.0, lon),
      ]),
      isTrue,
    );
    // A box across the antimeridian.
    expect(
      SphereRing.enclosesOnRight([
        (-10.0, 175.0),
        (-10.0, -175.0),
        (10.0, -175.0),
        (10.0, 175.0),
      ]),
      isFalse,
    );
  });

  test('land seen over Europe and Africa', () {
    final v = view(30, 10);
    final path = landPath(v);
    expect(isLand(v, path, 25, 10), isTrue, reason: 'Sahara');
    expect(isLand(v, path, 48, 2), isTrue, reason: 'Paris');
    expect(isLand(v, path, 35, 18), isFalse, reason: 'Mediterranean');
    expect(isLand(v, path, 30, -40), isFalse, reason: 'Atlantic');
  });

  test('a land mass round the far side of the globe stays in its place', () {
    // Eurasia wraps behind the globe and around the point opposite the
    // viewer (China), which naive horizon clipping fills the whole disc for.
    final v = view(-25, -65);
    final path = landPath(v);
    expect(isLand(v, path, 39, -8), isTrue, reason: 'Portugal');
    expect(isLand(v, path, -25, -65), isTrue, reason: 'Argentina');
    expect(isLand(v, path, -25, -110), isFalse, reason: 'Pacific');
    expect(isLand(v, path, -25, -20), isFalse, reason: 'South Atlantic');
    expect(isLand(v, path, 30, -45), isFalse, reason: 'North Atlantic');
  });

  test('Antarctica from below and Russia across the antimeridian', () {
    final south = view(-70, 0);
    final southPath = landPath(south);
    expect(isLand(south, southPath, -85, 0), isTrue);
    expect(isLand(south, southPath, -55, 0), isFalse);
    final east = view(60, 170);
    final eastPath = landPath(east);
    expect(isLand(east, eastPath, 65, 175), isTrue, reason: 'Chukotka');
    expect(isLand(east, eastPath, 65, -170), isFalse, reason: 'Bering Sea');
    expect(isLand(east, eastPath, 50, 175), isFalse, reason: 'Pacific');
  });

  test('the night side faces away from the sun', () {
    final v = view(0, 0);
    // Sun overhead at 0°E at the equinox: the near side is all day.
    expect(v.night(0, 0).getBounds().isEmpty, isTrue);
    // Sun over 90°W: the eastern half of the disc is night.
    final night = v.night(0, -90);
    expect(night.contains(v.project(0, 45)!), isTrue);
    expect(night.contains(v.project(0, -45)!), isFalse);
  });

  test('a ring split by the horizon is filled only on the near side', () {
    final v = view(0, 0);
    final ring = SphereRing.fromLatLon([
      (-10.0, 60.0),
      (-10.0, 120.0),
      (10.0, 120.0),
      (10.0, 60.0),
    ]);
    final path = Path();
    v.addRing(ring, path);
    expect(path.contains(v.project(0, 80)!), isTrue);
    expect(path.contains(v.project(0, -80)!), isFalse);
    expect(path.contains(v.project(30, 80)!), isFalse);
  });
}
