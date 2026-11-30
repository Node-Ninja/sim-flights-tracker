import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/live.dart';
import '../../data/models/airport.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../../widgets/notice_banner.dart';
import '../control/control_widgets.dart';
import '../events/event_mode.dart';
import '../flights/flight_pane.dart';
import '../tablet/tablet_widgets.dart';
import 'airport_sheet.dart';
import 'map_filter.dart';
import 'map_filter_sheet.dart';
import 'map_widgets.dart';

enum _DockTab { flights, airports, atc }

/// What floats over the map on tablets: the docked list on the left, the
/// selected flight on the right (along the bottom on narrow screens), and the
/// layer toggles and zoom buttons between them.
class TabletMapPanels extends StatefulWidget {
  final ValueNotifier<LatLngBounds?> view;
  final List<FlightSummary> flights;
  final List<ControllerSummary> controllers;
  final FlightSummary? selected;
  final FlightSummary? mine;
  final EventMode? eventMode;
  final EventTraffic? eventTraffic;
  final bool sectorsOn;
  final bool tracksOn;
  final bool boundariesOn;
  final bool following;
  final TextEditingController search;
  final ValueChanged<String> onSearch;
  final ValueChanged<FlightSummary> onSelect;
  final VoidCallback onClose;
  final ValueChanged<bool> onSectors;
  final ValueChanged<bool> onTracks;
  final ValueChanged<bool> onBoundaries;
  final VoidCallback onFollow;
  final ValueChanged<double> onZoom;
  final void Function(LatLng target, double zoom) onFlyTo;
  final VoidCallback? onGoToMine;
  final Widget attribution;

  const TabletMapPanels({
    super.key,
    required this.view,
    required this.flights,
    required this.controllers,
    required this.selected,
    required this.mine,
    required this.eventMode,
    required this.eventTraffic,
    required this.sectorsOn,
    required this.tracksOn,
    required this.boundariesOn,
    required this.following,
    required this.search,
    required this.onSearch,
    required this.onSelect,
    required this.onClose,
    required this.onSectors,
    required this.onTracks,
    required this.onBoundaries,
    required this.onFollow,
    required this.onZoom,
    required this.onFlyTo,
    required this.onGoToMine,
    required this.attribution,
  });

  @override
  State<TabletMapPanels> createState() => _TabletMapPanelsState();
}

class _TabletMapPanelsState extends State<TabletMapPanels> {
  _DockTab _tab = _DockTab.flights;
  bool _dockOpen = true;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 12;
    final bottom = MediaQuery.paddingOf(context).bottom + 12;
    final selected = widget.selected;
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= tabletWideContent;
        // Small tablets give up some panel width to keep the map and the
        // layer toggles between the list and the flight.
        final roomy = constraints.maxWidth >= 1000;
        final dockWidth = roomy ? 340.0 : 300.0;
        final paneWidth = roomy || !wide ? 372.0 : 320.0;
        // Where what floats beside the list starts, with the list closed too.
        final dockSpace = _dockOpen ? dockWidth + 24 : 72.0;
        final rightInset = wide && selected != null ? paneWidth + 24 : 12.0;
        // Too narrow for the flight beside the list: it goes under it instead.
        final paneUnderDock =
            !wide &&
            selected != null &&
            _dockOpen &&
            constraints.maxWidth - dockSpace - 12 < paneWidth;
        final pane = selected == null
            ? null
            : _Floating(
                child: FlightPaneBody(
                  key: ValueKey(selected.callsign),
                  flight: selected,
                  trailing: IconButton(
                    tooltip: l10n.closeLabel,
                    onPressed: widget.onClose,
                    icon: Icon(Icons.close, color: context.colors.textSoft),
                  ),
                  actions: [
                    PaneButton(
                      primary: true,
                      label: l10n.fullDetails,
                      onPressed: () => openFlight(context, selected),
                    ),
                    PaneButton(
                      label: widget.following ? l10n.following : l10n.follow,
                      icon: widget.following ? Icons.my_location : null,
                      onPressed: widget.onFollow,
                    ),
                  ],
                ),
              );

        return Stack(
          children: [
            if (_dockOpen)
              Positioned(
                left: 12,
                top: top,
                bottom: bottom + (paneUnderDock ? 372 : 0),
                width: dockWidth,
                child: _Dock(
                  tab: _tab,
                  onTab: (t) => setState(() => _tab = t),
                  view: widget.view,
                  flights: widget.flights,
                  controllers: widget.controllers,
                  selected: selected?.callsign,
                  search: widget.search,
                  onSearch: widget.onSearch,
                  onSelect: widget.onSelect,
                  onFlyTo: widget.onFlyTo,
                  onClose: () {
                    FocusScope.of(context).unfocus();
                    setState(() => _dockOpen = false);
                  },
                ),
              )
            else
              Positioned(
                left: 12,
                top: top,
                child: _ZoomButton(
                  icon: Icons.search,
                  label: l10n.searchMapHint,
                  onTap: () => setState(() => _dockOpen = true),
                ),
              ),
            // The layer toggles, then the event or the notice under them.
            Positioned(
              left: dockSpace,
              right: rightInset,
              top: top,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Consumer(
                        builder: (context, ref, _) {
                          final count = ref.watch(
                            mapFilterProvider.select(
                              (s) => s.filter.activeCount,
                            ),
                          );
                          return ChoicePill(
                            onMap: true,
                            label: count == 0
                                ? l10n.filtersLabel
                                : '${l10n.filtersLabel} · $count',
                            selected: count > 0,
                            onTap: () => showMapFilterSheet(context),
                          );
                        },
                      ),
                      ChoicePill(
                        onMap: true,
                        label: l10n.worldView,
                        selected: false,
                        onTap: () => context.go('/map/world'),
                      ),
                      ChoicePill(
                        onMap: true,
                        label: l10n.layerSectors,
                        selected: widget.sectorsOn,
                        onTap: () => widget.onSectors(!widget.sectorsOn),
                      ),
                      ChoicePill(
                        onMap: true,
                        label: l10n.layerTracks,
                        selected: widget.tracksOn,
                        onTap: () => widget.onTracks(!widget.tracksOn),
                      ),
                      ChoicePill(
                        onMap: true,
                        label: l10n.layerBoundaries,
                        selected: widget.boundariesOn,
                        onTap: () => widget.onBoundaries(!widget.boundariesOn),
                      ),
                    ],
                  ),
                  Consumer(
                    builder: (context, ref, _) =>
                        ref.watch(filteredTrafficProvider) == null
                        ? const SizedBox.shrink()
                        : const Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: ActiveFilterBar(),
                          ),
                  ),
                  if (widget.eventMode case final mode?) ...[
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: EventBar(mode: mode),
                    ),
                  ],
                  const NoticePill(),
                ],
              ),
            ),
            Positioned(
              right: rightInset,
              bottom: bottom + (!wide && selected != null ? 372 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 8,
                children: [
                  if (widget.onGoToMine != null)
                    GoToMyFlightButton(onPressed: widget.onGoToMine!),
                  _ZoomButton(
                    icon: Icons.add,
                    label: l10n.zoomIn,
                    onTap: () => widget.onZoom(1),
                  ),
                  _ZoomButton(
                    icon: Icons.remove,
                    label: l10n.zoomOut,
                    onTap: () => widget.onZoom(-1),
                  ),
                ],
              ),
            ),
            Positioned(
              left: dockSpace,
              bottom: bottom,
              child: wide || selected == null
                  ? widget.attribution
                  : const SizedBox.shrink(),
            ),
            if (pane != null && wide)
              Positioned(
                right: 12,
                top: top,
                bottom: bottom,
                width: paneWidth,
                child: pane,
              ),
            if (pane != null && !wide)
              Positioned(
                left: paneUnderDock ? 12 : dockSpace,
                right: 12,
                bottom: bottom,
                height: 360,
                child: pane,
              ),
          ],
        );
      },
    );
  }
}

class _Floating extends StatelessWidget {
  final Widget child;

  const _Floating({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: context.colors.panel,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.colors.outline),
      boxShadow: [BoxShadow(color: context.colors.shadow, blurRadius: 24)],
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ZoomButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: context.colors.outline),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Icon(icon, color: context.colors.text, semanticLabel: label),
      ),
    ),
  );
}

/// The docked list: what's in view right now, as flights, airports or ATC.
class _Dock extends ConsumerWidget {
  final _DockTab tab;
  final ValueChanged<_DockTab> onTab;
  final ValueNotifier<LatLngBounds?> view;
  final List<FlightSummary> flights;
  final List<ControllerSummary> controllers;
  final String? selected;
  final TextEditingController search;
  final ValueChanged<String> onSearch;
  final ValueChanged<FlightSummary> onSelect;
  final void Function(LatLng target, double zoom) onFlyTo;
  final VoidCallback onClose;

  const _Dock({
    required this.tab,
    required this.onTab,
    required this.view,
    required this.flights,
    required this.controllers,
    required this.selected,
    required this.search,
    required this.onSearch,
    required this.onSelect,
    required this.onFlyTo,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final airports = ref.watch(airportIndexProvider).value;
    final sectors = ref.watch(sectorsProvider).value;
    return _Floating(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: ValueListenableBuilder(
          valueListenable: view,
          builder: (context, bounds, _) {
            bool visible(double lat, double lon) =>
                bounds == null || bounds.contains(LatLng(lat, lon));
            final inView = flights
                .where((f) => visible(f.latitude, f.longitude))
                .toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SearchField(
                        hint: l10n.searchMapHint,
                        controller: search,
                        onSubmitted: onSearch,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.closeLabel,
                      visualDensity: VisualDensity.compact,
                      onPressed: onClose,
                      icon: Icon(Icons.close, color: context.colors.textSoft),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoicePill(
                      label: l10n.inViewCount(thousands(inView.length)),
                      selected: tab == _DockTab.flights,
                      onTap: () => onTab(_DockTab.flights),
                    ),
                    ChoicePill(
                      label: l10n.airportsCaption,
                      selected: tab == _DockTab.airports,
                      onTap: () => onTab(_DockTab.airports),
                    ),
                    ChoicePill(
                      label: l10n.atcShort,
                      selected: tab == _DockTab.atc,
                      onTap: () => onTab(_DockTab.atc),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: switch (tab) {
                    _DockTab.flights => _flightList(inView),
                    _DockTab.airports => _airportList(
                      context,
                      airports,
                      visible,
                    ),
                    _DockTab.atc => _atcList(airports, sectors, visible),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _flightList(List<FlightSummary> inView) {
    final sorted = [...inView]
      ..sort((a, b) => a.callsign.compareTo(b.callsign));
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: sorted.length,
      itemExtent: 58,
      itemBuilder: (_, i) => _FlightRow(
        flight: sorted[i],
        selected: sorted[i].callsign == selected,
        onTap: () => onSelect(sorted[i]),
      ),
    );
  }

  Widget _airportList(
    BuildContext context,
    Map<String, AirportRef>? airports,
    bool Function(double, double) visible,
  ) {
    if (airports == null) return const Loading();
    final movements = airportMovements(flights);
    final rows = [
      for (final e in movements.entries)
        if (airports[e.key] case final a? when visible(a.latitude, a.longitude))
          (a, e.key, e.value),
    ]..sort((a, b) => (b.$3.total).compareTo(a.$3.total));
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: rows.length,
      itemExtent: 58,
      itemBuilder: (_, i) {
        final (airport, icao, count) = rows[i];
        return SelectableRow(
          selected: false,
          onTap: () {
            onFlyTo(LatLng(airport.latitude, airport.longitude), 11);
            showAirportSheet(context, icao: icao, name: airport.name);
          },
          child: _TwoLineRow(
            title: icao,
            subtitle: airport.name,
            trailing: '${count.arrivals}↓ ${count.departures}↑',
          ),
        );
      },
    );
  }

  Widget _atcList(
    Map<String, AirportRef>? airports,
    List<Sector>? sectors,
    bool Function(double, double) visible,
  ) {
    final rows = [
      for (final c in controllers)
        if (_position(c, airports, sectors) case (final lat, final lon)
            when visible(lat, lon))
          c,
    ]..sort((a, b) => a.callsign.compareTo(b.callsign));
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: rows.length,
      itemExtent: 58,
      itemBuilder: (context, i) => SelectableRow(
        selected: false,
        onTap: () => showControllerSheet(context, rows[i]),
        child: _TwoLineRow(
          title: rows[i].callsign,
          subtitle: placeNameFor(rows[i].callsign, airports, sectors),
          trailing: frequencyLabel(rows[i].frequency),
        ),
      ),
    );
  }

  (double, double)? _position(
    ControllerSummary c,
    Map<String, AirportRef>? airports,
    List<Sector>? sectors,
  ) {
    if (c.latitude != null && c.longitude != null) {
      return (c.latitude!, c.longitude!);
    }
    if ((c.facility == Facility.center || c.facility == Facility.service) &&
        sectors != null) {
      final sector = sectorForCallsign(c.callsign, sectors);
      if (sector != null) return (sector.labelLat, sector.labelLon);
    }
    final airport = airports?[c.prefix] ?? airports?['K${c.prefix}'];
    return airport == null ? null : (airport.latitude, airport.longitude);
  }
}

class _FlightRow extends StatelessWidget {
  final FlightSummary flight;
  final bool selected;
  final VoidCallback onTap;

  const _FlightRow({
    required this.flight,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => SelectableRow(
    selected: selected,
    onTap: onTap,
    child: _TwoLineRow(
      title: flight.callsign,
      subtitle: flight.hasRoute
          ? '${flight.departure} → ${flight.arrival}'
          : '—',
      trailing: altitudeLabel(flight.altitude),
      trailingSub: flight.aircraftType,
    ),
  );
}

class _TwoLineRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String trailing;
  final String? trailingSub;

  const _TwoLineRow({
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.trailingSub,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.mono(13, weight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(11, color: context.colors.textMuted),
            ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            trailing,
            style: AppText.mono(11, color: context.colors.textSoft),
          ),
          if (trailingSub != null) ...[
            const SizedBox(height: 2),
            Text(
              trailingSub!,
              style: AppText.mono(11, color: context.colors.textMuted),
            ),
          ],
        ],
      ),
    ],
  );
}

/// How many flights are coming to and leaving each airport.
class AirportMovements {
  int arrivals = 0;
  int departures = 0;

  int get total => arrivals + departures;
}

Map<String, AirportMovements> airportMovements(List<FlightSummary> flights) {
  final movements = <String, AirportMovements>{};
  for (final f in flights) {
    final arrival = f.arrival?.toUpperCase();
    final departure = f.departure?.toUpperCase();
    if (arrival != null && arrival.isNotEmpty) {
      (movements[arrival] ??= AirportMovements()).arrivals++;
    }
    if (departure != null && departure.isNotEmpty) {
      (movements[departure] ??= AirportMovements()).departures++;
    }
  }
  return movements;
}
