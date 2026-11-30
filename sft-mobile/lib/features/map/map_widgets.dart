import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../control/control_widgets.dart';
import '../events/event_mode.dart';
import '../flights/flight_providers.dart';
import '../flights/my_flight_widgets.dart';
import '../flights/route_progress.dart';

/// Map pieces shared by the Google and OpenStreetMap screens.

class MapLegend extends StatelessWidget {
  const MapLegend({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final f in [
        Facility.delivery,
        Facility.ground,
        Facility.tower,
        Facility.approach,
      ])
        Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: context.colors.panel,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: context.colors.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FacilityMark(f),
              const SizedBox(width: 6),
              Text(
                facilityName(context.l10n, f),
                style: AppText.body(
                  12,
                  weight: FontWeight.w500,
                  color: context.colors.textSoft,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// The selected-flight popup from the design.
class SelectedFlightCard extends ConsumerWidget {
  final FlightSummary flight;
  final VoidCallback onClose;

  /// The signed-in pilot's own flight: coral outline and a YOU tag.
  final bool mine;

  /// Part of the event the map is showing: an EVENT tag.
  final bool inEvent;

  const SelectedFlightCard({
    super.key,
    required this.flight,
    required this.onClose,
    this.mine = false,
    this.inEvent = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final airports = ref.watch(airportIndexProvider).value;
    final progress = RouteProgress.compute(
      departure: flight.departure,
      arrival: flight.arrival,
      latitude: flight.latitude,
      longitude: flight.longitude,
      groundspeed: flight.groundspeed,
      airports: airports,
    );
    final icao = airlineIcao(flight.callsign);
    final airline = icao == null
        ? null
        : ref.watch(airlineProvider(icao)).value;
    final eta = progress?.eta;
    final aircraftCode = flight.aircraftType;
    final aircraft = !mine || aircraftCode == null
        ? null
        : ref.watch(aircraftProvider(aircraftCode)).value;

    return GestureDetector(
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 200) onClose();
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                AirlineBadge(callsign: flight.callsign, size: 40),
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
                              style: AppText.mono(17, weight: FontWeight.w700),
                            ),
                          ),
                          if (mine) ...[
                            const SizedBox(width: 8),
                            const YouTag(),
                          ],
                          if (inEvent) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.coral.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                context.l10n.eventTag,
                                style: AppText.body(
                                  10,
                                  weight: FontWeight.w700,
                                  color: context.colors.coralSoft,
                                ).copyWith(letterSpacing: 0.6),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        mine
                            ? [
                                context.l10n.yourFlight,
                                if (aircraft?.displayName.isNotEmpty == true)
                                  aircraft!.displayName
                                else
                                  ?aircraftCode,
                              ].join(' · ')
                            : airline?.name ??
                                  ((progress == null
                                          ? null
                                          : phaseName(
                                              context.l10n,
                                              progress.phase,
                                            )) ??
                                      context.l10n.noFlightPlan),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          12,
                          color: context.colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => context.push('/flight/${flight.callsign}'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: AppColors.onAccent,
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: AppText.body(14, weight: FontWeight.w700),
                  ),
                  child: Text(context.l10n.details),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  flight.departure ?? '----',
                  style: AppText.mono(13, weight: FontWeight.w700),
                ),
                const SizedBox(width: 10),
                Expanded(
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
                const SizedBox(width: 10),
                Text(
                  flight.arrival ?? '----',
                  style: AppText.mono(13, weight: FontWeight.w700),
                ),
              ],
            ),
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
                  child: Readout(
                    context.l10n.groundSpeedShort,
                    '${flight.groundspeed} kt',
                  ),
                ),
                Expanded(
                  child: Readout(
                    context.l10n.heading,
                    headingLabel(flight.heading),
                  ),
                ),
                Expanded(
                  child: Readout(
                    context.l10n.eta,
                    eta == null
                        ? '—'
                        : ref.watch(timeFormatterProvider).time(eta),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The coral map button that jumps to the pilot's own flight.
class GoToMyFlightButton extends StatelessWidget {
  final VoidCallback onPressed;

  const GoToMyFlightButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.goToMyFlight,
    child: Material(
      color: context.colors.panel,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.coral, width: 1.5),
      ),
      child: InkWell(
        onTap: onPressed,
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.flight, size: 20, color: AppColors.coral),
        ),
      ),
    ),
  );
}

/// The "YOU · callsign" flag beside the pilot's own plane.
class MyFlightLabel extends StatelessWidget {
  final String callsign;

  const MyFlightLabel({super.key, required this.callsign});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: context.colors.panel,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: AppColors.coral),
    ),
    child: Text(
      '${context.l10n.youTag} · $callsign',
      style: AppText.mono(
        10,
        weight: FontWeight.w700,
        color: context.colors.coralSoft,
      ),
    ),
  );
}

/// Takes the legend's place in event mode.
class EventBar extends ConsumerWidget {
  final EventMode mode;

  const EventBar({super.key, required this.mode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final traffic = ref.watch(eventTrafficProvider);
    final notifier = ref.read(eventModeProvider.notifier);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.coral),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow,
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.eventModeLive,
                      style: AppText.mono(
                        10,
                        color: context.colors.coralSoft,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mode.event.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(15, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: notifier.exit,
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.text,
                  backgroundColor: context.colors.surface,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  side: BorderSide(color: context.colors.outline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: AppText.body(12, weight: FontWeight.w600),
                ),
                child: Text(l10n.exitEventMode),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              Text(
                ref
                    .watch(timeFormatterProvider)
                    .range(mode.event.start, mode.event.end),
                style: AppText.mono(12, weight: FontWeight.w700),
              ),
              _EventFigure(
                '${traffic?.flights.length ?? 0}',
                l10n.eventFlightsLabel,
              ),
              _EventFigure('${mode.airports.length}', l10n.eventAirportsLabel),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.eventTrafficOnly,
                  style: AppText.body(13, color: context.colors.textSoft),
                ),
              ),
              Checkbox(
                value: mode.trafficOnly,
                activeColor: AppColors.coral,
                onChanged: (v) => notifier.setTrafficOnly(v ?? false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EventFigure extends StatelessWidget {
  final String value;
  final String label;

  const _EventFigure(this.value, this.label);

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: value,
          style: AppText.mono(12, weight: FontWeight.w700),
        ),
        TextSpan(
          text: ' $label',
          style: AppText.body(12, color: context.colors.textSoft),
        ),
      ],
    ),
  );
}

/// The flag on an event airport's ring: "EGLL · 128". Opens the airport.
class EventAirportLabel extends StatelessWidget {
  final String icao;
  final int count;

  const EventAirportLabel({super.key, required this.icao, required this.count});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => context.push('/airport/$icao'),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.coral),
      ),
      child: Text(
        '$icao · $count',
        style: AppText.mono(
          10,
          weight: FontWeight.w700,
          color: context.colors.coralSoft,
        ),
      ),
    ),
  );
}

/// The coral ring and dot on an event airport.
class EventAirportRing extends StatelessWidget {
  const EventAirportRing({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.coral.withValues(alpha: 0.14),
        border: Border.all(color: AppColors.coral, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.coral,
        ),
      ),
    ),
  );
}

/// The chip at an airport's boundary: "EGLL · TWR GND DEL" or "EGWU · no ATC".
class AirportBoundaryChip extends StatelessWidget {
  final String icao;
  final List<Facility> positions;
  final VoidCallback onTap;

  const AirportBoundaryChip({
    super.key,
    required this.icao,
    required this.positions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final online = positions.isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: context.colors.panel,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: online ? AppColors.teal : context.colors.dash,
          ),
        ),
        child: Text(
          online
              ? '$icao · ${positions.map((f) => f.code).join(' ')}'
              : '$icao · no ATC',
          maxLines: 1,
          style: AppText.mono(
            10,
            weight: FontWeight.w700,
            color: online
                ? context.colors.tealBright
                : context.colors.textMuted,
          ),
        ),
      ),
    );
  }
}
