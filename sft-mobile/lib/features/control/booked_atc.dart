import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/l10n.dart';
import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/live_data_provider.dart';
import '../../data/models/booking.dart';
import '../../data/models/live.dart';
import '../../data/reference_data.dart';
import '../../data/sft_api.dart';
import '../../widgets/common.dart';
import '../notifications/alerts.dart';
import '../tablet/tablet_widgets.dart';
import 'control_widgets.dart';

/// Booked ATC shows on VATSIM only: IVAO's bookings need an API key.
final bookingsAvailableProvider = Provider<bool>(
  (ref) => ref.watch(networkProvider) == SimNetwork.vatsim,
);

/// Upcoming VATSIM ATC bookings, refreshed every 5 minutes. Empty on IVAO.
final atcBookingsProvider =
    AsyncNotifierProvider<AtcBookingsNotifier, List<AtcBooking>>(
      AtcBookingsNotifier.new,
    );

class AtcBookingsNotifier extends AsyncNotifier<List<AtcBooking>> {
  static const interval = Duration(minutes: 5);
  Timer? _timer;

  @override
  Future<List<AtcBooking>> build() async {
    _timer?.cancel();
    ref.onDispose(() => _timer?.cancel());
    if (!ref.watch(bookingsAvailableProvider)) return const [];
    _timer = Timer.periodic(interval, (_) => refresh());
    return ref.read(sftApiProvider).atcBookings();
  }

  /// Keeps the last good list when a refresh fails.
  Future<void> refresh() async {
    try {
      state = AsyncData(await ref.read(sftApiProvider).atcBookings());
    } catch (e, st) {
      if (state.value == null) state = AsyncError(e, st);
    }
  }
}

/// Set by "All bookings" on the airport sheet: Control opens on Booked,
/// searched for that airport, and clears it.
final bookedFocusProvider = NotifierProvider<BookedFocus, String?>(
  BookedFocus.new,
);

class BookedFocus extends Notifier<String?> {
  @override
  String? build() => null;

  void focus(String? query) => state = query;
}

/// Opens Control's Booked tab searched for [icao].
void openAllBookings(BuildContext context, WidgetRef ref, String icao) {
  ref.read(bookedFocusProvider.notifier).focus(icao.toUpperCase());
  context.go('/control');
}

/// Opens the airport sheet for an airport position; area positions have
/// none.
void openBookedAirport(BuildContext context, WidgetRef ref, AtcBooking b) {
  if (b.facility == Facility.center || b.facility == Facility.service) return;
  if (ref.read(airportIndexProvider).value?[b.prefix] == null) return;
  context.push('/airport/${b.prefix}');
}

/// Midnight [offset] days from today, in the zone times are shown in.
DateTime _dayStart(DateTime now, bool local, int offset) {
  if (local) {
    final t = now.toLocal();
    return DateTime(t.year, t.month, t.day + offset).toUtc();
  }
  final t = now.toUtc();
  return DateTime.utc(t.year, t.month, t.day + offset);
}

/// Bookings on the day [offset] days from today; today leaves out ones that
/// have ended.
List<AtcBooking> bookingsOnDay(
  List<AtcBooking> all,
  DateTime now,
  bool local,
  int offset,
) {
  final from = offset == 0 ? now : _dayStart(now, local, offset);
  final to = _dayStart(now, local, offset + 1);
  return all.where((b) => b.end.isAfter(from) && b.start.isBefore(to)).toList()
    ..sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      return byStart != 0 ? byStart : a.callsign.compareTo(b.callsign);
    });
}

/// "Today", then "Wed 11" for the next days.
String dayChipLabel(AppLocalizations l10n, DateTime now, bool local, int i) {
  if (i == 0) return l10n.dayToday;
  final day = _dayStart(now, local, i);
  return DateFormat(
    'EEE d',
    l10n.localeName,
  ).format(local ? day.toLocal() : day.toUtc());
}

/// "18:30–20:30Z", or local times without the Z.
class BookingTimesFormat {
  final bool local;

  const BookingTimesFormat(this.local);

  String _hm(DateTime t) =>
      DateFormat('HH:mm').format(local ? t.toLocal() : t.toUtc());

  String range(AtcBooking b) =>
      '${_hm(b.start)}–${_hm(b.end)}${local ? '' : 'Z'}';
}

final bookingTimesProvider = Provider<BookingTimesFormat>(
  (ref) => BookingTimesFormat(
    ref.watch(settingsProvider.select((s) => s.localTime)),
  ),
);

/// Online / Booked switch at the top of Control.
class OnlineBookedSwitch extends StatelessWidget {
  final bool booked;
  final int? onlineCount;
  final int? bookedCount;
  final ValueChanged<bool> onChanged;

  const OnlineBookedSwitch({
    super.key,
    required this.booked,
    required this.onChanged,
    this.onlineCount,
    this.bookedCount,
  });

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, int? count, bool value) {
      final selected = booked == value;
      final color = selected
          ? context.colors.tealBright
          : context.colors.textMuted;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected
                ? AppColors.teal.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onChanged(value),
              child: SizedBox(
                height: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      label,
                      style: AppText.body(
                        14,
                        weight: selected ? FontWeight.w700 : FontWeight.w600,
                        color: color,
                      ),
                    ),
                    if (count != null)
                      Text('$count', style: AppText.mono(12, color: color)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.outline),
      ),
      child: Row(
        children: [
          tab(context.l10n.tabOnline, onlineCount, false),
          tab(context.l10n.tabBooked, bookedCount, true),
        ],
      ),
    );
  }
}

/// Today and the next three days.
class BookedDayChips extends ConsumerWidget {
  final int day;
  final ValueChanged<int> onChanged;

  const BookedDayChips({super.key, required this.day, required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(settingsProvider.select((s) => s.localTime));
    final now = DateTime.now().toUtc();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < 4; i++)
          ChoicePill(
            label: dayChipLabel(context.l10n, now, local, i),
            selected: day == i,
            onTap: () => onChanged(i),
          ),
      ],
    );
  }
}

/// Booked rows for one day, with the Today split into "Next 2 hours" and
/// "Later today". Used as a plain column inside a scroll view.
class BookedDayList extends ConsumerWidget {
  final List<AtcBooking> bookings;
  final bool today;
  final String? selected;
  final ValueChanged<AtcBooking>? onSelect;

  const BookedDayList({
    super.key,
    required this.bookings,
    required this.today,
    this.selected,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = DateTime.now().toUtc();
    final soon = now.add(const Duration(hours: 2));
    final groups = today
        ? [
            (
              l10n.bookedNext2Hours,
              [
                for (final b in bookings)
                  if (b.start.isBefore(soon)) b,
              ],
            ),
            (
              l10n.bookedLaterToday,
              [
                for (final b in bookings)
                  if (!b.start.isBefore(soon)) b,
              ],
            ),
          ]
        : [(null, bookings)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (title, group)) in groups.indexed)
          if (group.isNotEmpty) ...[
            if (title != null)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 4 : 18, bottom: 2),
                child: Text(
                  title.toUpperCase(),
                  style: AppText.eyebrow(color: context.colors.textMuted),
                ),
              ),
            for (final (j, b) in group.indexed)
              BookingRow(
                booking: b,
                divider: j < group.length - 1,
                showCountdown: today,
                selected: selected == b.callsign,
                onTap: onSelect == null ? null : () => onSelect!(b),
              ),
          ],
      ],
    );
  }
}

/// One booked position: facility bar, callsign and tag, place, times,
/// whether it's online, and the alert bell.
class BookingRow extends ConsumerWidget {
  final AtcBooking booking;
  final bool divider;
  final bool showCountdown;

  /// Shown under the callsign instead of the place name.
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;

  const BookingRow({
    super.key,
    required this.booking,
    this.divider = true,
    this.showCountdown = true,
    this.subtitle,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final place = placeNameFor(
      booking.callsign,
      ref.watch(airportIndexProvider).value,
      ref.watch(sectorsProvider).value,
    );
    final online =
        ref
            .watch(liveDataProvider)
            .value
            ?.controllers
            .any((c) => c.callsign.toUpperCase() == booking.callsign) ??
        false;
    final now = DateTime.now().toUtc();
    final (status, statusColor) = online
        ? (l10n.bookingOnlineNow, context.colors.tealBright)
        : booking.isActiveAt(now)
        ? (l10n.bookingNotOnlineYet, context.colors.textMuted)
        : showCountdown
        ? (
            l10n.bookingStartsIn(
              durationText(l10n, booking.start.difference(now)),
            ),
            context.colors.textMuted,
          )
        : (null, context.colors.textMuted);

    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: context.colors.hairline))
            : null,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: facilityColor(context, booking.facility),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            booking.callsign,
                            style: AppText.mono(15, weight: FontWeight.w700),
                          ),
                        ),
                      ),
                      if (booking.kind != BookingKind.booking) ...[
                        const SizedBox(width: 8),
                        BookingTag(booking.kind),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle ?? place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(13, color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  ref.watch(bookingTimesProvider).range(booking),
                  style: AppText.mono(14),
                ),
                if (status != null) ...[
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (online) ...[
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.teal,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        status,
                        style: AppText.body(
                          12,
                          weight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            const SizedBox(width: 10),
            Center(
              child: BookingAlertBell(
                callsign: booking.callsign,
                label: '$place ${facilityName(l10n, booking.facility)}',
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return row;
    return Material(
      color: selected
          ? AppColors.teal.withValues(alpha: 0.12)
          : Colors.transparent,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// EVENT, TRAINING or EXAM.
class BookingTag extends StatelessWidget {
  final BookingKind kind;

  const BookingTag(this.kind, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (kind) {
      BookingKind.event => (l10n.bookingTagEvent, context.colors.coralInk),
      BookingKind.training => (l10n.bookingTagTraining, context.colors.amber),
      BookingKind.exam => (l10n.bookingTagExam, context.colors.violet),
      BookingKind.booking => ('', context.colors.textMuted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppText.mono(
          10,
          weight: FontWeight.w700,
          color: color,
        ).copyWith(letterSpacing: 0.8),
      ),
    );
  }
}

/// Bell that sets an ATC alert for a booked position, so a push arrives when
/// it actually comes online. Reuses the ATC alerts subscriptions.
class BookingAlertBell extends ConsumerStatefulWidget {
  final String callsign;
  final String label;

  const BookingAlertBell({
    super.key,
    required this.callsign,
    required this.label,
  });

  @override
  ConsumerState<BookingAlertBell> createState() => _BookingAlertBellState();
}

class _BookingAlertBellState extends ConsumerState<BookingAlertBell> {
  bool _busy = false;

  Future<void> _toggle(bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final actions = ref.read(alertActionsProvider);
      if (on) {
        await actions.remove(widget.callsign);
      } else {
        if (await ref.read(alertsDeviceProvider.future) == null) {
          await ref.read(alertsDeviceProvider.notifier).enable();
          final device = ref.read(alertsDeviceProvider);
          if (device.hasError) throw device.error!;
        }
        // The list has to be loaded for add() to check the limit.
        await ref.read(alertSubscriptionsProvider.future);
        await actions.add(callsign: widget.callsign, label: widget.label);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.bookingAlertSet(widget.callsign))),
        );
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(describeError(context, e))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subs = ref.watch(alertSubscriptionsProvider).value ?? const [];
    final on = subs.any((s) => s.callsign == widget.callsign && s.active);
    return Semantics(
      toggled: on,
      child: Tooltip(
        message: context.l10n.bookingAlertBell,
        child: Material(
          color: on
              ? AppColors.teal.withValues(alpha: 0.18)
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: on ? AppColors.teal : context.colors.outline,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _busy ? null : () => _toggle(on),
            child: SizedBox(
              width: 44,
              height: 44,
              child: _busy
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      on
                          ? Icons.notifications_active
                          : Icons.notifications_none,
                      size: 20,
                      color: on
                          ? context.colors.tealBright
                          : context.colors.textMuted,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Booked today" on the airport sheet: a timeline of the airport's lanes
/// with a NOW line, then each booking with its bell. VATSIM only.
class AirportBookedSection extends ConsumerWidget {
  final String icao;
  final String airportName;

  /// Placed before the section, only when it shows.
  final Widget? leading;

  /// In a tablet side panel rather than the phone's sheet.
  final bool panel;

  const AirportBookedSection({
    super.key,
    required this.icao,
    required this.airportName,
    this.leading,
    this.panel = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(bookingsAvailableProvider)) return const SizedBox.shrink();
    final all = ref.watch(atcBookingsProvider).value;
    if (all == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final local = ref.watch(settingsProvider.select((s) => s.localTime));
    final now = DateTime.now().toUtc();
    final prefix = icao.toUpperCase();
    final today = bookingsOnDay(
      all.where((b) => b.prefix == prefix).toList(),
      now,
      local,
      0,
    );

    final link = GestureDetector(
      onTap: () => openAllBookings(context, ref, icao),
      child: Padding(
        padding: EdgeInsets.only(left: 12, bottom: panel ? 0 : 12),
        child: Text(
          l10n.allBookings,
          style: AppText.body(
            13,
            weight: FontWeight.w600,
            color: context.colors.tealInk,
          ),
        ),
      ),
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (panel) ...[
          PanelHeading(l10n.bookedToday, trailing: link),
          const SizedBox(height: 10),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: RuleHeading(l10n.bookedToday)),
              link,
            ],
          ),
        if (today.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.event_busy,
                  color: context.colors.textMuted,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.noBookingsHere,
                    style: AppText.body(14, color: context.colors.textMuted),
                  ),
                ),
              ],
            ),
          )
        else ...[
          Container(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
            decoration: BoxDecoration(
              color: context.colors.backdrop,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.hairline),
            ),
            child: Semantics(
              label: l10n.bookedTimelineLabel(airportName),
              child: ExcludeSemantics(
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _TimelinePainter(
                      bookings: today,
                      now: now,
                      local: local,
                      nowLabel: l10n.timelineNow,
                      eventLabel: l10n.bookingTagEvent.toUpperCase(),
                      colors: context.colors,
                      laneColors: [
                        for (final f in _lanes) facilityColor(context, f.$2),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          for (final (i, b) in today.indexed)
            BookingRow(
              booking: b,
              divider: i < today.length - 1,
              subtitle: [
                facilityName(l10n, b.facility),
                if (b.cid.isNotEmpty) l10n.bookedBy(b.cid),
              ].join(' · '),
            ),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?leading,
        panel ? TabletPanel(child: body) : body,
      ],
    );
  }
}

const _lanes = [
  ('DEL', Facility.delivery),
  ('GND', Facility.ground),
  ('TWR', Facility.tower),
  ('APP', Facility.approach),
];

int? _laneOf(Facility f) => switch (f) {
  Facility.delivery => 0,
  Facility.ground => 1,
  Facility.tower => 2,
  Facility.approach || Facility.departure => 3,
  _ => null,
};

class _TimelinePainter extends CustomPainter {
  final List<AtcBooking> bookings;
  final DateTime now;
  final bool local;
  final String nowLabel;
  final String eventLabel;
  final AppPalette colors;
  final List<Color> laneColors;

  _TimelinePainter({
    required this.bookings,
    required this.now,
    required this.local,
    required this.nowLabel,
    required this.eventLabel,
    required this.colors,
    required this.laneColors,
  });

  static const _labelWidth = 36.0;

  /// From [_from] to the last booking's end, 6 to 12 hours, in whole
  /// 3-hour steps.
  Duration get _span {
    final from = _from;
    var last = from;
    for (final b in bookings) {
      if (b.end.isAfter(last)) last = b.end;
    }
    final hours = (last.difference(from).inMinutes / 180).ceil() * 3;
    return Duration(hours: hours.clamp(6, 12));
  }

  /// Two hours before now, on the hour in the zone shown.
  DateTime get _from {
    final shown = local ? now.toLocal() : now.toUtc();
    final hour = local
        ? DateTime(shown.year, shown.month, shown.day, shown.hour)
        : DateTime.utc(shown.year, shown.month, shown.day, shown.hour);
    return hour.toUtc().subtract(const Duration(hours: 2));
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at,
    TextStyle style, {
    bool centre = false,
  }) {
    final p = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(canvas, centre ? at - Offset(p.width / 2, 0) : at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final from = _from;
    final span = _span;
    final left = _labelWidth;
    final width = size.width - left - 12;
    double x(DateTime t) =>
        left +
        width * (t.difference(from).inSeconds / span.inSeconds).clamp(0.0, 1.0);

    final tick = AppText.mono(10, color: colors.textMuted);
    for (var h = 0; h <= span.inHours; h++) {
      final t = from.add(Duration(hours: h));
      final shown = local ? t.toLocal() : t.toUtc();
      if (shown.hour % 3 != 0) continue;
      _text(
        canvas,
        shown.hour.toString().padLeft(2, '0'),
        Offset(x(t), 0),
        tick,
        centre: true,
      );
    }

    final lane = AppText.mono(
      11,
      weight: FontWeight.w700,
      color: colors.textMuted,
    );
    for (final (i, (code, _)) in _lanes.indexed) {
      final top = 22.0 + i * 30;
      _text(canvas, code, Offset(0, top + 1), lane);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, width, 16),
          const Radius.circular(4),
        ),
        Paint()..color = colors.surface,
      );
    }

    for (final b in bookings) {
      final i = _laneOf(b.facility);
      if (i == null) continue;
      final x0 = x(b.start), x1 = x(b.end);
      if (x1 - x0 < 1) continue;
      final top = 22.0 + i * 30;
      final event = b.kind == BookingKind.event;
      final fill = laneColors[i].withValues(alpha: event ? 0.95 : 0.6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x0, top, x1, top + 16),
          const Radius.circular(4),
        ),
        Paint()..color = fill,
      );
      if (event && x1 - x0 > 44) {
        final shown = Color.alphaBlend(fill, colors.surface);
        _text(
          canvas,
          eventLabel,
          Offset(x0 + 6, top + 2),
          AppText.mono(
            10,
            weight: FontWeight.w700,
            color: shown.computeLuminance() > 0.3
                ? AppColors.onAccent
                : AppColors.chalk,
          ),
        );
      }
    }

    final nx = x(now);
    canvas.drawLine(
      Offset(nx, 16),
      Offset(nx, 136),
      Paint()
        ..color = colors.text
        ..strokeWidth = 1.5,
    );
    _text(
      canvas,
      nowLabel,
      Offset(nx, 137),
      AppText.mono(10, weight: FontWeight.w700, color: colors.text),
      centre: true,
    );
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter old) =>
      old.bookings != bookings ||
      old.now != now ||
      old.local != local ||
      old.colors != colors ||
      old.nowLabel != nowLabel;
}
