import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/airport.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import '../../widgets/error_view.dart';
import '../../widgets/notice_banner.dart';
import '../map/live_map.dart';
import '../tablet/tablet_widgets.dart';
import '../../core/settings.dart';
import '../../data/models/booking.dart';
import 'booked_atc.dart';
import 'control_screen.dart';
import 'control_widgets.dart';

enum _FacilityFilter { all, center, approach, tower, ground }

/// VATSIM's numeric controller ratings; other values show nothing.
String? ratingLabel(int? rating) => switch (rating) {
  1 => 'OBS',
  2 => 'S1',
  3 => 'S2',
  4 => 'S3',
  5 => 'C1',
  6 => 'C2',
  7 => 'C3',
  8 => 'I1',
  9 => 'I2',
  10 => 'I3',
  11 => 'SUP',
  12 => 'ADM',
  _ => null,
};

/// Where a controller works: their sector's middle, or their airport.
(double, double)? controllerPosition(
  ControllerSummary c,
  Map<String, AirportRef>? airports,
  List<Sector>? sectors,
) {
  if ((c.facility == Facility.center || c.facility == Facility.service) &&
      sectors != null) {
    final sector = sectorForCallsign(c.callsign, sectors);
    if (sector != null) return (sector.labelLat, sector.labelLon);
  }
  final airport = airports?[c.prefix] ?? airports?['K${c.prefix}'];
  if (airport != null) return (airport.latitude, airport.longitude);
  if (c.latitude != null && c.longitude != null) {
    return (c.latitude!, c.longitude!);
  }
  return null;
}

/// Flights in a controller's area: inside their sector, or within 40 nm of
/// their airport.
int trafficInArea(
  ControllerSummary c,
  List<FlightSummary> flights,
  Map<String, AirportRef>? airports,
  List<Sector>? sectors,
) {
  final sector = sectors == null
      ? null
      : sectorForCallsign(c.callsign, sectors);
  final area = c.facility == Facility.center || c.facility == Facility.service;
  if (area && sector != null && sector.ring.length >= 3) {
    return flights
        .where((f) => pointInRing(f.latitude, f.longitude, sector.ring))
        .length;
  }
  final at = controllerPosition(c, airports, sectors);
  if (at == null) return 0;
  return flights
      .where((f) => distanceNm(at.$1, at.$2, f.latitude, f.longitude) <= 40)
      .length;
}

/// The tablet's Control: positions beside the sector map.
class TabletControlScreen extends ConsumerStatefulWidget {
  const TabletControlScreen({super.key});

  @override
  ConsumerState<TabletControlScreen> createState() =>
      _TabletControlScreenState();
}

class _TabletControlScreenState extends ConsumerState<TabletControlScreen> {
  final _map = MapController();
  String _query = '';
  _FacilityFilter _filter = _FacilityFilter.all;
  String? _selected;
  bool _sectors = true;
  bool _rings = true;
  bool _traffic = true;
  final _search = TextEditingController();
  bool _booked = false;
  int _day = 0;

  @override
  void initState() {
    super.initState();
    final focus = ref.read(bookedFocusProvider);
    if (focus != null) {
      _showBooked(focus);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(bookedFocusProvider.notifier).focus(null),
      );
    }
  }

  /// Booked tab, today, searched for [query].
  void _showBooked(String query) {
    _booked = true;
    _day = 0;
    _query = query;
    _search.text = query;
  }

  void _selectBooking(AtcBooking b) => _select(
    ControllerSummary(callsign: b.callsign, frequency: '', facilityRaw: ''),
  );

  bool _passes(ControllerSummary c) => switch (_filter) {
    _FacilityFilter.all => true,
    _FacilityFilter.center =>
      c.facility == Facility.center || c.facility == Facility.service,
    _FacilityFilter.approach =>
      c.facility == Facility.approach || c.facility == Facility.departure,
    _FacilityFilter.tower => c.facility == Facility.tower,
    _FacilityFilter.ground =>
      c.facility == Facility.ground || c.facility == Facility.delivery,
  };

  void _select(ControllerSummary c) {
    setState(() => _selected = c.callsign);
    final at = controllerPosition(
      c,
      ref.read(airportIndexProvider).value,
      ref.read(sectorsProvider).value,
    );
    if (at != null) {
      final area =
          c.facility == Facility.center || c.facility == Facility.service;
      _map.move(LatLng(at.$1, at.$2), area ? 4.6 : 8);
    }
  }

  @override
  void dispose() {
    _map.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(bookedFocusProvider, (_, focus) {
      if (focus == null) return;
      setState(() => _showBooked(focus));
      ref.read(bookedFocusProvider.notifier).focus(null);
    });
    final live = ref.watch(liveDataProvider);
    final network = ref.watch(networkProvider).label;
    final canBook = ref.watch(bookingsAvailableProvider);
    final booked = canBook && _booked;
    final bookings = canBook ? ref.watch(atcBookingsProvider) : null;
    final local = ref.watch(settingsProvider.select((s) => s.localTime));
    final now = DateTime.now().toUtc();
    final allBooked = bookings?.value;
    final bookedToday = allBooked == null
        ? null
        : bookingsOnDay(allBooked, now, local, 0).length;
    final controllers = live.value?.activeControllers ?? const [];
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final airports = ref.watch(airportIndexProvider).value;
    final sectors = ref.watch(sectorsProvider).value;
    final matches =
        controllers
            .where(
              (c) =>
                  _passes(c) &&
                  (_query.isEmpty || c.callsign.toUpperCase().contains(_query)),
            )
            .toList()
          ..sort((a, b) => a.callsign.compareTo(b.callsign));
    final selected = controllers.firstWhereOrNull(
      (c) => c.callsign == _selected,
    );
    final selectedSector =
        selected == null ||
            sectors == null ||
            (selected.facility != Facility.center &&
                selected.facility != Facility.service)
        ? null
        : sectorForCallsign(selected.callsign, sectors);
    final selectedAt = selected == null
        ? null
        : controllerPosition(selected, airports, sectors);

    return Material(
      color: context.colors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= tabletWideContent;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: wide ? 380 : 300,
                child: ColoredBox(
                  color: context.colors.backdrop,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, top + 14, 16, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PaneTitle(
                              eyebrow: booked && bookedToday != null
                                  ? l10n.eyebrowBookedToday(
                                      thousands(bookedToday),
                                      network,
                                    )
                                  : l10n.eyebrowOnline(
                                      thousands(controllers.length),
                                      network,
                                    ),
                              title: l10n.controlTitle,
                            ),
                            if (canBook) ...[
                              const SizedBox(height: 12),
                              OnlineBookedSwitch(
                                booked: booked,
                                onlineCount: controllers.length,
                                bookedCount: bookedToday,
                                onChanged: (v) => setState(() => _booked = v),
                              ),
                            ],
                            const SizedBox(height: 12),
                            SearchField(
                              hint: booked
                                  ? l10n.searchBookingsHint
                                  : l10n.searchAtcHint,
                              controller: _search,
                              onChanged: (v) => setState(
                                () => _query = v.trim().toUpperCase(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (booked)
                              BookedDayChips(
                                day: _day,
                                onChanged: (d) => setState(() => _day = d),
                              )
                            else
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final (value, label) in [
                                    (_FacilityFilter.all, l10n.filterAll),
                                    (_FacilityFilter.center, 'CTR'),
                                    (_FacilityFilter.approach, 'APP'),
                                    (_FacilityFilter.tower, 'TWR'),
                                    (_FacilityFilter.ground, 'GND'),
                                  ])
                                    ChoicePill(
                                      label: label,
                                      selected: _filter == value,
                                      onTap: () =>
                                          setState(() => _filter = value),
                                    ),
                                ],
                              ),
                            const NoticeCard(padding: EdgeInsets.only(top: 10)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: booked
                            ? _bookedList(bookings!, now, local)
                            : switch (live) {
                                AsyncValue(value: final LiveData _) =>
                                  matches.isEmpty
                                      ? (_query.isEmpty
                                            ? StateMessage(
                                                message:
                                                    l10n.noControllersOnline,
                                              )
                                            : NoMatchesCard(
                                                message: l10n.noPositionsMatch(
                                                  _query,
                                                ),
                                              ))
                                      : _PositionList(
                                          matches: matches,
                                          selected: _selected,
                                          onSelect: _select,
                                          onRefresh: () => ref
                                              .read(liveDataProvider.notifier)
                                              .refresh(),
                                        ),
                                AsyncError(:final error) => ErrorPanel(
                                  error: error,
                                  onRetry: () =>
                                      ref.invalidate(liveDataProvider),
                                ),
                                _ => const Loading(),
                              },
                      ),
                    ],
                  ),
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: context.colors.hairline,
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LiveMap(
                        controller: _map,
                        center: const LatLng(35, 0),
                        zoom: 2.2,
                        interactive: true,
                        showSectors: _sectors,
                        showRings: _rings,
                        showTraffic: _traffic,
                        onControllerTap: _select,
                        polygons: [
                          if (selectedSector != null &&
                              selectedSector.ring.length >= 3)
                            Polygon(
                              points: [
                                for (final (lat, lon) in selectedSector.ring)
                                  LatLng(lat, lon),
                              ],
                              color: AppColors.teal.withValues(alpha: 0.24),
                              borderColor: AppColors.teal,
                              borderStrokeWidth: 2,
                            ),
                        ],
                        markers: [
                          if (selected != null && selectedAt != null)
                            Marker(
                              point: LatLng(selectedAt.$1, selectedAt.$2),
                              width: 160,
                              height: 30,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.colors.panel,
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(color: AppColors.teal),
                                  ),
                                  child: Text(
                                    selected.callsign,
                                    style: AppText.mono(
                                      11,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: top + 12,
                      right: 12,
                      left: 12,
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoicePill(
                            onMap: true,
                            label: l10n.layerSectors,
                            selected: _sectors,
                            onTap: () => setState(() => _sectors = !_sectors),
                          ),
                          ChoicePill(
                            onMap: true,
                            label: l10n.layerRings,
                            selected: _rings,
                            onTap: () => setState(() => _rings = !_rings),
                          ),
                          ChoicePill(
                            onMap: true,
                            label: l10n.layerTraffic,
                            selected: _traffic,
                            onTap: () => setState(() => _traffic = !_traffic),
                          ),
                        ],
                      ),
                    ),
                    if (selected != null)
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: bottom + 14,
                        child: _ControllerCard(
                          controller: selected,
                          wide: wide,
                          onClose: () => setState(() => _selected = null),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

extension on _TabletControlScreenState {
  Widget _bookedList(
    AsyncValue<List<AtcBooking>> bookings,
    DateTime now,
    bool local,
  ) {
    final l10n = context.l10n;
    return switch (bookings) {
      AsyncValue(value: final List<AtcBooking> all) => () {
        final day = bookingsOnDay(
          all
              .where((b) => _query.isEmpty || b.callsign.contains(_query))
              .toList(),
          now,
          local,
          _day,
        );
        if (day.isEmpty) {
          return _query.isEmpty
              ? StateMessage(message: l10n.noBookingsDay)
              : NoMatchesCard(message: l10n.noBookingsMatch(_query));
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(atcBookingsProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            children: [
              BookedDayList(
                bookings: day,
                today: _day == 0,
                selected: _selected,
                onSelect: _selectBooking,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.bookingsFootnote,
                style: AppText.body(
                  12,
                  color: context.colors.textMuted,
                ).copyWith(height: 1.5),
              ),
            ],
          ),
        );
      }(),
      AsyncError(:final error) => ErrorPanel(
        error: error,
        onRetry: () => ref.invalidate(atcBookingsProvider),
      ),
      _ => const Loading(),
    };
  }
}

class _PositionList extends StatelessWidget {
  final List<ControllerSummary> matches;
  final String? selected;
  final ValueChanged<ControllerSummary> onSelect;
  final Future<void> Function() onRefresh;

  const _PositionList({
    required this.matches,
    required this.selected,
    required this.onSelect,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Object>[];
    for (final facility in controlGroupOrder) {
      final group = matches.where((c) => c.facility == facility).toList();
      if (group.isEmpty) continue;
      rows.add((facility, group.length));
      rows.addAll(group);
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
        itemCount: rows.length,
        itemBuilder: (_, i) => switch (rows[i]) {
          (final Facility f, final int count) => Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
            child: PanelHeading('${facilityName(context.l10n, f)} $count'),
          ),
          final ControllerSummary c => _PositionRow(
            controller: c,
            selected: c.callsign == selected,
            onTap: () => onSelect(c),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

class _PositionRow extends ConsumerWidget {
  final ControllerSummary controller;
  final bool selected;
  final VoidCallback onTap;

  const _PositionRow({
    required this.controller,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => SelectableRow(
    selected: selected,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.callsign,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.mono(13, weight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                placeNameFor(
                  controller.callsign,
                  ref.watch(airportIndexProvider).value,
                  ref.watch(sectorsProvider).value,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(11, color: context.colors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FrequencyDisplay(frequencyLabel(controller.frequency), size: 14),
      ],
    ),
  );
}

class _ControllerCard extends ConsumerWidget {
  final ControllerSummary controller;
  final bool wide;
  final VoidCallback onClose;

  const _ControllerCard({
    required this.controller,
    required this.wide,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final details = ref.watch(controllerDetailsProvider(controller.callsign));
    final d = details.value;
    final airports = ref.watch(airportIndexProvider).value;
    final sectors = ref.watch(sectorsProvider).value;
    final flights = ref.watch(liveDataProvider).value?.flights ?? const [];
    final place = placeNameFor(controller.callsign, airports, sectors);
    final rating = ratingLabel(d?.rating);
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          facilityName(l10n, controller.facility).toUpperCase(),
          style: AppText.eyebrow(
            color: facilityColor(context, controller.facility),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(controller.callsign, style: AppText.display(30)),
        ),
        Text(
          place,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body(13, color: context.colors.textSoft),
        ),
        const SizedBox(height: 8),
        FrequencyDisplay(frequencyLabel(controller.frequency), size: 20),
      ],
    );
    final facts = Wrap(
      spacing: 22,
      runSpacing: 10,
      children: [
        Readout(
          l10n.controllerLabel,
          d == null || d.name.isEmpty ? '—' : d.name,
        ),
        if (rating != null) Readout(l10n.ratingLabel, rating, mono: true),
        if (d?.logonTime != null)
          Readout(
            l10n.onlineFor,
            durationText(
              l10n,
              DateTime.now().toUtc().difference(d!.logonTime!),
            ),
            mono: true,
          ),
        Readout(
          l10n.trafficInArea,
          '${trafficInArea(controller, flights, airports, sectors)}',
          mono: true,
        ),
      ],
    );
    final atis = d == null || d.textAtis.isEmpty
        ? null
        : Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            constraints: const BoxConstraints(maxHeight: 96),
            decoration: BoxDecoration(
              color: context.colors.infoFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colors.infoEdge),
            ),
            child: SingleChildScrollView(
              child: Text(
                d.textAtis.join('\n'),
                style: AppText.mono(
                  11,
                  color: context.colors.displayBody,
                  height: 1.5,
                ),
              ),
            ),
          );
    return Material(
      color: context.colors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: context.colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(flex: 4, child: identity),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              facts,
                              if (atis != null) ...[
                                const SizedBox(height: 10),
                                atis,
                              ],
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        identity,
                        const SizedBox(height: 10),
                        facts,
                        if (atis != null) ...[const SizedBox(height: 10), atis],
                      ],
                    ),
            ),
            IconButton(
              tooltip: l10n.closeLabel,
              onPressed: onClose,
              icon: Icon(Icons.close, color: context.colors.textSoft),
            ),
          ],
        ),
      ),
    );
  }
}
