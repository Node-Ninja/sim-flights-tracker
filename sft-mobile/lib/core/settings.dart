import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sft_api.dart';
import 'l10n.dart';

/// Loaded in `main` and overridden there, so settings are available
/// synchronously from the first frame.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main'),
);

class AppSettings {
  final SimNetwork network;
  final bool localTime;

  /// Null follows the phone's language.
  final AppLanguage? language;

  final ThemeMode themeMode;

  /// Keeps the map dark in the light theme.
  final bool mapAlwaysDark;

  const AppSettings({
    this.network = SimNetwork.vatsim,
    this.localTime = false,
    this.language,
    this.themeMode = ThemeMode.system,
    this.mapAlwaysDark = false,
  });

  AppSettings copyWith({
    SimNetwork? network,
    bool? localTime,
    ThemeMode? themeMode,
    bool? mapAlwaysDark,
  }) => AppSettings(
    network: network ?? this.network,
    localTime: localTime ?? this.localTime,
    language: language,
    themeMode: themeMode ?? this.themeMode,
    mapAlwaysDark: mapAlwaysDark ?? this.mapAlwaysDark,
  );

  AppSettings withLanguage(AppLanguage? value) => AppSettings(
    network: network,
    localTime: localTime,
    language: value,
    themeMode: themeMode,
    mapAlwaysDark: mapAlwaysDark,
  );
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _networkKey = 'settings.network';
  static const _localTimeKey = 'settings.localTime';
  static const _languageKey = 'settings.language';
  static const _themeModeKey = 'settings.themeMode';
  static const _mapAlwaysDarkKey = 'settings.mapAlwaysDark';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() => AppSettings(
    network:
        SimNetwork.values.asNameMap()[_prefs.getString(_networkKey)] ??
        SimNetwork.vatsim,
    localTime: _prefs.getBool(_localTimeKey) ?? false,
    language: AppLanguage.values.asNameMap()[_prefs.getString(_languageKey)],
    themeMode:
        ThemeMode.values.asNameMap()[_prefs.getString(_themeModeKey)] ??
        ThemeMode.system,
    mapAlwaysDark: _prefs.getBool(_mapAlwaysDarkKey) ?? false,
  );

  void setNetwork(SimNetwork network) {
    _prefs.setString(_networkKey, network.name);
    state = state.copyWith(network: network);
  }

  void setLocalTime(bool value) {
    _prefs.setBool(_localTimeKey, value);
    state = state.copyWith(localTime: value);
  }

  void setLanguage(AppLanguage? language) {
    if (language == null) {
      _prefs.remove(_languageKey);
    } else {
      _prefs.setString(_languageKey, language.name);
    }
    state = state.withLanguage(language);
  }

  void setThemeMode(ThemeMode mode) {
    _prefs.setString(_themeModeKey, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  void setMapAlwaysDark(bool value) {
    _prefs.setBool(_mapAlwaysDarkKey, value);
    state = state.copyWith(mapAlwaysDark: value);
  }
}

/// Formats clock times in Zulu or the device's local time, per settings.
class TimeFormatter {
  final bool local;

  const TimeFormatter(this.local);

  /// "23:56Z" or "01:56".
  String time(DateTime t) => local
      ? DateFormat('HH:mm').format(t.toLocal())
      : '${DateFormat('HH:mm').format(t.toUtc())}Z';

  /// "2356Z" or "01:56", used in ranges.
  String compact(DateTime t) => local
      ? DateFormat('HH:mm').format(t.toLocal())
      : '${DateFormat('HHmm').format(t.toUtc())}Z';

  String range(DateTime start, DateTime end) =>
      '${compact(start)} – ${compact(end)}';

  /// Day label in the same zone as the times.
  String day(DateTime t, [String pattern = 'd MMM']) =>
      DateFormat(pattern).format(local ? t.toLocal() : t.toUtc());
}

final timeFormatterProvider = Provider<TimeFormatter>(
  (ref) =>
      TimeFormatter(ref.watch(settingsProvider.select((s) => s.localTime))),
);
