import 'package:intl/intl.dart';

final _thousands = NumberFormat.decimalPattern('en');

String thousands(num value) => _thousands.format(value);

/// Altitude as a flight level above 18,000 ft, otherwise in feet.
String altitudeLabel(int feet) => feet >= 18000
    ? 'FL${(feet / 100).round().toString().padLeft(3, '0')}'
    : '${thousands(feet)} ft';

String headingLabel(int degrees) =>
    '${(degrees % 360).toString().padLeft(3, '0')}°';

/// Normalises frequencies such as "122.8" to three decimals.
String frequencyLabel(String raw) {
  final value = double.tryParse(raw);
  return value == null ? raw : value.toStringAsFixed(3);
}

/// The airline ICAO code from a callsign like "QFA1", if it looks like one.
String? airlineIcao(String callsign) {
  final match = RegExp(r'^([A-Z]{3})\d').firstMatch(callsign.toUpperCase());
  return match?.group(1);
}

String airlineLogoUrl(String icao) =>
    'https://flightaware.com/images/airline_logos/90p/$icao.png';
