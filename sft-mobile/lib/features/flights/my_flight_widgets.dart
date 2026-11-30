import 'dart:math' as math;

import 'package:flutter/material.dart';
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
import '../../widgets/decor.dart';
import '../control/control_widgets.dart';
import 'my_flight.dart';
import 'route_progress.dart';

/// The small coral "YOU" chip next to the pilot's own callsign.
class YouTag extends StatelessWidget {
  const YouTag({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.coral,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      context.l10n.youTag,
      style: AppText.body(
        10,
        weight: FontWeight.w800,
        color: AppColors.onAccent,
      ).copyWith(letterSpacing: 0.8),
    ),
  );
}

/// A surface card with the coral outline and glow of the pilot's own flight.
class MyFlightFrame extends StatelessWidget {
  final double radius;
  final Widget child;

  const MyFlightFrame({super.key, required this.child, this.radius = 18});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: AppColors.coral.withValues(alpha: 0.16),
          spreadRadius: 4,
        ),
      ],
    ),
    child: Material(
      color: context.colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: const BorderSide(color: AppColors.coral, width: 1.5),
      ),
      child: child,
    ),
  );
}

/// Teal progress with a coral plane at the aircraft's position; without a
/// [fraction] (route unknown), just the empty bar.
class MyRouteBar extends StatelessWidget {
  final double? fraction;

  const MyRouteBar({super.key, this.fraction});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 16,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final p = fraction?.clamp(0.0, 1.0) ?? 0.0;
        return Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              width: width * p,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (fraction != null)
              Positioned(
                left: (width - 16) * p,
                child: Transform.rotate(
                  angle: math.pi / 2,
                  child: const Icon(
                    Icons.flight,
                    size: 16,
                    color: AppColors.coral,
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// Pinned on Home while the signed-in pilot is flying; takes no space
/// otherwise.
class YourFlightCard extends ConsumerWidget {
  const YourFlightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flight = ref.watch(myFlightProvider);
    if (flight == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final progress = RouteProgress.compute(
      departure: flight.departure,
      arrival: flight.arrival,
      latitude: flight.latitude,
      longitude: flight.longitude,
      groundspeed: flight.groundspeed,
      airports: ref.watch(airportIndexProvider).value,
    );
    final eta = progress?.eta;
    final cid = ref.watch(myCidProvider);
    final summary = [
      ?flight.aircraftType,
      [
        if (progress != null) phaseName(l10n, progress.phase),
        altitudeLabel(flight.altitude),
      ].join(' '),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: MyFlightFrame(
        radius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: AppColors.coral,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.coral.withValues(alpha: 0.25),
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.yourFlightCaps,
                          style: AppText.eyebrow(
                            color: context.colors.coralSoft,
                          ),
                        ),
                      ),
                      if (cid != null)
                        Text(
                          l10n.connectedAs(cid),
                          style: AppText.body(
                            12,
                            color: context.colors.textMuted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        flight.callsign,
                        style: AppText.mono(20, weight: FontWeight.w700),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          summary,
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            13,
                            color: context.colors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _End(
                        code: flight.departure,
                        name: progress == null
                            ? null
                            : shortAirportName(progress.departure),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: MyRouteBar(fraction: progress?.fraction),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _End(
                        code: flight.arrival,
                        name: progress == null
                            ? null
                            : shortAirportName(progress.arrival),
                        end: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Figure(
                          l10n.timeLeft,
                          progress?.timeToGo == null
                              ? '—'
                              : durationText(l10n, progress!.timeToGo!),
                        ),
                      ),
                      Expanded(
                        child: _Figure(
                          l10n.distanceToGo,
                          progress == null
                              ? '—'
                              : '${thousands(progress.remainingNm.round())} nm',
                        ),
                      ),
                      Expanded(
                        child: _Figure(
                          l10n.eta,
                          eta == null
                              ? '—'
                              : ref.watch(timeFormatterProvider).time(eta),
                          color: context.colors.tealBright,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const TicketDivider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                children: [
                  if (flight.arrival != null) ...[
                    _DestinationAtc(arrival: flight.arrival!),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            ref
                                .read(mapFocusProvider.notifier)
                                .request(flight.callsign);
                            context.go('/map');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.coral,
                            foregroundColor: AppColors.onAccent,
                            minimumSize: const Size(0, 44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: AppText.body(
                              14,
                              weight: FontWeight.w700,
                            ),
                          ),
                          child: Text(l10n.showOnMap),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              context.push('/flight/${flight.callsign}'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.colors.text,
                            minimumSize: const Size(0, 44),
                            side: BorderSide(color: context.colors.outline),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: AppText.body(
                              14,
                              weight: FontWeight.w600,
                            ),
                          ),
                          child: Text(l10n.details),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _End extends StatelessWidget {
  final String? code;
  final String? name;
  final bool end;

  const _End({this.code, this.name, this.end = false});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 110),
    child: Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(code ?? '----', style: AppText.display(30)),
        // Always a line here, so the progress bar stays level with the codes.
        Text(
          name ?? (code == null ? context.l10n.noFlightPlan : ' '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body(12, color: context.colors.textMuted),
        ),
      ],
    ),
  );
}

class _Figure extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _Figure(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.body(11, color: context.colors.textMuted)),
      const SizedBox(height: 2),
      Text(
        value,
        style: AppText.mono(
          15,
          weight: FontWeight.w700,
          color: color ?? context.colors.text,
        ),
      ),
    ],
  );
}

/// Who is working the destination; each one opens its controller sheet.
class _DestinationAtc extends ConsumerWidget {
  final String arrival;

  const _DestinationAtc({required this.arrival});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controllers = destinationControllers(
      ref.watch(liveDataProvider).value?.activeControllers ?? const [],
      arrival,
    );
    return Row(
      children: [
        Text(
          context.l10n.destinationAtc,
          style: AppText.body(13, color: context.colors.textMuted),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: controllers.isEmpty
              ? Text(
                  context.l10n.noAtcOnline,
                  textAlign: TextAlign.end,
                  style: AppText.body(13, color: context.colors.textMuted),
                )
              : Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in controllers) _AtcChip(controller: c),
                  ],
                ),
        ),
      ],
    );
  }
}

class _AtcChip extends StatelessWidget {
  final ControllerSummary controller;

  const _AtcChip({required this.controller});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.teal.withValues(alpha: 0.18),
    borderRadius: BorderRadius.circular(7),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => showControllerSheet(context, controller),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        child: Text(
          controller.callsign,
          style: AppText.mono(
            11,
            weight: FontWeight.w700,
            color: context.colors.tealBright,
          ),
        ),
      ),
    ),
  );
}
