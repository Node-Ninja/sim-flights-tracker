import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/router.dart';
import 'app/tablet_frame.dart';
import 'core/analytics.dart';
import 'core/env.dart';
import 'core/l10n.dart';
import 'core/layout.dart';
import 'core/settings.dart';
import 'core/tswana_material_localizations.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/events/reminders.dart';
import 'features/notifications/alerts.dart';
import 'features/support/support_screen.dart';
import 'firebase_options.dart';
import 'widgets/offline_view.dart';

final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

final _lightTheme = buildAppTheme(AppPalette.light);
final _darkTheme = buildAppTheme(AppPalette.dark);

/// Lets a sideloaded release build (shrunk and signed like the Play bundle)
/// reach the API for testing: --dart-define=APP_CHECK_DEBUG=true together
/// with APP_CHECK_DEBUG_TOKEN. Never set for the bundle uploaded to Play,
/// which must attest with Play Integrity.
const _debugAppCheck = !kReleaseMode || bool.fromEnvironment('APP_CHECK_DEBUG');

/// Runs a start-up step that the app can live without, logging a failure
/// instead of letting it stop `main` before the first frame.
Future<void> _optional(String name, Future<void> Function() step) async {
  try {
    await step();
  } catch (e, s) {
    debugPrint('Start-up step "$name" failed: $e');
    FlutterError.reportError(
      FlutterErrorDetails(exception: e, stack: s, library: 'startup'),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: Env.fileName);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Debug and profile builds use the debug provider (with the registered
  // token); only release builds attest with Play Integrity / App Attest.
  // Nothing below may stop the app from opening: a failed optional setup
  // step is reported and skipped (6.0.0 hung on the splash screen when the
  // reminder icon was missing from the release build).
  await _optional('App Check', () async {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: _debugAppCheck
          ? AndroidDebugProvider(
              debugToken: Env.appCheckDebugToken.isEmpty
                  ? null
                  : Env.appCheckDebugToken,
            )
          : const AndroidPlayIntegrityProvider(),
      providerApple: _debugAppCheck
          ? const AppleDebugProvider()
          : const AppleAppAttestProvider(),
    );
  });
  await _optional(
    'Analytics',
    () => FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(
      analyticsEnabled,
    ),
  );

  final prefs = await SharedPreferences.getInstance();
  // Tapping a reminder opens the events list.
  await _optional(
    'Reminders',
    () => initReminders(
      onOpen: () =>
          viewIsTablet ? appRouter.go('/schedule') : appRouter.push('/events'),
    ),
  );

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      // No silent automatic retries: failed loads show an error with a
      // "Try again" button, and live data already polls on its own.
      retry: (_, _) => null,
      child: const SimFlightsTrackerApp(),
    ),
  );
}

class SimFlightsTrackerApp extends ConsumerStatefulWidget {
  const SimFlightsTrackerApp({super.key});

  @override
  ConsumerState<SimFlightsTrackerApp> createState() =>
      _SimFlightsTrackerAppState();
}

class _SimFlightsTrackerAppState extends ConsumerState<SimFlightsTrackerApp> {
  @override
  void initState() {
    super.initState();
    initPushToken(ref);
    // The first tab; later tabs and pages are logged as they open.
    logScreen('/home');
    // Background pushes are shown by the system; show foreground ones here.
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text([n.title, n.body].whereType<String>().join('\n')),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Completes store purchases for the whole session.
    ref.watch(purchasesProvider);
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    return MaterialApp.router(
      scaffoldMessengerKey: scaffoldMessengerKey,
      onGenerateTitle: (context) => 'Sim Flights Tracker',
      debugShowCheckedModeBanner: false,
      locale: language?.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: (preferred, supported) =>
          resolveAppLocale(preferred, supported),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        // Flutter ships no Setswana Material/Cupertino strings.
        TNMaterialLocalizations.delegate,
        FallbackCupertinoLocalizationsDelegate(),
      ],
      // Dates (month and day names) follow the app language.
      builder: (context, child) {
        Intl.defaultLocale = Localizations.localeOf(context).toLanguageTag();
        final colors = context.colors;
        final icons = colors.isLight ? Brightness.dark : Brightness.light;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: icons,
            statusBarBrightness: colors.brightness,
            systemNavigationBarColor: colors.background,
            systemNavigationBarIconBrightness: icons,
          ),
          child: OfflineGate(child: TabletFrame(child: child!)),
        );
      },
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
