import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/env.dart';
import '../../core/l10n.dart';
import '../../data/models/vatsim_user.dart';
import '../../data/sft_api.dart';

const _authIdKey = 'vatsim.authId';

/// The page the backend redirects to when VATSIM sign-in finishes.
const authCompletePrefix = 'https://www.simflightstracker.com/oauth/complete';

/// The stored VATSIM auth session id, or null when signed out.
final authIdProvider = AsyncNotifierProvider<AuthIdNotifier, String?>(
  AuthIdNotifier.new,
);

class AuthIdNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_authIdKey);
    return (id == null || id.isEmpty) ? null : id;
  }

  /// Starts a sign-in and returns the VATSIM authorise URL to open.
  Future<Uri> start() async {
    final authId = await ref.read(sftApiProvider).startVatsimAuth();
    if (authId == null || authId.isEmpty) {
      throw LocalizedException((l) => l.signInStartFailed);
    }
    final server = Uri.parse(Env.vatsimAuthServer);
    return server.replace(
      path: '${server.path}/oauth/authorize',
      queryParameters: {
        'client_id': Env.vatsimClientId,
        'redirect_uri': Env.authRedirectUrl,
        'response_type': 'code',
        'scope': 'vatsim_details full_name country',
        'prompt': 'consent',
        'state': authId,
      },
    );
  }

  Future<void> complete(String authId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_authIdKey, authId);
    state = AsyncData(authId);
  }

  Future<void> signOut() async {
    final id = state.value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authIdKey);
    state = const AsyncData(null);
    if (id != null) {
      try {
        await ref.read(sftApiProvider).vatsimLogout(id);
      } catch (_) {
        // Signed out locally either way.
      }
    }
  }
}

final vatsimUserProvider = FutureProvider<VatsimUser?>((ref) async {
  final authId = await ref.watch(authIdProvider.future);
  if (authId == null) return null;
  return ref.read(sftApiProvider).vatsimUser(authId);
});

final vatsimHoursProvider = FutureProvider.family<VatsimHours?, String>(
  (ref, cid) => ref.read(sftApiProvider).vatsimHours(cid),
);

final flightHistoryProvider = FutureProvider.family<List<SessionItem>, String>(
  (ref, cid) => ref.read(sftApiProvider).flightHistory(cid),
);

final flightPlanHistoryProvider =
    FutureProvider.family<List<PastFlightPlan>, String>(
      (ref, cid) => ref.read(sftApiProvider).flightPlanHistory(cid),
    );

final atcHistoryProvider = FutureProvider.family<List<SessionItem>, String>(
  (ref, cid) => ref.read(sftApiProvider).atcHistory(cid),
);
