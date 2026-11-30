import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import 'my_flight_widgets.dart';
import 'route_progress.dart';
import '../../core/l10n.dart';

/// Compact ticket-stub row: callsign and level, then DEP ··✈·· ARR.
class FlightStubRow extends ConsumerWidget {
  final FlightSummary flight;

  const FlightStubRow({super.key, required this.flight});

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
    return InkWell(
      onTap: () => context.push('/flight/${flight.callsign}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 82,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    flight.callsign,
                    style: AppText.mono(15, weight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    altitudeLabel(flight.altitude),
                    style: AppText.mono(11, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            Text(
              flight.departure ?? '----',
              style: AppText.display(20, weight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            Expanded(child: RouteLine(progress: progress?.fraction ?? 0.5)),
            const SizedBox(width: 8),
            Text(
              flight.arrival ?? '----',
              style: AppText.display(20, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full boarding-pass card used on the Flights tab.
class BoardingPassCard extends ConsumerWidget {
  final FlightSummary flight;

  /// The signed-in pilot's own flight: coral outline and glow, YOU tag, and
  /// progress, ETA and time left in place of the phase and heading.
  final bool mine;

  const BoardingPassCard({super.key, required this.flight, this.mine = false});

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
    final eta = progress?.eta;

    final content = InkWell(
      onTap: () => context.push('/flight/${flight.callsign}'),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                AirlineBadge(callsign: flight.callsign),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          flight.callsign,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.mono(16, weight: FontWeight.w700),
                        ),
                      ),
                      if (mine) ...[const SizedBox(width: 10), const YouTag()],
                    ],
                  ),
                ),
                if (mine && eta != null)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${context.l10n.eta} ',
                          style: AppText.body(
                            12,
                            color: context.colors.textMuted,
                          ),
                        ),
                        TextSpan(
                          text: ref.watch(timeFormatterProvider).time(eta),
                          style: AppText.mono(12, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  )
                else if (progress != null)
                  Text(
                    phaseName(context.l10n, progress.phase),
                    style: AppText.body(12, color: context.colors.textMuted),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Airport(
                  code: flight.departure,
                  name: progress == null
                      ? null
                      : shortAirportName(progress.departure),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: mine
                        ? MyRouteBar(fraction: progress?.fraction)
                        : const RouteLine(arc: true, height: 26),
                  ),
                ),
                const SizedBox(width: 10),
                _Airport(
                  code: flight.arrival,
                  name: progress == null
                      ? null
                      : shortAirportName(progress.arrival),
                  end: true,
                ),
              ],
            ),
          ),
          const TicketDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Stat(context.l10n.statAlt, altitudeLabel(flight.altitude)),
                _Stat(context.l10n.statGs, '${flight.groundspeed}KT'),
                if (mine)
                  _Stat(
                    context.l10n.statLeft,
                    progress?.timeToGo == null
                        ? '—'
                        : durationText(context.l10n, progress!.timeToGo!),
                  )
                else
                  _Stat(context.l10n.statHdg, headingLabel(flight.heading)),
              ],
            ),
          ),
        ],
      ),
    );

    if (mine) return MyFlightFrame(child: content);
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}

class _Airport extends StatelessWidget {
  final String? code;
  final String? name;
  final bool end;

  const _Airport({this.code, this.name, this.end = false});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 110),
    child: Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(code ?? '----', style: AppText.display(34)),
        const SizedBox(height: 4),
        Text(
          name ?? context.l10n.noFlightPlan,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body(12, color: context.colors.textMuted),
        ),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$label ',
          style: AppText.mono(12, color: context.colors.textMuted),
        ),
        TextSpan(
          text: value,
          style: AppText.mono(12, weight: FontWeight.w700),
        ),
      ],
    ),
  );
}
