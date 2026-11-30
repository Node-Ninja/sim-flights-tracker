import 'package:flutter/cupertino.dart';

import '../data/models/live.dart';
import '../data/sft_api.dart';
import '../features/flights/route_progress.dart';
import '../l10n/generated/app_localizations.dart';

export '../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Languages offered in Settings, in their own names.
enum AppLanguage {
  en('English'),
  af('Afrikaans'),
  tn('Setswana'),
  ru('Русский'),
  id('Bahasa Indonesia');

  final String nativeName;

  const AppLanguage(this.nativeName);

  Locale get locale => Locale(name);
}

/// An error whose message is resolved in the user's language when shown.
class LocalizedException implements Exception {
  final String Function(AppLocalizations l10n) message;

  const LocalizedException(this.message);

  @override
  String toString() => 'LocalizedException';
}

/// Turns any error into a message for the user.
String describeError(BuildContext context, Object error) {
  final l10n = context.l10n;
  return switch (error) {
    LocalizedException e => e.message(l10n),
    ApiException(kind: ApiErrorKind.offline) => l10n.errorOffline,
    ApiException(kind: ApiErrorKind.timeout) => l10n.errorTimeout,
    ApiException(kind: ApiErrorKind.refused) => l10n.errorRefused,
    ApiException(kind: ApiErrorKind.server, :final statusCode) =>
      l10n.errorServer('${statusCode ?? ''}'),
    ApiException(kind: ApiErrorKind.alertsRefused, :final message) =>
      message ?? l10n.errorAlertsRefused,
    _ => l10n.errorGeneric,
  };
}

String facilityName(AppLocalizations l10n, Facility f) => switch (f) {
  Facility.delivery => l10n.facilityDelivery,
  Facility.ground => l10n.facilityGround,
  Facility.tower => l10n.facilityTower,
  Facility.approach => l10n.facilityApproach,
  Facility.departure => l10n.facilityDeparture,
  Facility.center => l10n.facilityCenter,
  Facility.service => l10n.facilityService,
  Facility.observer => l10n.facilityObserver,
  Facility.other => l10n.facilityOther,
};

String phaseName(AppLocalizations l10n, FlightPhase p) => switch (p) {
  FlightPhase.boarding => l10n.phaseBoarding,
  FlightPhase.circuits => l10n.phaseCircuits,
  FlightPhase.departing => l10n.phaseDeparting,
  FlightPhase.enRoute => l10n.phaseEnRoute,
  FlightPhase.arriving => l10n.phaseArriving,
  FlightPhase.arrived => l10n.phaseArrived,
  FlightPhase.unknown => l10n.phaseUnknown,
};

/// "15 min" / "2 h" for a reminder lead time.
String leadLabel(AppLocalizations l10n, Duration d) => d.inMinutes < 60
    ? l10n.leadMinutes('${d.inMinutes}')
    : l10n.leadHours('${d.inHours}');

/// "just now" / "12 s ago" / "3 min ago".
String agoLabel(AppLocalizations l10n, DateTime time) {
  final s = DateTime.now().toUtc().difference(time).inSeconds;
  if (s < 5) return l10n.agoJustNow;
  if (s < 60) return l10n.agoSeconds('$s');
  return l10n.agoMinutes('${s ~/ 60}');
}

/// "2h 05m" or "45m".
String durationText(AppLocalizations l10n, Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  return h == 0
      ? l10n.durationMinutes('$m')
      : l10n.durationHoursMinutes('$h', m.toString().padLeft(2, '0'));
}

/// Cupertino has no Setswana strings; fall back to English for those widgets.
class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'tn';

  @override
  Future<CupertinoLocalizations> load(Locale locale) async =>
      const DefaultCupertinoLocalizations();

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<CupertinoLocalizations> old,
  ) => false;
}

/// "Phone language": the first of the phone's preferred languages the app
/// supports, else English. (Flutter's default falls back to the first
/// supported locale, which is Afrikaans because the list is alphabetical.)
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final locale in preferred ?? const <Locale>[]) {
    for (final s in supported) {
      if (s.languageCode == locale.languageCode) return s;
    }
  }
  return const Locale('en');
}
