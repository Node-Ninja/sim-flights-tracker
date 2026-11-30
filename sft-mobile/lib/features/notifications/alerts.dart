import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../data/live_data_provider.dart';
import '../../data/sft_api.dart';

// The backend registers classic FCM registration tokens, so this keeps using
// getToken() rather than the newer FID-based register()/onRegistered flow.
// ignore_for_file: deprecated_member_use

const maxAlerts = 10;

/// The backend's id for this device's FCM token, or null while notifications
/// aren't allowed. Kept current from app start (the messaging backend needs
/// the token to send ATC alerts): registered once, then updated whenever FCM
/// rotates the token.
final alertsDeviceProvider =
    AsyncNotifierProvider<AlertsDeviceNotifier, String?>(
      AlertsDeviceNotifier.new,
    );

class AlertsDeviceNotifier extends AsyncNotifier<String?> {
  // Same keys as the previous app, so upgrading keeps the registered device
  // and its alert subscriptions.
  static const _tokenKey = 'firebaseMessagingToken';
  static const _tokenIdKey = 'firebaseMessagingTokenId';

  @override
  Future<String?> build() async {
    final messaging = FirebaseMessaging.instance;
    final sub = messaging.onTokenRefresh.listen(
      (token) =>
          _sync(token).then((id) => state = AsyncData(id), onError: (_) {}),
    );
    ref.onDispose(sub.cancel);

    final settings = await messaging.getNotificationSettings();
    if (settings.authorizationStatus == AuthorizationStatus.denied ||
        settings.authorizationStatus == AuthorizationStatus.notDetermined) {
      return _storedId;
    }
    final token = await messaging.getToken();
    if (token == null) return _storedId;
    return _sync(token);
  }

  String? get _storedId {
    final id = ref.read(sharedPreferencesProvider).getString(_tokenIdKey);
    return id == null || id.isEmpty ? null : id;
  }

  /// Registers [token] if this device has no id yet, or swaps it in for the
  /// stored one when FCM has rotated it.
  Future<String?> _sync(String token) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final api = ref.read(sftApiProvider);
    final tokenId = _storedId;
    final stored = prefs.getString(_tokenKey);
    if (tokenId != null && stored == token) return tokenId;

    final newId = tokenId == null
        ? await api.registerDeviceToken(token)
        : await api.updateDeviceToken(
            tokenId: tokenId,
            oldToken: stored ?? '',
            newToken: token,
          );
    if (newId == null || newId.isEmpty) return tokenId;
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_tokenIdKey, newId);
    return newId;
  }

  /// Asks for notification permission and registers this device.
  Future<void> enable() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        throw LocalizedException((l) => l.notificationsOffAlerts);
      }
      final token = await messaging.getToken();
      if (token == null) {
        throw LocalizedException((l) => l.pushTokenFailed);
      }
      final tokenId = await _sync(token);
      if (tokenId == null) {
        throw LocalizedException((l) => l.registerFailed);
      }
      return tokenId;
    });
  }
}

/// Run at app start, like the previous app: asks for notification permission
/// once, then registers or refreshes the device token in the background.
Future<void> initPushToken(WidgetRef ref) async {
  try {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  } catch (_) {}
  // Holding a listener keeps the token synced (and onTokenRefresh heard) for
  // the whole session.
  ref.listenManual(alertsDeviceProvider, (_, _) {});
}

final alertSubscriptionsProvider = FutureProvider<List<AlertSubscription>>((
  ref,
) async {
  final tokenId = await ref.watch(alertsDeviceProvider.future);
  if (tokenId == null) return const [];
  return ref
      .read(sftApiProvider)
      .alertSubscriptions(tokenId, ref.watch(networkProvider));
});

/// Create, mute and remove alerts, refreshing the list afterwards.
final alertActionsProvider = Provider<AlertActions>(AlertActions.new);

class AlertActions {
  final Ref ref;

  AlertActions(this.ref);

  Future<String> _tokenId() async {
    final id = await ref.read(alertsDeviceProvider.future);
    if (id == null) throw LocalizedException((l) => l.turnOnAlertsFirst);
    return id;
  }

  Future<void> add({required String callsign, required String label}) async {
    final existing = ref.read(alertSubscriptionsProvider).value ?? const [];
    if (existing.length >= maxAlerts) {
      throw LocalizedException((l) => l.maxAlertsReached('$maxAlerts'));
    }
    if (existing.any((s) => s.callsign == callsign)) {
      throw LocalizedException((l) => l.alertExists(callsign));
    }
    await ref
        .read(sftApiProvider)
        .subscribeAlert(
          await _tokenId(),
          callsign: callsign,
          label: label,
          network: ref.read(networkProvider),
        );
    ref.invalidate(alertSubscriptionsProvider);
  }

  Future<void> setActive(String callsign, bool active) async {
    await ref
        .read(sftApiProvider)
        .setAlertActive(
          await _tokenId(),
          callsign: callsign,
          active: active,
          network: ref.read(networkProvider),
        );
    ref.invalidate(alertSubscriptionsProvider);
  }

  Future<void> remove(String callsign) async {
    await ref
        .read(sftApiProvider)
        .removeAlert(
          await _tokenId(),
          callsign: callsign,
          network: ref.read(networkProvider),
        );
    ref.invalidate(alertSubscriptionsProvider);
  }
}
