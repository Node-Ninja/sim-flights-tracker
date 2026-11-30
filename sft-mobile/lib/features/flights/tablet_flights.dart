import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/airport.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../map/aircraft_category.dart';
import '../map/live_map.dart';
import '../tablet/tablet_widgets.dart';
import 'flight_pane.dart';
import 'flight_providers.dart';
import 'my_flight.dart';
import 'route_progress.dart';

enum PhaseFilter { all, departing, enRoute, arriving }

enum KindFilter { any, airliner, ga, helicopter }

enum FlightSort { callsign, route, type, altitude, speed, progress }

/// One row of the table, with its route worked out once per refresh.
class FlightRow {
  final FlightSummary flight;
  final RouteProgress? progress;

  const FlightRow(this.flight, this.progress);
}

bool matchesPhase(RouteProgress? progress, PhaseFilter filter) =>
    switch (filter) {
      PhaseFilter.all => true,
      PhaseFilter.departing =>
        progress?.phase == FlightPhase.boarding ||
            progress?.phase == FlightPhase.departing,
      PhaseFilter.enRoute => progress?.phase == FlightPhase.enRoute,
      PhaseFilter.arriving =>
        progress?.phase == FlightPhase.arriving ||
            progress?.phase == FlightPhase.arrived,
    };

bool matchesKind(String? type, KindFilter filter) {
  if (filter == KindFilter.any) return true;
  final category = AircraftCategory.fromType(type);
  return switch (filter) {
    KindFilter.any => true,
    KindFilter.airliner => const {
      AircraftCategory.heavyQuad,
      AircraftCategory.wideTwin,
      AircraftCategory.narrowBody,
      AircraftCategory.regionalJet,
    }.contains(category),
    KindFilter.ga => const {
      AircraftCategory.piston,
      AircraftCategory.turboprop,
      AircraftCategory.businessJet,
    }.contains(category),
    KindFilter.helicopter => category == AircraftCategory.helicopter,
  };
}

/// Filters and sorts the table. The search looks at callsigns, airports and
/// aircraft types.
List<FlightRow> filterFlights(
  List<FlightSummary> flights,
  Map<String, AirportRef>? airports, {
  String query = '',
  PhaseFilter phase = PhaseFilter.all,
  KindFilter kind = KindFilter.any,
  String airport = '',
  FlightSort sort = FlightSort.callsign,
  bool ascending = true,
}) {
  final rows = <FlightRow>[];
  for (final f in flights) {
    if (query.isNotEmpty &&
        !f.callsign.toUpperCase().contains(query) &&
        !(f.departure?.toUpperCase().contains(query) ?? false) &&
        !(f.arrival?.toUpperCase().contains(query) ?? false) &&
        !(f.aircraftType?.toUpperCase().contains(query) ?? false)) {
      continue;
    }
    if (airport.isNotEmpty &&
        f.departure?.toUpperCase() != airport &&
        f.arrival?.toUpperCase() != airport) {
      continue;
    }
    if (!matchesKind(f.aircraftType, kind)) continue;
    final progress = RouteProgress.compute(
      departure: f.departure,
      arrival: f.arrival,
      latitude: f.latitude,
      longitude: f.longitude,
      groundspeed: f.groundspeed,
      airports: airports,
    );
    if (!matchesPhase(progress, phase)) continue;
    rows.add(FlightRow(f, progress));
  }
  int compare(FlightRow a, FlightRow b) => switch (sort) {
    FlightSort.callsign => a.flight.callsign.compareTo(b.flight.callsign),
    FlightSort.route => (a.flight.departure ?? '').compareTo(
      b.flight.departure ?? '',
    ),
    FlightSort.type => (a.flight.aircraftType ?? '').compareTo(
      b.flight.aircraftType ?? '',
    ),
    FlightSort.altitude => a.flight.altitude.compareTo(b.flight.altitude),
    FlightSort.speed => a.flight.groundspeed.compareTo(b.flight.groundspeed),
    FlightSort.progress => (a.progress?.fraction ?? -1).compareTo(
      b.progress?.fraction ?? -1,
    ),
  };
  rows.sort((a, b) => ascending ? compare(a, b) : compare(b, a));
  return rows;
}

/// The tablet's Flights: filters, a sortable table and a details pane.
class TabletFlightsScreen extends ConsumerStatefulWidget {
  const TabletFlightsScreen({super.key});

  @override
  ConsumerState<TabletFlightsScreen> createState() =>
      _TabletFlightsScreenState();
}

class _TabletFlightsScreenState extends ConsumerState<TabletFlightsScreen> {
  String _query = '';
  String _airport = '';
  PhaseFilter _phase = PhaseFilter.all;
  KindFilter _kind = KindFilter.any;
  FlightSort _sort = FlightSort.callsign;
  bool _ascending = true;
  String? _selected;

  // Worked out once per refresh or filter change, not on every selection.
  Object? _rowsKey;
  List<FlightRow> _rows = const [];

  void _sortBy(FlightSort sort) => setState(() {
    if (_sort == sort) {
      _ascending = !_ascending;
    } else {
      _sort = sort;
      // Numbers read best biggest first.
      _ascending = const {
        FlightSort.callsign,
        FlightSort.route,
        FlightSort.type,
      }.contains(sort);
    }
  });

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(liveDataProvider);
    final airports = ref.watch(airportIndexProvider).value;
    final mine = ref.watch(myFlightProvider);
    final flights = live.value?.flights ?? const <FlightSummary>[];
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final l10n = context.l10n;

    final key = (
      live.value?.fetchedAt,
      airports != null,
      _query,
      _airport,
      _phase,
      _kind,
      _sort,
      _ascending,
    );
    if (key != _rowsKey) {
      _rowsKey = key;
      _rows = filterFlights(
        flights,
        airports,
        query: _query,
        airport: _airport,
        phase: _phase,
        kind: _kind,
        sort: _sort,
        ascending: _ascending,
      );
    }
    final rows = mine == null
        ? _rows
        : [
            ..._rows.where((r) => r.flight.callsign == mine.callsign),
            ..._rows.where((r) => r.flight.callsign != mine.callsign),
          ];
    final selected =
        flights.firstWhereOrNull((f) => f.callsign == _selected) ??
        mine ??
        rows.firstOrNull?.flight;

    final filters = _Filters(
      phase: _phase,
      kind: _kind,
      onPhase: (v) => setState(() => _phase = v),
      onKind: (v) => setState(() => _kind = v),
      onAirport: (v) => setState(() => _airport = v.trim().toUpperCase()),
    );
    Widget table({Widget? filterRow}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(14, top + 14, 14, 10),
          child: SearchField(
            hint: l10n.searchFlightsTableHint,
            onChanged: (v) => setState(() => _query = v.trim().toUpperCase()),
          ),
        ),
        ?filterRow,
        Expanded(
          child: switch (live) {
            AsyncValue(value: final LiveData _) =>
              rows.isEmpty
                  ? (_query.isEmpty && _airport.isEmpty
                        ? StateMessage(message: l10n.noFlightsOnline)
                        : NoMatchesCard(
                            message: l10n.noFlightsMatch(
                              _query.isEmpty ? _airport : _query,
                            ),
                          ))
                  : _Table(
                      rows: rows,
                      sort: _sort,
                      ascending: _ascending,
                      onSort: _sortBy,
                      selected: selected?.callsign,
                      mine: mine?.callsign,
                      onSelect: (f) => setState(() => _selected = f.callsign),
                      onRefresh: () =>
                          ref.read(liveDataProvider.notifier).refresh(),
                    ),
            AsyncError(:final error) => ErrorPanel(
              error: error,
              onRetry: () => ref.invalidate(liveDataProvider),
            ),
            _ => const Loading(),
          },
        ),
      ],
    );
    final pane = ColoredBox(
      color: context.colors.surface,
      child: selected == null
          ? const SizedBox.expand()
          : FlightPaneBody(
              key: ValueKey(selected.callsign),
              flight: selected,
              showPlan: true,
              padding: EdgeInsets.fromLTRB(16, top + 14, 16, bottom + 16),
              trailing: PaneButton(
                label: l10n.showOnMap,
                onPressed: () {
                  ref
                      .read(mapFocusProvider.notifier)
                      .request(selected.callsign);
                  context.go('/map');
                },
              ),
              leading: _RouteMap(flight: selected),
              actions: [
                PaneButton(
                  primary: true,
                  label: l10n.fullDetails,
                  onPressed: () => openFlight(context, selected),
                ),
              ],
            ),
    );
    final divider = VerticalDivider(
      width: 1,
      thickness: 1,
      color: context.colors.hairline,
    );

    return Material(
      color: context.colors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= tabletWideContent) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 228,
                  child: ColoredBox(
                    color: context.colors.backdrop,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(16, top + 14, 12, 20),
                      children: [
                        PaneTitle(
                          eyebrow: l10n.pilotsCount(thousands(flights.length)),
                          title: l10n.flightsTitle,
                        ),
                        const SizedBox(height: 16),
                        filters,
                      ],
                    ),
                  ),
                ),
                divider,
                Expanded(child: table()),
                divider,
                SizedBox(width: 372, child: pane),
              ],
            );
          }
          // Narrow: the filters over the table, the pane beside it.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: table(
                  filterRow: SizedBox(
                    height: 56,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                      child: filters.compact(context),
                    ),
                  ),
                ),
              ),
              divider,
              SizedBox(width: 320, child: pane),
            ],
          );
        },
      ),
    );
  }
}

/// The selected flight's route on a small map.
class _RouteMap extends ConsumerWidget {
  final FlightSummary flight;

  const _RouteMap({required this.flight});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final airports = ref.watch(airportIndexProvider).value;
    final track = ref.watch(flightTrackProvider(flight.callsign)).value;
    final dep = airports?[flight.departure?.toUpperCase()];
    final arr = airports?[flight.arrival?.toUpperCase()];
    final here = LatLng(flight.latitude, flight.longitude);
    final points = [
      ?(dep == null ? null : LatLng(dep.latitude, dep.longitude)),
      here,
      ?(arr == null ? null : LatLng(arr.latitude, arr.longitude)),
    ];
    final flown = [
      if (track != null)
        for (final p in track.points) LatLng(p.latitude, p.longitude),
      here,
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 130,
        child: LiveMap(
          // Fits once when built, so each flight gets its own.
          key: ValueKey('route-${flight.callsign}-${airports != null}'),
          fitPoints: points,
          fitMaxZoom: 8,
          flights: [flight],
          selectedFlight: flight.callsign,
          lines: [
            if (flown.length > 1)
              Polyline(points: flown, color: AppColors.teal, strokeWidth: 2.5),
            if (arr != null)
              Polyline(
                points: [here, LatLng(arr.latitude, arr.longitude)],
                color: AppColors.teal.withValues(alpha: 0.7),
                strokeWidth: 2,
                pattern: StrokePattern.dashed(segments: const [8, 6]),
              ),
          ],
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  final PhaseFilter phase;
  final KindFilter kind;
  final ValueChanged<PhaseFilter> onPhase;
  final ValueChanged<KindFilter> onKind;
  final ValueChanged<String> onAirport;

  const _Filters({
    required this.phase,
    required this.kind,
    required this.onPhase,
    required this.onKind,
    required this.onAirport,
  });

  List<Widget> _phases(BuildContext context) {
    final l10n = context.l10n;
    return [
      for (final (value, label) in [
        (PhaseFilter.all, l10n.filterAll),
        (PhaseFilter.departing, l10n.phaseDeparting),
        (PhaseFilter.enRoute, l10n.phaseEnRoute),
        (PhaseFilter.arriving, l10n.filterArriving),
      ])
        ChoicePill(
          label: label,
          selected: phase == value,
          onTap: () => onPhase(value),
        ),
    ];
  }

  List<Widget> _kinds(BuildContext context) {
    final l10n = context.l10n;
    return [
      for (final (value, label) in [
        (KindFilter.any, l10n.filterAny),
        (KindFilter.airliner, l10n.filterAirliner),
        (KindFilter.ga, l10n.filterGa),
        (KindFilter.helicopter, l10n.filterHelicopter),
      ])
        ChoicePill(
          label: label,
          selected: kind == value,
          onTap: () => onKind(value),
        ),
    ];
  }

  Widget _airport(BuildContext context) => TextField(
    onChanged: onAirport,
    textCapitalization: TextCapitalization.characters,
    style: AppText.mono(14),
    decoration: InputDecoration(hintText: context.l10n.airportFilterHint),
  );

  /// One scrolling row for narrow screens.
  Widget compact(BuildContext context) => Row(
    spacing: 6,
    children: [
      ..._phases(context),
      const SizedBox(width: 8),
      ..._kinds(context),
      const SizedBox(width: 8),
      SizedBox(width: 130, child: _airport(context)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PanelHeading(l10n.phaseCaption),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: _phases(context)),
        const SizedBox(height: 20),
        PanelHeading(l10n.aircraftCaption),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: _kinds(context)),
        const SizedBox(height: 20),
        PanelHeading(l10n.airportCaption),
        const SizedBox(height: 10),
        _airport(context),
      ],
    );
  }
}

class _Table extends StatelessWidget {
  final List<FlightRow> rows;
  final FlightSort sort;
  final bool ascending;
  final ValueChanged<FlightSort> onSort;
  final String? selected;
  final String? mine;
  final ValueChanged<FlightSummary> onSelect;
  final Future<void> Function() onRefresh;

  const _Table({
    required this.rows,
    required this.sort,
    required this.ascending,
    required this.onSort,
    required this.selected,
    required this.mine,
    required this.onSelect,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) {
      // The extra columns come in as there's room for them.
      final showType = constraints.maxWidth >= 440;
      final showProgress = constraints.maxWidth >= 520;
      final l10n = context.l10n;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: _Columns(
              showType: showType,
              showProgress: showProgress,
              callsign: _Head(l10n.colCallsign, FlightSort.callsign, this),
              route: _Head(l10n.colRoute, FlightSort.route, this),
              type: _Head(l10n.colType, FlightSort.type, this),
              altitude: _Head(
                l10n.colAlt,
                FlightSort.altitude,
                this,
                end: true,
              ),
              speed: _Head(l10n.colGs, FlightSort.speed, this, end: true),
              progress: _Head(l10n.colProgress, FlightSort.progress, this),
            ),
          ),
          Divider(height: 1, color: context.colors.hairline),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRefresh,
              child: ListView.builder(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: rows.length,
                itemExtent: 50,
                // The outer context: colours from the builder's own context
                // don't update when the theme changes.
                itemBuilder: (_, i) => _TableRow(
                  row: rows[i],
                  selected: rows[i].flight.callsign == selected,
                  mine: rows[i].flight.callsign == mine,
                  showType: showType,
                  showProgress: showProgress,
                  onTap: () => onSelect(rows[i].flight),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _Columns extends StatelessWidget {
  final bool showType;
  final bool showProgress;
  final Widget callsign;
  final Widget route;
  final Widget type;
  final Widget altitude;
  final Widget speed;
  final Widget progress;

  const _Columns({
    required this.showType,
    required this.showProgress,
    required this.callsign,
    required this.route,
    required this.type,
    required this.altitude,
    required this.speed,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (showProgress)
        SizedBox(width: 120, child: callsign)
      else
        Expanded(child: callsign),
      SizedBox(width: 106, child: route),
      if (showType) SizedBox(width: 52, child: type),
      SizedBox(width: 62, child: altitude),
      SizedBox(width: 44, child: speed),
      if (showProgress) ...[
        const SizedBox(width: 12),
        Expanded(child: progress),
      ],
    ],
  );
}

class _Head extends StatelessWidget {
  final String label;
  final FlightSort column;
  final _Table table;
  final bool end;

  const _Head(this.label, this.column, this.table, {this.end = false});

  @override
  Widget build(BuildContext context) {
    final active = table.sort == column;
    final color = active ? context.colors.text : context.colors.textMuted;
    return InkWell(
      onTap: () => table.onSort(column),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: end
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(12, weight: FontWeight.w600, color: color),
              ),
            ),
            if (active)
              Icon(
                table.ascending ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                size: 16,
                color: color,
              ),
          ],
        ),
      ),
    );
  }
}

class _TableRow extends ConsumerWidget {
  final FlightRow row;
  final bool selected;
  final bool mine;
  final bool showType;
  final bool showProgress;
  final VoidCallback onTap;

  const _TableRow({
    required this.row,
    required this.selected,
    required this.mine,
    required this.showType,
    required this.showProgress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = row.flight;
    final icao = airlineIcao(f.callsign);
    final airline = icao == null
        ? null
        : ref.watch(airlineProvider(icao)).value;
    final accent = mine ? AppColors.coral : AppColors.teal;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: mine
            ? AppColors.coral.withValues(alpha: 0.14)
            : selected
            ? AppColors.teal.withValues(alpha: 0.12)
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: selected || mine ? accent : Colors.transparent,
                  width: 2,
                ),
                bottom: BorderSide(color: context.colors.hairline),
              ),
            ),
            child: _Columns(
              showType: showType,
              showProgress: showProgress,
              callsign: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          f.callsign,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.mono(13, weight: FontWeight.w700),
                        ),
                      ),
                      if (mine) ...[
                        const SizedBox(width: 6),
                        Tag(
                          context.l10n.youTag,
                          background: AppColors.coral,
                          foreground: AppColors.onAccent,
                        ),
                      ],
                    ],
                  ),
                  if (airline != null)
                    Text(
                      airline.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(11, color: context.colors.textMuted),
                    ),
                ],
              ),
              route: Text(
                f.hasRoute ? '${f.departure} → ${f.arrival}' : '—',
                maxLines: 1,
                style: AppText.mono(11.5, color: context.colors.textSoft),
              ),
              type: Text(
                f.aircraftType ?? '—',
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: AppText.mono(11, color: context.colors.textMuted),
              ),
              altitude: Text(
                altitudeLabel(f.altitude),
                maxLines: 1,
                textAlign: TextAlign.end,
                style: AppText.mono(11, color: context.colors.textSoft),
              ),
              speed: Text(
                '${f.groundspeed}',
                maxLines: 1,
                textAlign: TextAlign.end,
                style: AppText.mono(11, color: context.colors.textSoft),
              ),
              progress: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: row.progress?.fraction ?? 0,
                  minHeight: 5,
                  backgroundColor: context.colors.outline,
                  color: accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
