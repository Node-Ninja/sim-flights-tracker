import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/airport.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import 'airport_screens.dart';

/// Where a flight on an airport's board has got to. Live positions are all
/// there is to go on; the feed has no gates, schedules or filed times.
enum BoardStatus {
  // Arrivals, furthest along first.
  landed,
  finalApproach,
  approach,
  descending,
  enRoute,
  notDeparted,
  // Departures, nearest the runway first.
  atGate,
  taxiing,
  departing,
  departed,
}

class BoardEntry {
  final FlightSummary flight;

  /// The other end of the route.
  final String otherIcao;
  final String otherName;
  final BoardStatus status;

  /// To this airport, for arrivals, and from it, for departures.
  final double? distanceNm;

  /// Worked out from position and ground speed; arrivals only.
  final DateTime? eta;

  const BoardEntry({
    required this.flight,
    required this.otherIcao,
    required this.otherName,
    required this.status,
    this.distanceNm,
    this.eta,
  });
}

class AirportBoards {
  final List<BoardEntry> arrivals;
  final List<BoardEntry> departures;

  const AirportBoards(this.arrivals, this.departures);

  /// Sorts the live flights to or from [icao] onto its two boards.
  factory AirportBoards.of(
    List<FlightSummary> flights,
    String icao,
    Map<String, AirportRef>? airports, {
    DateTime? now,
  }) {
    final code = icao.toUpperCase();
    final here = airports?[code];
    final at = now ?? DateTime.now().toUtc();
    String name(String? other) {
      final ref = airports?[other?.toUpperCase()];
      return ref == null ? '' : ref.name.replaceAll(_airportWord, '');
    }

    double? distanceTo(FlightSummary f, AirportRef? ref) => ref == null
        ? null
        : distanceNm(f.latitude, f.longitude, ref.latitude, ref.longitude);

    final arrivals = <BoardEntry>[];
    final departures = <BoardEntry>[];
    for (final f in flights) {
      if (f.arrival?.toUpperCase() == code) {
        final distance = distanceTo(f, here);
        final fromOrigin = distanceTo(f, airports?[f.departure?.toUpperCase()]);
        final status = arrivalStatus(
          distance: distance,
          fromOrigin: fromOrigin,
          groundspeed: f.groundspeed,
        );
        arrivals.add(
          BoardEntry(
            flight: f,
            otherIcao: f.departure ?? '----',
            otherName: name(f.departure),
            status: status,
            distanceNm: distance,
            eta:
                distance != null &&
                    f.groundspeed > 50 &&
                    status != BoardStatus.landed
                ? at.add(
                    Duration(
                      seconds: (distance / f.groundspeed * 3600).round(),
                    ),
                  )
                : null,
          ),
        );
      }
      if (f.departure?.toUpperCase() == code) {
        final distance = distanceTo(f, here);
        departures.add(
          BoardEntry(
            flight: f,
            otherIcao: f.arrival ?? '----',
            otherName: name(f.arrival),
            status: departureStatus(
              distance: distance,
              groundspeed: f.groundspeed,
            ),
            distanceNm: distance,
          ),
        );
      }
    }
    int byArrival(BoardEntry a, BoardEntry b) {
      final landed = (b.status == BoardStatus.landed ? 1 : 0).compareTo(
        a.status == BoardStatus.landed ? 1 : 0,
      );
      if (landed != 0) return landed;
      final (ea, eb) = (a.eta, b.eta);
      if (ea == null && eb == null) {
        return a.flight.callsign.compareTo(b.flight.callsign);
      }
      if (ea == null) return 1;
      if (eb == null) return -1;
      return ea.compareTo(eb);
    }

    int byDeparture(BoardEntry a, BoardEntry b) {
      final status = a.status.index.compareTo(b.status.index);
      if (status != 0) return status;
      return (a.distanceNm ?? 0).compareTo(b.distanceNm ?? 0);
    }

    return AirportBoards(
      arrivals..sort(byArrival),
      departures..sort(byDeparture),
    );
  }

  static final _airportWord = RegExp(
    r'\s+(International\s+)?(Airport|Aerodrome|Airfield)$',
    caseSensitive: false,
  );
}

BoardStatus arrivalStatus({
  required double? distance,
  required double? fromOrigin,
  required int groundspeed,
}) {
  if (distance == null) return BoardStatus.enRoute;
  if (distance < 3 && groundspeed < 60) return BoardStatus.landed;
  if (fromOrigin != null && fromOrigin < 3 && groundspeed < 60) {
    return BoardStatus.notDeparted;
  }
  if (distance <= 10) return BoardStatus.finalApproach;
  if (distance <= 40) return BoardStatus.approach;
  if (distance <= 150) return BoardStatus.descending;
  return BoardStatus.enRoute;
}

BoardStatus departureStatus({
  required double? distance,
  required int groundspeed,
}) {
  if (distance == null) return BoardStatus.departed;
  if (distance < 3) {
    if (groundspeed < 5) return BoardStatus.atGate;
    if (groundspeed < 60) return BoardStatus.taxiing;
    return BoardStatus.departing;
  }
  return BoardStatus.departed;
}

String boardStatusLabel(AppLocalizations l10n, BoardStatus s) => switch (s) {
  BoardStatus.landed => l10n.statusLanded,
  BoardStatus.finalApproach => l10n.statusFinal,
  BoardStatus.approach => l10n.statusApproach,
  BoardStatus.descending => l10n.statusDescending,
  BoardStatus.enRoute => l10n.phaseEnRoute,
  BoardStatus.notDeparted => l10n.statusNotDeparted,
  BoardStatus.atGate => l10n.statusAtGate,
  BoardStatus.taxiing => l10n.statusTaxiing,
  BoardStatus.departing => l10n.phaseDeparting,
  BoardStatus.departed => l10n.statusDeparted,
};

/// The status colour: teal close to the runway, coral on the move at the
/// airport, plain otherwise.
Color boardStatusColor(BoardStatus s, AppPalette colors) => switch (s) {
  BoardStatus.finalApproach ||
  BoardStatus.approach ||
  BoardStatus.descending ||
  BoardStatus.departing => colors.tealBright,
  BoardStatus.taxiing => colors.coralSoft,
  BoardStatus.landed ||
  BoardStatus.departed ||
  BoardStatus.notDeparted => colors.textMuted,
  BoardStatus.enRoute || BoardStatus.atGate => colors.textSoft,
};

/// A flight's secondary read-out on a board, e.g. "24 nm" or "FL240".
String boardDetail(BoardEntry e, {required bool departures}) {
  final f = e.flight;
  if (departures) {
    return switch (e.status) {
      BoardStatus.departed ||
      BoardStatus.departing => altitudeLabel(f.altitude),
      _ => '${f.groundspeed} kt',
    };
  }
  final distance = e.distanceNm;
  return switch (e.status) {
    BoardStatus.landed => '${f.groundspeed} kt',
    BoardStatus.descending when distance != null =>
      '${thousands(distance.round())} nm · ${altitudeLabel(f.altitude)}',
    _ when distance != null => '${thousands(distance.round())} nm',
    _ => '—',
  };
}

final airportBoardsProvider = Provider.autoDispose
    .family<AirportBoards, String>((ref, icao) {
      final flights = ref.watch(
        liveDataProvider.select((s) => s.value?.flights),
      );
      return AirportBoards.of(
        flights ?? const [],
        icao,
        ref.watch(airportIndexProvider).value,
      );
    });

/// The phones' arrivals and departures page, one board at a time.
class AirportBoardScreen extends ConsumerStatefulWidget {
  final String icao;
  final bool departures;

  const AirportBoardScreen({
    super.key,
    required this.icao,
    this.departures = false,
  });

  @override
  ConsumerState<AirportBoardScreen> createState() => _AirportBoardScreenState();
}

class _AirportBoardScreenState extends ConsumerState<AirportBoardScreen> {
  late bool _departures = widget.departures;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final icao = widget.icao.toUpperCase();
    final airport = ref.watch(airportProvider(icao)).value;
    final boards = ref.watch(airportBoardsProvider(icao));
    final entries = _departures ? boards.departures : boards.arrivals;
    final time = ref.watch(timeFormatterProvider);
    final network = ref.watch(networkProvider).label;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const BackCircleButton(),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(icao, style: AppText.display(30)),
                                  if (airport != null &&
                                      airport.iataCode.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      airport.iataCode,
                                      style: AppText.mono(
                                        12,
                                        color: context.colors.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                airport == null
                                    ? network
                                    : [
                                        airport.name,
                                        airport.countryName,
                                      ].where((s) => s.isNotEmpty).join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(
                                  13,
                                  color: context.colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.liveCaps,
                          style: AppText.eyebrow(
                            color: context.colors.tealBright,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _BoardSwitch(
                      arrivals: boards.arrivals.length,
                      departures: boards.departures.length,
                      showDepartures: _departures,
                      onChanged: (v) => setState(() => _departures = v),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverToBoxAdapter(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: context.colors.isLight
                        ? context.colors.surface
                        : context.colors.display,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: context.colors.isLight
                          ? context.colors.outline
                          : context.colors.displayEdge,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Transform.rotate(
                              angle: _departures ? 0.785 : 2.356,
                              child: Icon(
                                Icons.flight,
                                size: 18,
                                color: context.colors.coralInk,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              (_departures ? l10n.departures : l10n.arrivals)
                                  .toUpperCase(),
                              style: AppText.display(
                                18,
                                color: context.colors.text,
                              ).copyWith(letterSpacing: 1.2),
                            ),
                          ],
                        ),
                      ),
                      if (entries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 22),
                          child: Text(
                            _departures
                                ? l10n.noDeparturesNow
                                : l10n.noArrivalsNow,
                            style: AppText.body(
                              14,
                              color: context.colors.textMuted,
                            ),
                          ),
                        )
                      else
                        for (final e in entries.take(60))
                          _PhoneBoardRow(
                            entry: e,
                            departures: _departures,
                            time: time,
                          ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              sliver: SliverToBoxAdapter(
                child: Text(
                  _departures
                      ? l10n.boardNoteDepartures
                      : l10n.boardNoteArrivals,
                  style: AppText.body(
                    12,
                    color: context.colors.textMuted,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoardSwitch extends StatelessWidget {
  final int arrivals;
  final int departures;
  final bool showDepartures;
  final ValueChanged<bool> onChanged;

  const _BoardSwitch({
    required this.arrivals,
    required this.departures,
    required this.showDepartures,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget option(String label, int count, bool value) {
      final selected = showDepartures == value;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected ? AppColors.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onChanged(value),
              child: SizedBox(
                height: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          14,
                          weight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected
                              ? AppColors.onAccent
                              : context.colors.textSoft,
                        ),
                      ),
                    ),
                    Text(
                      '$count',
                      style: AppText.mono(
                        12,
                        color: selected
                            ? AppColors.onAccent
                            : context.colors.textSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.outline),
      ),
      child: Row(
        spacing: 4,
        children: [
          option(l10n.arrivals, arrivals, false),
          option(l10n.departures, departures, true),
        ],
      ),
    );
  }
}

class _PhoneBoardRow extends StatelessWidget {
  final BoardEntry entry;
  final bool departures;
  final TimeFormatter time;

  const _PhoneBoardRow({
    required this.entry,
    required this.departures,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final f = entry.flight;
    // Departures have no time to show: the feed has no filed times. Their
    // altitude or speed takes the time's place.
    final (lead, leadCaption) = departures
        ? (boardDetail(entry, departures: true), l10n.nowCaps)
        : entry.eta != null
        ? (time.time(entry.eta!), l10n.eta)
        : ('--:--', boardStatusLabel(l10n, entry.status).toUpperCase());
    final color = boardStatusColor(entry.status, colors);
    return InkWell(
      onTap: () => context.push('/flight/${f.callsign}'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: colors.isLight ? colors.hairline : colors.displayEdge,
            ),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 66,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      lead,
                      style: AppText.mono(
                        16,
                        color: colors.isLight
                            ? colors.tealBright
                            : colors.displayText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    leadCaption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.mono(
                      9,
                      color: colors.textMuted,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          f.callsign,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.mono(
                            15,
                            weight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                      ),
                      if (f.aircraftType != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          f.aircraftType!,
                          style: AppText.mono(11, color: colors.textMuted),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: entry.otherIcao,
                          style: AppText.mono(
                            12,
                            weight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                        TextSpan(
                          text: ' ${entry.otherName}',
                          style: AppText.body(12, color: colors.textSoft),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    boardStatusLabel(l10n, entry.status),
                    style: AppText.body(
                      11,
                      weight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                if (!departures) ...[
                  const SizedBox(height: 3),
                  Text(
                    boardDetail(entry, departures: false),
                    style: AppText.mono(10, color: colors.textMuted),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
