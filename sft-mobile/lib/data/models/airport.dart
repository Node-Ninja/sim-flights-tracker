import 'json.dart';

class Runway {
  final String lowEnd;
  final String highEnd;
  final int lengthFeet;
  final String surface;
  final bool closed;
  final double? lowLat;
  final double? lowLon;
  final double? highLat;
  final double? highLon;
  final double? lowHeading;

  const Runway({
    required this.lowEnd,
    required this.highEnd,
    required this.lengthFeet,
    required this.surface,
    required this.closed,
    this.lowLat,
    this.lowLon,
    this.highLat,
    this.highLon,
    this.lowHeading,
  });

  String get name => [lowEnd, highEnd].where((e) => e.isNotEmpty).join('/');

  bool get hasCoordinates =>
      lowLat != null && lowLon != null && highLat != null && highLon != null;

  factory Runway.fromJson(Json json) => Runway(
    lowEnd: str(json['le_ident']),
    highEnd: str(json['he_ident']),
    lengthFeet: integer(json['length_ft']),
    surface: str(json['surface']),
    closed: str(json['closed']) == '1',
    lowLat: decimalOrNull(json['le_latitude_deg']),
    lowLon: decimalOrNull(json['le_longitude_deg']),
    highLat: decimalOrNull(json['he_latitude_deg']),
    highLon: decimalOrNull(json['he_longitude_deg']),
    lowHeading: decimalOrNull(json['le_heading_degT']),
  );
}

class RadioFrequency {
  final String type;
  final String description;
  final String megahertz;

  const RadioFrequency(this.type, this.description, this.megahertz);

  factory RadioFrequency.fromJson(Json json) => RadioFrequency(
    str(json['type']),
    str(json['description']),
    str(json['frequency_mhz']),
  );
}

class Navaid {
  final String ident;
  final String name;
  final String type;

  const Navaid(this.ident, this.name, this.type);

  factory Navaid.fromJson(Json json) =>
      Navaid(str(json['ident']), str(json['name']), str(json['type']));
}

class Airport {
  final String ident;
  final String name;
  final String type;
  final String municipality;
  final String countryName;
  final String isoCountry;
  final String isoRegion;
  final String elevationFeet;
  final String gpsCode;
  final String iataCode;
  final double latitude;
  final double longitude;
  final List<RadioFrequency> frequencies;
  final List<Runway> runways;
  final List<Navaid> navaids;

  const Airport({
    required this.ident,
    required this.name,
    required this.type,
    required this.municipality,
    required this.countryName,
    required this.isoCountry,
    required this.isoRegion,
    required this.elevationFeet,
    required this.gpsCode,
    required this.iataCode,
    required this.latitude,
    required this.longitude,
    this.frequencies = const [],
    this.runways = const [],
    this.navaids = const [],
  });

  /// ICAO code where there is one, otherwise the OurAirports ident.
  String get icao => gpsCode.isNotEmpty ? gpsCode : ident;

  factory Airport.fromJson(Json json) {
    final country = json['country'];
    return Airport(
      ident: str(json['ident']),
      name: str(json['name']),
      type: str(json['type']),
      municipality: str(json['municipality']),
      countryName: country is Map ? str(country['name']) : '',
      isoCountry: str(json['iso_country']),
      isoRegion: str(json['iso_region']),
      elevationFeet: str(json['elevation_ft']),
      gpsCode: str(json['gps_code']),
      iataCode: str(json['iata_code']),
      latitude: decimal(json['latitude_deg']),
      longitude: decimal(json['longitude_deg']),
      frequencies: list(json['freqs'], RadioFrequency.fromJson),
      runways: list(
        json['runways'],
        Runway.fromJson,
      ).where((r) => !r.closed).toList(),
      navaids: list(json['navaids'], Navaid.fromJson),
    );
  }
}

/// Lightweight airport record from the bundled airports file, used for names
/// and coordinates without a network call.
class AirportRef {
  final String ident;
  final String name;
  final double latitude;
  final double longitude;

  const AirportRef(this.ident, this.name, this.latitude, this.longitude);
}
