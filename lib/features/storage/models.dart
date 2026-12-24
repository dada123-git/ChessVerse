/// Datenmodelle für Profil, Partieverlauf und laufende Partie.
///
/// Alle Modelle haben eine eindeutige `id` und `updatedAt`. Damit lassen sie
/// sich später mit einem Online-Konto (z. B. Supabase) abgleichen:
/// der neuere Stand gewinnt. Zeiten werden als UTC-ISO-Text gespeichert.
library;

import 'dart:math';

import '../board/chess_position.dart';
import '../../core/l10n/strings.dart';

/// Zufällige, eindeutige ID (UUID Version 4).
String newId([Random? random]) {
  final r = random ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  String hex(int i, int j) =>
      b.sublist(i, j).map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}

DateTime _time(Object? v) => DateTime.parse(v as String);
String _iso(DateTime t) => t.toUtc().toIso8601String();

enum GameMode {
  computer('Gegen den Computer', 'Against the computer'),
  local('Zu zweit am Gerät', 'Two players, one device'),
  online('Online', 'Online');

  const GameMode(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

/// Spielerprofil (nur auf diesem Gerät, kein Konto nötig).
class PlayerProfile {
  PlayerProfile({
    required this.id,
    required this.name,
    required this.avatarColor,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PlayerProfile.create({DateTime? now}) {
    final t = now ?? DateTime.now();
    return PlayerProfile(
      id: newId(),
      name: 'Spieler',
      avatarColor: 0,
      createdAt: t,
      updatedAt: t,
    );
  }

  final String id;
  final String name;

  /// Anzeigename: der Standardname „Spieler“ erscheint auf Englisch als „Player“.
  String get displayName => name == 'Spieler' ? tx('Spieler', 'Player') : name;

  /// Index in [kAvatarColors].
  final int avatarColor;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get initial =>
      displayName.trim().isEmpty ? '?' : displayName.trim()[0].toUpperCase();

  PlayerProfile copyWith({String? name, int? avatarColor, DateTime? now}) =>
      PlayerProfile(
        id: id,
        name: name ?? this.name,
        avatarColor: avatarColor ?? this.avatarColor,
        createdAt: createdAt,
        updatedAt: now ?? DateTime.now(),
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'avatarColor': avatarColor,
    'createdAt': _iso(createdAt),
    'updatedAt': _iso(updatedAt),
  };

  factory PlayerProfile.fromJson(Map<String, Object?> j) => PlayerProfile(
    id: j['id'] as String,
    name: j['name'] as String,
    avatarColor: j['avatarColor'] as int? ?? 0,
    createdAt: _time(j['createdAt']),
    updatedAt: _time(j['updatedAt']),
  );
}

/// Farben für den Avatar-Kreis (Royal-Luxury-Töne).
const List<int> kAvatarColors = [
  0xFFD4B477, // Gold
  0xFFB5651D, // Bernstein
  0xFF8C2F39, // Bordeaux
  0xFF2F5D50, // Smaragd
  0xFF2E4A7D, // Saphir
  0xFF6B4E8C, // Amethyst
];

/// Einstellungen einer Partie (für Fortsetzen und Verlauf).
class GameSettings {
  const GameSettings({
    required this.mode,
    this.computerLevel,
    this.humanColor = PieceColor.white,
    this.thinkTime = 'normal',
    this.timeBase,
    this.timeIncrement,
    this.chess960Number,
    this.opponentName,
    this.whiteName,
    this.blackName,
    this.autoRotate = false,
    this.tableMode = false,
    this.pieceFlip = false,
    this.allowUndo = true,
    this.rated = true,
    this.coach,
    this.coachElo,
    this.variant,
    this.mirror,
  });

  final GameMode mode;

  /// Schachvariante ohne eigene Startnummer: 'antichess' = Räuberschach.
  /// null = normales Schach (bzw. Chess960 über [chess960Number]).
  final String? variant;

  /// Spiegelgegner: 'now' oder 'past' (siehe premium/mirror.dart).
  final String? mirror;

  /// Räuberschach (Schlagen ist Pflicht, wer alles los ist, gewinnt).
  bool get antichess => variant == 'antichess';

  /// Gegen einen Trainer (Persona-Name), sonst null.
  final String? coach;

  /// Trainerpartie: gewählte Spielstärke des Trainers.
  final int? coachElo;

  /// Stufe 1–9 (nur gegen den Computer).
  final int? computerLevel;
  final PieceColor humanColor;

  /// Name der ThinkTime (short/normal/long).
  final String thinkTime;

  /// Zeitkontrolle in Sekunden; null = ohne Uhr.
  final int? timeBase;
  final int? timeIncrement;

  /// Startstellungs-Nummer bei Chess960; null = normales Schach.
  final int? chess960Number;

  /// Name des Gegners (nur online).
  final String? opponentName;

  /// Zu zweit am Gerät: eigene Spielernamen (null = „Weiß“/„Schwarz“).
  final String? whiteName;
  final String? blackName;

  /// Zu zweit am Gerät: Brett dreht sich nach jedem Zug.
  final bool autoRotate;

  /// Tischmodus: Ganzes Brett dreht sich nach jedem Zug um 180° zur Seite am Zug.
  final bool tableMode;

  /// Figuren drehen: Brett bleibt, alle Figuren stehen
  /// auf dem Kopf, wenn die obere Seite am Zug ist.
  final bool pieceFlip;

  /// Zurücknehmen erlaubt.
  final bool allowUndo;

  /// Zählt für die Wertung. Gegen den Computer false, sobald ein Zug
  /// zurückgenommen oder eine Hilfe benutzt wurde.
  final bool rated;

  bool get chess960 => chess960Number != null;
  bool get hasClock => timeBase != null;

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'computerLevel': computerLevel,
    'humanColor': humanColor.name,
    'thinkTime': thinkTime,
    'timeBase': timeBase,
    'timeIncrement': timeIncrement,
    'chess960Number': chess960Number,
    if (opponentName != null) 'opponentName': opponentName,
    if (whiteName != null) 'whiteName': whiteName,
    if (blackName != null) 'blackName': blackName,
    if (autoRotate) 'autoRotate': true,
    if (tableMode) 'tableMode': true,
    if (pieceFlip) 'pieceFlip': true,
    if (!allowUndo) 'allowUndo': false,
    if (!rated) 'rated': false,
    if (coach != null) 'coach': coach,
    if (coachElo != null) 'coachElo': coachElo,
    if (variant != null) 'variant': variant,
    if (mirror != null) 'mirror': mirror,
  };

  factory GameSettings.fromJson(Map<String, Object?> j) => GameSettings(
    mode: GameMode.values.byName(j['mode'] as String),
    computerLevel: j['computerLevel'] as int?,
    humanColor: PieceColor.values.byName(j['humanColor'] as String),
    thinkTime: j['thinkTime'] as String? ?? 'normal',
    timeBase: j['timeBase'] as int?,
    timeIncrement: j['timeIncrement'] as int?,
    chess960Number: j['chess960Number'] as int?,
    opponentName: j['opponentName'] as String?,
    whiteName: j['whiteName'] as String?,
    blackName: j['blackName'] as String?,
    autoRotate: j['autoRotate'] == true,
    tableMode: j['tableMode'] == true,
    pieceFlip: j['pieceFlip'] == true,
    allowUndo: j['allowUndo'] != false,
    rated: j['rated'] != false,
    coach: j['coach'] as String?,
    coachElo: (j['coachElo'] as num?)?.toInt(),
    variant: j['variant'] as String?,
    mirror: j['mirror'] as String?,
  );
}

/// Eine laufende, noch nicht beendete Partie (zum Fortsetzen).
class SavedGame {
  SavedGame({
    required this.id,
    required this.settings,
    required this.startFen,
    required this.moves,
    required this.startedAt,
    required this.updatedAt,
    this.whiteMs,
    this.blackMs,
    this.playMs = 0,
  });

  final String id;
  final GameSettings settings;
  final String startFen;

  /// Bisher aktiv gespielte Zeit (ohne Pausen) in Millisekunden.
  final int playMs;

  /// Züge in Koordinaten-Schreibweise (z. B. "e2e4", "e7e8q").
  final List<String> moves;
  final DateTime startedAt;
  final DateTime updatedAt;

  /// Restzeiten der Uhr in Millisekunden (nur mit Uhr).
  final int? whiteMs;
  final int? blackMs;

  Map<String, Object?> toJson() => {
    'id': id,
    'settings': settings.toJson(),
    'startFen': startFen,
    'moves': moves,
    'startedAt': _iso(startedAt),
    'updatedAt': _iso(updatedAt),
    'whiteMs': whiteMs,
    'blackMs': blackMs,
    if (playMs > 0) 'playMs': playMs,
  };

  factory SavedGame.fromJson(Map<String, Object?> j) => SavedGame(
    id: j['id'] as String,
    settings: GameSettings.fromJson(
      (j['settings'] as Map).cast<String, Object?>(),
    ),
    startFen: j['startFen'] as String,
    moves: (j['moves'] as List).cast<String>(),
    startedAt: _time(j['startedAt']),
    updatedAt: _time(j['updatedAt']),
    whiteMs: j['whiteMs'] as int?,
    blackMs: j['blackMs'] as int?,
    playMs: j['playMs'] as int? ?? 0,
  );
}

/// Eine beendete Partie im Verlauf.
class GameRecord {
  GameRecord({
    required this.id,
    required this.settings,
    required this.startFen,
    required this.moves,
    required this.pgn,
    required this.result,
    required this.reason,
    required this.startedAt,
    required this.endedAt,
    required this.updatedAt,
    required this.ratingAfter,
    required this.xpAfter,
    this.ratingBefore,
    this.pointsDelta,
    this.bonus = 0,
    this.playMs,
  });

  final String id;
  final GameSettings settings;
  final String startFen;
  final List<String> moves;

  /// Aktiv gespielte Zeit in Millisekunden (ab 0.64; ältere Partien null).
  final int? playMs;

  /// Geschätzte Spielzeit: gemessene Zeit, sonst Start bis Ende, höchstens
  /// 45 Minuten (ältere Partien ohne Messung).
  int get playTimeMs {
    final p = playMs;
    if (p != null) return p;
    final d = endedAt.difference(startedAt).inMilliseconds;
    return d.clamp(0, 45 * 60 * 1000);
  }

  /// Gültige Partie (für Serien und Erfolge): mindestens ein Zug je Seite.
  bool get isValid => moves.length >= 2;

  /// Partie aus Sicht des Spielers gewonnen (nicht zu zweit).
  bool get isWin => playerScore == 1;

  /// Partie im Standardformat PGN (englische Notation), z. B. für Export.
  final String pgn;

  /// "1-0", "0-1" oder "1/2-1/2"
  final String result;

  /// Name von GameEndReason (checkmate, stalemate, timeout …).
  final String reason;
  final DateTime startedAt;
  final DateTime endedAt;
  final DateTime updatedAt;

  /// Spielstärke vor/nach der Partie (vorher nur bei Computerpartien).
  final int? ratingBefore;
  final int ratingAfter;

  /// Gesammelte Erfahrungspunkte nach dieser Partie (insgesamt).
  final int xpAfter;

  /// Änderung der ChessRegent-Wertung durch das Ergebnis (nur gegen den
  /// Computer, sonst null).
  final int? pointsDelta;

  /// Bonus für starke Züge (aus der Analyse, kommt nach der Partie dazu).
  final int bonus;

  /// Gesamte Änderung der Wertung durch diese Partie.
  int? get pointsChange => pointsDelta == null ? null : pointsDelta! + bonus;

  GameRecord withPoints({int? pointsDelta, int? bonus}) => GameRecord(
    id: id,
    settings: settings,
    startFen: startFen,
    moves: moves,
    pgn: pgn,
    result: result,
    reason: reason,
    startedAt: startedAt,
    endedAt: endedAt,
    updatedAt: updatedAt,
    ratingBefore: ratingBefore,
    ratingAfter: ratingAfter,
    xpAfter: xpAfter,
    pointsDelta: pointsDelta ?? this.pointsDelta,
    bonus: bonus ?? this.bonus,
    playMs: playMs,
  );

  GameMode get mode => settings.mode;

  /// Ergebnis aus Sicht des Spielers (nur gegen den Computer):
  /// 1 Sieg, 0.5 Remis, 0 Niederlage. Bei lokalen Partien null.
  double? get playerScore {
    if (mode == GameMode.local) return null;
    if (result == '1/2-1/2') return 0.5;
    final whiteWon = result == '1-0';
    return whiteWon == (settings.humanColor == PieceColor.white) ? 1 : 0;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'settings': settings.toJson(),
    'startFen': startFen,
    'moves': moves,
    'pgn': pgn,
    'result': result,
    'reason': reason,
    'startedAt': _iso(startedAt),
    'endedAt': _iso(endedAt),
    'updatedAt': _iso(updatedAt),
    'ratingBefore': ratingBefore,
    'ratingAfter': ratingAfter,
    'xpAfter': xpAfter,
    if (pointsDelta != null) 'pointsDelta': pointsDelta,
    if (bonus != 0) 'bonus': bonus,
    if (playMs != null) 'playMs': playMs,
  };

  factory GameRecord.fromJson(Map<String, Object?> j) => GameRecord(
    id: j['id'] as String,
    settings: GameSettings.fromJson(
      (j['settings'] as Map).cast<String, Object?>(),
    ),
    startFen: j['startFen'] as String,
    moves: (j['moves'] as List).cast<String>(),
    pgn: j['pgn'] as String,
    result: j['result'] as String,
    reason: j['reason'] as String,
    startedAt: _time(j['startedAt']),
    endedAt: _time(j['endedAt']),
    updatedAt: _time(j['updatedAt']),
    ratingBefore: j['ratingBefore'] as int?,
    ratingAfter: j['ratingAfter'] as int,
    xpAfter: j['xpAfter'] as int,
    pointsDelta: j['pointsDelta'] as int?,
    bonus: j['bonus'] as int? ?? 0,
    playMs: j['playMs'] as int?,
  );
}

/// Spielt Züge in Koordinaten-Schreibweise ab [startFen] nach.
/// Ungültige Züge beenden das Nachspielen (beschädigte Daten).
ChessGame replayGame(
  String startFen,
  List<String> moves, {
  bool chess960 = false,
  bool antichess = false,
}) {
  final game = ChessGame(ChessPosition.fromFen(startFen,
      chess960: chess960, antichess: antichess));
  for (final uci in moves) {
    if (uci.length < 4) break;
    final from = parseSquare(uci.substring(0, 2));
    final to = parseSquare(uci.substring(2, 4));
    final promo = uci.length > 4
        ? switch (uci[4]) {
            'q' => PieceType.queen,
            'r' => PieceType.rook,
            'b' => PieceType.bishop,
            'n' => PieceType.knight,
            'k' => PieceType.king,
            _ => null,
          }
        : null;
    if (game.play(from, to, promotion: promo) == null) break;
  }
  return game;
}
