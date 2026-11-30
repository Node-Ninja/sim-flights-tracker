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
import '../../data/models/flight.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../control/control_widgets.dart';
import '../tablet/tablet_widgets.dart';
import 'flight_providers.dart';
import 'my_flight.dart';
import 'route_progress.dart';

/// Controllers working a flight's route: its two airports, and the area
/// sectors on the straight line between them.
List<ControllerSummary> controllersAlongRoute(
  FlightSummary flight,
  List<ControllerSummary> controllers,
  List<Sector>? sectors,
  Map<String, AirportRef>? airports,
) {
  final found = <ControllerSummary>[
    ...destinationControllers(controllers, flight.departure),
    ...destinationControllers(controllers, flight.arrival),
  ];
  final dep = airports?[flight.departure?.toUpperCase()];
  final arr = airports?[flight.arrival?.toUpperCase()];
  if (sectors != null && dep != null && arr != null) {
    const samples = 24;
    final points = [
      for (var i = 0; i <= samples; i++)
        (
          dep.latitude + (arr.latitude - dep.latitude) * i / samples,
          dep.longitude + (arr.longitude - dep.longitude) * i / samples,
        ),
    ];
    for (final c in controllers) {
      if (c.facility != Facility.center && c.facility != Facility.service) {
        continue;
      }
      final sector = sectorForCallsign(c.callsign, sectors);
      if (sector == null || sector.ring.length < 3) continue;
      if (points.any((p) => pointInRing(p.$1, p.$2, sector.ring))) {
        found.add(c);
      }
    }
  }
  return {for (final c in found) c.callsign: c}.values.toList();
}

/// A selected flight's details, for the panes beside the Flights table and
/// over the Map. The buttons are the screen's own.
class FlightPaneBody extends ConsumerWidget {
  final FlightSummary flight;
  final Widget? leading;
  final Widget? trailing;
  final bool showPlan;
  final EdgeInsets padding;
  final List<Widget> actions;

  const FlightPaneBody({
    super.key,
    required this.flight,
    this.leading,
    this.trailing,
    this.showPlan = false,
    this.padding = const EdgeInsets.all(16),
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final airports = ref.watch(airportIndexProvider).value;
    final sectors = ref.watch(sectorsProvider).value;
    final live = ref.watch(liveDataProvider).value;
    final details = ref.watch(flightProvider(flight.callsign)).value;
    final track = ref.watch(flightTrackProvider(flight.callsign)).value;
    final time = ref.watch(timeFormatterProvider);
    final mine = ref.watch(myFlightProvider)?.callsign == flight.callsign;
    final progress = RouteProgress.compute(
      departure: flight.departure,
      arrival: flight.arrival,
      latitude: flight.latitude,
      longitude: flight.longitude,
      groundspeed: flight.groundspeed,
      airports: airports,
    );
    final airlineCode = airlineIcao(flight.callsign);
    final airline = airlineCode == null
        ? null
        : ref.watch(airlineProvider(airlineCode)).value;
    final typeCode = flight.aircraftType;
    final aircraft = typeCode == null
        ? null
        : ref.watch(aircraftProvider(typeCode)).value;
    final aircraftName = aircraft?.displayName.isNotEmpty == true
        ? aircraft!.displayName
        : typeCode;
    final plan = details?.flightPlan;
    final atc = controllersAlongRoute(
      flight,
      live?.activeControllers ?? const [],
      sectors,
      airports,
    );
    final points = track?.points ?? const <TrackPoint>[];

    final body = ListView(
      padding: actions.isEmpty ? padding : padding.copyWith(bottom: 12),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                          style: AppText.display(28),
                        ),
                      ),
                      if (mine) ...[
                        const SizedBox(width: 8),
                        Tag(
                          l10n.youTag,
                          background: AppColors.coral,
                          foreground: AppColors.onAccent,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    [?airline?.name, ?aircraftName].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(13, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
        if (leading != null) ...[const SizedBox(height: 12), leading!],
        const SizedBox(height: 14),
        _RouteHeader(flight: flight, progress: progress, time: time),
        const SizedBox(height: 16),
        _Grid(
          children: [
            Readout(l10n.altitude, altitudeLabel(flight.altitude), mono: true),
            Readout(
              l10n.groundSpeedShort,
              '${flight.groundspeed} kt',
              mono: true,
            ),
            Readout(l10n.heading, headingLabel(flight.heading), mono: true),
            Readout(l10n.squawk, details?.transponder ?? '—', mono: true),
            Readout(
              l10n.distanceLabel,
              progress == null
                  ? '—'
                  : '${thousands(progress.totalNm.round())} nm',
              mono: true,
            ),
            _Pilot(name: details?.pilotName),
          ],
        ),
        if (points.length > 1) ...[
          const SizedBox(height: 18),
          PanelHeading(l10n.altitudeProfile),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: CustomPaint(
              size: Size.infinite,
              painter: _AltitudePainter(
                points: points,
                current: flight.altitude,
                remaining: progress == null || progress.totalNm <= 0
                    ? 0
                    : 1 - progress.fraction,
                colors: context.colors,
                top: altitudeLabel(
                  points
                      .map((p) => p.altitude)
                      .fold(flight.altitude, (a, b) => a > b ? a : b),
                ),
              ),
            ),
          ),
        ],
        if (plan != null && plan.route.isNotEmpty) ...[
          const SizedBox(height: 18),
          PanelHeading(l10n.routeCaption),
          const SizedBox(height: 8),
          Text(
            plan.route,
            maxLines: showPlan ? 6 : 3,
            overflow: TextOverflow.ellipsis,
            style: AppText.mono(
              12,
              color: context.colors.textSoft,
              height: 1.5,
            ),
          ),
        ],
        if (atc.isNotEmpty) ...[
          const SizedBox(height: 18),
          PanelHeading(l10n.atcAlongRoute),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final c in atc) AtcFrequencyChip(controller: c)],
          ),
        ],
        if (showPlan && plan != null) ...[
          const SizedBox(height: 18),
          PanelHeading(l10n.flightPlanCaption),
          const SizedBox(height: 10),
          _Grid(
            children: [
              if (plan.alternate.isNotEmpty)
                Readout(l10n.alternate, plan.alternate, mono: true),
              if (plan.altitude.isNotEmpty)
                Readout(
                  l10n.filedAltitude,
                  altitudeLabel(int.tryParse(plan.altitude) ?? 0),
                  mono: true,
                ),
              if (plan.aircraftFaa.isNotEmpty)
                Readout(l10n.aircraftLabel, plan.aircraftFaa, mono: true),
            ],
          ),
        ],
      ],
    );
    if (actions.isEmpty) return body;
    // The buttons stay in reach however long the details run.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: body),
        Container(
          padding: EdgeInsets.fromLTRB(
            padding.left,
            12,
            padding.right,
            padding.bottom,
          ),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.colors.hairline)),
          ),
          child: Row(
            spacing: 8,
            children: [for (final a in actions) Expanded(child: a)],
          ),
        ),
      ],
    );
  }
}

class _Pilot extends StatelessWidget {
  final String? name;

  const _Pilot({this.name});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.l10n.pilotLabel,
        style: AppText.body(11, color: context.colors.textMuted),
      ),
      const SizedBox(height: 2),
      Text(
        name == null || name!.isEmpty ? '—' : name!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.body(14, weight: FontWeight.w600),
      ),
    ],
  );
}

class _Grid extends StatelessWidget {
  final List<Widget> children;

  const _Grid({required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - 16) / 3;
      return Wrap(
        spacing: 8,
        runSpacing: 12,
        children: [for (final c in children) SizedBox(width: width, child: c)],
      );
    },
  );
}

class _RouteHeader extends StatelessWidget {
  final FlightSummary flight;
  final RouteProgress? progress;
  final TimeFormatter time;

  const _RouteHeader({
    required this.flight,
    required this.progress,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final toGo = progress?.timeToGo;
    final eta = progress?.eta;
    final summary = [
      if (progress != null) '${(progress!.fraction * 100).round()}%',
      if (toGo != null) durationText(l10n, toGo),
    ].join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _End(
          code: flight.departure ?? '----',
          name: progress == null ? '' : shortAirportName(progress!.departure),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress?.fraction ?? 0,
                    minHeight: 4,
                    backgroundColor: context.colors.outline,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  summary,
                  maxLines: 1,
                  style: AppText.mono(10, color: context.colors.textMuted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        _End(
          code: flight.arrival ?? '----',
          name: [
            if (progress != null) shortAirportName(progress!.arrival),
            if (eta != null) '${l10n.eta} ${time.time(eta)}',
          ].join('\n'),
          end: true,
        ),
      ],
    );
  }
}

class _End extends StatelessWidget {
  final String code;
  final String name;
  final bool end;

  const _End({required this.code, required this.name, this.end = false});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 110),
    child: Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(code, style: AppText.display(26)),
        if (name.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            name,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: end ? TextAlign.end : TextAlign.start,
            style: AppText.body(11, color: context.colors.textMuted),
          ),
        ],
      ],
    ),
  );
}

/// A controller's callsign and frequency in a small LCD chip.
class AtcFrequencyChip extends StatelessWidget {
  final ControllerSummary controller;

  const AtcFrequencyChip({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.display,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: BorderSide(color: context.colors.displayEdge),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => showControllerSheet(context, controller),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Text(
          '${controller.callsign} ${frequencyLabel(controller.frequency)}',
          style: AppText.mono(11, color: context.colors.displayText),
        ),
      ),
    ),
  );
}

/// The flight's altitude so far from its track, filled underneath, with a
/// dotted line for the part of the route still to fly.
class _AltitudePainter extends CustomPainter {
  final List<TrackPoint> points;
  final int current;
  final double remaining;
  final AppPalette colors;
  final String top;

  _AltitudePainter({
    required this.points,
    required this.current,
    required this.remaining,
    required this.colors,
    required this.top,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final first = points.first.timestamp;
    final span = (points.last.timestamp - first).toDouble();
    if (span <= 0) return;
    final ceiling = points
        .map((p) => p.altitude)
        .fold(current, (a, b) => a > b ? a : b)
        .toDouble();
    if (ceiling <= 0) return;
    final flown = size.width * (1 - remaining.clamp(0.0, 0.8));
    const labelSpace = 18.0;
    final plotHeight = size.height - labelSpace;
    double y(num altitude) =>
        size.height - (altitude / ceiling).clamp(0.0, 1.0) * plotHeight;

    final line = Path()..moveTo(0, y(points.first.altitude));
    // At most one point per pixel: long flights have thousands.
    final step = (points.length / flown).ceil().clamp(1, points.length);
    for (var i = 0; i < points.length; i += step) {
      final p = points[i];
      line.lineTo((p.timestamp - first) / span * flown, y(p.altitude));
    }
    line.lineTo(flown, y(current));

    final fill = Path.from(line)
      ..lineTo(flown, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = AppColors.teal.withValues(alpha: 0.18),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(
      Offset(flown, y(current)),
      3.5,
      Paint()..color = AppColors.teal,
    );

    if (flown < size.width) {
      final dash = Paint()
        ..color = colors.routeDot
        ..strokeWidth = 1.2;
      for (var x = flown + 8; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, y(current)), Offset(x + 3, y(current)), dash);
      }
    }
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      Paint()..color = colors.hairline,
    );
    TextPainter(
        text: TextSpan(
          text: top,
          style: AppText.mono(10, color: colors.textMuted),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset.zero);
  }

  @override
  bool shouldRepaint(covariant _AltitudePainter old) =>
      old.points != points ||
      old.current != current ||
      old.remaining != remaining ||
      old.colors != colors;
}

/// Opens the full page for a flight.
void openFlight(BuildContext context, FlightSummary flight) =>
    context.push('/flight/${flight.callsign}');
