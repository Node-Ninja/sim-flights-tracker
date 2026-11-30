import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/live.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import '../../widgets/decor.dart';
import '../../widgets/notice_banner.dart';
import '../../core/settings.dart';
import '../events/event_widgets.dart';
import '../events/events_provider.dart';
import '../flights/flight_widgets.dart';
import '../flights/my_flight.dart';
import '../flights/my_flight_widgets.dart';
import '../../core/l10n.dart';
import '../../core/layout.dart';
import 'tablet_home.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (context.isTablet) return const TabletHomeScreen();
    final live = ref.watch(liveDataProvider);
    final mine = ref.watch(myFlightProvider)?.callsign;

    return RefreshIndicator(
      onRefresh: () => ref.read(liveDataProvider.notifier).refresh(),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              live: live,
              network: ref.watch(networkProvider).label,
            ),
          ),
          const SliverToBoxAdapter(child: YourFlightCard()),
          const SliverToBoxAdapter(child: _EventsStrip()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
            sliver: SliverToBoxAdapter(
              child: SectionTitle(
                context.l10n.sectionFlights,
                action: context.l10n.viewMore,
                onAction: () => context.go('/flights'),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
            sliver: SliverToBoxAdapter(
              child: switch (live) {
                AsyncData(:final value) => _FlightStubs(
                  flights: value.flights
                      .where((f) => f.hasRoute && f.callsign != mine)
                      .take(5)
                      .toList(),
                ),
                AsyncError(:final error) => ErrorPanel(
                  error: error,
                  onRetry: () => ref.invalidate(liveDataProvider),
                ),
                _ => const SizedBox(height: 180, child: Loading()),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final AsyncValue<LiveData> live;
  final String network;

  const _Header({required this.live, required this.network});

  @override
  Widget build(BuildContext context) {
    final data = live.value;
    final top = MediaQuery.paddingOf(context).top;

    // Grows to fit an info notice under the logo.
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: 290 + top),
      child: IntrinsicHeight(
        child: DottedBackdrop(
          rings: true,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 16, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset(
                      context.colors.logoAsset,
                      width: 34,
                      height: 34,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      context.l10n.appNameCaps,
                      style: AppText.display(
                        20,
                        weight: FontWeight.w700,
                      ).copyWith(letterSpacing: 0.3),
                    ),
                  ],
                ),
                const NoticeCard(padding: EdgeInsets.only(top: 16, bottom: 24)),
                const Spacer(),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: data?.refreshError == null
                            ? AppColors.teal
                            : AppColors.coral,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.teal.withValues(alpha: 0.25),
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      data == null
                          ? context.l10n.connectingNetwork(network)
                          : (data.refreshError == null
                                ? context.l10n.liveNetwork(network)
                                : context.l10n.lastUpdate(
                                    agoLabel(
                                      context.l10n,
                                      data.fetchedAt,
                                    ).toUpperCase(),
                                  )),
                      style: AppText.eyebrow(color: context.colors.tealBright),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      data == null ? '—' : thousands(data.flights.length),
                      style: AppText.display(
                        84,
                        height: 0.9,
                      ).copyWith(letterSpacing: -1),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        context.l10n.pilotsInTheAir,
                        style: AppText.display(
                          22,
                          weight: FontWeight.w500,
                          color: context.colors.textSoft,
                          height: 1.05,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _Count(
                      value: data?.activeControllers.length,
                      label: context.l10n.controllersLower,
                      onTap: () => context.go('/control'),
                    ),
                    const SizedBox(width: 18),
                    _Count(
                      value: data?.observerCount,
                      label: context.l10n.observersLower,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final int? value;
  final String label;
  final VoidCallback? onTap;

  const _Count({required this.value, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: value == null ? '—' : '$value',
            style: AppText.mono(16, weight: FontWeight.w700),
          ),
          TextSpan(
            text: ' $label',
            style: AppText.body(14, color: context.colors.textSoft),
          ),
        ],
      ),
    ),
  );
}

class _EventsStrip extends ConsumerWidget {
  const _EventsStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    final time = ref.watch(timeFormatterProvider);
    final items = upcoming(events.value ?? const []).take(6).toList();
    if (events.hasValue && items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionTitle(
              context.l10n.sectionEvents,
              action: context.l10n.viewMore,
              onAction: () => context.push('/events'),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 196,
            child: events.isLoading && !events.hasValue
                ? const Loading()
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    // The outer context: colours from the builder's own context don't
                    // update when the theme changes.
                    itemBuilder: (_, i) {
                      final e = items[i];
                      return SizedBox(
                        width: 250,
                        child: GestureDetector(
                          onTap: () => showEventSheet(context, e),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EventPoster(event: e),
                              const SizedBox(height: 10),
                              Text(
                                e.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(
                                  16,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                eventTimeRange(e, time),
                                style: AppText.mono(
                                  12,
                                  color: context.colors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FlightStubs extends StatelessWidget {
  final List<FlightSummary> flights;

  const _FlightStubs({required this.flights});

  @override
  Widget build(BuildContext context) {
    if (flights.isEmpty) {
      return StateMessage(message: context.l10n.noFlightsOnline);
    }
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, f) in flights.indexed) ...[
            if (i > 0) const TicketDivider(),
            FlightStubRow(flight: f),
          ],
        ],
      ),
    );
  }
}
