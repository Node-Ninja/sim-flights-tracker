import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sim_flights_tracker/core/l10n.dart';
import 'package:sim_flights_tracker/core/settings.dart';
import 'package:sim_flights_tracker/core/theme/app_theme.dart';
import 'package:sim_flights_tracker/core/tswana_material_localizations.dart';
import 'package:sim_flights_tracker/data/models/event.dart';
import 'package:sim_flights_tracker/features/events/reminder_widgets.dart';
import 'package:sim_flights_tracker/features/events/reminders.dart';

class _FakeReminders extends RemindersNotifier {
  final Map<int, Reminder> initial;

  _FakeReminders(this.initial);

  @override
  Future<Map<int, Reminder>> build() async => initial;
}

EventSummary _event(Duration fromNow) {
  final start = DateTime.now().toUtc().add(fromNow);
  return EventSummary(
    id: 1,
    name: 'Frozen Fright: a very long event name that runs over two lines',
    start: start,
    end: start.add(const Duration(hours: 4)),
    poster: '',
  );
}

Future<void> _open(
  WidgetTester tester,
  EventSummary event, {
  Locale locale = const Locale('en'),
  double textScale = 1,
  Map<int, Reminder> reminders = const {},
}) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        remindersProvider.overrideWith(() => _FakeReminders(reminders)),
        timeFormatterProvider.overrideWithValue(const TimeFormatter(false)),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: locale,
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          // Flutter ships no Setswana Material/Cupertino strings.
          TNMaterialLocalizations.delegate,
          const FallbackCupertinoLocalizationsDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          // As main.dart does: dates follow the app language.
          Intl.defaultLocale = Localizations.localeOf(context).toLanguageTag();
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          );
        },
        home: Consumer(
          builder: (context, ref, _) {
            ref.watch(remindersProvider);
            return Scaffold(
              body: TextButton(
                onPressed: () => showReminderSheet(context, event),
                child: const Text('open'),
              ),
            );
          },
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a small phone in $locale at large text', (tester) async {
      await _open(
        tester,
        _event(const Duration(days: 3)),
        locale: locale,
        textScale: 1.5,
        reminders: {
          1: Reminder(
            1,
            DateTime.now().toUtc().add(const Duration(days: 3)),
            const Duration(minutes: 30),
          ),
        },
      );
    });
  }

  testWidgets('moving the lead time updates the timeline', (tester) async {
    await _open(tester, _event(const Duration(days: 3)));
    expect(find.text('15 min'), findsOneWidget);
    await tester.tap(find.text('30'));
    await tester.pumpAndSettle();
    expect(find.text('30 min'), findsOneWidget);
    expect(find.text('15 min'), findsNothing);
  });

  testWidgets('an unchanged reminder cannot be re-saved', (tester) async {
    final event = _event(const Duration(days: 3));
    await _open(
      tester,
      event,
      reminders: {1: Reminder(1, event.start, const Duration(minutes: 30))},
    );
    FilledButton button() =>
        tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button().onPressed, isNull);
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    expect(button().onPressed, isNotNull);
  });

  testWidgets('options that no longer fit are off, with a timeline left', (
    tester,
  ) async {
    await _open(tester, _event(const Duration(minutes: 40)));
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(find.text('15 min'), findsOneWidget);
  });

  testWidgets('under 15 minutes explains why nothing can be set', (
    tester,
  ) async {
    await _open(tester, _event(const Duration(minutes: 10)));
    expect(find.textContaining('too soon'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });
}
