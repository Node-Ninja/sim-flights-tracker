import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/features/map/aircraft_category.dart';

void main() {
  test('maps ICAO types to silhouette groups', () {
    expect(AircraftCategory.fromType('A35K'), AircraftCategory.wideTwin);
    expect(AircraftCategory.fromType('B744'), AircraftCategory.heavyQuad);
    expect(AircraftCategory.fromType('B38M'), AircraftCategory.narrowBody);
    expect(AircraftCategory.fromType('A20N'), AircraftCategory.narrowBody);
    expect(AircraftCategory.fromType('E190'), AircraftCategory.regionalJet);
    expect(AircraftCategory.fromType('AT76'), AircraftCategory.turboprop);
    expect(AircraftCategory.fromType('C56X'), AircraftCategory.businessJet);
    expect(AircraftCategory.fromType('C172'), AircraftCategory.piston);
    expect(AircraftCategory.fromType('EC35'), AircraftCategory.helicopter);
    expect(AircraftCategory.fromType('F16'), AircraftCategory.military);
  });

  test('reads designators out of FAA-style codes', () {
    expect(AircraftCategory.fromType('H/B744/L'), AircraftCategory.heavyQuad);
    expect(AircraftCategory.fromType('B738/L'), AircraftCategory.narrowBody);
  });

  test('unknown or missing types fall back to the generic icon', () {
    expect(AircraftCategory.fromType(null), isNull);
    expect(AircraftCategory.fromType(''), isNull);
    expect(AircraftCategory.fromType('ZZZZ'), isNull);
  });
}
