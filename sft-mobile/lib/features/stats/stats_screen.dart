import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../control/control_widgets.dart';
import '../flights/flight_providers.dart';
import '../flights/route_progress.dart';
import '../map/aircraft_category.dart';
import '../../core/l10n.dart';

/// Network statistics computed from the live-data feed.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(liveDataProvider);
    final network = ref.watch(networkProvider).label;

    return Scaffold(
      body: SafeArea(
        child: switch (live) {
          AsyncData(:final value) => RefreshIndicator(
            onRefresh: () => ref.read(liveDataProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                ScreenHeader(
                  eyebrow: context.l10n.eyebrowUpdated(
                    agoLabel(context.l10n, value.fetchedAt).toUpperCase(),
                    network,
                  ),
                  title: context.l10n.statsTitle,
                  showBack: true,
                ),
                const SizedBox(height: 22),
                _Totals(data: value),
                const SizedBox(height: 28),
                _ControllerMix(controllers: value.activeControllers),
                const SizedBox(height: 30),
                _TopAirlines(flights: value.flights),
                const SizedBox(height: 30),
                _TopAirports(flights: value.flights),
                const SizedBox(height: 30),
                _TopAircraft(flights: value.flights),
              ],
            ),
          ),
          AsyncError(:final error) => ErrorPanel(
            error: error,
            onRetry: () => ref.invalidate(liveDataProvider),
          ),
          _ => const Loading(),
        },
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  final LiveData data;

  const _Totals({required this.data});

  @override
  Widget build(BuildContext context) {
    final items = [
      (thousands(data.flights.length), context.l10n.pilots),
      (thousands(data.activeControllers.length), context.l10n.controllers),
      (thousands(data.observerCount), context.l10n.observers),
      (thousands(data.atis.length), 'ATIS'),
    ];
    return Row(
      children: [
        for (final (i, (value, label)) in items.indexed)
          Expanded(
            child: Container(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 12),
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : Border(left: BorderSide(color: context.colors.hairline)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    child: Text(
                      value,
                      style: AppText.display(i == 0 ? 40 : 32),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: AppText.body(12, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ControllerMix extends StatelessWidget {
  final List<ControllerSummary> controllers;

  const _ControllerMix({required this.controllers});

  @override
  Widget build(BuildContext context) {
    const order = [
      Facility.center,
      Facility.approach,
      Facility.tower,
      Facility.ground,
      Facility.delivery,
    ];
    final counts = {
      for (final f in order)
        f: controllers
            .where(
              (c) =>
                  c.facility == f ||
                  (f == Facility.approach && c.facility == Facility.departure),
            )
            .length,
    };
    final total = counts.values.sum;
    if (total == 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.atcOnlineCaps, style: AppText.display(22)),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: SizedBox(
            height: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final f in order)
                  if (counts[f]! > 0)
                    Expanded(
                      flex: counts[f]!,
                      child: Container(
                        margin: const EdgeInsets.only(right: 2),
                        color: facilityColor(context, f),
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final f in order)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FacilityMark(f),
                  const SizedBox(width: 6),
                  Text(
                    facilityName(context.l10n, f),
                    style: AppText.body(13, color: context.colors.textSoft),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${counts[f]}',
                    style: AppText.mono(13, weight: FontWeight.w700),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

String? _mostCommon(Iterable<String?> values) {
  final counts = <String, int>{};
  for (final v in values) {
    if (v != null && v.isNotEmpty) counts[v] = (counts[v] ?? 0) + 1;
  }
  return counts.entries
      .sorted((a, b) => b.value.compareTo(a.value))
      .firstOrNull
      ?.key;
}

class _TopAirlines extends ConsumerWidget {
  final List<FlightSummary> flights;

  const _TopAirlines({required this.flights});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = flights.groupListsBy((f) => airlineIcao(f.callsign))
      ..remove(null);
    final top = groups.entries
        .sorted((a, b) => b.value.length.compareTo(a.value.length))
        .take(5)
        .toList();
    if (top.isEmpty) return const SizedBox.shrink();
    final max = top.first.value.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.topAirlinesCaps, style: AppText.display(22)),
        const SizedBox(height: 6),
        for (final (i, entry) in top.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: i < top.length - 1
                  ? Border(bottom: BorderSide(color: context.colors.hairline))
                  : null,
            ),
            child: Row(
              children: [
                AirlineBadge(callsign: entry.value.first.callsign, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              ref
                                      .watch(airlineProvider(entry.key!))
                                      .value
                                      ?.name ??
                                  entry.key!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(15, weight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            '${entry.value.length}',
                            style: AppText.mono(15, weight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _Bar(
                        fraction: entry.value.length / max,
                        color: AppColors.teal,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.l10n.mostFromTo(
                          _mostCommon(entry.value.map((f) => f.departure)) ??
                              '—',
                          _mostCommon(entry.value.map((f) => f.arrival)) ?? '—',
                        ),
                        style: AppText.mono(
                          11,
                          color: context.colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TopAirports extends ConsumerWidget {
  final List<FlightSummary> flights;

  const _TopAirports({required this.flights});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final airports = ref.watch(airportIndexProvider).value;
    final dep = <String, int>{}, arr = <String, int>{};
    for (final f in flights) {
      if (f.departure?.isNotEmpty ?? false) {
        dep[f.departure!] = (dep[f.departure!] ?? 0) + 1;
      }
      if (f.arrival?.isNotEmpty ?? false) {
        arr[f.arrival!] = (arr[f.arrival!] ?? 0) + 1;
      }
    }
    final codes = {...dep.keys, ...arr.keys}
        .sorted(
          (a, b) => ((arr[b] ?? 0) + (dep[b] ?? 0)).compareTo(
            (arr[a] ?? 0) + (dep[a] ?? 0),
          ),
        )
        .take(5)
        .toList();
    if (codes.isEmpty) return const SizedBox.shrink();
    final max = codes
        .map((c) => (dep[c] ?? 0) + (arr[c] ?? 0))
        .reduce(math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.busiestAirportsCaps, style: AppText.display(22)),
        const SizedBox(height: 6),
        for (final (i, code) in codes.indexed)
          InkWell(
            onTap: () => context.push('/airport/$code'),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: i < codes.length - 1
                    ? Border(bottom: BorderSide(color: context.colors.hairline))
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      SizedBox(
                        width: 64,
                        child: Text(code, style: AppText.display(22)),
                      ),
                      Expanded(
                        child: Text(
                          airports?[code] == null
                              ? ''
                              : shortAirportName(airports![code]!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            13,
                            color: context.colors.textMuted,
                          ),
                        ),
                      ),
                      Text(
                        context.l10n.depArr(
                          '${arr[code] ?? 0}',
                          '${dep[code] ?? 0}',
                        ),
                        style: AppText.mono(12, color: context.colors.textSoft),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FractionallySizedBox(
                    widthFactor: ((dep[code] ?? 0) + (arr[code] ?? 0)) / max,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: SizedBox(
                        height: 6,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if ((dep[code] ?? 0) > 0)
                              Expanded(
                                flex: dep[code]!,
                                child: const ColoredBox(color: AppColors.coral),
                              ),
                            if ((dep[code] ?? 0) > 0 && (arr[code] ?? 0) > 0)
                              const SizedBox(width: 2),
                            if ((arr[code] ?? 0) > 0)
                              Expanded(
                                flex: arr[code]!,
                                child: const ColoredBox(color: AppColors.teal),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            _Key(color: AppColors.coral, label: context.l10n.departures),
            const SizedBox(width: 16),
            _Key(color: AppColors.teal, label: context.l10n.arrivals),
          ],
        ),
      ],
    );
  }
}

/// Aircraft types counted from the type each live pilot filed.
class _TopAircraft extends ConsumerWidget {
  final List<FlightSummary> flights;

  const _TopAircraft({required this.flights});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = <String, int>{};
    for (final f in flights) {
      final type = normalizeType(f.aircraftType);
      if (type != null) counts[type] = (counts[type] ?? 0) + 1;
    }
    final top = counts.entries
        .sorted((a, b) => b.value.compareTo(a.value))
        .take(10)
        .toList();
    if (top.isEmpty) return const SizedBox.shrink();
    final total = counts.values.sum;
    final max = top.first.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.mostUsedAircraftCaps, style: AppText.display(22)),
        const SizedBox(height: 6),
        for (final (i, entry) in top.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: i < top.length - 1
                  ? Border(bottom: BorderSide(color: context.colors.hairline))
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    SizedBox(
                      width: 64,
                      child: Text(entry.key, style: AppText.display(22)),
                    ),
                    Expanded(
                      child: Text(
                        ref
                                .watch(aircraftProvider(entry.key))
                                .value
                                ?.displayName ??
                            '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          13,
                          color: context.colors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${entry.value}',
                      style: AppText.mono(15, weight: FontWeight.w700),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        _percent(entry.value / total),
                        textAlign: TextAlign.right,
                        style: AppText.mono(12, color: context.colors.textSoft),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Bar(fraction: entry.value / max, color: AppColors.coral),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Text(
          context.l10n.aircraftShareNote(thousands(total)),
          style: AppText.body(12, color: context.colors.textMuted),
        ),
      ],
    );
  }

  static String _percent(double share) =>
      share < 0.01 ? '<1%' : '${(share * 100).round()}%';
}

class _Bar extends StatelessWidget {
  final double fraction;
  final Color color;

  const _Bar({required this.fraction, required this.color});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: fraction.clamp(0.02, 1),
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    ),
  );
}

class _Key extends StatelessWidget {
  final Color color;
  final String label;

  const _Key({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: AppText.body(12, color: context.colors.textMuted)),
    ],
  );
}
