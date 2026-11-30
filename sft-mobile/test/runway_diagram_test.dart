import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/data/models/airport.dart';
import 'package:sim_flights_tracker/features/airport/runway_diagram.dart';

Runway _runway(
  String low,
  String high,
  double lat1,
  double lon1,
  double lat2,
  double lon2, {
  int length = 10000,
  bool closed = false,
}) => Runway(
  lowEnd: low,
  highEnd: high,
  lengthFeet: length,
  surface: 'ASP',
  closed: closed,
  lowLat: lat1,
  lowLon: lon1,
  highLat: lat2,
  highLon: lon2,
);

/// Seven runways in three directions, packed like a big US hub.
final _hub = [
  _runway('17R', '35L', 32.93, -97.04, 32.88, -97.04),
  _runway('17C', '35C', 32.93, -97.045, 32.88, -97.045),
  _runway('17L', '35R', 32.93, -97.05, 32.88, -97.05),
  _runway('18L', '36R', 32.93, -97.02, 32.88, -97.02),
  _runway('18R', '36L', 32.93, -97.025, 32.88, -97.025),
  _runway('13L', '31R', 32.92, -97.08, 32.89, -97.05),
  _runway('13R', '31L', 32.92, -97.02, 32.89, -96.99),
];

const _size = Size(360, 360);

void main() {
  test('north stays up: a 18/36 runway is drawn vertically', () {
    final r = RunwayLayout([_runway('18', '36', 10.1, 20, 10, 20)], _size);
    final line = r.lines.single;
    expect(line.low.dx, closeTo(line.high.dx, 1e-6));
    expect(line.low.dy, lessThan(line.high.dy));
  });

  test('a 09/27 runway is drawn horizontally, low end to the west', () {
    final r = RunwayLayout([_runway('09', '27', 10, 20, 10, 20.1)], _size);
    final line = r.lines.single;
    expect(line.low.dy, closeTo(line.high.dy, 1e-6));
    expect(line.low.dx, lessThan(line.high.dx));
  });

  test('a diagonal keeps its true bearing at high latitude', () {
    // About 045° on the ground: a degree of longitude is half as long at 60°.
    final r = RunwayLayout([_runway('04', '22', 60, 10, 60.05, 10.1)], _size);
    final line = r.lines.single;
    final d = line.high - line.low;
    final bearing = math.atan2(d.dx, -d.dy) * 180 / math.pi;
    expect(bearing, closeTo(45, 1));
  });

  test('a single runway fills most of the diagram', () {
    final r = RunwayLayout([_runway('09', '27', 10, 20, 10, 20.1)], _size);
    final line = r.lines.single;
    expect((line.high - line.low).distance, greaterThan(_size.width * 0.8));
  });

  test('labels never overlap, and stay on the diagram, at a busy hub', () {
    final layout = RunwayLayout(_hub, _size);
    final labels = layout.labels;
    expect(labels.length, greaterThanOrEqualTo(10));
    for (var i = 0; i < labels.length; i++) {
      expect((Offset.zero & _size).contains(labels[i].rect.topLeft), isTrue);
      expect(
        (Offset.zero & _size).contains(labels[i].rect.bottomRight),
        isTrue,
      );
      for (var j = i + 1; j < labels.length; j++) {
        expect(labels[i].rect.overlaps(labels[j].rect), isFalse);
      }
    }
  });

  test('closed runways get no labels', () {
    final layout = RunwayLayout([
      _runway('09', '27', 10, 20, 10, 20.1),
      _runway('18', '36', 10.05, 20.05, 9.95, 20.05, closed: true),
    ], _size);
    expect(layout.labels.map((l) => l.text), ['09', '27']);
  });

  test('a tap finds the nearest runway, or none', () {
    final layout = RunwayLayout(_hub, _size);
    final line = layout.lines.first;
    final middle = Offset.lerp(line.low, line.high, 0.5)!;
    expect(identical(layout.hitTest(middle), line.runway), isTrue);
    expect(
      RunwayLayout([
        _runway('09', '27', 10, 20, 10, 20.1),
      ], _size).hitTest(const Offset(5, 5)),
      isNull,
    );
  });

  test('the diagram height follows the airport\'s shape', () {
    final flat = RunwayLayout.heightFor([
      _runway('09', '27', 10, 20, 10, 20.1),
    ], 360);
    final tall = RunwayLayout.heightFor(_hub, 360);
    expect(flat, 190);
    expect(tall, greaterThan(flat));
    expect(tall, lessThanOrEqualTo(360));
  });

  test('longest first, closed last', () {
    final sorted = sortRunways([
      _runway('A', 'A', 0, 0, 0, 0, length: 5000),
      _runway('B', 'B', 0, 0, 0, 0, length: 12000, closed: true),
      _runway('C', 'C', 0, 0, 0, 0, length: 9000),
    ]);
    expect(sorted.map((r) => r.lowEnd), ['C', 'A', 'B']);
  });
}
