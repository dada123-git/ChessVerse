import 'package:material_ui/material_ui.dart';

/// Royal-Luxury-Farbpalette.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF101114); // Haupthintergrund
  static const Color surface = Color(0xFF202126); // Menühintergrund
  static const Color gold = Color(0xFFD4B477); // Goldene Akzente
  static const Color text = Color(0xFFF5F0E6); // Schriftfarbe
  static const Color lightSquare = Color(0xFFE3D3AE); // Helle Schachfelder
  static const Color darkSquare = Color(0xFF77634A); // Dunkle Schachfelder

  // Abgeleitete Töne
  static const Color goldLight = Color(0xFFF0DCA8);
  static const Color goldDeep = Color(0xFFA8844A);
  static const Color surfaceHigh = Color(0xFF26272D);
  static const Color surfaceLow = Color(0xFF17181C);
  static const Color textMuted = Color(0xFFA9A397);
  static const Color divider = Color(0xFF2E2F36);

  /// Metallischer Goldverlauf für Buttons und Akzente.
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold, goldDeep],
    stops: [0.0, 0.45, 1.0],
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
