import 'json.dart';

class VatsimUser {
  final String cid;
  final String fullName;
  final String firstName;
  final String lastName;
  final String country;
  final String countryCode;
  final String division;
  final String pilotRating;
  final String controllerRating;

  const VatsimUser({
    required this.cid,
    required this.fullName,
    required this.firstName,
    required this.lastName,
    required this.country,
    required this.countryCode,
    required this.division,
    required this.pilotRating,
    required this.controllerRating,
  });

  String get initials {
    final parts = [firstName, lastName].where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) {
      return fullName.isEmpty ? '?' : fullName[0].toUpperCase();
    }
    return parts.map((s) => s[0].toUpperCase()).join();
  }

  factory VatsimUser.fromJson(Json json) => VatsimUser(
    cid: str(json['cid']),
    fullName: str(json['fullName']),
    firstName: str(json['firstName']),
    lastName: str(json['lastName']),
    country: str(json['country']),
    countryCode: str(json['countryCode']),
    division: str(json['division']),
    pilotRating: str(json['pilotRating']),
    controllerRating: str(json['controllerRating']),
  );
}

class VatsimHours {
  final double pilot;
  final double atc;
  final double sup;

  const VatsimHours(this.pilot, this.atc, this.sup);

  factory VatsimHours.fromJson(Json json) => VatsimHours(
    decimal(json['pilot']),
    decimal(json['atc']),
    decimal(json['sup']),
  );
}

/// A connection in the flight or ATC history.
class SessionItem {
  /// The network's connection id; filed flight plans point back to it.
  final int? id;
  final String callsign;
  final DateTime? start;
  final DateTime? end;
  final String server;

  /// What the controller did, for ATC sessions.
  final AtcStats? atc;

  const SessionItem({
    this.id,
    required this.callsign,
    this.start,
    this.end,
    required this.server,
    this.atc,
  });

  Duration? get duration =>
      (start != null && end != null) ? end!.difference(start!) : null;

  factory SessionItem.fromJson(Json json, [AtcStats? atc]) => SessionItem(
    id: json['id'] == null ? null : integer(json['id']),
    callsign: str(json['callsign']),
    start: dateTime(json['start']),
    end: dateTime(json['end']),
    server: str(json['server']),
    atc: atc,
  );

  /// ATC history items wrap the session in a `connection` object, next to
  /// the session's counters.
  factory SessionItem.fromAtcJson(Json json) => json['connection'] is Map
      ? SessionItem.fromJson(
          Map<String, dynamic>.from(json['connection'] as Map),
          AtcStats.fromJson(json),
        )
      : SessionItem.fromJson(json);
}

class AtcStats {
  final int aircraftSeen;
  final int aircraftTracked;
  final int squawksAssigned;

  const AtcStats({
    required this.aircraftSeen,
    required this.aircraftTracked,
    required this.squawksAssigned,
  });

  factory AtcStats.fromJson(Json json) => AtcStats(
    aircraftSeen: integer(json['aircraftseen']),
    aircraftTracked: integer(json['aircrafttracked']),
    squawksAssigned: integer(json['squawksassigned']),
  );
}

/// A flight plan filed on an earlier flight (`/history/plans`).
class PastFlightPlan {
  /// The flight session it was filed on ([SessionItem.id]).
  final int connectionId;
  final String callsign;
  final String flightType;
  final String aircraft;
  final String departure;
  final String arrival;
  final String alternate;
  final String altitude;
  final String cruiseSpeed;
  final String departureTime;
  final Duration enRoute;
  final Duration fuel;
  final String squawk;
  final String route;
  final String remarks;

  const PastFlightPlan({
    required this.connectionId,
    required this.callsign,
    required this.flightType,
    required this.aircraft,
    required this.departure,
    required this.arrival,
    required this.alternate,
    required this.altitude,
    required this.cruiseSpeed,
    required this.departureTime,
    required this.enRoute,
    required this.fuel,
    required this.squawk,
    required this.route,
    required this.remarks,
  });

  factory PastFlightPlan.fromJson(Json json) => PastFlightPlan(
    connectionId: integer(json['connectionId']),
    callsign: str(json['callSign']),
    flightType: str(json['flightType']),
    aircraft: str(json['aircraft']),
    departure: str(json['departure']),
    arrival: str(json['arrival']),
    alternate: str(json['alternate']),
    altitude: str(json['altitude']),
    cruiseSpeed: str(json['cruiseSpeed']),
    departureTime: str(json['departureTime']),
    enRoute: Duration(
      hours: integer(json['hoursEnRoute']),
      minutes: integer(json['minutesEnRoute']),
    ),
    fuel: Duration(
      hours: integer(json['hoursFuel']),
      minutes: integer(json['minutesFuel']),
    ),
    squawk: str(json['assignedSquawk']),
    route: str(json['route']),
    remarks: str(json['remarks']),
  );
}
