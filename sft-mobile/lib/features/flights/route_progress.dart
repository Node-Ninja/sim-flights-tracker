import '../../core/geo.dart';
import '../../data/models/airport.dart';

enum FlightPhase {
  boarding,
  circuits,
  departing,
  enRoute,
  arriving,
  arrived,
  unknown,
}

/// Where a flight is between its departure and arrival airports.
///
/// Travelled is measured from the departure airport to the aircraft and
/// remaining from the aircraft to the arrival airport. The total is their sum,
/// so the three numbers always add up (the old app showed the direct
/// departure-to-arrival distance as the total, which could be smaller than
/// what had already been flown).
class RouteProgress {
  final AirportRef departure;
  final AirportRef arrival;
  final double travelledNm;
  final double remainingNm;
  final FlightPhase phase;
  final Duration? timeToGo;

  const RouteProgress({
    required this.departure,
    required this.arrival,
    required this.travelledNm,
    required this.remainingNm,
    required this.phase,
    this.timeToGo,
  });

  double get totalNm => travelledNm + remainingNm;

  double get fraction => totalNm <= 0 ? 0 : travelledNm / totalNm;

  DateTime? get eta =>
      timeToGo == null ? null : DateTime.now().toUtc().add(timeToGo!);

  static RouteProgress? compute({
    required String? departure,
    required String? arrival,
    required double latitude,
    required double longitude,
    required int groundspeed,
    required Map<String, AirportRef>? airports,
  }) {
    if (airports == null || departure == null || arrival == null) return null;
    final dep = airports[departure.toUpperCase()];
    final arr = airports[arrival.toUpperCase()];
    if (dep == null || arr == null) return null;

    final travelled = distanceNm(
      dep.latitude,
      dep.longitude,
      latitude,
      longitude,
    );
    final remaining = distanceNm(
      latitude,
      longitude,
      arr.latitude,
      arr.longitude,
    );

    final FlightPhase phase;
    if (dep.ident == arr.ident) {
      phase = FlightPhase.circuits;
    } else if (travelled < 1) {
      phase = FlightPhase.boarding;
    } else if (travelled <= 20) {
      phase = FlightPhase.departing;
    } else if (remaining > 30) {
      phase = FlightPhase.enRoute;
    } else if (remaining >= 1 && groundspeed > 100) {
      phase = FlightPhase.arriving;
    } else if (remaining < 1 || groundspeed < 160) {
      phase = FlightPhase.arrived;
    } else {
      phase = FlightPhase.unknown;
    }

    final timeToGo = groundspeed > 50 && phase != FlightPhase.arrived
        ? Duration(seconds: (remaining / groundspeed * 3600).round())
        : null;

    return RouteProgress(
      departure: dep,
      arrival: arr,
      travelledNm: travelled,
      remainingNm: remaining,
      phase: phase,
      timeToGo: timeToGo,
    );
  }
}

/// Short display name for an airport ("London Heathrow" rather than
/// "London Heathrow Airport").
String shortAirportName(AirportRef airport) => airport.name.replaceAll(
  RegExp(
    r'\s+(International\s+)?(Airport|Aerodrome|Airfield)$',
    caseSensitive: false,
  ),
  '',
);
