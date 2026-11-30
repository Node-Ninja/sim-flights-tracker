import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart' as vmt;

import '../../core/env.dart';
import '../../core/geo.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/airport.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/notice_banner.dart';
import '../../widgets/common.dart';
import '../control/control_widgets.dart';
import '../events/event_mode.dart';
import '../flights/flight_providers.dart';
import '../flights/my_flight.dart';
import 'airport_boundaries.dart';
import 'airport_sheet.dart';
import 'aircraft_category.dart';
import 'aircraft_layer.dart';
import 'fly_path.dart';
import 'live_map.dart';
import 'map_filter.dart';
import 'map_filter_sheet.dart';
import 'map_widgets.dart';
import 'tablet_map_panels.dart';
import 'world_globe_screen.dart';

final _boundaryDash = StrokePattern.dashed(segments: const [7, 5]);

/// The live map on OpenStreetMap data.
class OsmMapScreen extends ConsumerStatefulWidget {
  const OsmMapScreen({super.key});

  @override
  ConsumerState<OsmMapScreen> createState() => _OsmMapScreenState();
}

class _OsmMapScreenState extends ConsumerState<OsmMapScreen>
    with SingleTickerProviderStateMixin {
  final _map = MapController();
  final _search = TextEditingController();
  final _sectorHits = LayerHitNotifier<ControllerSummary>(null);
  final _circleHits = LayerHitNotifier<ControllerSummary>(null);
  late final vmt.TileProviders _tiles = mapTileProviders();
  String? _selected;
  bool _mapReady = false;
  int? _framedEvent;
  ui.Image? _plane;
  final _mapMoves = ValueNotifier<int>(0);
  late final _flight = AnimationController(vsync: this);
  FlyPath? _flyPath;
  Map<AircraftCategory, ui.Image> _silhouettes = const {};

  // Sector and approach overlays only change with live data, so build them
  // once per refresh rather than on every zoom step.
  Object? _overlayKey;
  List<Polygon<ControllerSummary>> _sectorCache = const [];
  List<CircleMarker<ControllerSummary>> _circleCache = const [];
  List<_ControllerLabel> _sectorLabels = const [];
  List<_ControllerLabel> _approachLabels = const [];

  late final _boundaryLoader = AirportBoundaryLoader(
    _tiles.get('openmaptiles'),
  );
  Map<String, AirportBoundary> _boundaries = const {};
  Map<String, List<Facility>> _atcOnline = const {};
  bool _showBoundaries = false;
  Timer? _boundaryTimer;

  // The tablet layout's layer toggles and its follow button; on phones the
  // layers are always on and nothing follows. ATC layers follow the map
  // filter's switch on both.
  bool _tracksOn = true;
  bool _boundariesOn = true;
  bool _following = false;
  final _view = ValueNotifier<LatLngBounds?>(null);
  Timer? _viewTimer;

  @override
  void initState() {
    super.initState();
    _flight.addListener(_flyStep);
    loadPlaneImage().then((image) {
      if (mounted) setState(() => _plane = image);
    });
    renderSilhouettes().then((images) {
      if (mounted) setState(() => _silhouettes = images);
    });
  }

  static const _initialZoom = 2.5;
  double _zoom = _initialZoom;

  @override
  void dispose() {
    _boundaryTimer?.cancel();
    _viewTimer?.cancel();
    _view.dispose();
    _flight.dispose();
    _search.dispose();
    _map.dispose();
    _mapMoves.dispose();
    super.dispose();
  }

  void _select(FlightSummary flight, {bool move = false}) {
    setState(() => _selected = flight.callsign);
    if (move) {
      _flight.stop();
      _map.move(LatLng(flight.latitude, flight.longitude), 6);
    }
  }

  /// Loads boundaries for the view once the camera has settled.
  void _scheduleBoundaries() {
    _boundaryTimer?.cancel();
    _boundaryTimer = Timer(const Duration(milliseconds: 300), _loadBoundaries);
  }

  Future<void> _loadBoundaries() async {
    if (!mounted || !_mapReady || !_showBoundaries) return;
    final bounds = _map.camera.visibleBounds;
    final airports = ref.read(airportIndexProvider).value;
    final found = await Future.wait([
      _boundaryLoader.within(bounds),
      // Staffed airports whose tiles have no label to find them by.
      Future.wait([
        for (final icao in _atcOnline.keys)
          if (airports?[icao] case final a?
              when bounds.contains(LatLng(a.latitude, a.longitude)))
            _boundaryLoader.boundaryAt(
              icao,
              a.name,
              LatLng(a.latitude, a.longitude),
            ),
      ]).then((list) => list.nonNulls.toList()),
    ]);
    if (!mounted) return;
    final merged = {
      ..._boundaries,
      for (final list in found)
        for (final b in list) b.icao.isEmpty ? b.id : b.icao: b,
    };
    if (merged.length != _boundaries.length) {
      setState(() => _boundaries = merged);
    }
  }

  void _showAirportCard(AirportBoundary boundary) {
    final airport = ref.read(airportIndexProvider).value?[boundary.icao];
    showAirportSheet(
      context,
      icao: boundary.icao,
      name: airport?.name ?? boundary.name,
    );
  }

  /// Selects [flight] and flies the camera over to it, rather than cutting.
  void _flyTo(FlightSummary flight) {
    setState(() => _selected = flight.callsign);
    _flyCamera(LatLng(flight.latitude, flight.longitude), 6);
  }

  void _flyCamera(LatLng target, double zoom) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _map.move(target, zoom);
      return;
    }
    final camera = _map.camera;
    final path = FlyPath(
      fromLat: camera.center.latitude,
      fromLon: camera.center.longitude,
      fromZoom: camera.zoom,
      toLat: target.latitude,
      toLon: target.longitude,
      toZoom: zoom,
    );
    _flyPath = path;
    _flight
      ..duration = path.duration
      ..forward(from: 0);
  }

  void _flyStep() {
    final path = _flyPath;
    if (path == null) return;
    final view = path.at(Curves.easeInOutCubic.transform(_flight.value));
    _map.move(LatLng(view.lat, view.lon), view.zoom);
  }

  /// Flies to take in the event's airports, once per time event mode starts.
  void _frameEvent(EventMode mode) {
    if (!mounted || !_mapReady || _framedEvent == mode.event.id) return;
    final airports = ref.read(airportIndexProvider).value;
    final points = [
      for (final icao in mode.airports)
        if (airports?[icao] case final a?) LatLng(a.latitude, a.longitude),
    ];
    if (points.isEmpty) return;
    _framedEvent = mode.event.id;
    final padding = MediaQuery.paddingOf(context);
    final fit = CameraFit.coordinates(
      coordinates: points,
      maxZoom: 7,
      // Extra on the right for the flags beside the rings.
      padding: EdgeInsets.fromLTRB(
        40,
        padding.top + 230,
        120,
        padding.bottom + 60,
      ),
    ).fit(_map.camera);
    _flyCamera(fit.center, fit.zoom);
  }

  /// Goes to the flight "Show on map" asked for, once the map can move.
  void _applyFocus() {
    final callsign = ref.read(mapFocusProvider);
    if (callsign == null || !_mapReady) return;
    final flight = ref
        .read(liveDataProvider)
        .value
        ?.flights
        .firstWhereOrNull((f) => f.callsign == callsign);
    if (flight == null) return;
    ref.read(mapFocusProvider.notifier).clear();
    _select(flight, move: true);
  }

  void _searchFlight(String query, List<FlightSummary> flights) {
    final q = query.trim().toUpperCase();
    if (q.isEmpty) return;
    final match =
        flights.firstWhereOrNull((f) => f.callsign.toUpperCase() == q) ??
        flights.firstWhereOrNull((f) => f.callsign.toUpperCase().startsWith(q));
    if (match == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.noFlightMatchingOnline(q))),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    _select(match, move: true);
  }

  /// The tablet's search: a flight, then an airport, then a controller.
  void _searchAny(
    String query,
    List<FlightSummary> flights,
    List<ControllerSummary> controllers,
  ) {
    final q = query.trim().toUpperCase();
    if (q.isEmpty) return;
    final flight =
        flights.firstWhereOrNull((f) => f.callsign.toUpperCase() == q) ??
        flights.firstWhereOrNull((f) => f.callsign.toUpperCase().startsWith(q));
    if (flight != null) {
      FocusScope.of(context).unfocus();
      _select(flight, move: true);
      return;
    }
    final airport = ref.read(airportIndexProvider).value?[q];
    if (airport != null) {
      FocusScope.of(context).unfocus();
      _flyCamera(LatLng(airport.latitude, airport.longitude), 11);
      return;
    }
    final controller = controllers.firstWhereOrNull(
      (c) => c.callsign.toUpperCase().startsWith(q),
    );
    if (controller != null) {
      FocusScope.of(context).unfocus();
      showControllerSheet(context, controller);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.noFlightMatchingOnline(q))),
    );
  }

  void _zoomBy(double delta) {
    _flight.stop();
    _map.move(_map.camera.center, _map.camera.zoom + delta);
  }

  /// Keeps the camera on the followed flight as live data moves it.
  void _followStep(FlightSummary? flight) {
    if (!_following || flight == null || !_mapReady) return;
    final target = LatLng(flight.latitude, flight.longitude);
    if (_map.camera.center == target) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _following) _map.move(target, _map.camera.zoom);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    final live = ref.watch(liveDataProvider).value;
    final sectors = ref.watch(sectorsProvider).value;
    final stations = ref.watch(transceiversProvider).value;
    final allFlights = live?.flights ?? const <FlightSummary>[];
    final eventMode = ref.watch(eventModeProvider);
    final eventTraffic = ref.watch(eventTrafficProvider);
    final mine = ref.watch(myFlightProvider);
    if (eventMode == null) {
      _framedEvent = null;
    } else if (_framedEvent != eventMode.event.id) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _frameEvent(eventMode),
      );
    }
    final filter = ref.watch(mapFilterProvider.select((s) => s.filter));
    final filtered = ref.watch(filteredTrafficProvider);
    final sectorsOn = filter.showAtc;
    // The pilot's own flight always stays on the map.
    bool passes(FlightSummary f) =>
        filtered == null ||
        filtered.callsigns.contains(f.callsign) ||
        f.callsign == mine?.callsign;
    final eventOnly = eventMode?.trafficOnly == true && eventTraffic != null;
    final faded = filtered != null && filter.fadeOthers;
    // Everything that can be seen and tapped.
    final flights = !eventOnly && (filtered == null || faded)
        ? allFlights
        : allFlights
              .where(
                (f) =>
                    (!eventOnly ||
                        eventTraffic.flights.contains(f.callsign) ||
                        f.callsign == mine?.callsign) &&
                    (faded || passes(f)),
              )
              .toList();
    // What the filter lets through, faded traffic left out.
    final matching = faded ? flights.where(passes).toList() : flights;
    final controllers = live?.activeControllers ?? const <ControllerSummary>[];
    final selected = flights.firstWhereOrNull((f) => f.callsign == _selected);
    ref.listen(mapFocusProvider, (_, _) => _applyFocus());
    if (tablet) _followStep(selected);
    final routes = [
      if (_tracksOn) ...[
        if (mine != null) ..._route(mine, AppColors.coral),
        if (selected != null && selected.callsign != mine?.callsign)
          ..._route(selected, AppColors.teal),
      ],
    ];
    final atcOnline = atcOnlineByAirport(
      controllers,
      ref.watch(airportIndexProvider).value,
    );
    if (!const DeepCollectionEquality().equals(atcOnline, _atcOnline)) {
      _atcOnline = atcOnline;
      _scheduleBoundaries();
    }
    // One boundary per polygon, the staffed airport's when two share it.
    final boundaries = <String, AirportBoundary>{};
    if (_showBoundaries && _boundariesOn) {
      for (final b in _boundaries.values) {
        final other = boundaries[b.id];
        if (other == null ||
            other.icao.isEmpty ||
            atcOnline.containsKey(b.icao)) {
          boundaries[b.id] = b;
        }
      }
    }
    final overlayKey = (live?.fetchedAt, sectors, stations);
    if (overlayKey != _overlayKey) {
      _overlayKey = overlayKey;
      _sectorCache = sectorPolygons(controllers, sectors);
      _circleCache = approachCircles(stations, controllers);
      _sectorLabels = _sectorLabelsFor(controllers, sectors);
      _approachLabels = [
        for (final c in _circleCache)
          if (c.hitValue case final controller?)
            _ControllerLabel(c.point, controller.callsign, controller),
      ];
    }
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height;
    final airportIndex = ref.watch(airportIndexProvider).value;
    // The map's own light or dark, which Settings can keep dark on a light
    // theme; what floats over it follows the theme.
    final light = context.mapIsLight(ref);
    final mapColors = context.mapColors(ref);

    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: mapColors.mapBackground,
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: const LatLng(30, 10),
                initialZoom: _initialZoom,
                minZoom: 2,
                maxZoom: 18,
                backgroundColor: mapColors.mapBackground,
                onMapReady: () {
                  _mapReady = true;
                  _applyFocus();
                  _view.value = _map.camera.visibleBounds;
                },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onTap: (tap, point) {
                  final hit = tap.relative == null
                      ? null
                      : AircraftLayer.hitTest(
                          _map.camera,
                          flights,
                          tap.relative!,
                          _planeSize,
                        );
                  // A tap away from a selected flight only closes its popup.
                  final boundary = hit == null && _selected == null
                      ? AirportBoundary.at(point, boundaries.values)
                      : null;
                  setState(() => _selected = hit?.callsign);
                  if (boundary != null) _showAirportCard(boundary);
                },
                onPositionChanged: (camera, hasGesture) {
                  // The user's own pan or zoom takes over from a fly-over.
                  if (hasGesture) {
                    _flight.stop();
                    if (_following) setState(() => _following = false);
                  }
                  _mapMoves.value++;
                  if (tablet) {
                    _viewTimer?.cancel();
                    _viewTimer = Timer(
                      const Duration(milliseconds: 200),
                      () => _view.value = camera.visibleBounds,
                    );
                  }
                  final showBoundaries = camera.zoom >= airportBoundaryMinZoom;
                  if (showBoundaries != _showBoundaries) {
                    setState(() => _showBoundaries = showBoundaries);
                  }
                  if (showBoundaries) _scheduleBoundaries();
                  // Rebuild markers only when the zoom changes noticeably.
                  if ((camera.zoom - _zoom).abs() >= 0.5) {
                    setState(() => _zoom = camera.zoom);
                  }
                },
              ),
              children: [
                vmt.VectorTileLayer(
                  key: ValueKey(light),
                  theme: mapVectorTheme(light: light),
                  tileProviders: _tiles,
                ),
                if (boundaries.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      for (final b in boundaries.values)
                        for (final line in b.outlines)
                          Polyline(
                            points: line,
                            color: light ? mapColors.tealInk : AppColors.teal,
                            strokeWidth: 1.6,
                            pattern: _boundaryDash,
                          ),
                    ],
                  ),
                GestureDetector(
                  onTapUp: (d) {
                    if (_tapAircraft(d.localPosition, flights)) return;
                    final hit = _sectorHits.value?.hitValues.firstOrNull;
                    if (hit != null) showControllerSheet(context, hit);
                  },
                  child: PolygonLayer<ControllerSummary>(
                    hitNotifier: _sectorHits,
                    // Sector outlines would only clutter airport-level zooms.
                    polygons: _zoom > 9 || !sectorsOn ? const [] : _sectorCache,
                  ),
                ),
                GestureDetector(
                  onTapUp: (d) {
                    if (_tapAircraft(d.localPosition, flights)) return;
                    final hit = _circleHits.value?.hitValues.firstOrNull;
                    if (hit != null) showControllerSheet(context, hit);
                  },
                  child: CircleLayer<ControllerSummary>(
                    hitNotifier: _circleHits,
                    circles: _zoom > 11 || !sectorsOn ? const [] : _circleCache,
                  ),
                ),
                if (routes.isNotEmpty) PolylineLayer(polylines: routes),
                if (sectorsOn)
                  MarkerLayer(
                    markers: _stationMarkers(
                      stations,
                      controllers,
                      ref.watch(airportIndexProvider).value,
                    ),
                  ),
                MarkerLayer(
                  markers: [
                    for (final b in boundaries.values)
                      if (b.icao.isNotEmpty)
                        Marker(
                          point: b.top,
                          width: 190,
                          height: 22,
                          // Just above the boundary's top.
                          alignment: Alignment.topCenter,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: AirportBoundaryChip(
                              icao: b.icao,
                              positions: atcOnline[b.icao] ?? const [],
                              onTap: () => _showAirportCard(b),
                            ),
                          ),
                        ),
                  ],
                ),
                // Names, shown once there's room for them and hidden with
                // their outlines.
                MarkerLayer(
                  markers: [
                    if (_zoom >= 3.5 && _zoom <= 9 && sectorsOn)
                      for (final l in _sectorLabels)
                        _labelMarker(l, 13, mapColors),
                    if (_zoom >= 6.5 && _zoom <= 11 && sectorsOn)
                      for (final l in _approachLabels)
                        _labelMarker(l, 11, mapColors),
                  ],
                ),
                if (eventMode != null)
                  MarkerLayer(
                    markers: [
                      for (final icao in eventMode.airports)
                        if (airportIndex?[icao] case final a?)
                          Marker(
                            point: LatLng(a.latitude, a.longitude),
                            width: 44,
                            height: 44,
                            child: const EventAirportRing(),
                          ),
                    ],
                  ),
                if (_plane != null)
                  AircraftLayer(
                    controller: _map,
                    repaint: _mapMoves,
                    flights: flights,
                    selected: _selected,
                    mine: mine?.callsign,
                    event: eventTraffic?.flights,
                    matching: faded
                        ? {for (final f in matching) f.callsign}
                        : null,
                    image: _plane!,
                    silhouettes: _silhouettes,
                    size: _planeSize,
                  ),
                if (eventMode != null)
                  MarkerLayer(
                    markers: [
                      for (final icao in eventMode.airports)
                        if (airportIndex?[icao] case final a?)
                          Marker(
                            point: LatLng(a.latitude, a.longitude),
                            width: 130,
                            height: 24,
                            // Beside its ring.
                            alignment: Alignment.centerRight,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 26),
                                child: EventAirportLabel(
                                  icao: icao,
                                  count: eventTraffic?.counts[icao] ?? 0,
                                ),
                              ),
                            ),
                          ),
                    ],
                  ),
                if (mine != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(mine.latitude, mine.longitude),
                        width: 180,
                        height: 24,
                        // Beside the plane, clear of its ring.
                        alignment: Alignment.centerRight,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: AircraftLayer.myHaloRadius(_planeSize) + 4,
                            ),
                            child: GestureDetector(
                              onTap: () => _select(mine),
                              child: MyFlightLabel(callsign: mine.callsign),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        if (tablet)
          Positioned.fill(
            child: TabletMapPanels(
              view: _view,
              flights: matching,
              controllers: controllers,
              selected: selected,
              mine: mine,
              eventMode: eventMode,
              eventTraffic: eventTraffic,
              sectorsOn: sectorsOn,
              tracksOn: _tracksOn,
              boundariesOn: _boundariesOn,
              following: _following,
              search: _search,
              onSearch: (q) => _searchAny(q, flights, controllers),
              onSelect: (f) => _select(f, move: true),
              onClose: () => setState(() {
                _selected = null;
                _following = false;
              }),
              onSectors: (v) => ref
                  .read(mapFilterProvider.notifier)
                  .update((f) => f.copyWith(showAtc: v)),
              onTracks: (v) => setState(() => _tracksOn = v),
              onBoundaries: (v) => setState(() => _boundariesOn = v),
              onFollow: () => setState(() => _following = !_following),
              onZoom: _zoomBy,
              onFlyTo: _flyCamera,
              onGoToMine: mine == null ? null : () => _flyTo(mine),
              attribution: const _Attribution(),
            ),
          )
        else ...[
          Positioned(
            left: 16,
            right: 16,
            top: top + 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: SearchField(
                        hint: context.l10n.searchFlightHint,
                        controller: _search,
                        onBackdrop: true,
                        onSubmitted: (q) => _searchFlight(q, flights),
                      ),
                    ),
                    const MapFilterButton(),
                    const WorldViewButton(),
                  ],
                ),
                const SizedBox(height: 10),
                if (eventMode != null) ...[
                  EventBar(mode: eventMode),
                  if (filtered != null) ...[
                    const SizedBox(height: 8),
                    const ActiveFilterBar(),
                  ],
                ] else if (filtered != null)
                  const ActiveFilterBar()
                else if (sectorsOn)
                  const MapLegend(),
                if (!sectorsOn) ...[
                  const SizedBox(height: 6),
                  const AtcHiddenChip(),
                ],
                const NoticePill(),
              ],
            ),
          ),
          Positioned(
            right: 12,
            // The shell extends the body behind the nav bar; this inset already
            // includes its height.
            bottom: bottom + 6,
            child: const _Attribution(),
          ),
          if (mine != null)
            Positioned(
              right: 16,
              // Mid-screen where there's room, above the flight popup otherwise.
              top: math.min(top + 278, height - bottom - 320),
              child: GoToMyFlightButton(onPressed: () => _flyTo(mine)),
            ),
          if (selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: bottom + 26,
              child: SelectedFlightCard(
                flight: selected,
                mine: selected.callsign == mine?.callsign,
                inEvent:
                    eventTraffic?.flights.contains(selected.callsign) ?? false,
                onClose: () => setState(() => _selected = null),
              ),
            ),
        ],
      ],
    );
  }

  /// Plane icons grow with zoom: small over continents, readable at airports.
  double get _planeSize => (8 + _zoom * 1.4).clamp(11.0, 30.0);

  /// Selects the aircraft under [point], if any. Returns whether it did.
  bool _tapAircraft(Offset point, List<FlightSummary> flights) {
    final hit = AircraftLayer.hitTest(_map.camera, flights, point, _planeSize);
    if (hit == null) return false;
    setState(() => _selected = hit.callsign);
    return true;
  }

  /// One marker per airport with its Delivery, Ground and Tower stations side
  /// by side, always in that order and with no gaps, so an airport's
  /// stations never drift apart or overlap.
  List<Marker> _stationMarkers(
    List<StationTransceivers>? stations,
    List<ControllerSummary> controllers,
    Map<String, AirportRef>? airports,
  ) {
    if (stations == null) return const [];
    const order = [Facility.delivery, Facility.ground, Facility.tower];
    // ICAO prefix → facility → its stations.
    final byAirport = <String, Map<Facility, List<StationTransceivers>>>{};
    for (final s in stations) {
      final facility = Facility.fromCallsign(s.callsign);
      if (!order.contains(facility) || s.transceivers.isEmpty) continue;
      final icao = s.callsign.split('_').first.toUpperCase();
      ((byAirport[icao] ??= {})[facility] ??= []).add(s);
    }

    const size = 14.0;
    const gap = 2.0;
    final markers = <Marker>[];
    byAirport.forEach((icao, facilities) {
      final present = [for (final f in order) ?facilities[f]];
      // Every station shares one anchor: the airport itself when it's known
      // (US callsigns drop the K: ORD_TWR is KORD) and near the stations,
      // otherwise the middle of all their transceivers.
      final center = centerOf([
        for (final list in present)
          for (final s in list)
            for (final t in s.transceivers) (t.latitude, t.longitude),
      ]);
      final airport = airports?[icao] ?? airports?['K$icao'];
      final (lat, lon) =
          airport != null &&
              (airport.latitude - center.$1).abs() < 0.5 &&
              (airport.longitude - center.$2).abs() < 0.5
          ? (airport.latitude, airport.longitude)
          : center;
      markers.add(
        Marker(
          point: LatLng(lat, lon),
          width: present.length * size + (present.length - 1) * gap,
          height: size,
          // The row sits just above the airport.
          alignment: Alignment.topCenter,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [
              for (final list in present)
                _stationIcon(
                  Facility.fromCallsign(list.first.callsign),
                  controllers.firstWhereOrNull(
                    (c) => list.any((s) => s.callsign == c.callsign),
                  ),
                  size,
                ),
            ],
          ),
        ),
      );
    });
    return markers;
  }

  Widget _stationIcon(
    Facility facility,
    ControllerSummary? controller,
    double size,
  ) => GestureDetector(
    onTap: controller == null
        ? null
        : () => showControllerSheet(context, controller),
    child: Image.asset(
      switch (facility) {
        Facility.delivery => 'assets/images/markers/del.png',
        Facility.ground => 'assets/images/markers/gnd.png',
        _ => 'assets/images/markers/twr.png',
      },
      width: size,
      height: size,
    ),
  );

  /// Each online area controller's sector name, at the sector's label point.
  List<_ControllerLabel> _sectorLabelsFor(
    List<ControllerSummary> controllers,
    List<Sector>? sectors,
  ) {
    if (sectors == null) return const [];
    final labels = <_ControllerLabel>[];
    final seen = <String>{};
    for (final c in controllers.where(
      (c) => c.facility == Facility.center || c.facility == Facility.service,
    )) {
      final sector = sectorForCallsign(c.callsign, sectors);
      if (sector == null || sector.name.isEmpty) continue;
      if (!seen.add(sector.boundary)) continue;
      labels.add(
        _ControllerLabel(
          LatLng(sector.labelLat, sector.labelLon),
          sector.labelName,
          c,
        ),
      );
    }
    return labels;
  }

  Marker _labelMarker(
    _ControllerLabel label,
    double fontSize,
    AppPalette colors,
  ) => Marker(
    point: label.point,
    width: 180,
    height: 40,
    // Only the text itself takes taps, so aircraft around it stay tappable.
    child: Center(
      child: GestureDetector(
        onTap: () => showControllerSheet(context, label.controller),
        child: Text(
          label.text,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style:
              AppText.mono(
                fontSize,
                weight: FontWeight.w600,
                color: colors.tealBright,
                letterSpacing: 0.6,
              ).copyWith(
                shadows: [
                  Shadow(color: colors.background, blurRadius: 4),
                  Shadow(color: colors.background, blurRadius: 2),
                ],
              ),
        ),
      ),
    ),
  );

  List<Polyline> _route(FlightSummary flight, Color color) {
    final track = ref.watch(flightTrackProvider(flight.callsign)).value;
    final airports = ref.watch(airportIndexProvider).value;
    final arrival = flight.arrival == null
        ? null
        : airports?[flight.arrival!.toUpperCase()];
    final current = LatLng(flight.latitude, flight.longitude);
    return [
      if (track != null && track.points.isNotEmpty)
        Polyline(
          points: [
            ...track.points.map((p) => LatLng(p.latitude, p.longitude)),
            current,
          ],
          color: color,
          strokeWidth: 3,
          strokeJoin: StrokeJoin.round,
        ),
      if (arrival != null)
        Polyline(
          points: [current, LatLng(arrival.latitude, arrival.longitude)],
          color: color.withValues(alpha: 0.7),
          strokeWidth: 2,
          pattern: StrokePattern.dashed(segments: const [12, 8]),
        ),
    ];
  }
}

class _ControllerLabel {
  final LatLng point;
  final String text;
  final ControllerSummary controller;

  const _ControllerLabel(this.point, this.text, this.controller);
}

/// Attribution required by the tile data (OpenMapTiles / MapTiler) and
/// OpenStreetMap.
class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => launchUrl(
      Uri.parse('https://www.openstreetmap.org/copyright'),
      mode: LaunchMode.externalApplication,
    ),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: context.colors.background.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        Env.mapTilesUrl != null
            ? 'OpenFreeMap © OpenMapTiles © MapTiler © OpenStreetMap contributors'
            : '© MapTiler © OpenStreetMap contributors',
        style: AppText.body(9, color: context.colors.textMuted),
      ),
    ),
  );
}
