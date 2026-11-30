import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../core/format.dart';
import '../../core/layout.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/airport.dart';
import '../../data/models/flight.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import '../../core/settings.dart';
import '../../data/live_data_provider.dart';
import '../map/live_map.dart';
import 'airline_sheet.dart';
import 'flight_providers.dart';
import 'my_flight.dart';
import 'my_flight_widgets.dart';
import 'route_progress.dart';
import '../../core/l10n.dart';
import '../../core/tips.dart';
import '../../widgets/error_view.dart';
import '../../widgets/spotlight.dart';

class FlightDetailsScreen extends ConsumerWidget {
  final String callsign;

  const FlightDetailsScreen({super.key, required this.callsign});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flight = ref.watch(flightProvider(callsign));

    return Scaffold(
      body: switch (flight) {
        AsyncValue(value: final Flight f) => _Details(flight: f),
        AsyncValue(hasValue: true) => _Gone(callsign: callsign),
        AsyncError(:final error) => ErrorView.forError(
          context,
          error,
          onRetry: () => ref.invalidate(flightProvider(callsign)),
          secondaryLabel: context.l10n.backToFlights,
          onSecondary: () => _leave(context),
        ),
        _ => const Loading(),
      },
    );
  }
}

/// Back to wherever the flight was opened from, or the Flights tab.
void _leave(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/flights');
  }
}

/// The flight disconnected (or landed and logged off) while being viewed,
/// or before the link was opened.
class _Gone extends StatelessWidget {
  final String callsign;

  const _Gone({required this.callsign});

  @override
  Widget build(BuildContext context) => ErrorView(
    icon: Icons.link_off,
    title: context.l10n.flightGoneTitle(callsign),
    message: context.l10n.flightGoneMessage,
    primaryLabel: context.l10n.backToFlights,
    primaryIcon: Icons.flight,
    onPrimary: () => _leave(context),
    code: 'FLT-410 · $callsign',
  );
}

class _Details extends ConsumerStatefulWidget {
  final Flight flight;

  const _Details({required this.flight});

  @override
  ConsumerState<_Details> createState() => _DetailsState();
}

class _DetailsState extends ConsumerState<_Details> {
  final _airlineKey = GlobalKey();
  final _departureKey = GlobalKey();
  final _arrivalKey = GlobalKey();

  Flight get flight => widget.flight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowTip());
  }

  /// On the first visit, point out what can be tapped: the flight number
  /// (airline details) and both airports.
  Future<void> _maybeShowTip() async {
    final tips = ref.read(tipsProvider.notifier);
    if (!tips.shouldShow(Tip.flightDetails)) return;
    // Let the page finish sliding in, and the airline load.
    final animation = ModalRoute.of(context)?.animation;
    if (animation != null && !animation.isCompleted) {
      final done = Completer<void>();
      void listener(AnimationStatus status) {
        if (status.isCompleted && !done.isCompleted) done.complete();
      }

      animation.addStatusListener(listener);
      await done.future.timeout(const Duration(seconds: 2), onTimeout: () {});
      animation.removeStatusListener(listener);
    }
    final icao = airlineIcao(flight.callsign);
    if (icao != null) {
      try {
        await ref
            .read(airlineProvider(icao).future)
            .timeout(const Duration(seconds: 4));
      } catch (_) {
        return;
      }
    }
    // A beat for the card to rebuild with the airline before measuring.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final l10n = context.l10n;
    final plan = flight.flightPlan;
    bool known(String? code) => code != null && code.isNotEmpty;
    // Only once all three spots can be tapped (a known airline and both
    // airports), so the tip never shows something that does nothing; until
    // then it waits for the next flight.
    if (!_hasAirline ||
        _airlineKey.currentContext == null ||
        !known(plan?.departure) ||
        !known(plan?.arrival)) {
      return;
    }
    final targets = [
      SpotlightTarget(_airlineKey, l10n.tipAirline),
      SpotlightTarget(_departureKey, l10n.tipDeparture, below: true),
      SpotlightTarget(
        _arrivalKey,
        l10n.tipArrival,
        below: true,
        alignEnd: true,
      ),
    ];
    await tips.markSeen(Tip.flightDetails);
    if (!mounted) return;
    await showSpotlight(
      context,
      targets: targets,
      title: l10n.tipTitle,
      message: l10n.tipFlightDetails,
    );
  }

  bool get _hasAirline {
    final icao = airlineIcao(flight.callsign);
    return icao != null && ref.read(airlineProvider(icao)).value != null;
  }

  @override
  Widget build(BuildContext context) {
    final airports = ref.watch(airportIndexProvider).value;
    final plan = flight.flightPlan;
    final progress = RouteProgress.compute(
      departure: plan?.departure,
      arrival: plan?.arrival,
      latitude: flight.latitude,
      longitude: flight.longitude,
      groundspeed: flight.groundSpeed,
      airports: airports,
    );
    final track = ref.watch(flightTrackProvider(flight.callsign)).value;
    final icao = airlineIcao(flight.callsign);
    final airline = icao == null
        ? null
        : ref.watch(airlineProvider(icao)).value;
    final aircraftCode = plan?.aircraftShort ?? '';
    final aircraft = aircraftCode.isEmpty
        ? null
        : ref.watch(aircraftProvider(aircraftCode)).value;
    final top = MediaQuery.paddingOf(context).top;
    final mine =
        ref.watch(myFlightProvider.select((f) => f?.callsign)) ==
        flight.callsign;
    final myCid = ref.watch(myCidProvider);

    final summary = _SummaryCard(
      flight: flight,
      progress: progress,
      airline: airline,
      mine: mine,
      aircraftName: aircraft?.displayName,
      airlineKey: _airlineKey,
      departureKey: _departureKey,
      arrivalKey: _arrivalKey,
    );
    final sections = <Widget>[
      if (progress != null) _TimeToGo(progress: progress),
      const SizedBox(height: 26),
      _CrewRow(
        code: context.l10n.crewCaptain,
        title: mine
            ? context.l10n.you
            : (flight.pilotName.isEmpty
                  ? context.l10n.unknownPilot
                  : flight.pilotName),
        subtitle: mine && myCid != null
            ? context.l10n.connectedAs(myCid)
            : context.l10n.pilotInCommand,
      ),
      if (airline != null)
        _CrewRow(
          code: context.l10n.crewCompany,
          title: airline.name,
          subtitle: [
            airline.callsign,
            airline.country,
          ].where((s) => s.isNotEmpty).join(' · '),
          trailing: AirlineBadge(callsign: flight.callsign, size: 36),
          onTap: () => showAirlineSheet(
            context,
            airline,
            flightCallsign: flight.callsign,
          ),
        ),
      _CrewRow(
        code: context.l10n.crewAircraft,
        title: aircraft?.displayName.isNotEmpty == true
            ? aircraft!.displayName
            : (aircraftCode.isEmpty
                  ? context.l10n.unknownAircraft
                  : aircraftCode),
        subtitle: [
          aircraftCode,
          if (aircraft != null && aircraft.engines > 0)
            context.l10n.enginesCount('${aircraft.engines}'),
        ].where((s) => s.isNotEmpty).join(' · '),
        last: true,
      ),
      if (plan != null) ...[
        const SizedBox(height: 26),
        Text(context.l10n.flightPlanCaps, style: AppText.display(22)),
        const SizedBox(height: 12),
        _FlightPlanTicket(plan: plan),
      ] else ...[
        const SizedBox(height: 26),
        Text(
          context.l10n.noFlightPlanFiled,
          style: AppText.body(14, color: context.colors.textMuted),
        ),
      ],
    ];
    if (context.isTablet) {
      return _TabletLayout(
        flight: flight,
        mine: mine,
        map: _RouteOverview(flight: flight, track: track, mine: mine),
        summary: summary,
        sections: sections,
      );
    }

    return CustomScrollView(
      slivers: [
        // Header and summary card share one box so the card can overlap the
        // map (the viewport paints earlier slivers on top of later ones).
        SliverToBoxAdapter(
          child: Column(
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 290 + top,
                    child: DottedBackdrop(
                      arcs: false,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _TrackPainter(
                          flight: flight,
                          track: track,
                          departure: progress?.departure,
                          arrival: progress?.arrival,
                          topInset: top,
                          mine: mine,
                          colors: context.colors,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: top + 8,
                    child: const BackCircleButton(onBackdrop: true),
                  ),
                  Positioned(
                    right: 16,
                    top: top + 18,
                    child: mine
                        ? Tag(
                            context.l10n.yourFlightCaps,
                            background: AppColors.coral,
                            foreground: AppColors.onAccent,
                          )
                        : Tag.solid(ref.watch(networkProvider).label),
                  ),
                ],
              ),
              Transform.translate(
                offset: const Offset(0, -64),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: summary,
                ),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          sliver: SliverList.list(children: sections),
        ),
      ],
    );
  }
}

/// The tablet's page: the route on a real map, with the details beside it, or
/// under it on narrow screens.
class _TabletLayout extends ConsumerWidget {
  final Flight flight;
  final bool mine;
  final Widget map;
  final Widget summary;
  final List<Widget> sections;

  const _TabletLayout({
    required this.flight,
    required this.mine,
    required this.map,
    required this.summary,
    required this.sections,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final mapPane = Stack(
      fit: StackFit.expand,
      children: [
        map,
        Positioned(
          left: 16,
          top: top + 8,
          child: const BackCircleButton(onBackdrop: true),
        ),
        Positioned(
          right: 16,
          top: top + 18,
          child: mine
              ? Tag(
                  context.l10n.yourFlightCaps,
                  background: AppColors.coral,
                  foreground: AppColors.onAccent,
                )
              : Tag.solid(ref.watch(networkProvider).label),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= tabletWideContent;
        final details = ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            wide ? top + 12 : 12,
            16,
            bottom + 24,
          ),
          children: [summary, const SizedBox(height: 22), ...sections],
        );
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: mapPane),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: context.colors.hairline,
              ),
              SizedBox(width: 560, child: details),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 340 + top, child: mapPane),
            Expanded(child: details),
          ],
        );
      },
    );
  }
}

/// The flight's route on the live map: flown solid, the rest dashed, and both
/// airports labelled.
class _RouteOverview extends ConsumerWidget {
  final Flight flight;
  final FlightTrack? track;
  final bool mine;

  const _RouteOverview({
    required this.flight,
    required this.track,
    required this.mine,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final airports = ref.watch(airportIndexProvider).value;
    final plan = flight.flightPlan;
    final departure = airports?[plan?.departure?.toUpperCase()];
    final arrival = airports?[plan?.arrival?.toUpperCase()];
    final here = LatLng(flight.latitude, flight.longitude);
    final color = mine ? AppColors.coral : AppColors.teal;
    LatLng at(AirportRef a) => LatLng(a.latitude, a.longitude);
    Marker label(AirportRef a, String code) => Marker(
      point: at(a),
      width: 170,
      height: 62,
      // Hangs under its airport, with the dot on the spot.
      alignment: Alignment.bottomCenter,
      child: _AirportPin(code: code, name: shortAirportName(a)),
    );
    final flown = [
      if (track != null)
        for (final p in track!.points) LatLng(p.latitude, p.longitude),
      here,
    ];
    return LiveMap(
      // The camera fits once when built, so it waits for the airports.
      key: ValueKey('${flight.callsign}-${airports != null}'),
      interactive: true,
      fitPoints: [
        ?(departure == null ? null : at(departure)),
        here,
        ?(arrival == null ? null : at(arrival)),
      ],
      fitPadding: const EdgeInsets.fromLTRB(70, 90, 70, 70),
      fitMaxZoom: 8,
      selectedFlight: flight.callsign,
      lines: [
        if (flown.length > 1)
          Polyline(points: flown, color: color, strokeWidth: 3),
        if (arrival != null)
          Polyline(
            points: [here, at(arrival)],
            color: color.withValues(alpha: 0.7),
            strokeWidth: 2,
            pattern: StrokePattern.dashed(segments: const [12, 8]),
          ),
      ],
      markers: [
        if (departure != null) label(departure, plan!.departure!),
        if (arrival != null) label(arrival, plan!.arrival!),
      ],
    );
  }
}

class _AirportPin extends StatelessWidget {
  final String code;
  final String name;

  const _AirportPin({required this.code, required this.name});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: context.colors.panel,
          shape: BoxShape.circle,
          border: Border.all(color: context.colors.text, width: 2.5),
        ),
      ),
      const SizedBox(height: 4),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: context.colors.panel.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.colors.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(code, style: AppText.mono(12, weight: FontWeight.w700)),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(10, color: context.colors.textMuted),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SummaryCard extends StatelessWidget {
  final Flight flight;
  final RouteProgress? progress;

  final Airline? airline;
  final bool mine;
  final String? aircraftName;
  final GlobalKey airlineKey;
  final GlobalKey departureKey;
  final GlobalKey arrivalKey;

  const _SummaryCard({
    required this.flight,
    this.progress,
    this.airline,
    this.mine = false,
    this.aircraftName,
    required this.airlineKey,
    required this.departureKey,
    required this.arrivalKey,
  });

  @override
  Widget build(BuildContext context) {
    final plan = flight.flightPlan;
    // The airline's radio callsign, e.g. SPRINGBOK for SAA.
    final subtitle = airline?.callsign.trim().toUpperCase() ?? '';
    final mySubtitle = [
      ?airline?.name,
      if (aircraftName?.isNotEmpty == true)
        aircraftName!
      else if (plan?.aircraftShort.isNotEmpty == true)
        plan!.aircraftShort,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(22),
        border: mine
            ? Border.all(color: AppColors.coral, width: 1.5)
            : Border.all(color: context.colors.outline),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow,
            blurRadius: 30,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            key: airlineKey,
            borderRadius: BorderRadius.circular(12),
            onTap: airline == null
                ? null
                : () => showAirlineSheet(
                    context,
                    airline!,
                    flightCallsign: flight.callsign,
                  ),
            child: Row(
              children: [
                AirlineBadge(callsign: flight.callsign, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              flight.callsign,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.mono(22, weight: FontWeight.w700),
                            ),
                          ),
                          if (mine) ...[
                            const SizedBox(width: 8),
                            const YouTag(),
                          ],
                          if (airline != null) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: context.colors.textMuted,
                            ),
                          ],
                        ],
                      ),
                      if (mine)
                        Text(
                          mySubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            13,
                            color: context.colors.textMuted,
                          ),
                        )
                      else if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.mono(
                            12,
                            color: context.colors.tealBright,
                            letterSpacing: 1.4,
                          ),
                        ),
                    ],
                  ),
                ),
                if (progress != null)
                  Tag(phaseName(context.l10n, progress!.phase)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _End(
                key: departureKey,
                code: plan?.departure ?? '----',
                name: progress == null
                    ? ''
                    : shortAirportName(progress!.departure),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress?.fraction ?? 0,
                      minHeight: 4,
                      backgroundColor: context.colors.outline,
                      color: AppColors.teal,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _End(
                key: arrivalKey,
                code: plan?.arrival ?? '----',
                name: progress == null
                    ? ''
                    : shortAirportName(progress!.arrival),
                end: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: context.colors.hairline),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Readout(
                  context.l10n.altitude,
                  altitudeLabel(flight.altitude),
                ),
              ),
              Expanded(
                child: Readout(context.l10n.speed, '${flight.groundSpeed} kt'),
              ),
              Expanded(
                child: Readout(
                  context.l10n.heading,
                  headingLabel(flight.heading),
                  trailing: _Compass(heading: flight.heading),
                ),
              ),
              Expanded(
                child: Readout(
                  context.l10n.squawk,
                  flight.transponder.isEmpty ? '—' : flight.transponder,
                  mono: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _End extends StatelessWidget {
  final String code;
  final String name;
  final bool end;

  const _End({
    super.key,
    required this.code,
    required this.name,
    this.end = false,
  });

  @override
  Widget build(BuildContext context) {
    final known = code.isNotEmpty && code != '----';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 120),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: known ? () => context.push('/airport/$code') : null,
        child: Column(
          crossAxisAlignment: end
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Text(code, style: AppText.display(34)),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    name.isEmpty ? code : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(12, color: context.colors.textMuted),
                  ),
                ),
                if (known)
                  Icon(
                    Icons.chevron_right,
                    size: 14,
                    color: context.colors.textMuted,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Compass extends StatelessWidget {
  final int heading;

  const _Compass({required this.heading});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 14,
    height: 14,
    child: CustomPaint(painter: _CompassPainter(heading, context.colors)),
  );
}

class _CompassPainter extends CustomPainter {
  final AppPalette colors;
  final int heading;

  _CompassPainter(this.heading, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      size.width / 2 - 0.75,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = colors.dash,
    );
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(heading * math.pi / 180);
    final r = size.width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(0, -r * 0.7)
        ..lineTo(r * 0.3, 0)
        ..lineTo(-r * 0.3, 0)
        ..close(),
      Paint()..color = AppColors.coral,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CompassPainter old) =>
      old.heading != heading || old.colors != colors;
}

class _TimeToGo extends ConsumerWidget {
  final RouteProgress progress;

  const _TimeToGo({required this.progress});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eta = progress.eta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.timeToDestinationCaps,
                    style: AppText.eyebrow(color: context.colors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    progress.timeToGo == null
                        ? phaseName(context.l10n, progress.phase)
                        : durationText(context.l10n, progress.timeToGo!),
                    style: AppText.display(52),
                  ),
                ],
              ),
            ),
            if (eta != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    context.l10n.eta,
                    style: AppText.eyebrow(color: context.colors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ref.watch(timeFormatterProvider).time(eta),
                    style: AppText.display(
                      28,
                      weight: FontWeight.w600,
                      color: context.colors.tealBright,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: SizedBox(
            height: 10,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: math.max(1, progress.travelledNm.round()),
                  child: const ColoredBox(color: AppColors.teal),
                ),
                const SizedBox(width: 3),
                Expanded(
                  flex: math.max(1, progress.remainingNm.round()),
                  child: ColoredBox(color: context.colors.dash),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Distance(
              value: progress.travelledNm,
              label: context.l10n.nmTravelled,
            ),
            _Distance(value: progress.remainingNm, label: context.l10n.nmToGo),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.totalDistance(thousands(progress.totalNm.round())),
          style: AppText.body(12, color: context.colors.textMuted),
        ),
      ],
    );
  }
}

class _Distance extends StatelessWidget {
  final double value;
  final String label;

  const _Distance({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: thousands(value.round()),
          style: AppText.mono(13, weight: FontWeight.w700),
        ),
        TextSpan(
          text: ' $label',
          style: AppText.body(13, color: context.colors.textMuted),
        ),
      ],
    ),
  );
}

class _CrewRow extends StatelessWidget {
  final String code;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final bool last;
  final VoidCallback? onTap;

  const _CrewRow({
    required this.code,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.last = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: context.colors.hairline),
          bottom: last
              ? BorderSide(color: context.colors.hairline)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              code,
              style: AppText.mono(
                10,
                color: context.colors.textMuted,
                letterSpacing: 1,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.body(16, weight: FontWeight.w600)),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: AppText.body(12, color: context.colors.textMuted),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

class _FlightPlanTicket extends StatelessWidget {
  final FlightPlan plan;

  const _FlightPlanTicket({required this.plan});

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Readout(
                  context.l10n.filedAltitude,
                  _filedAltitude(plan.altitude),
                  mono: true,
                ),
              ),
              Expanded(
                child: Readout(
                  context.l10n.alternate,
                  plan.alternate.isEmpty ? '—' : plan.alternate,
                  mono: true,
                ),
              ),
              Expanded(
                child: Readout(
                  context.l10n.aircraft,
                  plan.aircraftShort.isEmpty ? '—' : plan.aircraftShort,
                  mono: true,
                ),
              ),
            ],
          ),
        ),
        const TicketDivider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: SelectableText(
            plan.route.isEmpty ? context.l10n.noRouteFiled : plan.route,
            style: AppText.mono(
              12,
              color: context.colors.textSoft,
              height: 1.7,
            ),
          ),
        ),
      ],
    ),
  );

  String _filedAltitude(String raw) {
    final feet = int.tryParse(raw);
    return feet == null ? (raw.isEmpty ? '—' : raw) : altitudeLabel(feet);
  }
}

/// Draws the flown track (solid), the rest of the way (dashed) and both
/// airports, fitted into the header.
class _TrackPainter extends CustomPainter {
  final Flight flight;
  final FlightTrack? track;
  final AirportRef? departure;
  final AirportRef? arrival;
  final double topInset;
  final bool mine;
  final AppPalette colors;

  _TrackPainter({
    required this.flight,
    this.track,
    this.departure,
    this.arrival,
    required this.topInset,
    this.mine = false,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final trackPoints = track?.points ?? const <TrackPoint>[];
    final raw = <(double, double)>[
      if (departure != null) (departure!.latitude, departure!.longitude),
      ...trackPoints.map((p) => (p.latitude, p.longitude)),
      (flight.latitude, flight.longitude),
      if (arrival != null) (arrival!.latitude, arrival!.longitude),
    ];

    // Unwrap longitudes so a route across the date line stays continuous.
    final points = <(double, double)>[];
    for (final (lat, lon) in raw) {
      var l = lon;
      if (points.isNotEmpty) {
        final prev = points.last.$2;
        while (l - prev > 180) {
          l -= 360;
        }
        while (l - prev < -180) {
          l += 360;
        }
      }
      points.add((lat, l));
    }
    final depIndex = departure != null ? 0 : null;
    final currentIndex = (departure != null ? 1 : 0) + trackPoints.length;
    final arrIndex = arrival != null ? currentIndex + 1 : null;

    final lats = points.map((p) => p.$1);
    final lons = points.map((p) => p.$2);
    var minLat = lats.reduce(math.min), maxLat = lats.reduce(math.max);
    var minLon = lons.reduce(math.min), maxLon = lons.reduce(math.max);
    final span = math.max(math.max(maxLat - minLat, maxLon - minLon), 0.5);
    final cx = (minLon + maxLon) / 2, cy = (minLat + maxLat) / 2;
    minLon = cx - span / 2;
    maxLon = cx + span / 2;
    minLat = cy - span / 2;
    maxLat = cy + span / 2;

    final area = Rect.fromLTRB(
      40,
      topInset + 70,
      size.width - 40,
      size.height - 84,
    );
    final scale = math.min(area.width, area.height) / span;
    Offset project((double, double) p) => Offset(
      area.center.dx + (p.$2 - cx) * scale,
      area.center.dy - (p.$1 - cy) * scale,
    );

    final flown = Path();
    final start = depIndex != null ? project(points[depIndex]) : null;
    final current = project(points[currentIndex]);
    for (var i = 0; i <= currentIndex; i++) {
      final o = project(points[i]);
      if (i == 0) {
        flown.moveTo(o.dx, o.dy);
      } else {
        flown.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(
      flown,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.teal,
    );

    if (arrIndex != null) {
      final end = project(points[arrIndex]);
      final dash = Paint()
        ..color = AppColors.teal.withValues(alpha: 0.7)
        ..strokeWidth = 2;
      final delta = end - current;
      final length = delta.distance;
      for (var d = 0.0; d < length; d += 10) {
        final a = current + delta * (d / length);
        final b = current + delta * (math.min(d + 5, length) / length);
        canvas.drawLine(a, b, dash);
      }
      _airport(canvas, end);
      _label(canvas, size, arrival!, end, current);
    }
    if (start != null) {
      _airport(canvas, start);
      _label(canvas, size, departure!, start, current);
    }

    canvas.drawCircle(
      current,
      mine ? 18 : 16,
      Paint()
        ..color = mine
            ? AppColors.coral.withValues(alpha: 0.25)
            : AppColors.teal.withValues(alpha: 0.22),
    );
    final icon = Icons.flight;
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 22,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: colors.text,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(current.dx, current.dy);
    canvas.rotate(flight.heading * math.pi / 180);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  void _airport(Canvas canvas, Offset o) {
    canvas.drawCircle(o, 5, Paint()..color = colors.background);
    canvas.drawCircle(
      o,
      5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = colors.text,
    );
  }

  /// Airport name (or ICAO code) next to its point, on the side away from
  /// the aircraft so it doesn't sit on the track.
  void _label(
    Canvas canvas,
    Size size,
    AirportRef airport,
    Offset point,
    Offset aircraft,
  ) {
    final name = shortAirportName(airport);
    final text = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: airport.ident,
            style: AppText.mono(
              11,
              weight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          if (name.isNotEmpty && name != airport.ident)
            TextSpan(
              text: '\n$name',
              style: AppText.body(11, color: colors.textSoft),
            ),
        ],
      ),
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: 140);

    const pad = EdgeInsets.symmetric(horizontal: 8, vertical: 5);
    final box = Size(text.width + pad.horizontal, text.height + pad.vertical);
    var away = point - aircraft;
    away = away.distance < 1 ? const Offset(0, 1) : away / away.distance;
    final anchor = point + away * 12;
    var left = away.dx >= 0 ? anchor.dx : anchor.dx - box.width;
    var top = away.dy >= 0 ? anchor.dy : anchor.dy - box.height;
    // Keep clear of the status bar/back button and the summary card below.
    left = left.clamp(8.0, size.width - box.width - 8);
    top = top.clamp(topInset + 56, size.height - 70 - box.height);

    final rect = RRect.fromRectAndRadius(
      Offset(left, top) & box,
      const Radius.circular(8),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = colors.background.withValues(alpha: 0.88),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = colors.outline,
    );
    text.paint(canvas, Offset(left + pad.left, top + pad.top));
  }

  @override
  bool shouldRepaint(covariant _TrackPainter old) =>
      old.flight != flight ||
      old.track != track ||
      old.departure != departure ||
      old.arrival != arrival ||
      old.topInset != topInset ||
      old.mine != mine ||
      old.colors != colors;
}
