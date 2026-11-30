import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/live_data_provider.dart';
import '../../data/models/event.dart';
import '../../data/models/live.dart';

/// The map's event mode: which live event it's showing.
class EventMode {
  final EventSummary event;

  /// ICAO codes of the event's airports, upper case.
  final List<String> airports;

  /// Hide other traffic altogether, rather than greying it out.
  final bool trafficOnly;

  const EventMode({
    required this.event,
    required this.airports,
    this.trafficOnly = false,
  });
}

/// An event's airports: the ones it lists, or else its routes' two ends.
List<String> eventAirports(EventDetails details) {
  final listed = details.airports.isNotEmpty
      ? details.airports
      : [
          for (final r in details.routes) ...[r.departure, r.arrival],
        ];
  return {
    for (final icao in listed)
      if (icao.isNotEmpty) icao.toUpperCase(),
  }.toList();
}

/// Set by "View on map" on a live event's card. Ends by itself when the event
/// does, or when the network changes.
final eventModeProvider = NotifierProvider<EventModeNotifier, EventMode?>(
  EventModeNotifier.new,
);

class EventModeNotifier extends Notifier<EventMode?> {
  Timer? _end;

  @override
  EventMode? build() {
    ref.watch(networkProvider);
    ref.onDispose(() => _end?.cancel());
    return null;
  }

  void enter(EventSummary event, List<String> airports) {
    final left = event.end.difference(DateTime.now().toUtc());
    if (left.isNegative) return;
    _end?.cancel();
    _end = Timer(left, exit);
    state = EventMode(event: event, airports: airports);
  }

  void setTrafficOnly(bool value) {
    final mode = state;
    if (mode == null) return;
    state = EventMode(
      event: mode.event,
      airports: mode.airports,
      trafficOnly: value,
    );
  }

  void exit() {
    _end?.cancel();
    state = null;
  }
}

/// The traffic an event is drawing right now.
class EventTraffic {
  /// Callsigns of flights departing from or arriving at an event airport.
  final Set<String> flights;

  /// How many of them touch each event airport. A flight between two event
  /// airports counts at both, and once in [flights].
  final Map<String, int> counts;

  const EventTraffic(this.flights, this.counts);

  factory EventTraffic.of(List<FlightSummary> online, List<String> airports) {
    final counts = {for (final icao in airports) icao: 0};
    final flights = <String>{};
    for (final f in online) {
      final dep = f.departure?.toUpperCase();
      final arr = f.arrival?.toUpperCase();
      final touches = {dep, arr}.where(counts.containsKey);
      if (touches.isEmpty) continue;
      flights.add(f.callsign);
      for (final icao in touches) {
        counts[icao!] = counts[icao]! + 1;
      }
    }
    return EventTraffic(flights, counts);
  }
}

/// The current event's traffic, or null outside event mode.
final eventTrafficProvider = Provider<EventTraffic?>((ref) {
  final airports = ref.watch(eventModeProvider.select((m) => m?.airports));
  if (airports == null) return null;
  final flights = ref.watch(liveDataProvider.select((s) => s.value?.flights));
  return EventTraffic.of(flights ?? const [], airports);
});
