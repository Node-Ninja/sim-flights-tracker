import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/booking.dart';
import '../../data/models/live.dart';
import '../../widgets/notice_banner.dart';
import '../../widgets/common.dart';
import '../../widgets/error_view.dart';
import 'booked_atc.dart';
import 'control_widgets.dart';
import 'tablet_control.dart';
import '../../core/layout.dart';
import '../../core/l10n.dart';

const controlGroupOrder = [
  Facility.center,
  Facility.service,
  Facility.approach,
  Facility.departure,
  Facility.tower,
  Facility.ground,
  Facility.delivery,
  Facility.other,
];

class ControlScreen extends ConsumerStatefulWidget {
  const ControlScreen({super.key});

  @override
  ConsumerState<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends ConsumerState<ControlScreen> {
  String _query = '';
  final _search = TextEditingController();
  bool _booked = false;
  int _day = 0;

  @override
  void initState() {
    super.initState();
    final focus = ref.read(bookedFocusProvider);
    if (focus != null) {
      _showBooked(focus);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(bookedFocusProvider.notifier).focus(null),
      );
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Booked tab, today, searched for [query].
  void _showBooked(String query) {
    _booked = true;
    _day = 0;
    _query = query;
    _search.text = query;
  }

  @override
  Widget build(BuildContext context) {
    if (context.isTablet) return const TabletControlScreen();
    ref.listen(bookedFocusProvider, (_, focus) {
      if (focus == null) return;
      setState(() => _showBooked(focus));
      ref.read(bookedFocusProvider.notifier).focus(null);
    });
    final live = ref.watch(liveDataProvider);
    final count = live.value?.activeControllers.length;
    final network = ref.watch(networkProvider).label;
    final canBook = ref.watch(bookingsAvailableProvider);
    final booked = canBook && _booked;
    final bookings = canBook ? ref.watch(atcBookingsProvider) : null;
    final local = ref.watch(settingsProvider.select((s) => s.localTime));
    final now = DateTime.now().toUtc();
    final bookedToday = bookings?.value == null
        ? null
        : bookingsOnDay(bookings!.value!, now, local, 0).length;

    return RefreshIndicator(
      onRefresh: () => booked
          ? ref.read(atcBookingsProvider.notifier).refresh()
          : ref.read(liveDataProvider.notifier).refresh(),
      child: CustomScrollView(
        slivers: [
          PinnedSearchHeader(
            eyebrow: booked
                ? (bookedToday == null
                      ? network
                      : context.l10n.eyebrowBookedToday(
                          thousands(bookedToday),
                          network,
                        ))
                : count == null
                ? network
                : context.l10n.eyebrowOnline(thousands(count), network),
            title: context.l10n.controlTitle,
            hint: booked
                ? context.l10n.searchBookingsHint
                : context.l10n.searchAtcHint,
            controller: _search,
            onChanged: (v) => setState(() => _query = v.trim().toUpperCase()),
            art: const Positioned(right: -70, top: -40, child: _RadarSweep()),
            above: canBook
                ? OnlineBookedSwitch(
                    booked: booked,
                    onlineCount: count,
                    bookedCount: bookedToday,
                    onChanged: (v) => setState(() => _booked = v),
                  )
                : null,
            aboveHeight: canBook ? 56 : 0,
          ),
          const SliverToBoxAdapter(
            child: NoticeCard(padding: EdgeInsets.fromLTRB(16, 4, 16, 8)),
          ),
          if (booked)
            ..._bookedSlivers(bookings!, now, local)
          else
            ...switch (live) {
              AsyncData(:final value) => _groups(value),
              AsyncError(:final error) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorPanel(
                    error: error,
                    onRetry: () => ref.invalidate(liveDataProvider),
                  ),
                ),
              ],
              _ => [
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Loading(),
                ),
              ],
            },
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  List<Widget> _bookedSlivers(
    AsyncValue<List<AtcBooking>> bookings,
    DateTime now,
    bool local,
  ) => [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      sliver: SliverToBoxAdapter(
        child: BookedDayChips(
          day: _day,
          onChanged: (d) => setState(() => _day = d),
        ),
      ),
    ),
    switch (bookings) {
      AsyncValue(value: final List<AtcBooking> all) => () {
        final day = bookingsOnDay(
          all
              .where((b) => _query.isEmpty || b.callsign.contains(_query))
              .toList(),
          now,
          local,
          _day,
        );
        if (day.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: _query.isEmpty
                ? StateMessage(message: context.l10n.noBookingsDay)
                : NoMatchesCard(message: context.l10n.noBookingsMatch(_query)),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BookedDayList(
                  bookings: day,
                  today: _day == 0,
                  onSelect: (b) => openBookedAirport(context, ref, b),
                ),
                const SizedBox(height: 14),
                Text(
                  context.l10n.bookingsFootnote,
                  style: AppText.body(
                    12,
                    color: context.colors.textMuted,
                  ).copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        );
      }(),
      AsyncError(:final error) => SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorPanel(
          error: error,
          onRetry: () => ref.invalidate(atcBookingsProvider),
        ),
      ),
      _ => const SliverFillRemaining(hasScrollBody: false, child: Loading()),
    },
  ];

  List<Widget> _groups(LiveData data) {
    final matches =
        data.activeControllers
            .where(
              (c) =>
                  _query.isEmpty || c.callsign.toUpperCase().contains(_query),
            )
            .toList()
          ..sort((a, b) => a.callsign.compareTo(b.callsign));
    if (matches.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _query.isEmpty
              ? StateMessage(message: context.l10n.noControllersOnline)
              : NoMatchesCard(message: context.l10n.noPositionsMatch(_query)),
        ),
      ];
    }

    final slivers = <Widget>[];
    for (final facility in controlGroupOrder) {
      final group = matches.where((c) => c.facility == facility).toList();
      if (group.isEmpty) continue;
      slivers
        ..add(
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
            sliver: SliverToBoxAdapter(
              child: _GroupHeader(facility: facility, count: group.length),
            ),
          ),
        )
        ..add(
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.builder(
              itemCount: group.length,
              itemBuilder: (_, i) => ControllerRow(
                controller: group[i],
                divider: i < group.length - 1,
              ),
            ),
          ),
        );
    }
    return slivers;
  }
}

class _GroupHeader extends StatelessWidget {
  final Facility facility;
  final int count;

  const _GroupHeader({required this.facility, required this.count});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(width: 18, height: 2, color: facilityColor(context, facility)),
      const SizedBox(width: 8),
      Text(
        facilityName(context.l10n, facility).toUpperCase(),
        style: AppText.display(
          15,
          weight: FontWeight.w600,
          color: context.colors.textMuted,
        ).copyWith(letterSpacing: 1.2),
      ),
      const SizedBox(width: 8),
      Text('$count', style: AppText.mono(12, color: context.colors.textMuted)),
    ],
  );
}

class _RadarSweep extends StatelessWidget {
  const _RadarSweep();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      size: const Size(220, 220),
      painter: _RadarPainter(context.colors),
    ),
  );
}

class _RadarPainter extends CustomPainter {
  final AppPalette colors;
  _RadarPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (final (r, color) in [
      (40.0, colors.ring1),
      (75.0, colors.ring2),
      (108.0, colors.ring3),
    ]) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color,
      );
    }
    final sweep = Path()
      ..moveTo(c.dx, c.dy)
      ..arcTo(Rect.fromCircle(center: c, radius: 108), -1.2, 0.7, false)
      ..close();
    canvas.drawPath(
      sweep,
      Paint()..color = AppColors.teal.withValues(alpha: 0.10),
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => old.colors != colors;
}
