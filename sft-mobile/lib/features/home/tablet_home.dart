import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/event.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../../widgets/notice_banner.dart';
import '../control/control_widgets.dart';
import '../events/events_provider.dart';
import '../flights/my_flight.dart';
import '../flights/route_progress.dart';
import '../map/live_map.dart';
import '../map/tablet_map_panels.dart';
import '../tablet/tablet_widgets.dart';

/// The tablet's Home: the live network at a glance.
class TabletHomeScreen extends ConsumerWidget {
  const TabletHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(liveDataProvider);
    final top = MediaQuery.paddingOf(context).top;
    if (live.value == null && live.hasError) {
      return ErrorPanel(
        error: live.error!,
        onRetry: () => ref.invalidate(liveDataProvider),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= tabletWideContent;
        final header = Padding(
          padding: EdgeInsets.fromLTRB(20, top + 16, 20, 14),
          child: const _Header(),
        );
        const notice = NoticeCard(padding: EdgeInsets.fromLTRB(20, 0, 20, 12));
        if (!wide) {
          return RefreshIndicator(
            onRefresh: () => ref.read(liveDataProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                header,
                notice,
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    spacing: 14,
                    children: [
                      SizedBox(height: 360, child: _MapPanel()),
                      _MyFlightPanel(),
                      _BusiestPanel(rows: 5),
                      _EventsPanel(),
                      _AtcPanel(),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            header,
            notice,
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  20 + MediaQuery.paddingOf(context).bottom,
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Expanded(
                      flex: 13,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          Expanded(child: _MapPanel()),
                          _EventsPanel(),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          _MyFlightPanel(),
                          Expanded(child: _BusiestPanel(rows: 12, fill: true)),
                          _AtcPanel(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  void _search(BuildContext context, WidgetRef ref, String raw) {
    final q = raw.trim().toUpperCase();
    if (q.isEmpty) return;
    final live = ref.read(liveDataProvider).value;
    for (final f in live?.flights ?? const <FlightSummary>[]) {
      if (f.callsign.toUpperCase() == q) {
        context.push('/flight/${f.callsign}');
        return;
      }
    }
    if (ref.read(airportIndexProvider).value?[q] != null) {
      context.push('/airport/$q');
      return;
    }
    for (final c in live?.activeControllers ?? const <ControllerSummary>[]) {
      if (c.callsign.toUpperCase().startsWith(q)) {
        showControllerSheet(context, c);
        return;
      }
    }
    for (final f in live?.flights ?? const <FlightSummary>[]) {
      if (f.callsign.toUpperCase().startsWith(q)) {
        context.push('/flight/${f.callsign}');
        return;
      }
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.nothingMatches(q))));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final time = ref.watch(timeFormatterProvider);
    final title = PaneTitle(
      eyebrow:
          '${time.day(now, 'EEEE d MMM').toUpperCase()} · ${time.time(now)}',
      title: context.l10n.liveNetworkTitle,
    );
    final search = SearchField(
      hint: context.l10n.searchEverythingHint,
      onSubmitted: (q) => _search(context, ref, q),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // A small tablet in portrait hasn't the width for both on one line.
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [title, search],
          );
        }
        return Row(
          children: [
            Expanded(child: title),
            const SizedBox(width: 20),
            SizedBox(width: 340, child: search),
          ],
        );
      },
    );
  }
}

class _MapPanel extends ConsumerWidget {
  const _MapPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final live = ref.watch(liveDataProvider).value;
    final mine = ref.watch(myFlightProvider);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          LiveMap(
            key: ValueKey(mine?.callsign),
            center: mine == null
                ? const LatLng(30, 10)
                : LatLng(mine.latitude, mine.longitude),
            zoom: mine == null ? 1.3 : 3,
            showSectors: true,
          ),
          Positioned(
            left: 12,
            top: 12,
            right: 12,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Count(l10n.pilots, live?.flights.length),
                _Count(
                  l10n.controllersLabel,
                  live?.activeControllers.length,
                  accent: true,
                ),
                _Count(l10n.observersLabel, live?.observerCount),
              ],
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Material(
              color: context.colors.panel,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: context.colors.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.go('/map'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Text(
                    '${l10n.openMap} →',
                    style: AppText.body(
                      13,
                      weight: FontWeight.w600,
                      color: context.colors.tealInk,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final String label;
  final int? value;
  final bool accent;

  const _Count(this.label, this.value, {this.accent = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: context.colors.panel.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: context.colors.outline),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.body(11, color: context.colors.textMuted)),
        const SizedBox(height: 2),
        Text(
          value == null ? '—' : thousands(value!),
          style: AppText.display(
            22,
            color: accent ? context.colors.tealBright : null,
          ),
        ),
      ],
    ),
  );
}

class _MyFlightPanel extends ConsumerWidget {
  const _MyFlightPanel();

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
    final toGo = progress?.timeToGo;
    return TabletPanel(
      borderColor: AppColors.coral,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Tag(
                l10n.youTag,
                background: AppColors.coral,
                foreground: AppColors.onAccent,
              ),
              const SizedBox(width: 8),
              Text(
                flight.callsign,
                style: AppText.mono(15, weight: FontWeight.w700),
              ),
              if (flight.aircraftType != null) ...[
                const SizedBox(width: 8),
                Text(
                  flight.aircraftType!,
                  style: AppText.mono(12, color: context.colors.textMuted),
                ),
              ],
              const Spacer(),
              Text(
                [
                  if (progress != null)
                    phaseName(l10n, progress.phase).toUpperCase(),
                  altitudeLabel(flight.altitude),
                ].join(' '),
                style: AppText.mono(11, color: context.colors.coralSoft),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(flight.departure ?? '----', style: AppText.display(28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: progress?.fraction ?? 0,
                        minHeight: 4,
                        backgroundColor: context.colors.outline,
                        color: AppColors.coral,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (progress != null)
                          '${thousands(progress.remainingNm.round())} nm',
                        if (toGo != null) durationText(l10n, toGo),
                      ].join(' · '),
                      style: AppText.mono(10, color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(flight.arrival ?? '----', style: AppText.display(28)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: PaneButton(
                  primary: true,
                  label: l10n.showOnMap,
                  onPressed: () {
                    ref
                        .read(mapFocusProvider.notifier)
                        .request(flight.callsign);
                    context.go('/map');
                  },
                ),
              ),
              Expanded(
                child: PaneButton(
                  label: l10n.details,
                  onPressed: () => context.push('/flight/${flight.callsign}'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BusiestPanel extends ConsumerWidget {
  final int rows;

  /// Takes the height it's given rather than sizing to its rows.
  final bool fill;

  const _BusiestPanel({required this.rows, this.fill = false});

  static const _rowHeight = 42.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flights = ref.watch(liveDataProvider).value?.flights ?? const [];
    final airports = ref.watch(airportIndexProvider).value;
    final ranked = airportMovements(flights).entries.toList()
      ..sort((a, b) => b.value.total.compareTo(a.value.total));
    final top = ranked.take(rows).toList();
    final most = top.isEmpty ? 1 : top.first.value.total;
    Widget row(MapEntry<String, AirportMovements> e) => SizedBox(
      height: _rowHeight,
      child: _AirportBar(
        icao: e.key,
        name: airports?[e.key]?.name ?? '',
        count: e.value.total,
        share: e.value.total / most,
      ),
    );
    return TabletPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PanelHeading(context.l10n.busiestAirports),
          const SizedBox(height: 10),
          if (fill)
            Expanded(
              // As many rows as fit the panel's height.
              child: LayoutBuilder(
                builder: (context, constraints) => Column(
                  children: [
                    for (final e in top.take(
                      (constraints.maxHeight / _rowHeight).floor(),
                    ))
                      row(e),
                  ],
                ),
              ),
            )
          else
            for (final e in top) row(e),
        ],
      ),
    );
  }
}

class _AirportBar extends StatelessWidget {
  final String icao;
  final String name;
  final int count;
  final double share;

  const _AirportBar({
    required this.icao,
    required this.name,
    required this.count,
    required this.share,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push('/airport/$icao'),
    child: Row(
      children: [
        SizedBox(
          width: 58,
          child: Text(icao, style: AppText.mono(14, weight: FontWeight.w700)),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(12, color: context.colors.textMuted),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: share,
                  minHeight: 5,
                  backgroundColor: context.colors.outline,
                  color: AppColors.teal,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: AppText.mono(14, color: context.colors.textSoft),
          ),
        ),
      ],
    ),
  );
}

class _EventsPanel extends ConsumerWidget {
  const _EventsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    final items = upcoming(events.value ?? const []).take(3).toList();
    final time = ref.watch(timeFormatterProvider);
    final l10n = context.l10n;
    return TabletPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PanelHeading(
            l10n.sectionEvents,
            trailing: GestureDetector(
              onTap: () => context.go('/schedule'),
              child: Text(
                l10n.allEvents,
                style: AppText.body(
                  12,
                  weight: FontWeight.w600,
                  color: context.colors.tealInk,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            SizedBox(
              height: 72,
              child: Center(
                child: events.isLoading
                    ? const Loading()
                    : Text(
                        l10n.noUpcomingEvents,
                        style: AppText.body(
                          13,
                          color: context.colors.textMuted,
                        ),
                      ),
              ),
            )
          else
            Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in items)
                  Expanded(
                    child: _EventTile(event: e, time: time),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final EventSummary event;
  final TimeFormatter time;

  const _EventTile({required this.event, required this.time});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now().toUtc();
    final live = event.isLive(now);
    return Material(
      color: context.colors.surfaceRaised,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/schedule?event=${event.id}'),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      live
                          ? l10n.eventUntil(time.compact(event.end))
                          : '${DateFormat('EEE').format(event.start.toLocal())} ${time.compact(event.start)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.mono(11, color: context.colors.tealBright),
                    ),
                  ),
                  if (live) ...[
                    const SizedBox(width: 4),
                    LiveTag(l10n.liveTag),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                event.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(14, weight: FontWeight.w600, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small coral LIVE label.
class LiveTag extends StatelessWidget {
  final String text;

  const LiveTag(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.coral,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      text,
      style: AppText.body(
        10,
        weight: FontWeight.w700,
        color: AppColors.onAccent,
      ),
    ),
  );
}

class _AtcPanel extends ConsumerWidget {
  const _AtcPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final live = ref.watch(liveDataProvider).value;
    final controllers = live?.activeControllers ?? const [];
    int count(Set<Facility> types) =>
        controllers.where((c) => types.contains(c.facility)).length;
    final cells = [
      (l10n.facilityCenter, count({Facility.center, Facility.service})),
      (l10n.facilityApproach, count({Facility.approach, Facility.departure})),
      (l10n.facilityTower, count({Facility.tower})),
      (l10n.facilityGround, count({Facility.ground})),
      (l10n.facilityDelivery, count({Facility.delivery})),
      (l10n.atis, live?.atis.length ?? 0),
    ];
    return TabletPanel(
      child: InkWell(
        onTap: () => context.go('/control'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PanelHeading(l10n.atcByType),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) => Wrap(
                runSpacing: 10,
                children: [
                  for (final (label, value) in cells)
                    SizedBox(
                      width: constraints.maxWidth / 3,
                      child: Readout(label, '$value', mono: true),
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
