import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/features/map/fallback_tile_provider.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';

class _Fake extends VectorTileProvider {
  final String name;
  int calls = 0;
  bool fail = false;
  int? failStatus;

  _Fake(this.name);

  @override
  Future<Uint8List> provide(TileIdentity tile) async {
    calls++;
    if (fail) {
      throw ProviderException(
        message: '$name down',
        statusCode: failStatus,
        retryable: Retryable.retry,
      );
    }
    return Uint8List.fromList(name.codeUnits);
  }

  @override
  int get maximumZoom => 14;
  @override
  int get minimumZoom => 0;
  @override
  TileOffset get tileOffset => TileOffset.DEFAULT;
}

void main() {
  final tile = TileIdentity(3, 4, 2);
  String body(Uint8List b) => String.fromCharCodes(b);

  test('uses the primary when it works', () async {
    final p = _Fake('primary'), f = _Fake('fallback');
    final provider = FallbackVectorTileProvider(primary: p, fallback: f);
    expect(body(await provider.provide(tile)), 'primary');
    expect(f.calls, 0);
  });

  test(
    'falls back per tile, then skips the dead primary for a while',
    () async {
      var clock = DateTime(2026, 11, 1, 12);
      final p = _Fake('primary')..fail = true, f = _Fake('fallback');
      final provider = FallbackVectorTileProvider(
        primary: p,
        fallback: f,
        tripAfter: 3,
        cooldown: const Duration(minutes: 5),
        now: () => clock,
      );
      for (var i = 0; i < 3; i++) {
        expect(body(await provider.provide(tile)), 'fallback');
      }
      expect(p.calls, 3);
      // Tripped: straight to the fallback.
      expect(body(await provider.provide(tile)), 'fallback');
      expect(p.calls, 3);
      // After the cooldown the primary is tried again.
      p.fail = false;
      clock = clock.add(const Duration(minutes: 6));
      expect(body(await provider.provide(tile)), 'primary');
    },
  );

  test('a missing tile is not a reason to fall back', () async {
    final p = _Fake('primary')
      ..fail = true
      ..failStatus = 404;
    final f = _Fake('fallback');
    final provider = FallbackVectorTileProvider(primary: p, fallback: f);
    await expectLater(
      provider.provide(tile),
      throwsA(isA<ProviderException>()),
    );
    expect(f.calls, 0);
  });
}
