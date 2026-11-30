import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/settings.dart';
import 'models/live.dart';
import 'sft_api.dart';

/// The network shown throughout the app, chosen in Settings.
final networkProvider = Provider<SimNetwork>(
  (ref) => ref.watch(settingsProvider.select((s) => s.network)),
);

/// Live flights, controllers and ATIS, refreshed every 20 seconds.
///
/// A failed refresh keeps the last good data and records the error on it, so
/// screens can show a quiet "couldn't refresh" note instead of going blank.
final liveDataProvider = AsyncNotifierProvider<LiveDataNotifier, LiveData>(
  LiveDataNotifier.new,
);

class LiveDataNotifier extends AsyncNotifier<LiveData> {
  static const interval = Duration(seconds: 20);
  Timer? _timer;

  @override
  Future<LiveData> build() async {
    final network = ref.watch(networkProvider);
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => refresh());
    ref.onDispose(() => _timer?.cancel());
    return ref.read(sftApiProvider).liveData(network);
  }

  Future<void> refresh() async {
    try {
      final data = await ref
          .read(sftApiProvider)
          .liveData(ref.read(networkProvider));
      state = AsyncData(data);
    } catch (e, st) {
      final previous = state.value;
      state = previous != null
          ? AsyncData(previous.withError(e.toString()))
          : AsyncError(e, st);
    }
  }
}

/// VATSIM voice transceivers, used to place tower/ground/approach stations on
/// the map. Refreshed with live data.
final transceiversProvider = FutureProvider<List<StationTransceivers>>((
  ref,
) async {
  ref.watch(liveDataProvider.select((s) => s.value?.fetchedAt));
  if (ref.watch(networkProvider) != SimNetwork.vatsim) return const [];
  return ref.read(sftApiProvider).transceivers();
});
