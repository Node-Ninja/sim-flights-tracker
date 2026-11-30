import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/live_data_provider.dart';
import '../../data/models/live.dart';
import '../../data/sft_api.dart';
import '../profile/auth.dart';

// Test builds can stand in for a signed-in pilot with the CID of someone
// flying right now: --dart-define=MY_FLIGHT_CID=<cid>
const _testCid = String.fromEnvironment('MY_FLIGHT_CID');

/// The signed-in member's VATSIM CID. Null when signed out, or when another
/// network is showing (the sign-in is VATSIM's).
final myCidProvider = Provider<String?>((ref) {
  if (ref.watch(networkProvider) != SimNetwork.vatsim) return null;
  if (_testCid.isNotEmpty) return _testCid;
  final cid = ref.watch(vatsimUserProvider).value?.cid;
  return cid == null || cid.isEmpty ? null : cid;
});

/// The callsign the member is flying with, checked with every live-data
/// refresh. A failed check keeps the last answer until the next refresh.
final connectedCallsignProvider = FutureProvider.family<String?, String>((
  ref,
  cid,
) async {
  ref.watch(liveDataProvider.select((s) => s.value?.fetchedAt));
  return (await ref.read(sftApiProvider).memberFlight(cid))?.callsign;
}, retry: (_, _) => null);

/// The signed-in pilot's flight in the live data, or null when they aren't
/// flying. Someone connected as a controller has a callsign that matches no
/// flight, so they get nothing.
final myFlightProvider = Provider<FlightSummary?>((ref) {
  final cid = ref.watch(myCidProvider);
  if (cid == null) return null;
  final callsign = ref.watch(connectedCallsignProvider(cid)).value;
  final flights = ref.watch(liveDataProvider.select((s) => s.value?.flights));
  return findMyFlight(flights ?? const [], callsign);
});

FlightSummary? findMyFlight(List<FlightSummary> flights, String? callsign) {
  if (callsign == null) return null;
  final wanted = callsign.toUpperCase();
  return flights.firstWhereOrNull((f) => f.callsign.toUpperCase() == wanted);
}

/// Controllers working the destination airport itself (not the en-route
/// sectors), lowest position first. US callsigns drop the K: ORD_TWR is KORD.
List<ControllerSummary> destinationControllers(
  List<ControllerSummary> controllers,
  String? arrival,
) {
  if (arrival == null || arrival.isEmpty) return const [];
  final icao = arrival.toUpperCase();
  const positions = {
    Facility.delivery,
    Facility.ground,
    Facility.tower,
    Facility.approach,
    Facility.departure,
  };
  return controllers
      .where(
        (c) =>
            positions.contains(c.facility) &&
            (c.prefix == icao || 'K${c.prefix}' == icao),
      )
      .sortedBy<num>((c) => c.facility.index);
}

/// A flight the Map tab should go to the next time it can, set by "Show on
/// map" on Home. The map clears it once it has moved.
final mapFocusProvider = NotifierProvider<MapFocus, String?>(MapFocus.new);

class MapFocus extends Notifier<String?> {
  @override
  String? build() => null;

  void request(String callsign) => state = callsign;

  void clear() => state = null;
}
