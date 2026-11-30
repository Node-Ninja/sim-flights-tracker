import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sim_flights_tracker/core/settings.dart';
import 'package:sim_flights_tracker/core/theme/app_colors.dart';
import 'package:sim_flights_tracker/core/theme/app_theme.dart';
import 'package:sim_flights_tracker/features/airport/airport_board.dart';
import 'package:sim_flights_tracker/l10n/generated/app_localizations.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<Color?> boardFill(WidgetTester tester, ThemeData theme) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AirportBoardScreen(icao: 'EGLL'),
        ),
      ),
    );
    await tester.pump();
    final panel = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.borderRadius == BorderRadius.circular(18));
    return panel.first.color;
  }

  testWidgets('the phone board follows light mode', (tester) async {
    expect(
      await boardFill(tester, buildAppTheme(AppPalette.light)),
      AppPalette.light.surface,
    );
  });

  testWidgets('the phone board stays an LCD read-out in dark mode', (
    tester,
  ) async {
    expect(await boardFill(tester, buildAppTheme()), AppPalette.dark.display);
  });
}
