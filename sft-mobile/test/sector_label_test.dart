import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/data/reference_data.dart';

Sector _sector(String name) => Sector(
  icao: 'XXXX',
  name: name,
  boundary: 'XXXX',
  labelLat: 0,
  labelLon: 0,
  ring: const [],
);

void main() {
  test('sector label names', () {
    expect(_sector('Johannesburg').labelName, 'Johannesburg Control');
    expect(
      _sector('Brisbane (Barra) 123.8* (120.15)').labelName,
      'Brisbane (Barra) Control',
    );
    expect(
      _sector('Melbourne (Bindook) 129.8').labelName,
      'Melbourne (Bindook) Control',
    );
    expect(
      _sector('Langen Radar (Hamm) - Langen').labelName,
      'Langen Radar (Hamm)',
    );
    expect(_sector('Cape Town ACC (West)').labelName, 'Cape Town ACC (West)');
    expect(
      _sector('Moscow ACC sector Penza').labelName,
      'Moscow ACC sector Penza',
    );
  });
}
