import 'package:material_ui/material_ui.dart';

/// Ein vollständiger Farbsatz der App (dunkel, hell, jeweils auch mit
/// hohem Kontrast). Welcher gerade gilt, steht in [AppColors.palette].
class AppPalette {
  const AppPalette({
    required this.name,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.surfaceLow,
    required this.gold,
    required this.goldLight,
    required this.goldDeep,
    required this.onGold,
    required this.text,
    required this.textMuted,
    required this.divider,
    required this.glow,
    required this.cardWarm,
    required this.shadow,
  });

  final String name;
  final Brightness brightness;
  final Color background; // Haupthintergrund
  final Color surface; // Menühintergrund, Dialoge
  final Color surfaceHigh;
  final Color surfaceLow;
  final Color gold; // Goldene Akzente (Schrift, Symbole, Rahmen)
  final Color goldLight;
  final Color goldDeep;
  final Color onGold; // Schrift auf Gold-Flächen
  final Color text; // Schriftfarbe
  final Color textMuted;
  final Color divider;
  final Color glow; // Schimmer oben im Hintergrund
  final Color cardWarm; // warmer Ton oben in Hervorhebungs-Karten
  final Color shadow;

  bool get isDark => brightness == Brightness.dark;

  /// Royal Luxury (Standard, dunkel).
  static const dark = AppPalette(
    name: 'dark',
    brightness: Brightness.dark,
    background: Color(0xFF101114),
    surface: Color(0xFF202126),
    surfaceHigh: Color(0xFF26272D),
    surfaceLow: Color(0xFF17181C),
    gold: Color(0xFFD4B477),
    goldLight: Color(0xFFF0DCA8),
    goldDeep: Color(0xFFA8844A),
    onGold: Color(0xFF101114),
    text: Color(0xFFF5F0E6),
    textMuted: Color(0xFFA9A397),
    divider: Color(0xFF2E2F36),
    glow: Color(0xFF221E17),
    cardWarm: Color(0xFF2A2620),
    shadow: Color(0xFF000000),
  );

  /// Royal Ivory (hell): Elfenbein mit Bronze-Gold.
  static const light = AppPalette(
    name: 'light',
    brightness: Brightness.light,
    background: Color(0xFFF6F1E6),
    surface: Color(0xFFFFFDF8),
    surfaceHigh: Color(0xFFFFFCF5),
    surfaceLow: Color(0xFFEFE7D6),
    gold: Color(0xFF8C672A),
    goldLight: Color(0xFFB48A45),
    goldDeep: Color(0xFF6E4F1E),
    onGold: Color(0xFFFFFDF8),
    text: Color(0xFF1E1B16),
    textMuted: Color(0xFF5E5649),
    divider: Color(0xFFDDD2BC),
    glow: Color(0xFFEBDDBE),
    cardWarm: Color(0xFFF3E7CC),
    shadow: Color(0xFF6E5A35),
  );

  /// Dunkel mit hohem Kontrast.
  static const darkContrast = AppPalette(
    name: 'darkContrast',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF15161A),
    surfaceHigh: Color(0xFF1D1E23),
    surfaceLow: Color(0xFF0B0B0D),
    gold: Color(0xFFF2D08A),
    goldLight: Color(0xFFFFE7B3),
    goldDeep: Color(0xFFC99A4E),
    onGold: Color(0xFF000000),
    text: Color(0xFFFFFFFF),
    textMuted: Color(0xFFE6E0D4),
    divider: Color(0xFF6A6455),
    glow: Color(0xFF1A160F),
    cardWarm: Color(0xFF221E16),
    shadow: Color(0xFF000000),
  );

  /// Hell mit hohem Kontrast.
  static const lightContrast = AppPalette(
    name: 'lightContrast',
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFFFFFFF),
    surfaceLow: Color(0xFFF1EBDD),
    gold: Color(0xFF6E4F1E),
    goldLight: Color(0xFF8C672A),
    goldDeep: Color(0xFF523A14),
    onGold: Color(0xFFFFFFFF),
    text: Color(0xFF000000),
    textMuted: Color(0xFF2E2A24),
    divider: Color(0xFF8A7D66),
    glow: Color(0xFFF1E6CC),
    cardWarm: Color(0xFFF5EBD3),
    shadow: Color(0xFF3A2E1A),
  );

  static AppPalette pick({required bool dark, required bool highContrast}) =>
      dark
          ? (highContrast ? darkContrast : AppPalette.dark)
          : (highContrast ? lightContrast : AppPalette.light);
}

/// Royal-Luxury-Farben der App. Die Werte kommen aus dem aktuellen
/// Farbsatz ([palette]), damit Hell/Dunkel und hoher Kontrast überall wirken.
class AppColors {
  AppColors._();

  /// Aktueller Farbsatz. Wird von den Einstellungen gesetzt.
  static AppPalette palette = AppPalette.dark;

  static Color get background => palette.background;
  static Color get surface => palette.surface;
  static Color get gold => palette.gold;
  static Color get text => palette.text;

  /// Standard-Brettfarben (Royal Gold). Weitere Bretter: board_themes.dart.
  static const Color lightSquare = Color(0xFFE3D3AE);
  static const Color darkSquare = Color(0xFF77634A);

  static Color get goldLight => palette.goldLight;
  static Color get goldDeep => palette.goldDeep;
  static Color get onGold => palette.onGold;
  static Color get surfaceHigh => palette.surfaceHigh;
  static Color get surfaceLow => palette.surfaceLow;
  static Color get textMuted => palette.textMuted;
  static Color get divider => palette.divider;
  static Color get glow => palette.glow;
  static Color get cardWarm => palette.cardWarm;
  static Color get shadow => palette.shadow;
  static bool get isDark => palette.isDark;

  /// Hintergrund von Fortschrittsbalken und eingelassenen Feldern.
  static Color get track => isDark
      ? const Color(0xFF000000).withValues(alpha: 0.3)
      : palette.text.withValues(alpha: 0.07);

  /// Weicher Schatten unter Karten.
  static Color softShadow([double darkAlpha = 0.35]) =>
      shadow.withValues(alpha: isDark ? darkAlpha : darkAlpha * 0.4);

  /// Metallischer Goldverlauf für Buttons und Akzente.
  static LinearGradient get goldGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [goldLight, gold, goldDeep],
        stops: const [0.0, 0.45, 1.0],
      );

  /// Feiner Goldrand (Verlauf) für Karten.
  static LinearGradient goldBorder({double strength = 1}) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          gold.withValues(alpha: 0.55 * strength),
          gold.withValues(alpha: 0.08 * strength),
          gold.withValues(alpha: 0.30 * strength),
        ],
      );
}
