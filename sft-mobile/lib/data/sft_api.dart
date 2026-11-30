import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/env.dart';
import 'models/airport.dart';
import 'models/booking.dart';
import 'models/event.dart';
import 'models/flight.dart';
import 'models/json.dart';
import 'models/live.dart';
import 'models/vatsim_user.dart';

enum SimNetwork {
  vatsim('VATSIM'),
  ivao('IVAO');

  final String label;

  const SimNetwork(this.label);
}

enum ApiErrorKind {
  offline,
  timeout,
  refused,
  server,
  empty,
  alertsRefused,
  unknown,
}

/// A failed backend call. The message shown to the user is chosen per
/// language by `describeError` from [kind].
class ApiException implements Exception {
  final ApiErrorKind kind;
  final int? statusCode;

  /// Text from the server, when it sent one (notifications server only).
  final String? message;

  const ApiException(this.kind, {this.statusCode, this.message});

  @override
  String toString() => 'ApiException($kind, $statusCode, $message)';
}

/// Sends the Firebase App Check token as a bearer token on every request.
class AppCheckInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!options.headers.containsKey('Authorization')) {
      try {
        final token = await FirebaseAppCheck.instance.getToken();
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
      } catch (_) {
        // Without a token the backend rejects the call; that error surfaces
        // through the normal response path.
      }
    }
    handler.next(options);
  }
}

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiHost,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  dio.interceptors.add(AppCheckInterceptor());
  return dio;
});

final sftApiProvider = Provider<SftApi>(
  (ref) => SftApi(ref.watch(dioProvider)),
);

// Test builds can read VATSIM ATC Bookings straight from VATSIM, before the
// backend serves it: --dart-define=BOOKINGS_DIRECT=true
const _bookingsDirect = bool.fromEnvironment('BOOKINGS_DIRECT');

/// Client for the Sim Flights Tracker backend (`/api/v2`).
class SftApi {
  final Dio _dio;

  SftApi(this._dio);

  Future<Object?> _call(String method, String path, {Object? body}) async {
    try {
      final res = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(method: method),
      );
      final data = res.data;
      if (data is String) {
        if (data.isEmpty || data == 'null') return null;
        try {
          return jsonDecode(data);
        } on FormatException {
          return data;
        }
      }
      return data;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final kind = switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout => ApiErrorKind.offline,
        DioExceptionType.receiveTimeout => ApiErrorKind.timeout,
        _ when code == 401 || code == 403 => ApiErrorKind.refused,
        _ when code != null => ApiErrorKind.server,
        _ => ApiErrorKind.unknown,
      };
      throw ApiException(kind, statusCode: code);
    }
  }

  Json? _object(Object? data) =>
      data is Map ? Map<String, dynamic>.from(data) : null;

  Future<LiveData> liveData(SimNetwork network) async {
    final json = _object(
      await _call('POST', '/api/v2/${network.name}/live-data'),
    );
    if (json == null) throw const ApiException(ApiErrorKind.empty);
    return LiveData.fromJson(json);
  }

  Future<Flight?> flight(String callsign, SimNetwork network) async {
    final json = _object(
      await _call('POST', '/api/v2/${network.name}/flights/$callsign'),
    );
    return json == null ? null : Flight.fromJson(json);
  }

  /// The flight a VATSIM member is connected with, or null when they aren't
  /// flying.
  Future<Flight?> memberFlight(String cid) async {
    final json = _object(
      await _call('POST', '/api/v2/vatsim/members/$cid/flight'),
    );
    return json == null ? null : Flight.fromJson(json);
  }

  Future<FlightTrack> flightTrack(String callsign, SimNetwork network) async {
    final json = _object(
      await _call('POST', '/api/v2/${network.name}/flights/$callsign/track'),
    );
    return json == null
        ? FlightTrack(callsign, const [])
        : FlightTrack.fromJson(json);
  }

  Future<ControllerDetails?> controller(
    String callsign,
    SimNetwork network,
  ) async {
    final json = _object(
      await _call('POST', '/api/v2/${network.name}/atc/$callsign'),
    );
    return json == null ? null : ControllerDetails.fromJson(json);
  }

  /// Upcoming VATSIM ATC bookings, cached by the backend from VATSIM ATC
  /// Bookings. VATSIM only: IVAO's bookings need an API key.
  Future<List<AtcBooking>> atcBookings() async {
    final data = _bookingsDirect
        ? (await Dio().get<Object?>(
            'https://atc-bookings.vatsim.net/api/booking',
          )).data
        : await _call('POST', '/api/v2/vatsim/bookings');
    return data is List
        ? data
              .whereType<Map>()
              .map((e) => AtcBooking.fromJson(Map<String, dynamic>.from(e)))
              .nonNulls
              .toList()
        : const [];
  }

  Future<List<StationTransceivers>> transceivers() async => list(
    await _call('POST', '/api/v2/vatsim/transceivers'),
    StationTransceivers.fromJson,
  );

  Future<Airport?> airport(String icao) async {
    final json = _object(await _call('GET', '/api/v2/airport/$icao'));
    return json == null ? null : Airport.fromJson(json);
  }

  Future<List<Airport>> searchAirports(String query) async => list(
    await _call('POST', '/api/v2/airport/${Uri.encodeComponent(query)}'),
    Airport.fromJson,
  );

  Future<String?> metar(String icao) async {
    final data = await _call('POST', '/api/v2/vatsim/metar/$icao');
    return data is String && data.trim().isNotEmpty ? data.trim() : null;
  }

  Future<Airline?> airline(String icao) async {
    final json = _object(await _call('GET', '/api/v2/airline/$icao'));
    return json == null ? null : Airline.fromJson(json);
  }

  Future<Aircraft?> aircraft(String icao) async {
    final json = _object(await _call('GET', '/api/v2/aircraft/$icao'));
    return json == null ? null : Aircraft.fromJson(json);
  }

  Future<List<EventSummary>> events(SimNetwork network) async => list(
    await _call('POST', '/api/v2/${network.name}/events'),
    EventSummary.fromJson,
  );

  Future<EventDetails?> eventDetails(int id, SimNetwork network) async {
    final json = _object(
      await _call('POST', '/api/v2/${network.name}/events/$id'),
    );
    return json == null ? null : EventDetails.fromJson(json);
  }

  // VATSIM account

  Future<String?> startVatsimAuth() async {
    final data = await _call('POST', '/api/v2/vatsim/auth/start');
    return data?.toString();
  }

  Future<VatsimUser?> vatsimUser(String authId) async {
    final json = _object(
      await _call('POST', '/api/v2/vatsim/user/details/$authId'),
    );
    return json == null ? null : VatsimUser.fromJson(json);
  }

  Future<void> vatsimLogout(String authId) =>
      _call('POST', '/api/v2/vatsim/user/logout/$authId');

  Future<VatsimHours?> vatsimHours(String cid) async {
    final json = _object(
      await _call('POST', '/api/v2/vatsim/history/hours/$cid'),
    );
    return json == null ? null : VatsimHours.fromJson(json);
  }

  Future<List<SessionItem>> flightHistory(String cid, {int offset = 0}) async {
    final json = _object(
      await _call('POST', '/api/v2/vatsim/history/flights/$cid/$offset'),
    );
    return list(json?['items'], SessionItem.fromJson);
  }

  /// Plans filed on the latest flights (about 50), matched to flights by
  /// [PastFlightPlan.connectionId].
  Future<List<PastFlightPlan>> flightPlanHistory(String cid) async => list(
    await _call('POST', '/api/v2/vatsim/history/plans/$cid'),
    PastFlightPlan.fromJson,
  );

  Future<List<SessionItem>> atcHistory(String cid) async {
    final json = _object(
      await _call('POST', '/api/v2/vatsim/history/atc/$cid'),
    );
    return list(json?['items'], SessionItem.fromAtcJson);
  }

  // Feature requests

  Future<void> submitSuggestion({
    required String submitter,
    required String title,
    required String description,
    required SimNetwork network,
  }) => _call(
    'POST',
    '/api/v2/suggestions',
    body: {
      'submitter': submitter,
      'title': title,
      'description': description,
      'simNetwork': network.name,
    },
  );

  // Push notifications (ATC alerts). Device tokens are registered with the
  // main API; subscriptions live on the separate notifications server.

  Future<String?> registerDeviceToken(String token) async {
    final data = await _call(
      'POST',
      '/api/v2/messaging/token/register',
      body: {
        'token': token,
        'platform': Platform.operatingSystem,
        'device': Platform.operatingSystemVersion,
      },
    );
    return data?.toString();
  }

  Future<String?> updateDeviceToken({
    required String tokenId,
    required String oldToken,
    required String newToken,
  }) async {
    final data = await _call(
      'POST',
      '/api/v2/messaging/token/update',
      body: {'tokenId': tokenId, 'oldToken': oldToken, 'newToken': newToken},
    );
    return data?.toString();
  }

  String get _alerts => Env.notificationsHost;

  Future<List<AlertSubscription>> alertSubscriptions(
    String tokenId,
    SimNetwork network,
  ) async {
    final json = _object(
      await _call(
        'POST',
        '$_alerts/api/v1/subscriptions/all',
        body: {
          'tokenId': tokenId,
          'subscriptionData': {'simNetwork': network.name},
        },
      ),
    );
    _checkCode(json);
    return list(json?['Subscriptions'], AlertSubscription.fromJson);
  }

  Future<void> subscribeAlert(
    String tokenId, {
    required String callsign,
    required String label,
    required SimNetwork network,
  }) async {
    _checkCode(
      _object(
        await _call(
          'POST',
          '$_alerts/api/v1/subscribe',
          body: {
            'tokenId': tokenId,
            'subscriptionData': {
              'callsign': callsign,
              'callSignText': label,
              'simNetwork': network.name,
              'isActive': true,
            },
          },
        ),
      ),
    );
  }

  Future<void> setAlertActive(
    String tokenId, {
    required String callsign,
    required bool active,
    required SimNetwork network,
  }) async {
    _checkCode(
      _object(
        await _call(
          'POST',
          '$_alerts/api/v1/subscriptions/mute',
          body: {
            'tokenId': tokenId,
            'subscriptionData': {
              'callsign': callsign,
              'simNetwork': network.name,
              'isActive': active,
            },
          },
        ),
      ),
    );
  }

  Future<void> removeAlert(
    String tokenId, {
    required String callsign,
    required SimNetwork network,
  }) async {
    _checkCode(
      _object(
        await _call(
          'POST',
          '$_alerts/api/v1/subscriptions/remove',
          body: {
            'tokenId': tokenId,
            'subscriptionData': {
              'callsign': callsign,
              'simNetwork': network.name,
            },
          },
        ),
      ),
    );
  }

  /// The notifications server answers `{Code, Message}`; a negative or 4xx/5xx
  /// code is a failure even on HTTP 200.
  void _checkCode(Json? json) {
    final code = json == null ? null : integer(json['Code'], 0);
    if (code != null && (code < 0 || code >= 400)) {
      throw ApiException(
        ApiErrorKind.alertsRefused,
        message: strOrNull(json!['Message']),
      );
    }
  }
}

class AlertSubscription {
  final String callsign;
  final String label;
  final bool active;

  const AlertSubscription({
    required this.callsign,
    required this.label,
    required this.active,
  });

  factory AlertSubscription.fromJson(Json json) => AlertSubscription(
    callsign: str(json['callsign']),
    label: str(json['callSignText']),
    active: json['isActive'] != false,
  );
}
