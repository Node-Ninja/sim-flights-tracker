import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/live.dart';
import '../../data/models/vatsim_user.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../../widgets/decor.dart';
import '../flights/route_progress.dart';

/// The plan filed on a past flight, as a boarding-pass ticket.
void showPastFlightPlanSheet(
  BuildContext context,
  SessionItem flight,
  PastFlightPlan plan,
) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _FlightPlanSheet(flight: flight, plan: plan),
  );
}

/// A past ATC session: when, how long and what the controller handled.
void showAtcSessionSheet(BuildContext context, SessionItem session) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _AtcSessionSheet(session: session),
  );
}

class _FlightPlanSheet extends ConsumerWidget {
  final SessionItem flight;
  final PastFlightPlan plan;

  const _FlightPlanSheet({required this.flight, required this.plan});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final airports = ref.watch(airportIndexProvider).value;
    String name(String code) => switch (airports?[code.toUpperCase()]) {
      final airport? => shortAirportName(airport),
      null => code,
    };
    final type = switch (plan.flightType.toUpperCase()) {
      'I' => 'IFR',
      'V' => 'VFR',
      'Y' => 'IFR/VFR',
      'Z' => 'VFR/IFR',
      final t => t,
    };

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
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
                          l10n.flightPlanCaps,
                          style: AppText.eyebrow(
                            color: context.colors.tealBright,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          plan.callsign.isEmpty
                              ? flight.callsign
                              : plan.callsign,
                          style: AppText.mono(24, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  if (type.isNotEmpty) Tag(type),
                ],
              ),
              const SizedBox(height: 16),
              Material(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _Airport(
                            code: plan.departure,
                            name: name(plan.departure),
                          ),
                          const Expanded(child: _RouteLine()),
                          _Airport(
                            code: plan.arrival,
                            name: name(plan.arrival),
                            end: true,
                          ),
                        ],
                      ),
                    ),
                    const TicketDivider(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Readout(
                              l10n.aircraft,
                              _aircraftType(plan.aircraft),
                              mono: true,
                            ),
                          ),
                          Expanded(
                            child: Readout(
                              l10n.filedAltitude,
                              _altitude(plan.altitude),
                              mono: true,
                            ),
                          ),
                          Expanded(
                            child: Readout(
                              l10n.cruiseSpeed,
                              _orDash(plan.cruiseSpeed),
                              mono: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Readout(
                              l10n.phaseEnRoute,
                              _hm(plan.enRoute),
                              mono: true,
                            ),
                          ),
                          Expanded(
                            child: Readout(
                              l10n.alternate,
                              _orDash(plan.alternate),
                              mono: true,
                            ),
                          ),
                          Expanded(
                            child: Readout(
                              l10n.squawk,
                              _orDash(plan.squawk),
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
                        plan.route.isEmpty ? l10n.noRouteFiled : plan.route,
                        style: AppText.mono(
                          12,
                          color: context.colors.textSoft,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (plan.remarks.trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                Caption(l10n.remarksCaps),
                const SizedBox(height: 6),
                SelectableText(
                  plan.remarks.trim(),
                  style: AppText.mono(
                    11,
                    color: context.colors.textMuted,
                    height: 1.6,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Just the type from the filed equipment string: "A320" from
  /// "A320/M-SDE3FGHIRWY/LB1", "B744" from the older "H/B744/F".
  static String _aircraftType(String raw) {
    final parts = raw.trim().split('/');
    final type = parts.length > 1 && parts.first.length == 1
        ? parts[1]
        : parts.first;
    return _orDash(type.split('-').first);
  }

  static String _orDash(String s) => s.trim().isEmpty ? '—' : s.trim();

  static String _altitude(String raw) {
    final feet = int.tryParse(raw.trim());
    return feet == null ? _orDash(raw) : altitudeLabel(feet);
  }

  static String _hm(Duration d) => d == Duration.zero
      ? '—'
      : '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}';
}

class _Airport extends StatelessWidget {
  final String code;
  final String name;
  final bool end;

  const _Airport({required this.code, required this.name, this.end = false});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 120),
    child: Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(code.isEmpty ? '----' : code, style: AppText.display(34)),
        const SizedBox(height: 4),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.body(12, color: context.colors.textMuted),
        ),
      ],
    ),
  );
}

/// A dotted line with the plane in the middle, between the two airports.
class _RouteLine extends StatelessWidget {
  const _RouteLine();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 0, 10, 24),
    child: Row(
      children: [
        const Expanded(child: _Dots()),
        Transform.rotate(
          angle: 1.5708,
          child: const Icon(Icons.flight, size: 18, color: AppColors.coral),
        ),
        const Expanded(child: _Dots()),
      ],
    ),
  );
}

class _Dots extends StatelessWidget {
  const _Dots();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final count = (constraints.maxWidth / 7).floor().clamp(0, 60);
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < count; i++)
            Container(width: 3, height: 1.5, color: context.colors.dash),
        ],
      );
    },
  );
}

class _AtcSessionSheet extends ConsumerWidget {
  final SessionItem session;

  const _AtcSessionSheet({required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final time = ref.watch(timeFormatterProvider);
    final facility = Facility.fromCallsign(session.callsign);
    final place = placeNameFor(
      session.callsign,
      ref.watch(airportIndexProvider).value,
      ref.watch(sectorsProvider).value,
    );
    final start = session.start;
    final end = session.end;
    final stats = session.atc;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              facilityName(l10n, facility).toUpperCase(),
              style: AppText.eyebrow(color: context.colors.tealBright),
            ),
            const SizedBox(height: 4),
            Text(
              session.callsign,
              style: AppText.mono(24, weight: FontWeight.w700),
            ),
            if (place.isNotEmpty)
              Text(
                place,
                style: AppText.body(14, color: context.colors.textSoft),
              ),
            const SizedBox(height: 16),
            Material(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Readout(
                            start == null ? '' : time.day(start),
                            start == null || end == null
                                ? (start == null ? '—' : time.time(start))
                                : time.range(start, end),
                            mono: true,
                          ),
                        ),
                        Readout(
                          l10n.duration,
                          session.duration == null
                              ? l10n.onlineNow
                              : durationText(l10n, session.duration!),
                          mono: true,
                          align: CrossAxisAlignment.end,
                        ),
                      ],
                    ),
                  ),
                  if (stats != null) ...[
                    const TicketDivider(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _Stat(
                              l10n.aircraftTracked,
                              stats.aircraftTracked,
                            ),
                          ),
                          Expanded(
                            child: _Stat(l10n.aircraftSeen, stats.aircraftSeen),
                          ),
                          Expanded(
                            child: _Stat(
                              l10n.squawksAssigned,
                              stats.squawksAssigned,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A big number with its label, like a radio frequency readout.
class _Stat extends StatelessWidget {
  final String label;
  final int value;

  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '$value',
        style: AppText.mono(
          26,
          weight: FontWeight.w700,
          color: context.colors.isLight
              ? context.colors.tealInk
              : context.colors.displayText,
        ),
      ),
      const SizedBox(height: 2),
      Text(label, style: AppText.body(11, color: context.colors.textMuted)),
    ],
  );
}
