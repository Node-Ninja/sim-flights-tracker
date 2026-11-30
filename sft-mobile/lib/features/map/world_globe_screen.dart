import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../flights/my_flight.dart';
import 'globe_geometry.dart';
import 'live_map.dart';
import 'map_widgets.dart';

/// The globe's own colours: space and oceans, which no theme token covers.
class GlobePalette {
  final Color space;
  final Color? stars;
  final Color ocean;
  final Color land;
  final Color coast;
  final Color graticule;
  final Color rim;
  final Color night;

  const GlobePalette({
    required this.space,
    required this.stars,
    required this.ocean,
    required this.land,
    required this.coast,
    required this.graticule,
    required this.rim,
    required this.night,
  });

  static const dark = GlobePalette(
    space: Color(0xFF0B0E16),
    stars: Color(0xFF2A3248),
    ocean: Color(0xFF111726),
    land: Color(0xFF1F2739),
    coast: Color(0xFF2C354C),
    graticule: Color(0xFF1C2436),
    rim: Color(0xFF2E3550),
    night: Color(0x8C020309),
  );

  static const light = GlobePalette(
    space: Color(0xFFDDE2EB),
    stars: null,
    ocean: Color(0xFFC3D0DE),
    land: Color(0xFFEEF0F4),
    coast: Color(0xFFA9B4C5),
    graticule: Color(0xFFB4C1D1),
    rim: Color(0xFFA9B4C5),
    night: Color(0x4D1B2236),
  );
}

/// The whole network on a globe you spin with a finger: every live flight,
/// the staffed FIRs and the night side.
class WorldGlobeScreen extends ConsumerStatefulWidget {
  const WorldGlobeScreen({super.key});

  @override
  ConsumerState<WorldGlobeScreen> createState() => _WorldGlobeScreenState();
}

class _WorldGlobeScreenState extends ConsumerState<WorldGlobeScreen>
    with TickerProviderStateMixin {
  /// Where the globe faces, and how far it's zoomed; ticks on every move so
  /// the painter repaints without a rebuild.
  final _camera = ValueNotifier<({double lat, double lon, double zoom})>((
    lat: 30,
    lon: 10,
    zoom: 1,
  ));
  late final Ticker _inertia = createTicker(_inertiaStep);
  Offset _velocity = Offset.zero;
  Duration _lastTick = Duration.zero;
  late final _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  double _spinFrom = 0, _spinTo = 0;
  double _zoomStart = 1;
  double _radius = 160;
  double _headerHeight = 200, _controlsHeight = 260;
  Offset _center = Offset.zero;

  bool _night = true;
  DateTime _now = DateTime.now();
  Timer? _clock;
  String? _selected;

  // Unit vectors for the live flights, rebuilt only when the data changes.
  Object? _flightsKey;
  List<FlightSummary> _flights = const [];
  Float64List _flightXyz = Float64List(0);

  // Staffed FIR outlines, rebuilt with the live data.
  Object? _firKey;
  List<SphereRing> _firs = const [];

  static const _minZoom = 1.0, _maxZoom = 2.6;

  @override
  void initState() {
    super.initState();
    _spin.addListener(() {
      final t = Curves.easeInOutCubic.transform(_spin.value);
      final c = _camera.value;
      _camera.value = (
        lat: c.lat,
        lon: _wrap(_spinFrom + (_spinTo - _spinFrom) * t),
        zoom: c.zoom,
      );
    });
    // The night side creeps west; once a minute is plenty.
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    // Start over the pilot's own flight when they're flying.
    final mine = ref.read(myFlightProvider);
    if (mine != null) {
      _camera.value = (lat: mine.latitude, lon: mine.longitude, zoom: 1);
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _inertia.dispose();
    _spin.dispose();
    _camera.dispose();
    super.dispose();
  }

  static double _wrap(double lon) => (lon + 180) % 360 - 180;

  GlobeView get _view => GlobeView(
    lat: _camera.value.lat,
    lon: _camera.value.lon,
    radius: _radius * _camera.value.zoom,
    center: _center,
  );

  /// Turns a drag of [delta] pixels into a turn of the globe under it.
  void _rotateBy(Offset delta) {
    final c = _camera.value;
    final r = _radius * c.zoom;
    final degPerPx = 180 / (math.pi * r);
    _camera.value = (
      lat: (c.lat + delta.dy * degPerPx).clamp(-80.0, 80.0),
      lon: _wrap(c.lon - delta.dx * degPerPx / math.max(0.35, _cosDeg(c.lat))),
      zoom: c.zoom,
    );
  }

  static double _cosDeg(double deg) => math.cos(deg * math.pi / 180);

  void _stopMotion() {
    _inertia.stop();
    _spin.stop();
  }

  void _inertiaStep(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0) return;
    _rotateBy(_velocity * dt);
    // Slows to a stop in about a second.
    _velocity *= math.exp(-5 * dt);
    if (_velocity.distance < 8) _inertia.stop();
  }

  void _spinBy(double degrees) {
    _stopMotion();
    if (MediaQuery.disableAnimationsOf(context)) {
      final c = _camera.value;
      _camera.value = (lat: c.lat, lon: _wrap(c.lon + degrees), zoom: c.zoom);
      return;
    }
    _spinFrom = _camera.value.lon;
    _spinTo = _spinFrom + degrees;
    _spin.forward(from: 0);
  }

  void _tap(Offset point) {
    final view = _view;
    String? best;
    var bestDistance = 22.0;
    for (var i = 0; i < _flights.length; i++) {
      final x = _flightXyz[i * 3],
          y = _flightXyz[i * 3 + 1],
          z = _flightXyz[i * 3 + 2];
      if (view.depth(x, y, z) <= 0) continue;
      final p = view.project(_flights[i].latitude, _flights[i].longitude);
      if (p == null) continue;
      final distance = (p - point).distance;
      if (distance < bestDistance) {
        bestDistance = distance;
        best = _flights[i].callsign;
      }
    }
    setState(() => _selected = best);
  }

  void _updateFlights(List<FlightSummary> flights) {
    if (identical(flights, _flightsKey)) return;
    _flightsKey = flights;
    _flights = flights;
    _flightXyz = Float64List(flights.length * 3);
    for (var i = 0; i < flights.length; i++) {
      final (x, y, z) = unitVector(flights[i].latitude, flights[i].longitude);
      _flightXyz[i * 3] = x;
      _flightXyz[i * 3 + 1] = y;
      _flightXyz[i * 3 + 2] = z;
    }
  }

  void _updateFirs(List<ControllerSummary> controllers, List<Sector>? sectors) {
    final key = (controllers, sectors);
    if (key == _firKey) return;
    _firKey = key;
    if (sectors == null) {
      _firs = const [];
      return;
    }
    final seen = <String>{};
    _firs = [
      for (final c in controllers.where(
        (c) => c.facility == Facility.center || c.facility == Facility.service,
      ))
        if (sectorForCallsign(c.callsign, sectors) case final s?
            when s.ring.length >= 3 && seen.add(s.boundary))
          SphereRing.fromLatLon(s.ring),
    ];
  }

  int _facingCount() {
    final view = _view;
    var count = 0;
    for (var i = 0; i < _flights.length; i++) {
      if (view.depth(
            _flightXyz[i * 3],
            _flightXyz[i * 3 + 1],
            _flightXyz[i * 3 + 2],
          ) >
          0) {
        count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(liveDataProvider).value;
    final land = ref.watch(landShapesProvider).value;
    final sectors = ref.watch(sectorsProvider).value;
    final network = ref.watch(settingsProvider.select((s) => s.network));
    final mine = ref.watch(myFlightProvider);
    final controllers = live?.activeControllers ?? const <ControllerSummary>[];
    _updateFlights(live?.flights ?? const []);
    _updateFirs(controllers, sectors);
    final selected = _flights.firstWhereOrNull((f) => f.callsign == _selected);
    final light = context.mapIsLight(ref);
    final colors = context.mapColors(ref);
    final globe = light ? GlobePalette.light : GlobePalette.dark;
    final l10n = context.l10n;
    final padding = MediaQuery.paddingOf(context);
    final sun = subsolarPoint(_now);

    return ColoredBox(
      color: globe.space,
      child: LayoutBuilder(
        builder: (context, box) {
          // The globe sits between the header and the controls, and once
          // zoomed carries on behind them.
          final top = _headerHeight, bottom = box.maxHeight - _controlsHeight;
          _radius = math.max(60, math.min(box.maxWidth, bottom - top) / 2 - 22);
          _center = Offset(box.maxWidth / 2, (top + bottom) / 2);
          final globeLayer = GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _tap(d.localPosition),
            onScaleStart: (_) {
              _stopMotion();
              _zoomStart = _camera.value.zoom;
            },
            onScaleUpdate: (d) {
              _rotateBy(d.focalPointDelta);
              if (d.pointerCount > 1) {
                final c = _camera.value;
                _camera.value = (
                  lat: c.lat,
                  lon: c.lon,
                  zoom: (_zoomStart * d.scale).clamp(_minZoom, _maxZoom),
                );
              }
            },
            onScaleEnd: (d) {
              if (d.pointerCount > 0 ||
                  MediaQuery.disableAnimationsOf(context)) {
                return;
              }
              // A flick carries on for about a sixth of a turn at most.
              final v = d.velocity.pixelsPerSecond;
              _velocity = v.distance > 800 ? v / v.distance * 800 : v;
              if (_velocity.distance < 50) return;
              _lastTick = Duration.zero;
              _inertia.start();
            },
            child: Semantics(
              label: l10n.worldViewGlobeLabel(thousands(_flights.length)),
              child: ClipRect(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _GlobePainter(
                    camera: _camera,
                    radius: _radius,
                    center: _center,
                    land: land,
                    firs: _firs,
                    flights: _flights,
                    flightXyz: _flightXyz,
                    selected: _selected,
                    mine: mine?.callsign,
                    sunLat: _night ? sun.$1 : null,
                    sunLon: sun.$2,
                    palette: globe,
                    selectedColor: colors.text,
                  ),
                ),
              ),
            ),
          );
          // Fades the globe out under the header and controls.
          Widget scrim({required bool atTop}) => IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: atTop ? Alignment.topCenter : Alignment.bottomCenter,
                  end: atTop ? Alignment.bottomCenter : Alignment.topCenter,
                  colors: [
                    globe.space.withValues(alpha: 0.9),
                    globe.space.withValues(alpha: 0.7),
                    globe.space.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.7, 1],
                ),
              ),
            ),
          );
          return Stack(
            children: [
              if (globe.stars != null)
                Positioned.fill(
                  child: CustomPaint(painter: _StarsPainter(globe.stars!)),
                ),
              Positioned.fill(child: globeLayer),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: top + 16,
                child: scrim(atTop: true),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _controlsHeight + 16,
                child: scrim(atTop: false),
              ),
              Positioned(
                left: 20,
                right: 20,
                top: 0,
                child: _SizeReporter(
                  onSize: (size) => _measured(header: size.height),
                  child: Padding(
                    padding: EdgeInsets.only(top: padding.top + 12, bottom: 8),
                    child: _Header(
                      network: network.label,
                      pilots: live?.flights.length,
                      controllers: controllers.length,
                      camera: _camera,
                      facing: _facingCount,
                      colors: colors,
                      error: live?.refreshError != null,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _SizeReporter(
                  onSize: (size) => _measured(controls: size.height),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: padding.bottom),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: selected != null
                          ? Padding(
                              key: const ValueKey('card'),
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 26),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 520,
                                  ),
                                  child: SelectedFlightCard(
                                    flight: selected,
                                    mine: selected.callsign == mine?.callsign,
                                    onClose: () =>
                                        setState(() => _selected = null),
                                  ),
                                ),
                              ),
                            )
                          : Padding(
                              key: const ValueKey('controls'),
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Center(
                                child: ConstrainedBox(
                                  // Spin buttons in reach of each other on a
                                  // tablet.
                                  constraints: const BoxConstraints(
                                    maxWidth: 480,
                                  ),
                                  child: _Controls(
                                    camera: _camera,
                                    colors: colors,
                                    night: _night,
                                    onSpin: _spinBy,
                                    onNight: () =>
                                        setState(() => _night = !_night),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Keeps the globe centred between the header and controls as they change
  /// size (a flight card is taller than the controls).
  void _measured({double? header, double? controls}) {
    if ((header == null || header == _headerHeight) &&
        (controls == null || controls == _controlsHeight)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _headerHeight = header ?? _headerHeight;
        _controlsHeight = controls ?? _controlsHeight;
      });
    });
  }
}

/// Reports its child's size after each layout.
class _SizeReporter extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onSize;

  const _SizeReporter({required this.onSize, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onSize);

  @override
  void updateRenderObject(BuildContext context, _RenderSizeReporter render) =>
      render.onSize = onSize;
}

class _RenderSizeReporter extends RenderProxyBox {
  ValueChanged<Size> onSize;

  _RenderSizeReporter(this.onSize);

  @override
  void performLayout() {
    super.performLayout();
    onSize(size);
  }
}

class _Header extends StatelessWidget {
  final String network;
  final int? pilots;
  final int controllers;
  final ValueListenable<Object?> camera;
  final int Function() facing;
  final AppPalette colors;
  final bool error;

  const _Header({
    required this.network,
    required this.pilots,
    required this.controllers,
    required this.camera,
    required this.facing,
    required this.colors,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget count(Widget value, String label) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTextStyle(
          style: AppText.display(26, color: colors.text, height: 1),
          child: value,
        ),
        Text(label, style: AppText.body(12, color: colors.textSoft)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: error ? AppColors.coral : AppColors.teal,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.liveNetwork(network),
              style: AppText.eyebrow(color: colors.tealBright),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.worldView,
                  style: AppText.display(36, color: colors.text, height: 1),
                ),
              ),
            ),
            _Pill(
              colors: colors,
              onTap: () =>
                  context.canPop() ? context.pop() : context.go('/map'),
              child: Text(
                l10n.flatMap,
                style: AppText.body(
                  13,
                  weight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 18,
          children: [
            count(
              Text(pilots == null ? '—' : thousands(pilots!)),
              l10n.pilotsLower,
            ),
            count(Text(thousands(controllers)), l10n.controllersLower),
            count(
              ValueListenableBuilder(
                valueListenable: camera,
                builder: (_, _, _) => Text(thousands(facing())),
              ),
              l10n.facingYou,
            ),
          ],
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  final ValueNotifier<({double lat, double lon, double zoom})> camera;
  final AppPalette colors;
  final bool night;
  final void Function(double degrees) onSpin;
  final VoidCallback onNight;

  const _Controls({
    required this.camera,
    required this.colors,
    required this.night,
    required this.onSpin,
    required this.onNight,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget spinButton(IconData icon, String label, double degrees) => Material(
      color: colors.panel,
      shape: CircleBorder(side: BorderSide(color: colors.outline)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onSpin(degrees),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: colors.text, semanticLabel: label),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Row(
          children: [
            spinButton(Icons.chevron_left, l10n.spinWest, -30),
            Expanded(
              child: Column(
                children: [
                  ValueListenableBuilder(
                    valueListenable: camera,
                    builder: (_, c, _) => Text(
                      regionName(l10n, c.lat, c.lon),
                      style: AppText.body(
                        15,
                        weight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.globeHint,
                    textAlign: TextAlign.center,
                    style: AppText.body(12, color: colors.textSoft),
                  ),
                ],
              ),
            ),
            spinButton(Icons.chevron_right, l10n.spinEast, 30),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Semantics(
              toggled: night,
              child: _Pill(
                colors: colors,
                selected: night,
                onTap: onNight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Icon(
                      Icons.contrast,
                      size: 16,
                      color: night ? colors.tealBright : colors.text,
                    ),
                    Text(
                      l10n.dayNight,
                      style: AppText.body(
                        13,
                        weight: FontWeight.w600,
                        color: night ? colors.tealBright : colors.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _Pill(
              colors: colors,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.coral,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Text(
                    l10n.aircraft,
                    style: AppText.body(12, color: colors.textSoft),
                  ),
                ],
              ),
            ),
            _Pill(
              colors: colors,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.35),
                      border: Border.all(color: AppColors.teal),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Text(
                    l10n.staffedFir,
                    style: AppText.body(12, color: colors.textSoft),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A rounded chip: a button when it has [onTap], a legend entry otherwise.
class _Pill extends StatelessWidget {
  final AppPalette colors;
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;

  const _Pill({
    required this.colors,
    required this.child,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final body = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: selected ? AppColors.teal.withValues(alpha: 0.18) : null,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? AppColors.teal : colors.outline),
      ),
      // As wide as what it holds, not the row it sits in.
      child: Align(widthFactor: 1, child: child),
    );
    if (onTap == null) return body;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        // A 48 high target around the 36 high chip.
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: body,
        ),
      ),
    );
  }
}

/// Roughly what part of the world faces you, for the label under the globe.
String regionName(AppLocalizations l10n, double lat, double lon) {
  bool box(double s, double n, double w, double e) =>
      lat >= s && lat <= n && lon >= w && lon <= e;
  if (lat > 66) return l10n.regionArctic;
  if (lat < -60) return l10n.regionAntarctica;
  if (box(35, 72, -12, 40)) return l10n.regionEurope;
  if (box(-35, 37, -18, 52)) return l10n.regionAfrica;
  if (box(15, 72, -170, -52) || box(7, 15, -92, -77)) {
    return l10n.regionNorthAmerica;
  }
  if (box(-56, 12, -82, -34)) return l10n.regionSouthAmerica;
  if (box(5, 75, 40, 180) || box(-10, 5, 95, 141)) return l10n.regionAsia;
  if (box(-50, 0, 110, 180)) return l10n.regionOceania;
  if (lon >= -70 && lon <= 20) return l10n.regionAtlantic;
  if (lon > 20 && lon <= 120 && lat < 30) return l10n.regionIndianOcean;
  return l10n.regionPacific;
}

class _StarsPainter extends CustomPainter {
  final Color color;

  const _StarsPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // The same scatter every time, so the sky doesn't shimmer on rebuilds.
    final random = math.Random(7);
    final points = [
      for (var i = 0; i < (size.width * size.height / 900).round(); i++)
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
    ];
    canvas.drawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = color
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_StarsPainter old) => old.color != color;
}

class _GlobePainter extends CustomPainter {
  final ValueNotifier<({double lat, double lon, double zoom})> camera;
  final double radius;
  final Offset center;
  final LandShapes? land;
  final List<SphereRing> firs;
  final List<FlightSummary> flights;
  final Float64List flightXyz;
  final String? selected;
  final String? mine;

  /// Where the sun is overhead; null leaves the night side off.
  final double? sunLat;
  final double sunLon;
  final GlobePalette palette;
  final Color selectedColor;

  _GlobePainter({
    required this.camera,
    required this.radius,
    required this.center,
    required this.land,
    required this.firs,
    required this.flights,
    required this.flightXyz,
    required this.selected,
    required this.mine,
    required this.sunLat,
    required this.sunLon,
    required this.palette,
    required this.selectedColor,
  }) : super(repaint: camera);

  // Land only moves with the camera; the same view reuses its paths.
  static Object? _landKey;
  static Path? _landFill, _landCoast, _lakes;

  static final List<List<(double, double)>> _graticule = [
    for (var lon = -180; lon < 180; lon += 30)
      [
        for (var lat = -90; lat <= 90; lat += 3)
          (lat.toDouble(), lon.toDouble()),
      ],
    for (var lat = -60; lat <= 60; lat += 30)
      [
        for (var lon = -180; lon <= 180; lon += 3)
          (lat.toDouble(), lon.toDouble()),
      ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final c = camera.value;
    final r = radius * c.zoom;
    final view = GlobeView(lat: c.lat, lon: c.lon, radius: r, center: center);
    final disc = Rect.fromCircle(center: center, radius: r);

    canvas.drawCircle(
      center,
      r + 10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.teal.withValues(alpha: 0.18),
    );
    canvas.drawCircle(center, r, Paint()..color = palette.ocean);
    canvas.save();
    canvas.clipPath(Path()..addOval(disc));

    final graticule = Path();
    for (final line in _graticule) {
      view.addLine(line, graticule);
    }
    canvas.drawPath(
      graticule,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = palette.graticule,
    );

    if (land case final shapes?) {
      final key = (c, radius, center, shapes);
      if (key != _landKey) {
        _landKey = key;
        final fill = Path(), coast = Path(), lakes = Path();
        for (final ring in shapes.land) {
          view.addRing(ring, fill, coast);
        }
        for (final ring in shapes.holes) {
          view.addRing(ring, lakes, coast);
        }
        _landFill = fill;
        _landCoast = coast;
        _lakes = lakes;
      }
      canvas
        ..drawPath(_landFill!, Paint()..color = palette.land)
        ..drawPath(_lakes!, Paint()..color = palette.ocean)
        ..drawPath(
          _landCoast!,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.6
            ..strokeJoin = StrokeJoin.round
            ..color = palette.coast,
        );
    }

    if (firs.isNotEmpty) {
      final fill = Path(), edge = Path();
      for (final ring in firs) {
        final one = Path();
        view.addRing(ring, one, edge);
        fill.addPath(one, Offset.zero);
      }
      canvas
        ..drawPath(
          fill,
          Paint()..color = AppColors.teal.withValues(alpha: 0.20),
        )
        ..drawPath(
          edge,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = AppColors.teal,
        );
    }

    if (sunLat case final lat?) {
      canvas.drawPath(
        view.night(lat, sunLon),
        Paint()
          ..color = palette.night
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 7 * c.zoom),
      );
    }

    // Every plane facing you as one batch of dots.
    final dot = math.min(5.0, 3.2 * math.sqrt(c.zoom));
    final points = <Offset>[];
    Offset? picked, own;
    for (var i = 0; i < flights.length; i++) {
      final x = flightXyz[i * 3],
          y = flightXyz[i * 3 + 1],
          z = flightXyz[i * 3 + 2];
      if (view.depth(x, y, z) <= 0) continue;
      final p = view.project(flights[i].latitude, flights[i].longitude)!;
      final callsign = flights[i].callsign;
      if (callsign == mine) {
        own = p;
      } else if (callsign == selected) {
        picked = p;
      } else {
        points.add(p);
      }
    }
    canvas.drawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = AppColors.coral
        ..strokeWidth = dot
        ..strokeCap = StrokeCap.round,
    );
    if (picked != null) {
      canvas
        ..drawCircle(picked, dot * 2.6, Paint()..color = AppColors.coral)
        ..drawCircle(
          picked,
          dot * 2.6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = selectedColor,
        );
    }
    if (own != null) {
      canvas
        ..drawCircle(
          own,
          dot * 4,
          Paint()..color = AppColors.coral.withValues(alpha: 0.35),
        )
        ..drawCircle(own, dot * 1.6, Paint()..color = selectedColor);
    }
    canvas.restore();

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = palette.rim,
    );
  }

  @override
  bool shouldRepaint(_GlobePainter old) =>
      old.radius != radius ||
      old.center != center ||
      old.land != land ||
      old.firs != firs ||
      old.flights != flights ||
      old.selected != selected ||
      old.mine != mine ||
      old.sunLat != sunLat ||
      old.sunLon != sunLon ||
      old.palette != palette ||
      old.selectedColor != selectedColor;
}

/// The Map screen's way into the globe.
class WorldViewButton extends StatelessWidget {
  const WorldViewButton({super.key});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.worldView,
    child: Material(
      color: context.colors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/map/world'),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            Icons.public,
            color: context.colors.text,
            semanticLabel: context.l10n.worldView,
          ),
        ),
      ),
    ),
  );
}
