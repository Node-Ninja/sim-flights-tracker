import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/data/models/live.dart';
import 'package:sim_flights_tracker/features/flights/my_flight.dart';

FlightSummary _flight(String callsign) => FlightSummary(
  callsign: callsign,
  latitude: 0,
  longitude: 0,
  groundspeed: 400,
  altitude: 35000,
  heading: 90,
);

ControllerSummary _atc(String callsign) => ControllerSummary(
  callsign: callsign,
  frequency: '118.100',
  facilityRaw: '',
);

void main() {
  group('findMyFlight', () {
    final flights = [_flight('SAA335'), _flight('QFA1')];

    test('matches the connected callsign, ignoring case', () {
      expect(findMyFlight(flights, 'qfa1')?.callsign, 'QFA1');
    });

    test('nothing when offline', () {
      expect(findMyFlight(flights, null), isNull);
    });

    test('nothing when connected as a controller', () {
      expect(findMyFlight(flights, 'FACT_TWR'), isNull);
    });
  });

  group('destinationControllers', () {
    final online = [
      _atc('FACT_APP'),
      _atc('FACT_TWR'),
      _atc('FACT_N_GND'),
      _atc('FACT_CTR'),
      _atc('FACT_OBS'),
      _atc('FAOR_TWR'),
      _atc('ORD_TWR'),
    ];

    List<String> names(String? arrival) => [
      for (final c in destinationControllers(online, arrival)) c.callsign,
    ];

    test('the airport\'s own positions, lowest first', () {
      expect(names('FACT'), ['FACT_N_GND', 'FACT_TWR', 'FACT_APP']);
    });

    test('US callsigns drop the K', () {
      expect(names('KORD'), ['ORD_TWR']);
    });

    test('none without a destination', () {
      expect(names(null), isEmpty);
      expect(names(''), isEmpty);
    });
  });
}
