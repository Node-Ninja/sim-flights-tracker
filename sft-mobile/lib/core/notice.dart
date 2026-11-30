import 'dart:async';
import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings.dart';

/// How a notice reads: an announcement, or a warning that the data is off.
enum NoticeLevel { info, outage }

/// The app-wide notice from Remote Config (`has_notice`, `notice_message`,
/// `notice_level`).
class Notice {
  final NoticeLevel level;
  final String message;

  /// Outage notices only: folded to one line by the user.
  final bool collapsed;

  const Notice({
    required this.level,
    required this.message,
    this.collapsed = false,
  });

  bool get isOutage => level == NoticeLevel.outage;
}

/// The notice to show right now, or null. Info notices can be dismissed
/// (remembered per message, so a new message shows again); outage notices
/// stay while the flag is on and can only be collapsed.
final noticeProvider = NotifierProvider<NoticeNotifier, Notice?>(
  NoticeNotifier.new,
);

class NoticeNotifier extends Notifier<Notice?> {
  static const _dismissedKey = 'notice.dismissed';

  // Debug and profile builds can force a notice for testing:
  // --dart-define=NOTICE_MESSAGE="..." [--dart-define=NOTICE_LEVEL=outage]
  static const _debugMessage = String.fromEnvironment('NOTICE_MESSAGE');
  static const _debugLevel = String.fromEnvironment('NOTICE_LEVEL');

  bool _collapsed = false;

  @override
  Notice? build() {
    if (!kReleaseMode && _debugMessage.isNotEmpty) {
      return _resolve(true, _debugMessage, _debugLevel);
    }
    unawaited(_init());
    return null;
  }

  Future<void> _init() async {
    final config = FirebaseRemoteConfig.instance;
    try {
      await config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(minutes: 1),
          minimumFetchInterval: kReleaseMode
              ? const Duration(hours: 12)
              : Duration.zero,
        ),
      );
      await config.setDefaults(const {
        'has_notice': false,
        'notice_message': '',
        'notice_level': 'info',
      });
      _apply(config);
      final sub = config.onConfigUpdated.listen((_) async {
        await config.activate();
        _apply(config);
      });
      ref.onDispose(sub.cancel);
      await config.fetchAndActivate();
      _apply(config);
    } catch (_) {
      // Offline or Remote Config unavailable: no notice.
    }
  }

  void _apply(FirebaseRemoteConfig config) {
    state = _resolve(
      config.getBool('has_notice'),
      config.getString('notice_message'),
      config.getString('notice_level'),
    );
  }

  Notice? _resolve(bool on, String message, String level) {
    final text = message.trim();
    if (!on || text.isEmpty) return null;
    final outage = level.trim().toLowerCase() == 'outage';
    if (!outage && _dismissed == _hash(text)) return null;
    return Notice(
      level: outage ? NoticeLevel.outage : NoticeLevel.info,
      message: text,
      collapsed: outage && _collapsed,
    );
  }

  String? get _dismissed =>
      ref.read(sharedPreferencesProvider).getString(_dismissedKey);

  /// Hides an info notice until its message changes.
  Future<void> dismiss() async {
    final notice = state;
    if (notice == null || notice.isOutage) return;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_dismissedKey, _hash(notice.message));
    state = null;
  }

  void toggleCollapsed() {
    final notice = state;
    if (notice == null || !notice.isOutage) return;
    _collapsed = !_collapsed;
    state = Notice(
      level: notice.level,
      message: notice.message,
      collapsed: _collapsed,
    );
  }

  /// FNV-1a over the UTF-8 bytes: stable across app runs and versions,
  /// unlike [String.hashCode].
  static String _hash(String s) {
    var h = 0x811c9dc5;
    for (final b in utf8.encode(s)) {
      h = ((h ^ b) * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16);
  }
}
