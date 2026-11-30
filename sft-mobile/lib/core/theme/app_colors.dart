import 'package:flutter/material.dart';

/// Brand colours that look the same in both themes. Teal and coral are fills
/// here; for text and small icons use [AppPalette.tealInk], [AppPalette.coralInk].
class AppColors {
  const AppColors._();

  static const teal = Color(0xFF2A9D8F);
  static const coral = Color(0xFFE76F51);

  /// Text and icons on a teal or coral fill.
  static const onAccent = Color(0xFF151926);

  /// The light disc or tile behind airline logos and event dates.
  static const chalk = Color(0xFFEEF1F7);

  /// Coral text on [chalk].
  static const coralOnChalk = Color(0xFFB4482E);

  /// Dims the app behind the first-run spotlight.
  static const scrim = Color(0xFF0F131D);
}

/// Colours that differ between the themes, read with `context.colors`.
///
/// The light palette is deliberately muted: a grey-blue page with off-white
/// cards rather than white, and soft borders instead of heavy shadows.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Brightness brightness;

  final Color background;
  final Color backdrop;
  final Color surface;
  final Color surfaceRaised;

  /// Floating cards and controls over the map or a backdrop.
  final Color panel;
  final Color outline;
  final Color hairline;
  final Color dash;
  final Color dot;
  final Color routeDot;

  final Color text;
  final Color textSoft;
  final Color textMuted;

  final Color tealBright;
  final Color coralSoft;

  /// Teal and coral for text and small icons, dark enough to read on the page.
  final Color tealInk;
  final Color coralInk;

  // Radio and LCD style read-outs: dark in the dark theme, pale teal in light.
  final Color display;
  final Color displayEdge;
  final Color displayText;
  final Color displayBody;
  final Color displayMuted;

  /// The heading on a read-out, and its small tag.
  final Color displayCaption;
  final Color displayTag;

  /// Longer text from a controller. It only takes the read-out look in light.
  final Color infoFill;
  final Color infoEdge;

  final Color switchThumb;
  final Color shadow;

  // Radar rings on backdrops, innermost first.
  final Color ring1;
  final Color ring2;
  final Color ring3;

  final Color mapBackground;

  final Color runway;
  final Color runwaySelected;
  final Color runwayMarking;

  // Facility colours, matching the map legend.
  final Color delivery;
  final Color ground;

  // Outage notices: amber reads as a warning without competing with coral,
  // which stays for primary actions.
  final Color amber;
  final Color amberFill;
  final Color amberEdge;
  final Color amberText;
  final Color amberSoft;

  /// ATC exam bookings; amber and coral already mean training and events.
  final Color violet;

  const AppPalette({
    required this.brightness,
    required this.background,
    required this.backdrop,
    required this.surface,
    required this.surfaceRaised,
    required this.panel,
    required this.outline,
    required this.hairline,
    required this.dash,
    required this.dot,
    required this.routeDot,
    required this.text,
    required this.textSoft,
    required this.textMuted,
    required this.tealBright,
    required this.coralSoft,
    required this.tealInk,
    required this.coralInk,
    required this.display,
    required this.displayEdge,
    required this.displayText,
    required this.displayBody,
    required this.displayMuted,
    required this.displayCaption,
    required this.displayTag,
    required this.infoFill,
    required this.infoEdge,
    required this.switchThumb,
    required this.shadow,
    required this.ring1,
    required this.ring2,
    required this.ring3,
    required this.mapBackground,
    required this.runway,
    required this.runwaySelected,
    required this.runwayMarking,
    required this.delivery,
    required this.ground,
    required this.amber,
    required this.amberFill,
    required this.amberEdge,
    required this.amberText,
    required this.amberSoft,
    required this.violet,
  });

  /// The navy, teal and coral come from the original app.
  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF151926),
    backdrop: Color(0xFF0F131D),
    surface: Color(0xFF1E2436),
    surfaceRaised: Color(0xFF242A3C),
    panel: Color(0xFF151926),
    outline: Color(0xFF2E3550),
    hairline: Color(0xFF232A3E),
    dash: Color(0xFF39415F),
    dot: Color(0xFF262E44),
    routeDot: Color(0xFF4A5476),
    text: Color(0xFFEEF1F7),
    textSoft: Color(0xFFC9D2E6),
    textMuted: Color(0xFFA3ACC2),
    tealBright: Color(0xFF5FD3C4),
    coralSoft: Color(0xFFF29A82),
    tealInk: AppColors.teal,
    coralInk: AppColors.coral,
    display: Color(0xFF0E1119),
    displayEdge: Color(0xFF2A3047),
    displayText: Color(0xFF7FE0D3),
    displayBody: Color(0xFFC9D2E6),
    displayMuted: Color(0xFFA3ACC2),
    displayCaption: Color(0xFF5FD3C4),
    displayTag: Color(0xFF5FD3C4),
    infoFill: Color(0xFF1E2436),
    infoEdge: Color(0xFF232A3E),
    switchThumb: Color(0xFFEEF1F7),
    shadow: Color(0x66000000),
    ring1: Color(0xFF1F3A44),
    ring2: Color(0xFF1C2C3A),
    ring3: Color(0xFF19232F),
    mapBackground: Color(0xFF161B29),
    runway: Color(0xFF39415F),
    runwaySelected: Color(0xFF55608A),
    runwayMarking: Color(0xFFEEF1F7),
    delivery: Color(0xFF6FA8FF),
    ground: Color(0xFF7BC67E),
    amber: Color(0xFFF2C462),
    amberFill: Color(0xFF2A2418),
    amberEdge: Color(0xFF6B5524),
    amberText: Color(0xFFF5EBD3),
    amberSoft: Color(0xFFE6D3A8),
    violet: Color(0xFFB79CF0),
  );

  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFE8EBF1),
    backdrop: Color(0xFFDDE2EB),
    surface: Color(0xFFF6F7FA),
    surfaceRaised: Color(0xFFECEFF5),
    panel: Color(0xFFF6F7FA),
    outline: Color(0xFFCDD3DF),
    hairline: Color(0xFFD9DEE7),
    dash: Color(0xFFB8C1D1),
    dot: Color(0xFFC6CEDC),
    routeDot: Color(0xFF9AA4B8),
    text: Color(0xFF151926),
    textSoft: Color(0xFF3A4256),
    textMuted: Color(0xFF535D71),
    tealBright: Color(0xFF1A6C62),
    coralSoft: Color(0xFFA8412A),
    tealInk: Color(0xFF1A6C62),
    coralInk: Color(0xFFA8412A),
    display: Color(0xFFDDEEEB),
    displayEdge: Color(0xFFB7D8D3),
    displayText: Color(0xFF17635A),
    displayBody: Color(0xFF2F5F59),
    displayMuted: Color(0xFF4E7A74),
    displayCaption: Color(0xFF4E7A74),
    displayTag: Color(0xFF17635A),
    infoFill: Color(0xFFDDEEEB),
    infoEdge: Color(0xFFB7D8D3),
    switchThumb: Color(0xFFF6F7FA),
    shadow: Color(0x1F151926),
    ring1: Color(0xFFBFD9D6),
    ring2: Color(0xFFCCDDE3),
    ring3: Color(0xFFD8E2EA),
    mapBackground: Color(0xFFE9ECF1),
    runway: Color(0xFF8E98AC),
    runwaySelected: Color(0xFF5F6A84),
    runwayMarking: Color(0xFFF6F7FA),
    delivery: Color(0xFF2663C2),
    ground: Color(0xFF287A33),
    amber: Color(0xFF7A5A0E),
    amberFill: Color(0xFFF3E9CF),
    amberEdge: Color(0xFFD8BE7C),
    amberText: Color(0xFF3F3110),
    amberSoft: Color(0xFF7A5A0E),
    violet: Color(0xFF5E3FA8),
  );

  bool get isLight => brightness == Brightness.light;

  /// The logo's lettering is white on dark and navy on light.
  String get logoAsset => isLight
      ? 'assets/images/brand/sft_transparent_on_light.png'
      : 'assets/images/brand/sft_transparent.png';

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: c(background, other.background),
      backdrop: c(backdrop, other.backdrop),
      surface: c(surface, other.surface),
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      panel: c(panel, other.panel),
      outline: c(outline, other.outline),
      hairline: c(hairline, other.hairline),
      dash: c(dash, other.dash),
      dot: c(dot, other.dot),
      routeDot: c(routeDot, other.routeDot),
      text: c(text, other.text),
      textSoft: c(textSoft, other.textSoft),
      textMuted: c(textMuted, other.textMuted),
      tealBright: c(tealBright, other.tealBright),
      coralSoft: c(coralSoft, other.coralSoft),
      tealInk: c(tealInk, other.tealInk),
      coralInk: c(coralInk, other.coralInk),
      display: c(display, other.display),
      displayEdge: c(displayEdge, other.displayEdge),
      displayText: c(displayText, other.displayText),
      displayBody: c(displayBody, other.displayBody),
      displayMuted: c(displayMuted, other.displayMuted),
      displayCaption: c(displayCaption, other.displayCaption),
      displayTag: c(displayTag, other.displayTag),
      infoFill: c(infoFill, other.infoFill),
      infoEdge: c(infoEdge, other.infoEdge),
      switchThumb: c(switchThumb, other.switchThumb),
      shadow: c(shadow, other.shadow),
      ring1: c(ring1, other.ring1),
      ring2: c(ring2, other.ring2),
      ring3: c(ring3, other.ring3),
      mapBackground: c(mapBackground, other.mapBackground),
      runway: c(runway, other.runway),
      runwaySelected: c(runwaySelected, other.runwaySelected),
      runwayMarking: c(runwayMarking, other.runwayMarking),
      delivery: c(delivery, other.delivery),
      ground: c(ground, other.ground),
      amber: c(amber, other.amber),
      amberFill: c(amberFill, other.amberFill),
      amberEdge: c(amberEdge, other.amberEdge),
      amberText: c(amberText, other.amberText),
      amberSoft: c(amberSoft, other.amberSoft),
      violet: c(violet, other.violet),
    );
  }
}

extension AppPaletteContext on BuildContext {
  /// The current theme's colours. Falls back to dark for a bare test harness.
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
