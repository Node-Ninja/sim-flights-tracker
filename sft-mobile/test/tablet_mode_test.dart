import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sim_flights_tracker/app/tablet_frame.dart';
import 'package:sim_flights_tracker/core/geo.dart';
import 'package:sim_flights_tracker/core/settings.dart';
import 'package:sim_flights_tracker/data/models/airport.dart';
import 'package:sim_flights_tracker/data/models/event.dart';
import 'package:sim_flights_tracker/data/models/live.dart';
import 'package:sim_flights_tracker/features/airport/airport_board.dart';
import 'package:sim_flights_tracker/features/events/tablet_events.dart';
import 'package:sim_flights_tracker/features/flights/tablet_flights.dart';
import 'package:sim_flights_tracker/features/tablet/tablet_widgets.dart';
import 'package:sim_flights_tracker/l10n/generated/app_localizations.dart';
import 'package:sim_flights_tracker/widgets/spotlight.dart';

const _airports = {
  'EGLL': AirportRef('EGLL', 'London Heathrow Airport', 51.47, -0.45),
  'EHAM': AirportRef('EHAM', 'Amsterdam Schiphol Airport', 52.31, 4.76),
};

FlightSummary _flight(
  String callsign,
  double lat,
  double lon, {
  int speed = 400,
  String dep = 'EHAM',
  String arr = 'EGLL',
  String? type,
}) => FlightSummary(
  callsign: callsign,
  latitude: lat,
  longitude: lon,
  groundspeed: speed,
  altitude: 10000,
  heading: 0,
  departure: dep,
  arrival: arr,
  aircraftType: type,
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('airport boards', () {
    test('arrivals: on the ground first, then soonest, not departed last', () {
      final boards = AirportBoards.of(
        [
          _flight('FAR', 52, 2.5),
          _flight('NEAR', 51.5, -0.3, speed: 150),
          _flight('DOWN', 51.47, -0.45, speed: 20),
          _flight('GATE', 52.31, 4.76, speed: 0),
        ],
        'EGLL',
        _airports,
      );
      expect(boards.arrivals.map((e) => e.flight.callsign), [
        'DOWN',
        'NEAR',
        'FAR',
        'GATE',
      ]);
      expect(boards.arrivals.first.status, BoardStatus.landed);
      expect(boards.arrivals[1].status, BoardStatus.finalApproach);
      expect(boards.arrivals[2].status, BoardStatus.descending);
      expect(boards.arrivals.last.status, BoardStatus.notDeparted);
      expect(boards.arrivals.last.eta, isNull);
      expect(boards.arrivals[1].eta, isNotNull);
      expect(boards.departures, isEmpty);
    });

    test('departures: from the gate outwards', () {
      final boards = AirportBoards.of(
        [
          _flight('GONE', 52, 3, dep: 'EGLL', arr: 'EHAM'),
          _flight('ROLL', 51.47, -0.45, speed: 30, dep: 'EGLL', arr: 'EHAM'),
          _flight('PARK', 51.47, -0.45, speed: 0, dep: 'EGLL', arr: 'EHAM'),
        ],
        'EGLL',
        _airports,
      );
      expect(boards.departures.map((e) => e.status), [
        BoardStatus.atGate,
        BoardStatus.taxiing,
        BoardStatus.departed,
      ]);
    });
  });

  group('flights table', () {
    final flights = [
      _flight('BAW1', 52, 3, type: 'A320'),
      _flight('CES1', 51.6, 1, type: 'C172'),
      _flight('HEL1', 51.47, -0.45, speed: 20, type: 'H145'),
    ];

    test('filters by aircraft kind, airport and search', () {
      List<String> names(List<FlightRow> rows) =>
          rows.map((r) => r.flight.callsign).toList();
      expect(
        names(filterFlights(flights, _airports, kind: KindFilter.airliner)),
        ['BAW1'],
      );
      expect(names(filterFlights(flights, _airports, kind: KindFilter.ga)), [
        'CES1',
      ]);
      expect(names(filterFlights(flights, _airports, query: 'H145')), ['HEL1']);
      expect(filterFlights(flights, _airports, airport: 'KJFK'), isEmpty);
    });

    test('sorts both ways', () {
      List<String> names(List<FlightRow> rows) =>
          rows.map((r) => r.flight.callsign).toList();
      expect(
        names(
          filterFlights(
            flights,
            _airports,
            sort: FlightSort.speed,
            ascending: false,
          ),
        ).last,
        'HEL1',
      );
      expect(
        names(filterFlights(flights, _airports, sort: FlightSort.speed)).first,
        'HEL1',
      );
    });
  });

  test('event filters use the viewer\'s days', () {
    final now = DateTime(2026, 11, 4, 12);
    EventSummary event(int id, DateTime start) => EventSummary(
      id: id,
      name: '$id',
      start: start.toUtc(),
      end: start.add(const Duration(hours: 2)).toUtc(),
      poster: '',
    );
    final events = [
      event(1, DateTime(2026, 11, 4, 18)),
      event(2, DateTime(2026, 11, 7, 18)),
      event(3, DateTime(2026, 11, 12, 18)),
    ];
    List<int> ids(EventFilter f) =>
        filterEvents(events, f, {3}, now).map((e) => e.id).toList();
    expect(ids(EventFilter.all), [1, 2, 3]);
    expect(ids(EventFilter.today), [1]);
    expect(ids(EventFilter.thisWeek), [1, 2]);
    expect(ids(EventFilter.reminders), [3]);
  });

  test('the rail highlights the right tab and keeps it for shared pages', () {
    expect(railIndexFor('/map'), 3);
    expect(railIndexFor('/map/world'), 3);
    expect(railIndexFor('/schedule'), 4);
    expect(railIndexFor('/settings'), 5);
    expect(railIndexFor('/profile/sign-in'), 5);
    expect(railIndexFor('/flight/BAW1'), isNull);
    expect(railIndexFor('/airport/EGLL'), isNull);
  });

  test('a point falls inside a sector ring', () {
    const ring = [(0.0, 0.0), (0.0, 10.0), (10.0, 10.0), (10.0, 0.0)];
    expect(pointInRing(5, 5, ring), isTrue);
    expect(pointInRing(15, 5, ring), isFalse);
  });

  test('the map stays dark when asked, and it persists', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    final first = container();
    expect(first.read(settingsProvider).mapAlwaysDark, isFalse);
    first.read(settingsProvider.notifier).setMapAlwaysDark(true);
    // Changing the language keeps it.
    first.read(settingsProvider.notifier).setLanguage(null);
    expect(first.read(settingsProvider).mapAlwaysDark, isTrue);
    expect(container().read(settingsProvider).mapAlwaysDark, isTrue);
  });

  testWidgets('a pane title shrinks rather than wrapping when it is tight', (
    tester,
  ) async {
    Future<double> height(double width) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: const PaneTitle(eyebrow: 'E', title: 'Live network'),
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(PaneTitle)).height;
    }

    final roomy = await height(800);
    expect(await height(120), lessThanOrEqualTo(roomy));
  });

  testWidgets('a tip lines up with its target beside the rail', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final target = GlobalKey();
    final endTarget = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => Row(
          children: [
            const SizedBox(width: 88),
            Expanded(child: child!),
          ],
        ),
        home: Stack(
          children: [
            Positioned(
              left: 200,
              top: 300,
              child: SizedBox(key: target, width: 100, height: 40),
            ),
            Positioned(
              right: 50,
              top: 300,
              child: SizedBox(key: endTarget, width: 100, height: 40),
            ),
          ],
        ),
      ),
    );
    final context = tester.element(find.byKey(target));
    unawaited(
      showSpotlight(
        context,
        targets: [
          SpotlightTarget(target, 'first'),
          SpotlightTarget(endTarget, 'second', alignEnd: true),
        ],
        title: 'Title',
        message: 'Message',
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    Rect label(String text) => tester.getRect(
      find
          .ancestor(of: find.text(text), matching: find.byType(Container))
          .first,
    );
    // Inflated by 6 around the target; the screen is 1280 wide.
    expect(label('FIRST').left, 88 + 200 - 6);
    expect(label('SECOND').right, 1280 - 50 + 6);
  });
}
