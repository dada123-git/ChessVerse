import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import '../l10n/language_pack.dart';
import '../l10n/strings.dart';
import '../l10n/strings_table.dart';

/// Schriften: Playfair Display (Serif) für Überschriften, System-Sans für Text.
class AppText {
  AppText._();

  static const String serif = 'PlayfairDisplay';

  /// Andere Schriftzeichen: Diese Schriften lädt [LanguagePack] nur mit der
  /// passenden Sprache; die letzte enthält nur „中文“ für die Sprachauswahl.
  static const List<String> fallback = [
    ...LanguagePack.fonts,
    'NotoSansSCName',
  ];

  static TextStyle display(double size,
          {double weight = 600, Color? color}) =>
      TextStyle(
        fontFamily: serif,
        fontFamilyFallback: fallback,
        fontSize: size,
        height: 1.15,
        color: color ?? AppColors.text,
        fontWeight: _w(weight),
        fontVariations: [FontVariation.weight(weight)],
        fontFeatures: [FontFeature.liningFigures()],
      );

  /// Gesperrte Schrift nur dort, wo Buchstaben einzeln stehen. In Hindi,
  /// Bengalisch, Arabisch und Urdu hängen sie zusammen und zerfallen sonst.
  static double tracking(double spacing) => switch (AppStrings.current) {
        StringsTable(lang: final l) when l.joinedLetters => 0,
        _ => spacing,
      };

  static TextStyle overline({Color? color}) => TextStyle(
        fontSize: 11,
        letterSpacing: tracking(2.4),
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
      // Ausgewählte Chips/Segmente: helles Gold mit gut lesbarer Schrift.
      secondaryContainer: Color.alphaBlend(
        p.gold.withValues(alpha: p.isDark ? 0.28 : 0.30),
        p.surface,
      ),
      onSecondaryContainer: p.text,
      error: Color(0xFFCF6679),
      onError: p.onGold,
      surface: p.surface,
      onSurface: p.text,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamilyFallback: AppText.fallback,
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      textTheme: base.textTheme.apply(
        bodyColor: p.text,
        displayColor: p.text,
      ),
      // InkRipple statt InkSparkle: Sparkle braucht im Browser ein eigenes
      // Grafikprogramm und stockt auf schwachen Handys beim Antippen.
      splashFactory: InkRipple.splashFactory,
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
      // Umriss-Knöpfe: Goldrand passend zu den Karten.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? p.divider
                  : p.gold.withValues(alpha: 0.55),
            ),
          ),
        ),
      ),
      // Auswahl-Chips: dezenter Goldrand statt hartem weißen Rand.
      chipTheme: ChipThemeData(
        side: BorderSide(color: p.gold.withValues(alpha: 0.40)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      // Eingabefelder: abgerundet, leicht gefüllt, Goldrand beim Tippen.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: p.surface.withValues(alpha: 0.65),
        labelStyle: TextStyle(color: p.textMuted),
        floatingLabelStyle: TextStyle(color: p.gold),
        hintStyle: TextStyle(color: p.textMuted),
        prefixIconColor: p.gold,
        suffixIconColor: p.textMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.gold.withValues(alpha: 0.30)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.gold, width: 1.4),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.divider),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
      ),
    );
  }
}
