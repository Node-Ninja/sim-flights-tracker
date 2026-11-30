import 'dart:typed_data';

import 'package:vector_map_tiles/vector_map_tiles.dart';

/// Fetches tiles from [primary] (our free tile source) and, when it fails,
/// from [fallback] (MapTiler), so an outage of the free source doesn't blank
/// the map. After [tripAfter] failures in a row it goes straight to the
/// fallback for [cooldown], instead of waiting on a dead server per tile.
class FallbackVectorTileProvider extends VectorTileProvider {
  final VectorTileProvider primary;
  final VectorTileProvider fallback;
  final int tripAfter;
  final Duration cooldown;

  /// For tests.
  final DateTime Function() now;

  int _failures = 0;
  DateTime? _skipPrimaryUntil;

  FallbackVectorTileProvider({
    required this.primary,
    required this.fallback,
    this.tripAfter = 3,
    this.cooldown = const Duration(minutes: 5),
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;

  bool get usingFallback {
    final until = _skipPrimaryUntil;
    return until != null && now().isBefore(until);
  }

  @override
  Future<Uint8List> provide(TileIdentity tile) async {
    if (!usingFallback) {
      try {
        final bytes = await primary.provide(tile);
        _failures = 0;
        _skipPrimaryUntil = null;
        return bytes;
      } on ProviderException catch (e) {
        // A tile that doesn't exist (bad coordinates) won't exist upstream
        // either.
        if (e.statusCode == 400 || e.statusCode == 404) rethrow;
        _recordFailure();
      } catch (_) {
        _recordFailure();
      }
    }
    return fallback.provide(tile);
  }

  void _recordFailure() {
    _failures++;
    if (_failures >= tripAfter) {
      _skipPrimaryUntil = now().add(cooldown);
      _failures = 0;
    }
  }

  @override
  int get maximumZoom => primary.maximumZoom;

  @override
  int get minimumZoom => primary.minimumZoom;

  @override
  TileOffset get tileOffset => primary.tileOffset;
}
