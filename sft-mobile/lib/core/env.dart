import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Values read from the bundled `.env.production` file.
///
/// No silent fallbacks: a missing key should fail loudly at startup rather
/// than send production users to a development server.
class Env {
  const Env._();

  static const fileName = '.env.production';

  static String get apiHost => dotenv.get('SFT_SERVER_URL');
  static String get vatsimAuthServer => dotenv.get('VATSIM_AUTH_SERVER_URL');
  static String get vatsimClientId => dotenv.get('VATSIM_CLIENT_ID');
  static String get authRedirectUrl => dotenv.get('SFT_AUTH_RECIRECT_URL');
  static String get notificationsHost =>
      dotenv.get('SFT_NOTIFICATIONS_SERVER_URL');

  /// Map tiles: `{z}/{x}/{y}` URL templates for OpenMapTiles-schema vector
  /// tiles. `MAP_TILES_URL` is the main source (OpenFreeMap, or our own tile
  /// server); MapTiler (`MAPTILER_KEY`) is the fallback, or the only source
  /// when `MAP_TILES_URL` isn't set.
  static String? get mapTilesUrl {
    final url = dotenv.maybeGet('MAP_TILES_URL')?.trim() ?? '';
    return url.isEmpty ? null : url;
  }

  static String? get mapTilerTilesUrl {
    final key = dotenv.maybeGet('MAPTILER_KEY')?.trim() ?? '';
    return key.isEmpty
        ? null
        : 'https://api.maptiler.com/tiles/v3/{z}/{x}/{y}.pbf?key=$key';
  }

  /// Debug-only App Check token, passed with
  /// `--dart-define=APP_CHECK_DEBUG_TOKEN=<uuid>` so it is never bundled.
  static const appCheckDebugToken = String.fromEnvironment(
    'APP_CHECK_DEBUG_TOKEN',
  );
}
