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

/// Wie Figuren zum Zielfeld kommen: direkt gleiten, geduckt schleichen,
/// Feld für Feld laufen oder hüpfen.
enum PieceMotion { glide, sneak, walk, hop }

/// Wie viel Schwung laufende Figuren haben (Sprunghöhe, Neigung, Streckung).
enum WalkSwing {
  soft(0.5),
  normal(1),
  strong(1.7);

  const WalkSwing(this.factor);
  final double factor;
}

/// Schritt-Klang laufender Figuren. [auto]: passend zur Figur.
enum WalkSound { off, auto, wood, hooves, stone, armor, snow, magic }

/// Sprache der Oberfläche.
enum AppLanguage {
  de('Deutsch', 'de-DE', 'KDTLS'),
  en('English', 'en-US', 'KQRBN'),
  zh('中文', 'zh-CN', 'KQRBN'),
  hi('हिन्दी', 'hi-IN', 'KQRBN'),
  es('Español', 'es-ES', 'RDTAC'),
  ar('العربية', 'ar-SA', 'KQRBN'),
  fr('Français', 'fr-FR', 'RDTFC'),
  bn('বাংলা', 'bn-BD', 'KQRBN'),
  pt('Português', 'pt-BR', 'RDTBC'),
  id('Bahasa Indonesia', 'id-ID', 'RMBGK'),
  ur('اردو', 'ur-PK', 'KQRBN'),
  ru('Русский', 'ru-RU', 'KQRBN');

  const AppLanguage(this.nativeName, this.localeTag, this.pieceLetters);

  /// Passend zu den Sprachen des Geräts, die liebste zuerst; sonst Englisch.
  static AppLanguage forDevice(Iterable<String> languageCodes) {
    for (final code in languageCodes) {
      // Ältere Android-Geräte melden Indonesisch als „in“.
      final name = code == 'in' ? 'id' : code;
      for (final l in values) {
        if (l.name == name) return l;
      }
    }
    return en;
  }

  /// Name in der eigenen Sprache, damit ihn jeder wiederfindet.
  final String nativeName;

  /// Kennung für Sprachausgabe und Schriftauswahl.
  final String localeTag;

  /// Notation: König, Dame, Turm, Läufer, Springer.
  final String pieceLetters;

  /// Schreibrichtung von rechts nach links.
  bool get rtl => this == ar || this == ur;

  /// Schrift mit verbundenen Buchstaben (kein Sperrsatz).
  bool get joinedLetters => rtl || this == hi || this == bn;

  /// Texte kommen aus einer Tabelle (alles außer Deutsch und Englisch).
  bool get usesTable => this != de && this != en;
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
    this.pieceMotion = PieceMotion.glide,
    this.walkSwing = WalkSwing.normal,
    this.walkTempo = 1.0,
    this.walkKnightOnly = false,
    this.walkShadow = true,
    this.knightTurns = true,
    this.knightJumps = true,
    this.walkSound = WalkSound.auto,
    this.walkVolume = 0.6,
    this.gameShow = true,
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
    this.freeChat = false,
    this.localWhiteName = '',
    this.localBlackName = '',
    this.localAutoRotate = true,
    this.localTableMode = false,
    this.localPieceFlip = false,
    this.localAllowUndo = true,
    this.coachVoice = true,
    this.coachVolume = 0.8,
    this.soundPack = 'classic',
    this.customLight = 0xFFE8DCC0,
    this.customDark = 0xFF4B5D67,
    this.customMark = 0xFFE0B85A,
  });

  final AppThemeMode themeMode;

  /// ID eines Bretts aus board_themes.dart.
  final String boardTheme;

  /// ID eines Figurensatzes aus board_themes.dart.
  final String pieceSet;

  final bool animations;
  final AnimationSpeed animationSpeed;

  /// Figuren gleiten oder laufen Feld für Feld.
  final PieceMotion pieceMotion;

  final WalkSwing walkSwing;

  /// Lauf-Tempo: 0.5 (gemütlich) bis 2.0 (flott).
  final double walkTempo;

  /// Nur der Springer läuft, alle anderen gleiten.
  final bool walkKnightOnly;

  /// Schatten unter laufenden Figuren.
  final bool walkShadow;

  /// Springer schaut in Laufrichtung.
  final bool knightTurns;

  /// Springer setzt über Figuren im Weg hinweg.
  final bool knightJumps;

  final WalkSound walkSound;

  /// Lautstärke der Schritte im Verhältnis zur Gesamtlautstärke (0–1).
  final double walkVolume;

  /// Auftritte zum Spielanfang und Spielende (Tor, Siegerehrung).
  final bool gameShow;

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

  /// Online: freier Text im Chat. Erst an, wenn der Spieler bestätigt hat,
  /// dass er mindestens 13 ist und die Chat-Regeln einhält.
  final bool freeChat;

  /// Zu zweit am Gerät: zuletzt benutzte Namen ('' = „Weiß“/„Schwarz“).
  final String localWhiteName;
  final String localBlackName;

  /// Zu zweit am Gerät: Brett nach jedem Zug drehen.
  final bool localAutoRotate;

  /// Zu zweit am Gerät: Tischmodus (Handy liegt zwischen den Spielern).
  final bool localTableMode;

  /// Lokal zu zweit: Figuren drehen (Brett bleibt fest).
  final bool localPieceFlip;

  /// Zu zweit am Gerät: Züge zurücknehmen erlaubt.
  final bool localAllowUndo;

  /// Trainer sprechen ihre Kommentare vor (Text erscheint immer).
  final bool coachVoice;

  /// Lautstärke der Trainerstimme (0–1).
  final double coachVolume;

  /// ID eines Klangpakets aus sound_packs.dart.
  final String soundPack;

  /// Brett-Werkstatt: eigene Farben (ARGB) für helle und dunkle Felder
  /// und die Markierung des letzten Zugs.
  final int customLight;
  final int customDark;
  final int customMark;

  /// Dauer einer Zug-Animation (0 = aus).
  Duration get moveDuration =>
      Duration(milliseconds: animations ? animationSpeed.ms : 0);

  AppSettings copyWith({
    AppThemeMode? themeMode,
    String? boardTheme,
    String? pieceSet,
    bool? animations,
    AnimationSpeed? animationSpeed,
    PieceMotion? pieceMotion,
    WalkSwing? walkSwing,
    double? walkTempo,
    bool? walkKnightOnly,
    bool? walkShadow,
    bool? knightTurns,
    bool? knightJumps,
    WalkSound? walkSound,
    double? walkVolume,
    bool? gameShow,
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
    bool? freeChat,
    String? localWhiteName,
    String? localBlackName,
    bool? localAutoRotate,
    bool? localTableMode,
    bool? localPieceFlip,
    bool? localAllowUndo,
    bool? coachVoice,
    double? coachVolume,
    String? soundPack,
    int? customLight,
    int? customDark,
    int? customMark,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        boardTheme: boardTheme ?? this.boardTheme,
        pieceSet: pieceSet ?? this.pieceSet,
        animations: animations ?? this.animations,
        animationSpeed: animationSpeed ?? this.animationSpeed,
        pieceMotion: pieceMotion ?? this.pieceMotion,
        walkSwing: walkSwing ?? this.walkSwing,
        walkTempo: (walkTempo ?? this.walkTempo).clamp(0.5, 2.0),
        walkKnightOnly: walkKnightOnly ?? this.walkKnightOnly,
        walkShadow: walkShadow ?? this.walkShadow,
        knightTurns: knightTurns ?? this.knightTurns,
        knightJumps: knightJumps ?? this.knightJumps,
        walkSound: walkSound ?? this.walkSound,
        walkVolume: (walkVolume ?? this.walkVolume).clamp(0.0, 1.0),
        gameShow: gameShow ?? this.gameShow,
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
        freeChat: freeChat ?? this.freeChat,
        localWhiteName: localWhiteName ?? this.localWhiteName,
        localBlackName: localBlackName ?? this.localBlackName,
        localAutoRotate: localAutoRotate ?? this.localAutoRotate,
        localTableMode: localTableMode ?? this.localTableMode,
        localPieceFlip: localPieceFlip ?? this.localPieceFlip,
        localAllowUndo: localAllowUndo ?? this.localAllowUndo,
        coachVoice: coachVoice ?? this.coachVoice,
        coachVolume: coachVolume ?? this.coachVolume,
        soundPack: soundPack ?? this.soundPack,
        customLight: customLight ?? this.customLight,
        customDark: customDark ?? this.customDark,
        customMark: customMark ?? this.customMark,
      );

  Map<String, Object?> toJson() => {
        'themeMode': themeMode.name,
        'boardTheme': boardTheme,
        'pieceSet': pieceSet,
        'animations': animations,
        'animationSpeed': animationSpeed.name,
        'pieceMotion': pieceMotion.name,
        'walkSwing': walkSwing.name,
        'walkTempo': walkTempo,
        'walkKnightOnly': walkKnightOnly,
        'walkShadow': walkShadow,
        'knightTurns': knightTurns,
        'knightJumps': knightJumps,
        'walkSound': walkSound.name,
        'walkVolume': walkVolume,
        'gameShow': gameShow,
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
        'freeChat': freeChat,
        'localWhiteName': localWhiteName,
        'localBlackName': localBlackName,
        'localAutoRotate': localAutoRotate,
        'localTableMode': localTableMode,
        'localPieceFlip': localPieceFlip,
        'localAllowUndo': localAllowUndo,
        'coachVoice': coachVoice,
        'coachVolume': coachVolume,
        'soundPack': soundPack,
        'customLight': customLight,
        'customDark': customDark,
        'customMark': customMark,
      };

  /// Liest gespeicherte Einstellungen. Fehlende oder unbekannte Werte
  /// bekommen den Standard (wichtig, wenn spätere Versionen Neues ergänzen).
  factory AppSettings.fromJson(Map<String, Object?> j) {
    const d = AppSettings();
    bool b(String k, bool def) => j[k] is bool ? j[k] as bool : def;
    // Farben immer deckend.
    int color(String k, int def) => j[k] is int ? (j[k] as int) | 0xFF000000 : def;
    return AppSettings(
      themeMode: _enumByName(AppThemeMode.values, j['themeMode'], d.themeMode),
      boardTheme: j['boardTheme'] is String ? j['boardTheme'] as String : d.boardTheme,
      pieceSet: j['pieceSet'] is String ? j['pieceSet'] as String : d.pieceSet,
      animations: b('animations', d.animations),
      animationSpeed: _enumByName(
          AnimationSpeed.values, j['animationSpeed'], d.animationSpeed),
      pieceMotion: _enumByName(
          PieceMotion.values, j['pieceMotion'], d.pieceMotion),
      walkSwing: _enumByName(WalkSwing.values, j['walkSwing'], d.walkSwing),
      walkTempo: j['walkTempo'] is num
          ? (j['walkTempo'] as num).toDouble().clamp(0.5, 2.0)
          : d.walkTempo,
      walkKnightOnly: b('walkKnightOnly', d.walkKnightOnly),
      walkShadow: b('walkShadow', d.walkShadow),
      knightTurns: b('knightTurns', d.knightTurns),
      knightJumps: b('knightJumps', d.knightJumps),
      walkSound: _enumByName(WalkSound.values, j['walkSound'], d.walkSound),
      walkVolume: j['walkVolume'] is num
          ? (j['walkVolume'] as num).toDouble().clamp(0.0, 1.0)
          : d.walkVolume,
      gameShow: b('gameShow', d.gameShow),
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
      freeChat: b('freeChat', d.freeChat),
      localWhiteName: j['localWhiteName'] is String ? j['localWhiteName'] as String : '',
      localBlackName: j['localBlackName'] is String ? j['localBlackName'] as String : '',
      localAutoRotate: b('localAutoRotate', d.localAutoRotate),
      localTableMode: b('localTableMode', d.localTableMode),
      localPieceFlip: b('localPieceFlip', d.localPieceFlip),
      localAllowUndo: b('localAllowUndo', d.localAllowUndo),
      coachVoice: b('coachVoice', d.coachVoice),
      coachVolume: j['coachVolume'] is num
          ? (j['coachVolume'] as num).toDouble().clamp(0.0, 1.0)
          : d.coachVolume,
      soundPack: j['soundPack'] is String ? j['soundPack'] as String : d.soundPack,
      customLight: color('customLight', d.customLight),
      customDark: color('customDark', d.customDark),
      customMark: color('customMark', d.customMark),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.toJson().toString() == toJson().toString();

  @override
  int get hashCode => toJson().toString().hashCode;
}
