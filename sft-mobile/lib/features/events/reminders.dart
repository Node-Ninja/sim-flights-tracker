import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/l10n.dart';
import '../../data/models/event.dart';

/// How long before the start a reminder can fire.
const reminderOptions = [
  Duration(minutes: 15),
  Duration(minutes: 30),
  Duration(hours: 1),
  Duration(hours: 2),
];

final _plugin = FlutterLocalNotificationsPlugin();

NotificationDetails _details(AppLocalizations l10n) => NotificationDetails(
  android: AndroidNotificationDetails(
    'event_reminders',
    l10n.reminderChannelName,
    channelDescription: l10n.reminderChannelDescription,
    importance: Importance.high,
    priority: Priority.high,
    color: const Color(0xFF151926),
  ),
  iOS: const DarwinNotificationDetails(),
);

/// Sets up local notifications. [onOpen] runs when the user taps a reminder,
/// including one that launched the app.
Future<void> initReminders({required VoidCallback onOpen}) async {
  tzdata.initializeTimeZones();
  await _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_sft'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: (_) => onOpen(),
  );
  final launch = await _plugin.getNotificationAppLaunchDetails();
  if (launch?.didNotificationLaunchApp ?? false) onOpen();
}

/// A scheduled reminder, as stored in the notification payload.
class Reminder {
  final int eventId;
  final DateTime eventStart;
  final Duration before;

  const Reminder(this.eventId, this.eventStart, this.before);

  DateTime get fireAt => eventStart.subtract(before);

  String toPayload() => jsonEncode({
    'event': eventId,
    'start': eventStart.toUtc().toIso8601String(),
    'before': before.inMinutes,
  });

  static Reminder? fromPayload(int id, String? payload) {
    if (payload == null) return null;
    try {
      final json = jsonDecode(payload) as Map<String, dynamic>;
      return Reminder(
        id,
        DateTime.parse(json['start'] as String).toUtc(),
        Duration(minutes: json['before'] as int),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Pending event reminders keyed by event id.
final remindersProvider =
    AsyncNotifierProvider<RemindersNotifier, Map<int, Reminder>>(
      RemindersNotifier.new,
    );

class RemindersNotifier extends AsyncNotifier<Map<int, Reminder>> {
  @override
  Future<Map<int, Reminder>> build() => _load();

  Future<Map<int, Reminder>> _load() async {
    final pending = await _plugin.pendingNotificationRequests();
    final now = DateTime.now().toUtc();
    final reminders = <int, Reminder>{};
    for (final p in pending) {
      final r = Reminder.fromPayload(p.id, p.payload);
      if (r == null) continue;
      if (r.fireAt.isBefore(now)) {
        await _plugin.cancel(id: p.id);
      } else {
        reminders[p.id] = r;
      }
    }
    return reminders;
  }

  /// Schedules a reminder [before] the event starts. Returns false if the
  /// user declined notification permission.
  Future<bool> schedule(
    EventSummary event,
    Duration before, {
    required String timeLabel,
    required AppLocalizations l10n,
  }) async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final granted =
        await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, sound: true) ??
        true;
    if (!granted) return false;

    final reminder = Reminder(event.id, event.start.toUtc(), before);
    Future<void> scheduleWith(AndroidScheduleMode mode) =>
        _plugin.zonedSchedule(
          id: event.id,
          title: event.name,
          body: l10n.reminderBody(leadLabel(l10n, before), timeLabel),
          scheduledDate: tz.TZDateTime.from(reminder.fireAt, tz.UTC),
          notificationDetails: _details(l10n),
          androidScheduleMode: mode,
          payload: reminder.toPayload(),
        );
    try {
      // Exact, like the live app (USE_EXACT_ALARM in the manifest).
      await scheduleWith(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException catch (e) {
      // Only if the system refuses exact alarms (e.g. the user revoked
      // "Alarms & reminders" on Android 12): still remind, a little late.
      if (e.code != 'exact_alarms_not_permitted') rethrow;
      await scheduleWith(AndroidScheduleMode.inexactAllowWhileIdle);
    }
    state = AsyncData(await _load());
    return true;
  }

  Future<void> cancel(int eventId) async {
    await _plugin.cancel(id: eventId);
    state = AsyncData(await _load());
  }
}
