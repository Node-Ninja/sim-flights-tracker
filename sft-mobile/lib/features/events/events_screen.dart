import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/event.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../../core/settings.dart';
import '../../data/live_data_provider.dart';
import 'event_widgets.dart';
import 'reminder_widgets.dart';
import 'events_provider.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import 'tablet_events.dart';

class EventsScreen extends ConsumerStatefulWidget {
  /// On tablets, the event to open first.
  final int? selectEvent;

  const EventsScreen({super.key, this.selectEvent});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  late DateTime _day = _dateOnly(DateTime.now());

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime get _weekStart => _day.subtract(Duration(days: _day.weekday - 1));

  @override
  Widget build(BuildContext context) {
    if (context.isTablet) {
      return TabletEventsScreen(selectEvent: widget.selectEvent);
    }
    final events = ref.watch(eventsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              child: ScreenHeader(
                eyebrow: ref.watch(networkProvider).label,
                title: context.l10n.eventsTitle,
                showBack: true,
              ),
            ),
            _WeekStrip(
              weekStart: _weekStart,
              selected: _day,
              eventDays: {
                for (final e in events.value ?? const <EventSummary>[])
                  _dateOnly(e.start.toLocal()),
              },
              onSelect: (d) => setState(() => _day = d),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: switch (events) {
                AsyncData(:final value) => _list(value),
                AsyncError(:final error) => ErrorPanel(
                  error: error,
                  onRetry: () => ref.invalidate(eventsProvider),
                ),
                _ => const Loading(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<EventSummary> all) {
    final dayEnd = _day.add(const Duration(days: 1));
    // An event belongs to every day it overlaps, in the viewer's time zone.
    final events = all
        .where(
          (e) =>
              e.start.toLocal().isBefore(dayEnd) &&
              e.end.toLocal().isAfter(_day),
        )
        .toList();
    if (events.isEmpty) {
      return StateMessage(
        message: context.l10n.noEventsOn(
          DateFormat('EEEE d MMMM').format(_day),
        ),
        icon: Icons.event_busy,
      );
    }
    final now = DateTime.now().toUtc();
    final time = ref.watch(timeFormatterProvider);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
      itemCount: events.length,
      separatorBuilder: (_, _) => const SizedBox(height: 18),
      // The outer context: colours from the builder's own context don't update
      // when the theme changes.
      itemBuilder: (_, i) {
        final e = events[i];
        return GestureDetector(
          onTap: () => showEventSheet(context, e),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EventPoster(
                event: e,
                height: 150,
                showDate: false,
                showLive: true,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          style: AppText.body(17, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          e.end.isBefore(now)
                              ? context.l10n.eventFinished(
                                  eventTimeRange(e, time),
                                )
                              : eventTimeRange(e, time),
                          style: AppText.mono(
                            12,
                            color: context.colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ReminderBell(event: e),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeekStrip extends StatelessWidget {
  final DateTime weekStart;
  final DateTime selected;
  final Set<DateTime> eventDays;
  final ValueChanged<DateTime> onSelect;

  const _WeekStrip({
    required this.weekStart,
    required this.selected,
    required this.eventDays,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: context.l10n.previousWeek,
                onPressed: () =>
                    onSelect(selected.subtract(const Duration(days: 7))),
                icon: Icon(Icons.chevron_left, color: context.colors.textMuted),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    DateFormat('MMMM yyyy').format(selected).toUpperCase(),
                    style: AppText.display(20, weight: FontWeight.w600),
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.nextWeek,
                onPressed: () =>
                    onSelect(selected.add(const Duration(days: 7))),
                icon: Icon(
                  Icons.chevron_right,
                  color: context.colors.textMuted,
                ),
              ),
            ],
          ),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelect(d),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          Text(
                            DateFormat('EEE').format(d).toUpperCase(),
                            style: AppText.body(
                              11,
                              weight: FontWeight.w500,
                              color: d == selected
                                  ? context.colors.coralSoft
                                  : context.colors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: d == selected ? AppColors.coral : null,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${d.day}',
                              style: AppText.mono(
                                15,
                                weight: FontWeight.w700,
                                color: d == selected
                                    ? AppColors.onAccent
                                    : context.colors.text,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: eventDays.contains(d) && d != selected
                                  ? AppColors.teal
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
