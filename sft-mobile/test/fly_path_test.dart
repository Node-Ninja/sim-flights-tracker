import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/features/map/fly_path.dart';

void main() {
  FlyPath path(double fromLat, double fromLon, double toLat, double toLon) =>
      FlyPath(
        fromLat: fromLat,
        fromLon: fromLon,
        fromZoom: 6,
        toLat: toLat,
        toLon: toLon,
        toZoom: 6,
      );

  test('starts and ends exactly on the two views', () {
    final p = path(51.5, -0.1, -33.97, 18.6);
    final start = p.at(0), end = p.at(1);
    expect(start.lat, closeTo(51.5, 1e-9));
    expect(start.lon, closeTo(-0.1, 1e-9));
    expect(start.zoom, 6);
    expect(end.lat, closeTo(-33.97, 1e-9));
    expect(end.lon, closeTo(18.6, 1e-9));
    expect(end.zoom, 6);
  });

  test('pulls back on the way across a long distance', () {
    final p = path(51.5, -0.1, -33.97, 18.6);
    expect(p.at(0.5).zoom, lessThan(4));
    expect(p.at(0.5).zoom, greaterThanOrEqualTo(2));
  });

  test('stays at the same zoom over a short hop', () {
    final p = path(-33.97, 18.6, -33.9, 18.7);
    expect(p.dip, 0);
    expect(p.at(0.5).zoom, 6);
  });

  test('takes the short way across the date line', () {
    final p = path(0, 179, 0, -179);
    final middle = p.at(0.5).lon.abs();
    expect(middle, closeTo(180, 0.01));
  });

  test('does nothing odd when already there', () {
    final p = path(10, 20, 10, 20);
    expect(p.at(0.5).lat, closeTo(10, 1e-9));
    expect(p.at(0.5).lon, closeTo(20, 1e-9));
    expect(p.at(0.5).zoom, 6);
  });

  test('longer flights take longer', () {
    expect(
      path(51.5, -0.1, -33.97, 18.6).duration,
      greaterThan(path(-33.97, 18.6, -33.9, 18.7).duration),
    );
  });
}
