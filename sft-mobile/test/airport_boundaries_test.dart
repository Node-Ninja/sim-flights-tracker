import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/data/models/airport.dart';
import 'package:sim_flights_tracker/data/models/live.dart';
import 'package:sim_flights_tracker/features/map/airport_boundaries.dart';

void main() {
  test('a ring running out of the box is cut to it', () {
    final clipped = clipRing(
      const [(0.5, 0.2), (1.5, 0.2), (1.5, 0.8), (0.5, 0.8), (0.5, 0.2)],
      0,
      0,
      1,
      1,
    );
    expect(clipped, containsAll(const [(1.0, 0.2), (1.0, 0.8)]));
    expect(clipped.every((p) => p.$1 <= 1), isTrue);
  });

  test('the outline leaves out the cut along the tile edge', () {
    final runs = outlineRuns(
      const [(0.5, 0.2), (1.0, 0.2), (1.0, 0.8), (0.5, 0.8)],
      0,
      0,
      1,
      1,
    );
    expect(runs, [
      const [(1.0, 0.8), (0.5, 0.8), (0.5, 0.2), (1.0, 0.2)],
    ]);
  });

  test('positions online map to airports, US callsigns without the K', () {
    const airports = {
      'EGLL': AirportRef('EGLL', 'Heathrow', 51.47, -0.45),
      'KORD': AirportRef('KORD', "O'Hare", 41.97, -87.9),
    };
    ControllerSummary c(String callsign) =>
        ControllerSummary(callsign: callsign, frequency: '', facilityRaw: '');
    final online = atcOnlineByAirport([
      c('EGLL_DEL'),
      c('EGLL_N_TWR'),
      c('ORD_GND'),
      c('LON_CTR'),
    ], airports);
    expect(online['EGLL'], [Facility.tower, Facility.delivery]);
    expect(online['KORD'], [Facility.ground]);
    expect(online.length, 2);
  });
  test(
    'an airport\'s controllers come tower first, without other airports',
    () {
      ControllerSummary c(String callsign) =>
          ControllerSummary(callsign: callsign, frequency: '', facilityRaw: '');
      final at = controllersAtAirport('KORD', [
        c('ORD_GND'),
        c('KORD_TWR'),
        c('EGLL_TWR'),
        c('ORD_CTR'),
      ]);
      expect(at.map((e) => e.callsign), ['KORD_TWR', 'ORD_GND']);
    },
  );
}
