import 'json.dart';

class FlightPlan {
  final String? departure;
  final String? arrival;
  final String alternate;
  final String altitude;
  final String aircraftFaa;
  final String aircraftShort;
  final String route;

  const FlightPlan({
    this.departure,
    this.arrival,
    required this.alternate,
    required this.altitude,
    required this.aircraftFaa,
    required this.aircraftShort,
    required this.route,
  });

  factory FlightPlan.fromJson(Json json) => FlightPlan(
    departure: strOrNull(json['departure']),
    arrival: strOrNull(json['arrival']),
    alternate: str(json['alternate']),
    altitude: str(json['altitude']),
    aircraftFaa: str(json['aircraftFaa']),
    aircraftShort: str(json['aircraftShort']),
    route: str(json['route']),
  );
}

class Flight {
  final int id;
  final String pilotName;
  final String callsign;
  final double latitude;
  final double longitude;
  final int altitude;
  final int heading;
  final int groundSpeed;
  final String transponder;
  final FlightPlan? flightPlan;

  const Flight({
    required this.id,
    required this.pilotName,
    required this.callsign,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.heading,
    required this.groundSpeed,
    required this.transponder,
    this.flightPlan,
  });

  factory Flight.fromJson(Json json) => Flight(
    id: integer(json['id']),
    pilotName: str(json['pilotName']),
    callsign: str(json['callsign']),
    latitude: decimal(json['latitude']),
    longitude: decimal(json['longitude']),
    altitude: integer(json['altitude']),
    heading: integer(json['heading']),
    groundSpeed: integer(json['groundSpeed']),
    transponder: str(json['transponder']),
    flightPlan: json['flightPlan'] is Map
        ? FlightPlan.fromJson(
            Map<String, dynamic>.from(json['flightPlan'] as Map),
          )
        : null,
  );
}

class TrackPoint {
  final double latitude;
  final double longitude;
  final int timestamp;

  /// Feet.
  final int altitude;

  const TrackPoint(
    this.latitude,
    this.longitude,
    this.timestamp, {
    this.altitude = 0,
  });
}

class FlightTrack {
  final String callsign;
  final List<TrackPoint> points;

  const FlightTrack(this.callsign, this.points);

  factory FlightTrack.fromJson(Json json) {
    final points = list(
      json['points'],
      (p) => TrackPoint(
        decimal(p['latitude']),
        decimal(p['longitude']),
        integer(p['timestamp']),
        altitude: integer(p['altitude']),
      ),
    )..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return FlightTrack(str(json['callsign']), points);
  }
}

class Airline {
  final String name;
  final String icao;
  final String iata;
  final String callsign;
  final String country;
  final bool isVirtual;

  const Airline({
    required this.name,
    required this.icao,
    required this.iata,
    required this.callsign,
    required this.country,
    this.isVirtual = false,
  });

  factory Airline.fromJson(Json json) => Airline(
    name: str(json['name']),
    icao: str(json['icao']),
    iata: str(json['iata']),
    callsign: str(json['callsign']),
    country: str(json['country']),
    isVirtual: json['isVirtual'] == true,
  );
}

class Aircraft {
  final String icaoCode;
  final String model;
  final String manufacturer;
  final String description;
  final int engines;

  const Aircraft({
    required this.icaoCode,
    required this.model,
    required this.manufacturer,
    required this.description,
    required this.engines,
  });

  String get displayName =>
      [manufacturer, model].where((s) => s.isNotEmpty).join(' ');

  factory Aircraft.fromJson(Json json) => Aircraft(
    icaoCode: str(json['icaoCode']),
    model: str(json['model']),
    manufacturer: str(json['manufacture']),
    description: str(json['description']),
    engines: integer(json['numberEngines']),
  );
}

class ControllerDetails {
  final String name;
  final String callsign;
  final String frequency;
  final int? rating;
  final DateTime? logonTime;
  final List<String> textAtis;
  final String? positionName;

  const ControllerDetails({
    required this.name,
    required this.callsign,
    required this.frequency,
    this.rating,
    this.logonTime,
    this.textAtis = const [],
    this.positionName,
  });

  factory ControllerDetails.fromJson(Json json) {
    final position = json['atcPosition'];
    return ControllerDetails(
      name: str(json['name']),
      callsign: str(json['callsign']),
      frequency: str(json['frequency']),
      rating: json['rating'] == null ? null : integer(json['rating']),
      logonTime: dateTime(json['logonTime']),
      textAtis: strings(json['textAtis']),
      positionName: position is Map
          ? strOrNull(position['composePosition'])
          : null,
    );
  }
}
