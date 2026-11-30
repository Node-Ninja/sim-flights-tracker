import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings.dart';

/// First-visit hints. Each tip shows once; the "Show tips" setting turns
/// them all off, and turning it back on shows every tip again.
enum Tip { flightDetails }

final tipsProvider = NotifierProvider<TipsNotifier, bool>(TipsNotifier.new);

class TipsNotifier extends Notifier<bool> {
  static const _enabledKey = 'tips.enabled';
  static String _seenKey(Tip tip) => 'tips.seen.${tip.name}';

  /// Whether tips are switched on.
  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(_enabledKey) ?? true;

  bool shouldShow(Tip tip) =>
      state &&
      !(ref.read(sharedPreferencesProvider).getBool(_seenKey(tip)) ?? false);

  Future<void> markSeen(Tip tip) =>
      ref.read(sharedPreferencesProvider).setBool(_seenKey(tip), true);

  Future<void> setEnabled(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_enabledKey, enabled);
    if (enabled) {
      for (final tip in Tip.values) {
        await prefs.remove(_seenKey(tip));
      }
    }
    state = enabled;
  }
}
