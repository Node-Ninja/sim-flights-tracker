import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/data/models/event.dart';
import 'package:sim_flights_tracker/data/models/live.dart';
import 'package:sim_flights_tracker/features/events/event_mode.dart';

FlightSummary _flight(String callsign, String? dep, String? arr) =>
    FlightSummary(
      callsign: callsign,
      latitude: 0,
      longitude: 0,
      groundspeed: 400,
      altitude: 35000,
      heading: 90,
      departure: dep,
      arrival: arr,
    );

EventDetails _details({
  List<String> airports = const [],
  List<EventRoute> routes = const [],
}) => EventDetails(
  id: 1,
  name: 'x',
  link: '',
  shortDescription: '',
  description: '',
  banner: '',
  airports: airports,
  routes: routes,
);

void main() {
  group('EventTraffic', () {
    final traffic = EventTraffic.of(
      [
        _flight('IN', 'YSSY', 'EGLL'),
        _flight('OUT', 'EHAM', 'KJFK'),
        _flight('BOTH', 'egll', 'eham'),
        _flight('OTHER', 'KJFK', 'YSSY'),
        _flight('NOPLAN', null, null),
      ],
      ['EGLL', 'EHAM', 'LFPG'],
    );

    test('flights departing from or arriving at an event airport', () {
      expect(traffic.flights, {'IN', 'OUT', 'BOTH'});
    });

    test('counts per airport, a flight between two counting at both', () {
      expect(traffic.counts, {'EGLL': 2, 'EHAM': 2, 'LFPG': 0});
    });
  });

  group('eventAirports', () {
    test('the listed airports, upper case and without repeats', () {
      expect(eventAirports(_details(airports: ['egll', 'EGLL', 'EHAM'])), [
        'EGLL',
        'EHAM',
      ]);
    });

    test('falls back to the routes\' ends', () {
      expect(
        eventAirports(_details(routes: [const EventRoute('EGLL', 'EHAM', '')])),
        ['EGLL', 'EHAM'],
      );
    });

    test('nothing to show when it has neither', () {
      expect(eventAirports(_details()), isEmpty);
    });
  });
}
