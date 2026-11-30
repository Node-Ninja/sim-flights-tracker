import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/transitions.dart';

import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Type helpers: Barlow Semi Condensed for display, JetBrains Mono for codes
/// and frequencies, Inter for everything else. Without a colour, text takes
/// the theme's from its surroundings.
class AppText {
  const AppText._();

  static TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? height,
  }) => GoogleFonts.barlowSemiCondensed(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height ?? 1,
  );

  static TextStyle mono(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
    double? height,
  }) => GoogleFonts.jetBrainsMono(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
  }) => GoogleFonts.inter(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );

  /// Small spaced-out label, e.g. "LIVE · VATSIM".
  static TextStyle eyebrow({required Color color}) =>
      mono(11, color: color, letterSpacing: 1.6);
}

ThemeData buildAppTheme([AppPalette colors = AppPalette.dark]) {
  final base = ThemeData(brightness: colors.brightness, useMaterial3: true);
  final scheme = colors.isLight
      ? ColorScheme.light(
          surface: colors.background,
          primary: AppColors.teal,
          secondary: AppColors.coral,
          onPrimary: AppColors.onAccent,
          onSecondary: AppColors.onAccent,
          onSurface: colors.text,
          outline: colors.outline,
        )
      : ColorScheme.dark(
          surface: colors.background,
          primary: AppColors.teal,
          secondary: AppColors.coral,
          onPrimary: AppColors.onAccent,
          onSecondary: AppColors.onAccent,
          onSurface: colors.text,
          outline: colors.outline,
        );

  return base.copyWith(
    scaffoldBackgroundColor: colors.background,
    extensions: [colors],
    colorScheme: scheme,
    textTheme: base.textTheme.apply(
      fontFamily: GoogleFonts.inter().fontFamily,
      bodyColor: colors.text,
      displayColor: colors.text,
    ),
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SlidePageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.teal,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colors.surfaceRaised,
      contentTextStyle: AppText.body(14, color: colors.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.background,
      showDragHandle: true,
      dragHandleColor: colors.dash,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      hintStyle: AppText.body(15, color: colors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide(color: colors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide(color: colors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.teal),
      ),
    ),
  );
}
