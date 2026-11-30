import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Collection is on in release builds only. Debug and profile builds can
/// opt in with `--dart-define=ANALYTICS=on` (to check events in DebugView).
const analyticsEnabled =
    kReleaseMode || String.fromEnvironment('ANALYTICS') == 'on';

FirebaseAnalytics get _analytics => FirebaseAnalytics.instance;

/// screen_view, as the old app logged on every navigation.
Future<void> logScreen(String name) async {
  if (name.isEmpty) return;
  try {
    await _analytics.logScreenView(screenName: name, screenClass: name);
  } catch (_) {}
}

/// The old app's donate event, sent when "Buy me a coffee" is tapped.
Future<void> logDonateButtonClick() async {
  try {
    await _analytics.logEvent(
      name: 'donate_button_click',
      parameters: {'dateTime': DateTime.now().toIso8601String()},
    );
  } catch (_) {}
}

/// Logs a screen_view for each pushed page, named by its route path
/// ("/flight/:callsign"). Tab switches are logged by the shell.
class ScreenViewObserver extends NavigatorObserver {
  /// Tabs, logged by the shell when switched to (the router also reports
  /// each tab's first page here, which would count them twice).
  static const tabPaths = {'/home', '/control', '/flights', '/map', '/menu'};

  void _log(Route<dynamic>? route) {
    final name = route is PageRoute ? route.settings.name ?? '' : '';
    if (name.startsWith('/') && !tabPaths.contains(name)) logScreen(name);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _log(newRoute);
}
