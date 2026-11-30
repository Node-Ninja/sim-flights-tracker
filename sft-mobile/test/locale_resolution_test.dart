import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sim_flights_tracker/core/l10n.dart';

void main() {
  const supported = AppLocalizations.supportedLocales;

  test('an unsupported phone language falls back to English', () {
    expect(
      resolveAppLocale([const Locale('fr', 'FR')], supported).languageCode,
      'en',
    );
    expect(resolveAppLocale(null, supported).languageCode, 'en');
    expect(resolveAppLocale(const [], supported).languageCode, 'en');
  });

  test('the first supported phone language wins, by language code', () {
    expect(
      resolveAppLocale([
        const Locale('fr'),
        const Locale('ru', 'RU'),
        const Locale('en'),
      ], supported).languageCode,
      'ru',
    );
    expect(
      resolveAppLocale([const Locale('af', 'ZA')], supported).languageCode,
      'af',
    );
    expect(
      resolveAppLocale([const Locale('en', 'ZA')], supported).languageCode,
      'en',
    );
  });
}
