import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sim_flights_tracker/core/notice.dart';
import 'package:sim_flights_tracker/core/theme/app_theme.dart';
import 'package:sim_flights_tracker/data/live_data_provider.dart';
import 'package:sim_flights_tracker/data/sft_api.dart';
import 'package:sim_flights_tracker/features/menu/menu_screen.dart';
import 'package:sim_flights_tracker/features/support/donations.dart';
import 'package:sim_flights_tracker/l10n/generated/app_localizations.dart';

class _NoNotice extends NoticeNotifier {
  @override
  Notice? build() => null;
}

Future<void> _pumpMenu(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        networkProvider.overrideWithValue(SimNetwork.vatsim),
        noticeProvider.overrideWith(_NoNotice.new),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: MenuScreen()),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('donations are off on Apple platforms only', () {
    for (final (platform, expected) in [
      (TargetPlatform.android, true),
      (TargetPlatform.iOS, false),
      (TargetPlatform.macOS, false),
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(donationsEnabled, expected, reason: '$platform');
    }
  });

  testWidgets('Menu hides "Buy me a coffee" on iOS', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await _pumpMenu(tester);
    expect(find.byIcon(Icons.coffee_outlined), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Menu shows "Buy me a coffee" on Android', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await _pumpMenu(tester);
    expect(find.byIcon(Icons.coffee_outlined), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });
}
