import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/event.dart';
import 'event_widgets.dart';
import 'reminders.dart';
import '../../core/l10n.dart';

/// Bell button for an event: outlined when no reminder is set, filled coral
/// when one is. Hidden once the event has started.
class ReminderBell extends ConsumerWidget {
  final EventSummary event;

  const ReminderBell({super.key, required this.event});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!event.start.isAfter(DateTime.now().toUtc())) {
      return const SizedBox.shrink();
    }
    final reminder = ref.watch(remindersProvider).value?[event.id];
    final set = reminder != null;
    return Material(
      color: set ? AppColors.coral : Colors.transparent,
      shape: CircleBorder(
        side: set ? BorderSide.none : BorderSide(color: context.colors.outline),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => showReminderSheet(context, event),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            set ? Icons.notifications_active : Icons.notifications_none,
            size: 20,
            color: set ? AppColors.onAccent : context.colors.text,
            semanticLabel: set
                ? context.l10n.reminderSetFor(event.name)
                : context.l10n.setReminderFor(event.name),
          ),
        ),
      ),
    );
  }
}

/// Inline reminder control for the event details sheet.
class ReminderPanel extends ConsumerWidget {
  final EventSummary event;

  const ReminderPanel({super.key, required this.event});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!event.start.isAfter(DateTime.now().toUtc())) {
      return const SizedBox.shrink();
    }
    final reminder = ref.watch(remindersProvider).value?[event.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: reminder == null
          ? OutlinedButton.icon(
              onPressed: () => showReminderSheet(context, event),
              icon: const Icon(Icons.notifications_none, size: 18),
              label: Text(context.l10n.remindMe),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.text,
                side: BorderSide(color: context.colors.outline),
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            )
          : Container(
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              decoration: BoxDecoration(
                color: AppColors.coral.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active,
                    color: context.colors.coralInk,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.reminderBeforeStart(
                        leadLabel(context.l10n, reminder.before),
                      ),
                      style: AppText.body(
                        14,
                        weight: FontWeight.w600,
                        color: context.colors.coralSoft,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(remindersProvider.notifier).cancel(event.id),
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.text,
                    ),
                    child: Text(context.l10n.remove),
                  ),
                ],
              ),
            ),
    );
  }
}

void showReminderSheet(BuildContext context, EventSummary event) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _ReminderSheet(event: event),
  );
}

class _ReminderSheet extends ConsumerStatefulWidget {
  final EventSummary event;

  const _ReminderSheet({required this.event});

  @override
  ConsumerState<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends ConsumerState<_ReminderSheet> {
  Duration? _choice;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(remindersProvider).value?[widget.event.id];
    _choice = existing?.before ?? _available.firstOrNull;
  }

  List<Duration> get _available {
    final left = widget.event.start.difference(DateTime.now().toUtc());
    return reminderOptions.where((d) => d < left).toList();
  }

  Future<void> _save() async {
    final choice = _choice;
    if (choice == null) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final ok = await ref
        .read(remindersProvider.notifier)
        .schedule(
          widget.event,
          choice,
          timeLabel: ref.read(timeFormatterProvider).time(widget.event.start),
          l10n: l10n,
        );
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? l10n.reminderConfirm(widget.event.name, leadLabel(l10n, choice))
              : l10n.notificationsOffReminders,
        ),
      ),
    );
  }

  Future<void> _remove() async {
    final navigator = Navigator.of(context);
    await ref.read(remindersProvider.notifier).cancel(widget.event.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final available = _available;
    final existing = ref.watch(remindersProvider).value?[event.id];
    final choice = _choice;
    final canSave =
        !_saving &&
        choice != null &&
        available.contains(choice) &&
        choice != existing?.before;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 96,
                  child: EventPoster(event: event, height: 64, showDate: false),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.remindMeCaps,
                        style: AppText.eyebrow(
                          color: context.colors.tealBright,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(24, height: 1.1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _LeadPicker(
              choice: choice,
              available: available,
              onChanged: (d) {
                HapticFeedback.selectionClick();
                setState(() => _choice = d);
              },
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.beforeEventStarts,
              textAlign: TextAlign.center,
              style: AppText.body(12, color: context.colors.textMuted),
            ),
            const SizedBox(height: 16),
            if (choice != null && available.contains(choice))
              _ReminderTimeline(event: event, before: choice)
            else if (available.isEmpty)
              _TooSoonNotice(),
            const SizedBox(height: 16),
            Row(
              children: [
                if (existing != null) ...[
                  OutlinedButton(
                    onPressed: _saving ? null : _remove,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.colors.coralSoft,
                      side: BorderSide(color: context.colors.outline),
                      minimumSize: const Size(54, 54),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Tooltip(
                      message: context.l10n.removeReminder,
                      child: const Icon(
                        Icons.notifications_off_outlined,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton.icon(
                    onPressed: canSave ? _save : null,
                    icon: _saving
                        ? SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.colors.textMuted,
                            ),
                          )
                        : const Icon(Icons.notifications_active, size: 18),
                    label: Text(
                      existing == null
                          ? context.l10n.setReminder
                          : context.l10n.updateReminder,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.coral,
                      foregroundColor: AppColors.onAccent,
                      disabledBackgroundColor: context.colors.surfaceRaised,
                      disabledForegroundColor: context.colors.textMuted,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: AppText.body(15, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One-row segmented control for the lead time, with a teal thumb that
/// slides to the selected option. Options too close to the start are dimmed.
class _LeadPicker extends StatelessWidget {
  final Duration? choice;
  final List<Duration> available;
  final ValueChanged<Duration> onChanged;

  const _LeadPicker({
    required this.choice,
    required this.available,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final index = reminderOptions.indexOf(choice ?? Duration.zero);
    return Container(
      height: 72,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.outline),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (index >= 0)
            AnimatedAlign(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment(
                -1 + 2 * index / (reminderOptions.length - 1),
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / reminderOptions.length,
                heightFactor: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final d in reminderOptions)
                Expanded(
                  child: _Option(
                    duration: d,
                    selected: choice == d,
                    enabled: available.contains(d),
                    onTap: () => onChanged(d),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final Duration duration;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _Option({
    required this.duration,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final big = duration.inMinutes < 60
        ? '${duration.inMinutes}'
        : '${duration.inHours}';
    final unit = duration.inMinutes < 60
        ? context.l10n.unitMinCaps
        : (duration.inHours == 1
              ? context.l10n.unitHourCaps
              : context.l10n.unitHoursCaps);
    final fg = !enabled
        ? context.colors.dash
        : (selected ? AppColors.onAccent : context.colors.text);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: context.l10n.leadBefore(leadLabel(context.l10n, duration)),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: ExcludeSemantics(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(big, style: AppText.display(26, color: fg)),
                    const SizedBox(height: 2),
                    Text(
                      unit,
                      style: AppText.mono(10, color: fg, letterSpacing: 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// When the reminder rings against when the event starts, drawn like the
/// route strip on a flight card, with the lead time on the line between them.
class _ReminderTimeline extends ConsumerWidget {
  final EventSummary event;
  final Duration before;

  const _ReminderTimeline({required this.event, required this.before});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = ref.watch(timeFormatterProvider);
    final fireAt = event.start.subtract(before);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TimelineStop(
                  label: context.l10n.reminderCaps,
                  time: time.time(fireAt),
                  day: time.day(fireAt, 'EEE d MMM'),
                  color: context.colors.coralSoft,
                  crossAxisAlignment: CrossAxisAlignment.start,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimelineStop(
                  label: context.l10n.eventStartsCaps,
                  time: time.time(event.start),
                  day: time.day(event.start, 'EEE d MMM'),
                  color: context.colors.text,
                  crossAxisAlignment: CrossAxisAlignment.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // The chip shrinks before it can push the line off the card: the
          // Setswana labels are long.
          LayoutBuilder(
            builder: (context, constraints) => Row(
              children: [
                const _TimelineDot(color: AppColors.coral),
                const Expanded(child: _TimelineLine()),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.7,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        leadLabel(context.l10n, before),
                        maxLines: 1,
                        style: AppText.mono(
                          11,
                          weight: FontWeight.w700,
                          color: context.colors.coralSoft,
                        ),
                      ),
                    ),
                  ),
                ),
                const Expanded(child: _TimelineLine()),
                _TimelineDot(color: context.colors.text),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStop extends StatelessWidget {
  final String label;
  final String time;
  final String day;
  final Color color;
  final CrossAxisAlignment crossAxisAlignment;

  const _TimelineStop({
    required this.label,
    required this.time,
    required this.day,
    required this.color,
    required this.crossAxisAlignment,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: crossAxisAlignment,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.mono(
          10,
          color: context.colors.textMuted,
          letterSpacing: 1.4,
        ),
      ),
      const SizedBox(height: 6),
      Text(time, style: AppText.display(34, color: color)),
      const SizedBox(height: 4),
      Text(day, style: AppText.mono(12, color: context.colors.textMuted)),
    ],
  );
}

class _TimelineDot extends StatelessWidget {
  final Color color;

  const _TimelineDot({required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _TimelineLine extends StatelessWidget {
  const _TimelineLine();

  @override
  Widget build(BuildContext context) =>
      Container(height: 2, color: context.colors.outline);
}

/// Shown instead of the timeline when no lead time still fits before the start.
class _TooSoonNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(Icons.schedule, size: 20, color: context.colors.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            context.l10n.reminderTooSoon(
              leadLabel(context.l10n, reminderOptions.first),
            ),
            style: AppText.body(14, color: context.colors.textSoft),
          ),
        ),
      ],
    ),
  );
}
