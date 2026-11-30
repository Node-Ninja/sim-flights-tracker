import 'json.dart';

/// One aircraft in the live-data feed.
class FlightSummary {
  final String callsign;
  final double latitude;
  final double longitude;
  final int groundspeed;
  final int altitude;
  final int heading;
  final String? departure;
  final String? arrival;

  /// ICAO aircraft type (e.g. "A35K") when the live feed provides it.
  final String? aircraftType;

  const FlightSummary({
    required this.callsign,
    required this.latitude,
    required this.longitude,
    required this.groundspeed,
    required this.altitude,
    required this.heading,
    this.departure,
    this.arrival,
    this.aircraftType,
  });

  bool get hasRoute =>
      (departure?.isNotEmpty ?? false) && (arrival?.isNotEmpty ?? false);

  factory FlightSummary.fromJson(Json json) {
    final plan = json['flightPlan'];
    return FlightSummary(
      callsign: str(json['callsign']),
      latitude: decimal(json['latitude']),
      longitude: decimal(json['longitude']),
      groundspeed: integer(json['groundspeed']),
      altitude: integer(json['altitude']),
      heading: integer(json['heading']),
      departure: plan is Map ? strOrNull(plan['departure']) : null,
      arrival: plan is Map ? strOrNull(plan['arrival']) : null,
      // Not in the feed yet; read whichever name the API adds it under.
      aircraftType: plan is Map
          ? strOrNull(
              plan['aircraftShort'] ??
                  plan['aircraft'] ??
                  plan['aircraftType'] ??
                  plan['aircraftFaa'],
            )
          : null,
    );
  }
}

/// Controller position types, derived from the callsign suffix.
enum Facility {
  delivery('DEL', 'Delivery'),
  ground('GND', 'Ground'),
  tower('TWR', 'Tower'),
  approach('APP', 'Approach'),
  departure('DEP', 'Departure'),
  center('CTR', 'Center'),
  service('FSS', 'Flight service'),
  observer('OBS', 'Observer'),
  other('', 'Other');

  final String code;
  final String label;

  const Facility(this.code, this.label);

  static Facility fromCallsign(String callsign) {
    final suffix = callsign.split('_').last.toUpperCase();
    return Facility.values.firstWhere(
      (f) => f.code == suffix,
      orElse: () => Facility.other,
    );
  }
}

class ControllerSummary {
  final String callsign;
  final String frequency;
  final String facilityRaw;
  final double? latitude;
  final double? longitude;

  const ControllerSummary({
    required this.callsign,
    required this.frequency,
    required this.facilityRaw,
    this.latitude,
    this.longitude,
  });

  Facility get facility => Facility.fromCallsign(callsign);

  /// First callsign segment, usually an airport or FIR identifier.
  String get prefix => callsign.split('_').first.toUpperCase();

  factory ControllerSummary.fromJson(Json json) => ControllerSummary(
    callsign: str(json['callsign']),
    frequency: str(json['frequency']),
    facilityRaw: str(json['facility']),
    latitude: decimalOrNull(json['latitude']),
    longitude: decimalOrNull(json['longitude']),
  );
}

class AtisSummary {
  final String callsign;
  final String? code;
  final List<String> lines;

  const AtisSummary({required this.callsign, this.code, this.lines = const []});

  factory AtisSummary.fromJson(Json json) => AtisSummary(
    callsign: str(json['callsign']),
    code: strOrNull(json['atis_code']),
    lines: strings(json['text_atis']),
  );
}

class LiveData {
  final List<FlightSummary> flights;
  final List<ControllerSummary> controllers;
  final List<AtisSummary> atis;
  final DateTime fetchedAt;

  /// Set when the latest refresh failed; the lists are then from the last
  /// successful refresh.
  final String? refreshError;

  const LiveData({
    required this.flights,
    required this.controllers,
    required this.atis,
    required this.fetchedAt,
    this.refreshError,
  });

  List<ControllerSummary> get activeControllers =>
      controllers.where((c) => c.facility != Facility.observer).toList();

  int get observerCount =>
      controllers.where((c) => c.facility == Facility.observer).length;

  LiveData withError(String error) => LiveData(
    flights: flights,
    controllers: controllers,
    atis: atis,
    fetchedAt: fetchedAt,
    refreshError: error,
  );

  factory LiveData.fromJson(Json json) => LiveData(
    flights: list(json['flights'], FlightSummary.fromJson),
    controllers: list(json['controllers'], ControllerSummary.fromJson),
    atis: list(json['atis'], AtisSummary.fromJson),
    fetchedAt: DateTime.now().toUtc(),
  );
}

class Transceiver {
  final double latitude;
  final double longitude;

  const Transceiver(this.latitude, this.longitude);
}

class StationTransceivers {
  final String callsign;
  final List<Transceiver> transceivers;

  const StationTransceivers(this.callsign, this.transceivers);

  factory StationTransceivers.fromJson(Json json) => StationTransceivers(
    str(json['callsign']),
    list(
      json['transceivers'],
      (t) => Transceiver(decimal(t['latDeg']), decimal(t['lonDeg'])),
    ),
  );
}
