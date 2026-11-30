import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/about/about_screen.dart';
import '../features/airport/airport_board.dart';
import '../features/airport/airport_screens.dart';
import '../features/control/control_screen.dart';
import '../features/events/events_screen.dart';
import '../features/flights/flight_details_screen.dart';
import '../features/feedback/feature_request_screen.dart';
import '../features/flights/flights_screen.dart';
import '../features/home/home_screen.dart';
import '../features/map/osm_map_screen.dart';
import '../features/map/world_globe_screen.dart';
import '../features/menu/menu_screen.dart';
import '../features/notifications/alerts_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/profile/vatsim_sign_in_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/stats/stats_screen.dart';
import '../features/support/donations.dart';
import '../features/support/support_screen.dart';
import '../widgets/app_shell.dart';
import 'transitions.dart';
import '../core/analytics.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  observers: [ScreenViewObserver()],
  routes: [
    StatefulShellRoute(
      builder: (context, state, shell) => AppShell(shell: shell),
      navigatorContainerBuilder: (context, shell, children) =>
          FadeThroughTabs(index: shell.currentIndex, children: children),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/control', builder: (_, _) => const ControlScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/flights', builder: (_, _) => const FlightsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/map',
              builder: (_, _) => const OsmMapScreen(),
              routes: [
                // Inside the Map tab, so the nav bar stays.
                GoRoute(
                  path: 'world',
                  pageBuilder: (_, state) => MaterialPage<void>(
                    key: state.pageKey,
                    name: state.fullPath,
                    child: const WorldGlobeScreen(),
                  ),
                ),
              ],
            ),
          ],
        ),
        // The rail's Events tab; phones push /events instead.
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/schedule',
              builder: (_, state) => EventsScreen(
                selectEvent: int.tryParse(
                  state.uri.queryParameters['event'] ?? '',
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/menu', builder: (_, _) => const MenuScreen()),
          ],
        ),
      ],
    ),
    _route(
      '/flight/:callsign',
      (state) =>
          FlightDetailsScreen(callsign: state.pathParameters['callsign']!),
    ),
    _route('/airports', (_) => const AirportSearchScreen()),
    _route(
      '/airport/:icao',
      (state) => AirportDetailsScreen(icao: state.pathParameters['icao']!),
      routes: [
        _route(
          'board',
          (state) => AirportBoardScreen(
            icao: state.pathParameters['icao']!,
            departures: state.uri.queryParameters['show'] == 'departures',
          ),
        ),
      ],
    ),
    _route('/events', (_) => const EventsScreen()),
    _route('/stats', (_) => const StatsScreen()),
    _route('/notifications', (_) => const AlertsScreen()),
    _route('/settings', (_) => const SettingsScreen()),
    _route('/feature-request', (_) => const FeatureRequestScreen()),
    _route('/about', (_) => const AboutScreen()),
    // No tip jar on Apple platforms: a stray link lands on the Menu.
    _route(
      '/support',
      (_) => const SupportScreen(),
      redirect: (_, _) => donationsEnabled ? null : '/menu',
    ),
    _route(
      '/profile',
      (_) => const ProfileScreen(),
      routes: [
        _route(
          'sign-in',
          (state) => VatsimSignInScreen(authUri: state.extra! as Uri),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) =>
      Scaffold(body: Center(child: Text('Page not found: ${state.uri}'))),
);

/// A pushed page. Spelled out as a [MaterialPage] because go_router can
/// fall back to transition-less pages when it doesn't spot the MaterialApp,
/// which made every push an instant cut.
GoRoute _route(
  String path,
  Widget Function(GoRouterState state) build, {
  List<RouteBase> routes = const [],
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: path,
  routes: routes,
  redirect: redirect,
  pageBuilder: (_, state) => MaterialPage<void>(
    key: state.pageKey,
    // The route pattern ("/flight/:callsign"), for screen_view.
    name: state.fullPath,
    arguments: state.extra,
    restorationId: state.pageKey.value,
    child: build(state),
  ),
);
