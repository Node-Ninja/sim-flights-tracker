import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/event.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../../core/settings.dart';
import 'event_mode.dart';
import 'events_provider.dart';
import 'reminder_widgets.dart';
import '../../core/l10n.dart';

/// Event poster with an optional tear-off calendar date.
class EventPoster extends StatelessWidget {
  final EventSummary event;
  final double height;
  final bool showDate;
  final bool showLive;

  const EventPoster({
    super.key,
    required this.event,
    this.height = 140,
    this.showDate = true,
    this.showLive = false,
  });

  @override
  Widget build(BuildContext context) {
    final start = event.start.toUtc();
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (event.poster.isNotEmpty)
              CachedNetworkImage(
                imageUrl: event.poster,
                fit: BoxFit.cover,
                placeholder: (_, _) =>
                    ColoredBox(color: context.colors.surfaceRaised),
                errorWidget: (_, _, _) =>
                    ColoredBox(color: context.colors.surfaceRaised),
              )
            else
              ColoredBox(color: context.colors.surfaceRaised),
            if (showDate)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 46,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.chalk,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${start.day}',
                        style: AppText.display(20, color: AppColors.onAccent),
                      ),
                      Text(
                        DateFormat('MMM').format(start).toUpperCase(),
                        style: AppText.display(
                          11,
                          weight: FontWeight.w600,
                          color: AppColors.coralOnChalk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (showLive && event.isLive(DateTime.now().toUtc()))
              Positioned(
                top: 12,
                left: 12,
                child: Tag.solid(context.l10n.inProgressCaps),
              ),
          ],
        ),
      ),
    );
  }
}

String eventTimeRange(EventSummary e, TimeFormatter time) =>
    time.range(e.start, e.end);

/// Bottom sheet with an event's details from `/events/{id}`.
void showEventSheet(BuildContext context, EventSummary event) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) =>
          _EventSheet(event: event, controller: controller),
    ),
  );
}

class _EventSheet extends ConsumerWidget {
  final EventSummary event;
  final ScrollController controller;

  const _EventSheet({required this.event, required this.controller});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(eventDetailsProvider(event.id));
    final time = ref.watch(timeFormatterProvider);
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        EventPoster(event: event, height: 170, showDate: false, showLive: true),
        const SizedBox(height: 14),
        Text(event.name, style: AppText.display(28)),
        const SizedBox(height: 4),
        Text(
          '${time.day(event.start, 'EEE d MMM')} · ${eventTimeRange(event, time)}',
          style: AppText.mono(13, color: context.colors.textMuted),
        ),
        const SizedBox(height: 18),
        ReminderPanel(event: event),
        details.when(
          loading: () =>
              const Padding(padding: EdgeInsets.all(24), child: Loading()),
          error: (e, _) => ErrorPanel(
            error: e,
            onRetry: () => ref.invalidate(eventDetailsProvider(event.id)),
          ),
          data: (d) => d == null
              ? StateMessage(message: context.l10n.noEventDetails)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (event.isLive(DateTime.now().toUtc()) &&
                        eventAirports(d).isNotEmpty) ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            ref
                                .read(eventModeProvider.notifier)
                                .enter(event, eventAirports(d));
                            final router = GoRouter.of(context);
                            Navigator.of(context).pop();
                            router.go('/map');
                          },
                          icon: const Icon(Icons.map_outlined, size: 18),
                          label: Text(context.l10n.viewOnMap),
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
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (d.organisers.isNotEmpty) ...[
                      Text(
                        d.organisers.join(', '),
                        style: AppText.body(13, color: context.colors.textSoft),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (d.airports.isNotEmpty) ...[
                      Caption(context.l10n.airportsCaption),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final icao in d.airports)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.surface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                icao,
                                style: AppText.mono(
                                  12,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (d.routes.isNotEmpty) ...[
                      Caption(context.l10n.routesCaption),
                      const SizedBox(height: 8),
                      for (final r in d.routes)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${r.departure} → ${r.arrival}',
                                style: AppText.mono(
                                  13,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              if (r.route.isNotEmpty)
                                Text(
                                  r.route,
                                  style: AppText.mono(
                                    12,
                                    color: context.colors.textSoft,
                                    height: 1.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      eventPlainText(
                        d.description.isNotEmpty
                            ? d.description
                            : d.shortDescription,
                      ),
                      style: AppText.body(
                        14,
                        color: context.colors.textSoft,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Event descriptions arrive as HTML or Markdown; show them as plain text.
String eventPlainText(String text) => text
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll(RegExp(r'[*_#]{1,3}'), '')
    .trim();
