import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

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
import '../home/tablet_home.dart' show LiveTag;
import '../map/airport_boundaries.dart';
import '../map/live_map.dart';
import '../tablet/tablet_widgets.dart';
import 'event_mode.dart';
import 'event_widgets.dart';
import 'events_provider.dart';
import 'reminder_widgets.dart';
import 'reminders.dart';

enum EventFilter { all, today, thisWeek, reminders }

/// Which of [events] pass [filter], in the viewer's time zone.
List<EventSummary> filterEvents(
  List<EventSummary> events,
  EventFilter filter,
  Set<int> reminded,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final weekEnd = today.add(Duration(days: 8 - today.weekday));
  return events.where((e) {
    final start = e.start.toLocal();
    final end = e.end.toLocal();
    return switch (filter) {
      EventFilter.all => true,
      EventFilter.today => start.isBefore(tomorrow) && end.isAfter(today),
      EventFilter.thisWeek => start.isBefore(weekEnd) && end.isAfter(today),
      EventFilter.reminders => reminded.contains(e.id),
    };
  }).toList();
}

/// The tablet's Events: the schedule beside the chosen event.
class TabletEventsScreen extends ConsumerStatefulWidget {
  /// An event to open, from Home's event cards.
  final int? selectEvent;

  const TabletEventsScreen({super.key, this.selectEvent});

  @override
  ConsumerState<TabletEventsScreen> createState() => _TabletEventsScreenState();
}

class _TabletEventsScreenState extends ConsumerState<TabletEventsScreen> {
  EventFilter _filter = EventFilter.all;
  late int? _selected = widget.selectEvent;

  @override
  void didUpdateWidget(TabletEventsScreen old) {
    super.didUpdateWidget(old);
    if (widget.selectEvent != null && widget.selectEvent != old.selectEvent) {
      _selected = widget.selectEvent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final events = ref.watch(eventsProvider);
    final network = ref.watch(networkProvider).label;
    final reminded =
        ref.watch(remindersProvider).value?.keys.toSet() ?? const <int>{};
    final now = DateTime.now();
    final all = upcoming(events.value ?? const []);
    final shown = filterEvents(all, _filter, reminded, now);
    final selected =
        all.firstWhereOrNull((e) => e.id == _selected) ?? shown.firstOrNull;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;

    final Widget list = switch (events) {
      AsyncError(:final error) when !events.hasValue => ErrorPanel(
        error: error,
        onRetry: () => ref.invalidate(eventsProvider),
      ),
      _ when !events.hasValue => const Loading(),
      _ when shown.isEmpty => StateMessage(
        message: l10n.noEventsForFilter,
        icon: Icons.event_busy,
      ),
      _ => _Schedule(
        events: shown,
        selected: selected?.id,
        onSelect: (e) => setState(() => _selected = e.id),
      ),
    };

    return Material(
      color: context.colors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= tabletWideContent;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: wide ? 392 : 300,
                child: ColoredBox(
                  color: context.colors.backdrop,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, top + 14, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PaneTitle(
                              eyebrow: l10n.eyebrowUpcoming(
                                network,
                                all.length,
                              ),
                              title: l10n.eventsTitle,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final (value, label) in [
                                  (EventFilter.all, l10n.filterAll),
                                  (EventFilter.today, l10n.filterToday),
                                  (EventFilter.thisWeek, l10n.filterThisWeek),
                                  (EventFilter.reminders, l10n.filterReminders),
                                ])
                                  ChoicePill(
                                    label: label,
                                    selected: _filter == value,
                                    onTap: () =>
                                        setState(() => _filter = value),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(child: list),
                    ],
                  ),
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: context.colors.hairline,
              ),
              Expanded(
                child: selected == null
                    ? const SizedBox.expand()
                    : _EventDetail(
                        key: ValueKey(selected.id),
                        event: selected,
                        wide: wide,
                        padding: EdgeInsets.fromLTRB(
                          20,
                          top + 14,
                          20,
                          bottom + 20,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Schedule extends ConsumerWidget {
  final List<EventSummary> events;
  final int? selected;
  final ValueChanged<EventSummary> onSelect;

  const _Schedule({
    required this.events,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.watch(timeFormatterProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final rows = <Object>[];
    DateTime? day;
    for (final e in events) {
      final start = e.start.toLocal();
      var date = DateTime(start.year, start.month, start.day);
      // One already running sits under today.
      if (date.isBefore(today)) date = today;
      if (date != day) {
        day = date;
        rows.add(date);
      }
      rows.add(e);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
      itemCount: rows.length,
      // The outer context: colours from the builder's own context don't update
      // when the theme changes.
      itemBuilder: (_, i) => switch (rows[i]) {
        final DateTime date => Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
          child: PanelHeading(
            date == today
                ? '${context.l10n.todayCaps} · ${DateFormat('EEE d MMM').format(date)}'
                : DateFormat('EEE d MMM').format(date),
          ),
        ),
        final EventSummary e => SelectableRow(
          selected: e.id == selected,
          onTap: () => onSelect(e),
          padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(14, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      eventTimeRange(e, time),
                      style: AppText.mono(11, color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
              if (e.isLive(DateTime.now().toUtc()))
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: LiveTag(context.l10n.liveTag),
                )
              else
                ReminderBell(event: e),
            ],
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _EventDetail extends ConsumerWidget {
  final EventSummary event;
  final bool wide;
  final EdgeInsets padding;

  const _EventDetail({
    super.key,
    required this.event,
    required this.wide,
    required this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final details = ref.watch(eventDetailsProvider(event.id));
    final d = details.value;
    final time = ref.watch(timeFormatterProvider);
    final live = ref.watch(liveDataProvider).value;
    final index = ref.watch(airportIndexProvider).value;
    final airports = d == null ? const <String>[] : eventAirports(d);
    final traffic = EventTraffic.of(live?.flights ?? const [], airports);
    final controllers = <ControllerSummary>[
      for (final icao in airports)
        ...controllersAtAirport(icao, live?.activeControllers ?? const []),
    ];

    final poster = Stack(
      children: [
        EventPoster(event: event, height: 170, showDate: false),
        if (event.isLive(DateTime.now().toUtc()))
          Positioned(top: 12, left: 12, child: LiveTag(l10n.liveTag)),
      ],
    );
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(event.name, style: AppText.display(30)),
        const SizedBox(height: 4),
        Text(
          '${time.day(event.start, 'EEE d MMM')} · ${eventTimeRange(event, time)}',
          style: AppText.mono(13, color: context.colors.textMuted),
        ),
        if (d != null && d.organisers.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            d.organisers.join(', '),
            style: AppText.body(13, color: context.colors.textSoft),
          ),
        ],
      ],
    );
    final status = _StatusCard(
      event: event,
      details: d,
      flights: traffic.flights.length,
      controllers: controllers.length,
    );
    final airportCards = airports.isEmpty
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PanelHeading(l10n.airportsCaption),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final icao in airports)
                    _AirportCard(
                      icao: icao,
                      name: index?[icao]?.name ?? '',
                      flights: traffic.counts[icao] ?? 0,
                    ),
                ],
              ),
            ],
          );
    final about = d == null
        ? (details.isLoading
              ? const SizedBox(height: 80, child: Loading())
              : const SizedBox.shrink())
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PanelHeading(l10n.aboutCaption),
              const SizedBox(height: 8),
              Text(
                eventPlainText(
                  d.description.isNotEmpty ? d.description : d.shortDescription,
                ),
                style: AppText.body(
                  14,
                  color: context.colors.textSoft,
                  height: 1.5,
                ),
              ),
              if (d.routes.isNotEmpty) ...[
                const SizedBox(height: 16),
                PanelHeading(l10n.routesCaption),
                const SizedBox(height: 8),
                for (final r in d.routes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      [
                        '${r.departure} → ${r.arrival}',
                        if (r.route.isNotEmpty) r.route,
                      ].join('\n'),
                      style: AppText.mono(
                        12,
                        color: context.colors.textSoft,
                        height: 1.5,
                      ),
                    ),
                  ),
              ],
            ],
          );
    final map = airports.isEmpty || index == null
        ? null
        : _TrafficPreview(
            key: ValueKey('${event.id}-${airports.length}'),
            airports: airports,
            traffic: traffic,
          );

    return ListView(
      padding: padding,
      children: [
        poster,
        const SizedBox(height: 14),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    const SizedBox(height: 16),
                    if (airportCards != null) ...[
                      airportCards,
                      const SizedBox(height: 16),
                    ],
                    about,
                  ],
                ),
              ),
              SizedBox(
                width: 304,
                child: Column(spacing: 14, children: [status, ?map]),
              ),
            ],
          )
        else ...[
          title,
          const SizedBox(height: 14),
          status,
          const SizedBox(height: 16),
          if (airportCards != null) ...[
            airportCards,
            const SizedBox(height: 16),
          ],
          if (map != null) ...[map, const SizedBox(height: 16)],
          about,
        ],
      ],
    );
  }
}

class _AirportCard extends StatelessWidget {
  final String icao;
  final String name;
  final int flights;

  const _AirportCard({
    required this.icao,
    required this.name,
    required this.flights,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push('/airport/$icao'),
      child: SizedBox(
        width: 148,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(icao, style: AppText.mono(14, weight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(12, color: context.colors.textMuted),
              ),
              const SizedBox(height: 3),
              Text(
                context.l10n.flightsNow(flights),
                style: AppText.body(
                  12,
                  weight: FontWeight.w600,
                  color: context.colors.tealInk,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StatusCard extends ConsumerWidget {
  final EventSummary event;
  final EventDetails? details;
  final int flights;
  final int controllers;

  const _StatusCard({
    required this.event,
    required this.details,
    required this.flights,
    required this.controllers,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final time = ref.watch(timeFormatterProvider);
    final now = DateTime.now().toUtc();
    final live = event.isLive(now);
    final d = details;
    final airports = d == null ? const <String>[] : eventAirports(d);
    final total = event.end.difference(event.start).inSeconds;
    final done = now.difference(event.start).inSeconds;
    return TabletPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            live ? l10n.happeningNow : l10n.startsIn,
            style: AppText.body(12, color: context.colors.textMuted),
          ),
          const SizedBox(height: 3),
          Text(
            live
                ? l10n.eventTimeLeft(
                    durationText(l10n, event.end.difference(now)),
                  )
                : durationText(l10n, event.start.difference(now)),
            style: AppText.display(24),
          ),
          if (live && total > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: (done / total).clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: context.colors.outline,
                color: AppColors.coral,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Readout(
                  l10n.startsLabel,
                  time.compact(event.start),
                  mono: true,
                ),
              ),
              Expanded(
                child: Readout(
                  l10n.endsLabel,
                  time.compact(event.end),
                  mono: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Readout(l10n.eventFlights, '$flights', mono: true),
              ),
              Expanded(
                child: Readout(l10n.atcOnlineLabel, '$controllers', mono: true),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (live && d != null && airports.isNotEmpty) ...[
            PaneButton(
              primary: true,
              label: l10n.showEventOnMap,
              onPressed: () {
                ref.read(eventModeProvider.notifier).enter(event, airports);
                context.go('/map');
              },
            ),
          ] else if (!live)
            ReminderPanel(event: event),
        ],
      ),
    );
  }
}

/// The event's airports and the traffic it's drawing, others greyed out.
class _TrafficPreview extends ConsumerWidget {
  final List<String> airports;
  final EventTraffic traffic;

  const _TrafficPreview({
    super.key,
    required this.airports,
    required this.traffic,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(airportIndexProvider).value;
    final points = [
      for (final icao in airports)
        if (index?[icao] case final a?) LatLng(a.latitude, a.longitude),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 250,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LiveMap(
              fitPoints: points,
              fitMaxZoom: 6,
              highlighted: traffic.flights,
            ),
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: context.colors.panel,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  context.l10n.eventTrafficCount(traffic.flights.length),
                  style: AppText.body(
                    11,
                    weight: FontWeight.w600,
                    color: context.colors.coralSoft,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
