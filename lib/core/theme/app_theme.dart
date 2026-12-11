import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Schriften: Playfair Display (Serif) für Überschriften, System-Sans für Text.
class AppText {
  AppText._();

  static const String serif = 'PlayfairDisplay';

  static TextStyle display(double size,
          {double weight = 600, Color color = AppColors.text}) =>
      TextStyle(
        fontFamily: serif,
        fontSize: size,
        height: 1.15,
        color: color,
        fontWeight: _w(weight),
        fontVariations: [FontVariation.weight(weight)],
        fontFeatures: const [FontFeature.liningFigures()],
      );

  static TextStyle overline({Color color = AppColors.gold}) => TextStyle(
        fontSize: 11,
        letterSpacing: 2.4,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static FontWeight _w(double w) =>
      FontWeight.values[((w / 100).round() - 1).clamp(0, 8)];
}

/// App-weites Theme. Light Mode folgt in Phase 6.8.
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.gold,
      onPrimary: AppColors.background,
      secondary: AppColors.darkSquare,
      onSecondary: AppColors.text,
      error: Color(0xFFCF6679),
      onError: AppColors.background,
      surface: AppColors.surface,
      onSurface: AppColors.text,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.gold,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.display(20, color: AppColors.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.gold.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
        ),
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            letterSpacing: 0.3,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.gold : AppColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? AppColors.gold : AppColors.textMuted,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider),
    );
  }
}
