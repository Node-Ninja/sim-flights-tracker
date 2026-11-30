import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sim_flights_tracker/core/settings.dart';
import 'package:sim_flights_tracker/core/theme/app_colors.dart';

double _contrast(Color a, Color b) {
  final (hi, lo) = a.computeLuminance() > b.computeLuminance()
      ? (a, b)
      : (b, a);
  return (hi.computeLuminance() + 0.05) / (lo.computeLuminance() + 0.05);
}

Future<ProviderContainer> _container() async {
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test(
    'theme follows the phone until chosen, and the choice persists',
    () async {
      SharedPreferences.setMockInitialValues({});
      final first = await _container();
      expect(first.read(settingsProvider).themeMode, ThemeMode.system);
      first.read(settingsProvider.notifier).setThemeMode(ThemeMode.light);
      expect(first.read(settingsProvider).themeMode, ThemeMode.light);

      final again = await _container();
      expect(again.read(settingsProvider).themeMode, ThemeMode.light);
    },
  );

  test('read-outs keep dark mode and turn pale teal in light mode', () {
    const dark = AppPalette.dark;
    expect(dark.display, const Color(0xFF0E1119));
    expect(dark.displayEdge, const Color(0xFF2A3047));
    expect(dark.displayText, const Color(0xFF7FE0D3));
    expect(dark.infoFill, dark.surface);
    expect(dark.infoEdge, dark.hairline);
    expect(dark.displayBody, dark.textSoft);
    expect(dark.displayMuted, dark.textMuted);

    const light = AppPalette.light;
    expect(light.display, const Color(0xFFDDEEEB));
    expect(light.displayEdge, const Color(0xFFB7D8D3));
    expect(light.infoFill, light.display);
    expect(light.infoEdge, light.displayEdge);
    for (final ink in [light.displayText, light.displayBody]) {
      expect(_contrast(ink, light.display), greaterThanOrEqualTo(4.5));
    }
  });

  test('light text colours pass AA on every light surface', () {
    const c = AppPalette.light;
    for (final surface in [c.background, c.surface, c.panel, c.surfaceRaised]) {
      for (final ink in [
        c.text,
        c.textSoft,
        c.textMuted,
        c.tealBright,
        c.tealInk,
        c.coralSoft,
        c.coralInk,
      ]) {
        expect(_contrast(ink, surface), greaterThanOrEqualTo(4.5));
      }
    }
    expect(_contrast(c.amberText, c.amberFill), greaterThanOrEqualTo(4.5));
    expect(_contrast(c.amber, c.amberFill), greaterThanOrEqualTo(4.5));
  });

  test('the light theme is not pure white anywhere large', () {
    const c = AppPalette.light;
    for (final fill in [c.background, c.backdrop, c.surface, c.panel]) {
      expect(fill, isNot(const Color(0xFFFFFFFF)));
    }
  });

  test('text on accent fills stays readable in both themes', () {
    expect(_contrast(AppColors.onAccent, AppColors.coral), greaterThan(4.5));
    expect(_contrast(AppColors.onAccent, AppColors.teal), greaterThan(4.5));
  });
}
