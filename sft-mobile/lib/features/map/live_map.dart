import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart' as vmt;
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as vtr;

import '../../core/env.dart';
import '../../core/geo.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../flights/my_flight.dart';
import 'aircraft_category.dart';
import 'aircraft_layer.dart';
import 'aviation_style.dart';
import 'fallback_tile_provider.dart';

/// Our aviation styles over OpenMapTiles-schema vector tiles (our own tile
/// server, or MapTiler as a fallback), which carry airport detail (aprons,
/// taxiways, runway and gate numbers).
final _darkVectorTheme = vtr.ThemeReader().read(darkAviationStyle);
final _lightVectorTheme = vtr.ThemeReader().read(lightAviationStyle);

vtr.Theme mapVectorTheme({required bool light}) =>
    light ? _lightVectorTheme : _darkVectorTheme;

vmt.TileProviders mapTileProviders() {
  // OpenMapTiles tiles go to z14; deeper zooms reuse them.
  vmt.VectorTileProvider network(String url) =>
      vmt.NetworkVectorTileProvider(urlTemplate: url, maximumZoom: 14);
  final main = Env.mapTilesUrl;
  final mapTiler = Env.mapTilerTilesUrl;
  return vmt.TileProviders({
    'openmaptiles': switch ((main, mapTiler)) {
      (final m?, final f?) => FallbackVectorTileProvider(
        primary: network(m),
        fallback: network(f),
      ),
      (final m?, null) => network(m),
      (null, final f?) => network(f),
      (null, null) => throw StateError('No map tile source configured'),
    },
  });
}

/// The palette for drawing on the map: the map stays dark in the light theme
/// when Settings asks for that, so labels on it have to as well.
extension MapPalette on BuildContext {
  bool mapIsLight(WidgetRef ref) =>
      colors.isLight &&
      !ref.watch(settingsProvider.select((s) => s.mapAlwaysDark));

  AppPalette mapColors(WidgetRef ref) =>
      mapIsLight(ref) ? AppPalette.light : AppPalette.dark;
}

/// Area controllers' sector outlines.
List<Polygon<ControllerSummary>> sectorPolygons(
  List<ControllerSummary> controllers,
  List<Sector>? sectors,
) {
  if (sectors == null) return const [];
  return [
    for (final c in controllers.where(
      (c) => c.facility == Facility.center || c.facility == Facility.service,
    ))
      if (sectorForCallsign(c.callsign, sectors) case final sector?
          when sector.ring.length >= 3)
        Polygon(
          points: [for (final (lat, lon) in sector.ring) LatLng(lat, lon)],
          color: AppColors.teal.withValues(alpha: 0.07),
          borderColor: AppColors.teal.withValues(alpha: 0.8),
          borderStrokeWidth: 1,
          hitValue: c,
        ),
  ];
}

/// A ring around each staffed approach or departure position.
List<CircleMarker<ControllerSummary>> approachCircles(
  List<StationTransceivers>? stations,
  List<ControllerSummary> controllers,
) {
  if (stations == null) return const [];
  final circles = <CircleMarker<ControllerSummary>>[];
  final seen = <String>{};
  for (final s in stations) {
    final facility = Facility.fromCallsign(s.callsign);
    if ((facility != Facility.approach && facility != Facility.departure) ||
        s.transceivers.isEmpty) {
      continue;
    }
    final parts = s.callsign.split('_');
    if (!seen.add('${parts.first}_${parts.last}')) continue;
    final (lat, lon) = centerOf([
      for (final t in s.transceivers) (t.latitude, t.longitude),
    ]);
    ControllerSummary? controller;
    for (final c in controllers) {
      if (c.callsign == s.callsign) controller = c;
    }
    circles.add(
      CircleMarker(
        point: LatLng(lat, lon),
        radius: 40000,
        useRadiusInMeter: true,
        color: AppColors.teal.withValues(alpha: 0.16),
        borderColor: AppColors.teal.withValues(alpha: 0.6),
        borderStrokeWidth: 1.5,
        hitValue: controller,
      ),
    );
  }
  return circles;
}

// One copy of the plane images for all the maps on tablet screens.
final _planeImage = loadPlaneImage();
final _silhouetteImages = renderSilhouettes();

/// A compact live map for the tablet screens: traffic, optionally sectors and
/// rings, and whatever lines and markers the screen adds. The Map tab has its
/// own, fuller screen.
class LiveMap extends ConsumerStatefulWidget {
  final MapController? controller;
  final LatLng center;
  final double zoom;

  /// Fits the view to these points instead of [center] and [zoom].
  final List<LatLng>? fitPoints;
  final double fitMaxZoom;
  final EdgeInsets fitPadding;
  final bool interactive;

  /// The traffic to draw; all of it when null.
  final List<FlightSummary>? flights;
  final bool showTraffic;
  final bool showSectors;
  final bool showRings;
  final String? selectedFlight;

  /// In a preview, flights that aren't part of it are greyed out.
  final Set<String>? highlighted;
  final List<Polyline> lines;
  final List<Polygon<ControllerSummary>> polygons;
  final List<Marker> markers;
  final ValueChanged<FlightSummary>? onFlightTap;
  final ValueChanged<ControllerSummary>? onControllerTap;

  const LiveMap({
    super.key,
    this.controller,
    this.center = const LatLng(30, 10),
    this.zoom = 1.6,
    this.fitPoints,
    this.fitMaxZoom = 9,
    this.fitPadding = const EdgeInsets.all(36),
    this.interactive = false,
    this.flights,
    this.showTraffic = true,
    this.showSectors = false,
    this.showRings = false,
    this.selectedFlight,
    this.highlighted,
    this.lines = const [],
    this.polygons = const [],
    this.markers = const [],
    this.onFlightTap,
    this.onControllerTap,
  });

  @override
  ConsumerState<LiveMap> createState() => _LiveMapState();
}

class _LiveMapState extends ConsumerState<LiveMap> {
  late final vmt.TileProviders _tiles = mapTileProviders();
  final _ownController = MapController();
  final _moves = ValueNotifier<int>(0);
  final _sectorHits = LayerHitNotifier<ControllerSummary>(null);
  final _circleHits = LayerHitNotifier<ControllerSummary>(null);
  ui.Image? _plane;
  Map<AircraftCategory, ui.Image> _silhouettes = const {};
  double _zoom = 0;

  MapController get _map => widget.controller ?? _ownController;

  @override
  void initState() {
    super.initState();
    _zoom = widget.zoom;
    _planeImage.then((image) {
      if (mounted) setState(() => _plane = image);
    });
    _silhouetteImages.then((images) {
      if (mounted) setState(() => _silhouettes = images);
    });
  }

  @override
  void dispose() {
    _moves.dispose();
    _ownController.dispose();
    super.dispose();
  }

  double get _planeSize => (8 + _zoom * 1.4).clamp(11.0, 30.0);

  bool _tapAircraft(Offset point, List<FlightSummary> flights) {
    final onTap = widget.onFlightTap;
    if (onTap == null) return false;
    final hit = AircraftLayer.hitTest(_map.camera, flights, point, _planeSize);
    if (hit == null) return false;
    onTap(hit);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(liveDataProvider).value;
    final flights = widget.flights ?? live?.flights ?? const [];
    final controllers = live?.activeControllers ?? const [];
    final light = context.mapIsLight(ref);
    final background = context.mapColors(ref).mapBackground;
    final mine = ref.watch(myFlightProvider)?.callsign;
    final fit = widget.fitPoints;
    final sectors = widget.showSectors
        ? sectorPolygons(controllers, ref.watch(sectorsProvider).value)
        : const <Polygon<ControllerSummary>>[];
    final rings = widget.showRings
        ? approachCircles(ref.watch(transceiversProvider).value, controllers)
        : const <CircleMarker<ControllerSummary>>[];

    return ColoredBox(
      color: background,
      child: IgnorePointer(
        ignoring: !widget.interactive && widget.onFlightTap == null,
        child: FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: widget.center,
            initialZoom: widget.zoom,
            initialCameraFit: fit == null || fit.isEmpty
                ? null
                : CameraFit.coordinates(
                    coordinates: fit,
                    maxZoom: widget.fitMaxZoom,
                    padding: widget.fitPadding,
                  ),
            minZoom: 1,
            maxZoom: 18,
            backgroundColor: background,
            interactionOptions: InteractionOptions(
              flags: widget.interactive
                  ? InteractiveFlag.all & ~InteractiveFlag.rotate
                  : InteractiveFlag.none,
            ),
            onTap: (tap, _) {
              if (tap.relative != null) _tapAircraft(tap.relative!, flights);
            },
            onPositionChanged: (camera, _) {
              _moves.value++;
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
            if (sectors.isNotEmpty || widget.polygons.isNotEmpty)
              GestureDetector(
                onTapUp: (d) {
                  if (_tapAircraft(d.localPosition, flights)) return;
                  final hit = _sectorHits.value?.hitValues.firstOrNull;
                  if (hit != null) widget.onControllerTap?.call(hit);
                },
                child: PolygonLayer<ControllerSummary>(
                  hitNotifier: _sectorHits,
                  polygons: [...sectors, ...widget.polygons],
                ),
              ),
            if (rings.isNotEmpty)
              GestureDetector(
                onTapUp: (d) {
                  if (_tapAircraft(d.localPosition, flights)) return;
                  final hit = _circleHits.value?.hitValues.firstOrNull;
                  if (hit != null) widget.onControllerTap?.call(hit);
                },
                child: CircleLayer<ControllerSummary>(
                  hitNotifier: _circleHits,
                  circles: rings,
                ),
              ),
            if (widget.lines.isNotEmpty) PolylineLayer(polylines: widget.lines),
            if (widget.showTraffic && _plane != null)
              AircraftLayer(
                controller: _map,
                repaint: _moves,
                flights: flights,
                selected: widget.selectedFlight,
                mine: mine,
                event: widget.highlighted,
                image: _plane!,
                silhouettes: _silhouettes,
                size: _planeSize,
              ),
            if (widget.markers.isNotEmpty) MarkerLayer(markers: widget.markers),
          ],
        ),
      ),
    );
  }
}
