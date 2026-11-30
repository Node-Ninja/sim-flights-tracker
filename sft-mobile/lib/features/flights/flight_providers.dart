import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/live_data_provider.dart';
import '../../data/models/flight.dart';
import '../../data/sft_api.dart';

/// Full flight details; re-fetched whenever live data refreshes.
final flightProvider = FutureProvider.autoDispose.family<Flight?, String>((
  ref,
  callsign,
) {
  ref.watch(liveDataProvider.select((s) => s.value?.fetchedAt));
  return ref.read(sftApiProvider).flight(callsign, ref.watch(networkProvider));
});

final flightTrackProvider = FutureProvider.autoDispose
    .family<FlightTrack, String>((ref, callsign) {
      ref.watch(liveDataProvider.select((s) => s.value?.fetchedAt));
      return ref
          .read(sftApiProvider)
          .flightTrack(callsign, ref.watch(networkProvider));
    });

final airlineProvider = FutureProvider.family<Airline?, String>(
  (ref, icao) => ref.read(sftApiProvider).airline(icao),
);

final aircraftProvider = FutureProvider.family<Aircraft?, String>(
  (ref, icao) => ref.read(sftApiProvider).aircraft(icao),
);
