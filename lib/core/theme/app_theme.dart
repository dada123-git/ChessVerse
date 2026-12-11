import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Schriften: Playfair Display (Serif) für Überschriften, System-Sans für Text.
class AppText {
  AppText._();

  static const String serif = 'PlayfairDisplay';

  static TextStyle display(double size,
          {double weight = 600, Color? color}) =>
      TextStyle(
        fontFamily: serif,
        fontSize: size,
        height: 1.15,
        color: color ?? AppColors.text,
        fontWeight: _w(weight),
        fontVariations: [FontVariation.weight(weight)],
        fontFeatures: [FontFeature.liningFigures()],
      );

  static TextStyle overline({Color? color}) => TextStyle(
        fontSize: 11,
        letterSpacing: 2.4,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.gold,
      );

  static FontWeight _w(double w) =>
      FontWeight.values[((w / 100).round() - 1).clamp(0, 8)];
}

/// App-weites Theme aus dem aktuellen Farbsatz (dunkel oder hell).
class AppTheme {
  AppTheme._();

  /// Theme zum aktuellen Farbsatz [AppColors.palette].
  static ThemeData get current => of(AppColors.palette);

  static ThemeData of(AppPalette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.gold,
      onPrimary: p.onGold,
      secondary: AppColors.darkSquare,
      onSecondary: p.text,
      error: Color(0xFFCF6679),
      onError: p.onGold,
      surface: p.surface,
      onSurface: p.text,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      textTheme: base.textTheme.apply(
        bodyColor: p.text,
        displayColor: p.text,
      ),
      splashFactory: InkSparkle.splashFactory,
      dialogTheme: DialogThemeData(backgroundColor: p.surface),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.gold,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.display(20, color: p.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surfaceLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.gold.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.gold.withValues(alpha: 0.35)),
        ),
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            letterSpacing: 0.3,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? p.gold : p.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? p.gold : p.textMuted,
          );
        }),
      ),
      dividerTheme: DividerThemeData(color: p.divider),
    );
  }
}
