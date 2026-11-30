import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/data/models/airport.dart';
import 'package:sim_flights_tracker/data/models/live.dart';
import 'package:sim_flights_tracker/features/map/map_filter.dart';

FlightSummary _flight(
  String callsign, {
  String? type,
  int altitude = 35000,
  int groundspeed = 450,
  String? departure,
  String? arrival,
  double lat = 0,
  double lon = 0,
}) => FlightSummary(
  callsign: callsign,
  latitude: lat,
  longitude: lon,
  groundspeed: groundspeed,
  altitude: altitude,
  heading: 0,
  departure: departure,
  arrival: arrival,
  aircraftType: type,
);

void main() {
  test('groups come from the filed type', () {
    expect(TrafficGroup.of('A20N'), TrafficGroup.airliners);
    expect(TrafficGroup.of('H/B744/L'), TrafficGroup.airliners);
    expect(TrafficGroup.of('AT76'), TrafficGroup.airliners);
    expect(TrafficGroup.of('C172'), TrafficGroup.lightGa);
    expect(TrafficGroup.of('PC12'), TrafficGroup.lightGa);
    expect(TrafficGroup.of('EC35'), TrafficGroup.helicopters);
    expect(TrafficGroup.of('C25A'), isNull);
    expect(TrafficGroup.of(null), isNull);
  });

  test('every part of the filter has to match', () {
    const filter = MapFilter(
      group: TrafficGroup.airliners,
      airlines: {'SAA'},
      minLevel: 200,
      phases: {FlightPhase.cruising},
    );
    expect(
      filter.matches(_flight('SAA234', type: 'A359'), FlightPhase.cruising),
      isTrue,
    );
    expect(
      filter.matches(_flight('BAW234', type: 'A359'), FlightPhase.cruising),
      isFalse,
    );
    expect(
      filter.matches(
        _flight('SAA234', type: 'A359', altitude: 12000),
        FlightPhase.cruising,
      ),
      isFalse,
    );
    expect(
      filter.matches(_flight('SAA234', type: 'C172'), FlightPhase.cruising),
      isFalse,
    );
    expect(
      filter.matches(_flight('SAA234', type: 'A359'), FlightPhase.climbing),
      isFalse,
    );
    expect(filter.activeCount, 4);
  });

  test('the top of the altitude range has no upper limit', () {
    const filter = MapFilter(minLevel: 300);
    expect(filter.matches(_flight('X', altitude: 51000), null), isTrue);
    const capped = MapFilter(maxLevel: 100);
    expect(capped.matches(_flight('X', altitude: 11000), null), isFalse);
    expect(capped.matches(_flight('X', altitude: 0), null), isTrue);
  });

  test('a filter survives a save and load', () {
    const filter = MapFilter(
      group: TrafficGroup.helicopters,
      types: {'EC35'},
      airlines: {'SAA'},
      minLevel: 10,
      maxLevel: 120,
      phases: {FlightPhase.onGround, FlightPhase.descending},
      showAtc: false,
      fadeOthers: true,
    );
    final back = MapFilter.fromJson(filter.toJson());
    expect(back.group, filter.group);
    expect(back.types, filter.types);
    expect(back.airlines, filter.airlines);
    expect(back.minLevel, 10);
    expect(back.maxLevel, 120);
    expect(back.phases, filter.phases);
    expect(back.showAtc, isFalse);
    expect(back.fadeOthers, isTrue);
    expect(MapFilter.fromJson(const {}).isActive, isFalse);
  });

  test('phases from speed, climb rate, or the route when seen once', () {
    expect(
      flightPhase(_flight('X', groundspeed: 12), 0, null),
      FlightPhase.onGround,
    );
    expect(flightPhase(_flight('X'), 1500, null), FlightPhase.climbing);
    expect(flightPhase(_flight('X'), -900, null), FlightPhase.descending);
    expect(flightPhase(_flight('X'), 40, null), FlightPhase.cruising);
    const airports = {
      'FAOR': AirportRef('FAOR', 'Johannesburg', -26.1, 28.2),
      'FACT': AirportRef('FACT', 'Cape Town', -33.9, 18.6),
    };
    final nearFrom = _flight(
      'X',
      altitude: 8000,
      departure: 'FAOR',
      arrival: 'FACT',
      lat: -26.3,
      lon: 28,
    );
    expect(flightPhase(nearFrom, null, airports), FlightPhase.climbing);
    final nearTo = _flight(
      'X',
      altitude: 8000,
      departure: 'FAOR',
      arrival: 'FACT',
      lat: -33.7,
      lon: 18.8,
    );
    expect(flightPhase(nearTo, null, airports), FlightPhase.descending);
  });
}
