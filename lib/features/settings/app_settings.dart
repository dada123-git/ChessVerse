/// Alle Einstellungen der App (Personalisierung, Spiel, Sound, Sprache,
/// Barrierefreiheit). Unveränderlich; Änderungen über [AppSettings.copyWith].
library;

/// Hell, Dunkel oder wie das Gerät eingestellt ist.
enum AppThemeMode { dark, light, system }

/// Geschwindigkeit der Figuren-Animation.
enum AnimationSpeed {
  slow(380),
  normal(230),
  fast(120);

  const AnimationSpeed(this.ms);
  final int ms;
}

/// Sprache der Oberfläche.
enum AppLanguage {
  de('Deutsch'),
  en('English');

  const AppLanguage(this.nativeName);
  final String nativeName;
}

/// Schriftgröße (Barrierefreiheit).
enum TextSize {
  normal(1.0),
  large(1.15),
  extraLarge(1.3);

  const TextSize(this.factor);
  final double factor;
}

/// Online-Züge erst nach „Senden“ abschicken: nie, nur Fernschach, immer.
enum ConfirmMoves { never, daily, always }

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.dark,
    this.boardTheme = 'royal',
    this.pieceSet = 'celtic',
    this.animations = true,
    this.animationSpeed = AnimationSpeed.normal,
    this.sound = true,
    this.volume = 0.7,
    this.showLegalMoves = true,
    this.showCoordinates = true,
    this.showLastMove = true,
    this.autoQueen = false,
    this.language = AppLanguage.de,
    this.textSize = TextSize.normal,
    this.highContrast = false,
    this.confirmMoves = ConfirmMoves.daily,
    this.premoves = true,
  });

  final AppThemeMode themeMode;

  /// ID eines Bretts aus board_themes.dart.
  final String boardTheme;

  /// ID eines Figurensatzes aus board_themes.dart.
  final String pieceSet;

  final bool animations;
  final AnimationSpeed animationSpeed;

  final bool sound;

  /// Lautstärke 0.0 bis 1.0.
  final double volume;

  /// Mögliche Zielfelder anzeigen, wenn eine Figur ausgewählt ist.
  final bool showLegalMoves;
  final bool showCoordinates;
  final bool showLastMove;

  /// Bauern automatisch in eine Dame umwandeln (ohne Auswahl-Fenster).
  final bool autoQueen;

  final AppLanguage language;
  final TextSize textSize;
  final bool highContrast;

  /// Online: Zug erst nach Bestätigung senden.
  final ConfirmMoves confirmMoves;

  /// Online: Zug vormerken, während der Gegner nachdenkt.
  final bool premoves;

  /// Dauer einer Zug-Animation (0 = aus).
  Duration get moveDuration =>
      Duration(milliseconds: animations ? animationSpeed.ms : 0);

  AppSettings copyWith({
    AppThemeMode? themeMode,
    String? boardTheme,
    String? pieceSet,
    bool? animations,
    AnimationSpeed? animationSpeed,
    bool? sound,
    double? volume,
    bool? showLegalMoves,
    bool? showCoordinates,
    bool? showLastMove,
    bool? autoQueen,
    AppLanguage? language,
    TextSize? textSize,
    bool? highContrast,
    ConfirmMoves? confirmMoves,
    bool? premoves,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        boardTheme: boardTheme ?? this.boardTheme,
        pieceSet: pieceSet ?? this.pieceSet,
        animations: animations ?? this.animations,
        animationSpeed: animationSpeed ?? this.animationSpeed,
        sound: sound ?? this.sound,
        volume: (volume ?? this.volume).clamp(0.0, 1.0),
        showLegalMoves: showLegalMoves ?? this.showLegalMoves,
        showCoordinates: showCoordinates ?? this.showCoordinates,
        showLastMove: showLastMove ?? this.showLastMove,
        autoQueen: autoQueen ?? this.autoQueen,
        language: language ?? this.language,
        textSize: textSize ?? this.textSize,
        highContrast: highContrast ?? this.highContrast,
        confirmMoves: confirmMoves ?? this.confirmMoves,
        premoves: premoves ?? this.premoves,
      );

  Map<String, Object?> toJson() => {
        'themeMode': themeMode.name,
        'boardTheme': boardTheme,
        'pieceSet': pieceSet,
        'animations': animations,
        'animationSpeed': animationSpeed.name,
        'sound': sound,
        'volume': volume,
        'showLegalMoves': showLegalMoves,
        'showCoordinates': showCoordinates,
        'showLastMove': showLastMove,
        'autoQueen': autoQueen,
        'language': language.name,
        'textSize': textSize.name,
        'highContrast': highContrast,
        'confirmMoves': confirmMoves.name,
        'premoves': premoves,
      };

  /// Liest gespeicherte Einstellungen. Fehlende oder unbekannte Werte
  /// bekommen den Standard (wichtig, wenn spätere Versionen Neues ergänzen).
  factory AppSettings.fromJson(Map<String, Object?> j) {
    const d = AppSettings();
    bool b(String k, bool def) => j[k] is bool ? j[k] as bool : def;
    return AppSettings(
      themeMode: _enumByName(AppThemeMode.values, j['themeMode'], d.themeMode),
      boardTheme: j['boardTheme'] is String ? j['boardTheme'] as String : d.boardTheme,
      pieceSet: j['pieceSet'] is String ? j['pieceSet'] as String : d.pieceSet,
      animations: b('animations', d.animations),
      animationSpeed: _enumByName(
          AnimationSpeed.values, j['animationSpeed'], d.animationSpeed),
      sound: b('sound', d.sound),
      volume: j['volume'] is num
          ? (j['volume'] as num).toDouble().clamp(0.0, 1.0)
          : d.volume,
      showLegalMoves: b('showLegalMoves', d.showLegalMoves),
      showCoordinates: b('showCoordinates', d.showCoordinates),
      showLastMove: b('showLastMove', d.showLastMove),
      autoQueen: b('autoQueen', d.autoQueen),
      language: _enumByName(AppLanguage.values, j['language'], d.language),
      textSize: _enumByName(TextSize.values, j['textSize'], d.textSize),
      highContrast: b('highContrast', d.highContrast),
      confirmMoves: _enumByName(ConfirmMoves.values, j['confirmMoves'], d.confirmMoves),
      premoves: b('premoves', d.premoves),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.toJson().toString() == toJson().toString();

  @override
  int get hashCode => toJson().toString().hashCode;
}
