/// Tiefere Coach-Analyse: Fehlerart erkennen, Stellungsdaten zählen und
/// nach der Partie einen ausführlichen Bericht erstellen.
///
/// Wichtig (Regel von M): Während der Partie wird der beste Zug nie
/// ungefragt verraten. Hier steht nur, WAS schiefging, nicht WIE es besser
/// geht. Im Bericht nach der Partie liegt der bessere Zug hinter einem Knopf.
library;

import 'dart:math';

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';
import '../engine/chess_engine.dart';
import 'coach_analyst.dart';

/// Art eines Fehlers – so konkret, dass man ihn wiedererkennt.
enum ErrorKind {
  allowsMate('Matt zugelassen', 'Allowed mate'),
  hangsMoved('Figur eingestellt', 'Hung a piece'),
  missedThreat('Drohung übersehen', 'Missed a threat'),
  dropsDefence('Deckung aufgegeben', 'Gave up a defence'),
  allowsFork('Gabel zugelassen', 'Allowed a fork'),
  missedMate('Matt verpasst', 'Missed a mate'),
  missedWin('Gewinn verpasst', 'Missed a win of material'),
  positional('Stellung verschlechtert', 'Weakened the position');

  const ErrorKind(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);

  /// Was dahinter steckt und wie man es beim nächsten Mal merkt.
  String get explain => switch (this) {
        allowsMate => tx('Nach deinem Zug kann ich dich mattsetzen. Schau nach jedem Zug zuerst auf deinen König: Welche Schachgebote habe ich?',
            'After your move I can checkmate you. After every move look at your king first: which checks do I have?'),
        hangsMoved => tx('Die Figur, die du gezogen hast, steht jetzt auf einem Feld, wo ich sie schlagen kann, ohne genug zu verlieren. Frag dich vor dem Loslassen: Wer greift dieses Feld an, wer deckt es?',
            'The piece you moved now stands where I can take it without losing enough back. Before letting go ask: who attacks this square, who defends it?'),
        missedThreat => tx('Eine deiner Figuren war schon vorher angegriffen, und du hast sie nicht gerettet. Schau dir nach jedem meiner Züge an: Was greife ich an?',
            'One of your pieces was already under attack and you did not save it. After each of my moves check: what am I attacking?'),
        dropsDefence => tx('Die gezogene Figur hat vorher eine andere gedeckt. Jetzt ist diese ungeschützt. Bevor du eine Figur wegziehst: Was hat sie bewacht?',
            'The piece you moved was defending another one, which is now unprotected. Before moving a piece away: what was it guarding?'),
        allowsFork => tx('Ich kann jetzt zwei deiner Figuren gleichzeitig angreifen. Achte auf Felder, von denen aus meine Springer oder meine Dame zwei Ziele treffen.',
            'I can now attack two of your pieces at once. Watch squares from which my knights or queen hit two targets.'),
        missedMate => tx('Du hattest ein Matt und hast es nicht gespielt. Prüfe immer zuerst alle Schachgebote.',
            'You had a mate and did not play it. Always check every check first.'),
        missedWin => tx('Du hättest Material gewinnen können. Suche nach ungedeckten Figuren und nach Schlagzügen.',
            'You could have won material. Look for undefended pieces and captures.'),
        positional => tx('Kein Material verloren, aber deine Stellung ist schlechter geworden – z. B. schwächere Figuren oder mehr Druck auf dich.',
            'No material lost, but your position got worse – for example weaker pieces or more pressure on you.'),
      };
}

/// Ermittelt die Fehlerart (nur für Ungenauigkeit und schlechter).
/// [dangerSquare] wird auf das Feld der Figur gesetzt, die in Gefahr ist.
({ErrorKind kind, int? square})? classifyError({
  required ChessPosition before,
  required ChessMove played,
  required EngineResult? best,
  required EngineResult? reply,
  required MoveQuality quality,
}) {
  if (quality.index < MoveQuality.inaccuracy.index) return null;
  final me = before.sideToMove;
  final after = before.after(played);
  if (reply != null && isMateScore(reply.score) && reply.score > 0) {
    return (kind: ErrorKind.allowsMate, square: after.kingSquare(me));
  }
  if (best != null && isMateScore(best.score) && best.score > 0) {
    return (kind: ErrorKind.missedMate, square: null);
  }
  if (reply != null && quality.index >= MoveQuality.mistake.index) {
    final cap = reply.move.captured;
    final to = reply.move.to;
    if (cap != null && pieceValue(cap.type) >= 1) {
      if (to == played.to) return (kind: ErrorKind.hangsMoved, square: to);
      final wasAttacked = before.isAttacked(to, me.opposite);
      final wasDefended = before.isAttacked(to, me);
      final nowDefended = after.isAttacked(to, me);
      if (wasDefended && !nowDefended) return (kind: ErrorKind.dropsDefence, square: to);
      if (wasAttacked) return (kind: ErrorKind.missedThreat, square: to);
      return (kind: ErrorKind.hangsMoved, square: to);
    }
    final f = moveFeatures(after, reply.move, me: true);
    if (f.any((x) => x.contains('Gabel') || x.contains('fork'))) {
      return (kind: ErrorKind.allowsFork, square: reply.move.to);
    }
  }
  if (best != null && best.move != played && best.move.captured != null &&
      pieceValue(best.move.captured!.type) >= 3 && played.captured == null) {
    return (kind: ErrorKind.missedWin, square: null);
  }
  return (kind: ErrorKind.positional, square: null);
}

/// Partie-Abschnitt.
enum GamePhase {
  opening('Eröffnung', 'Opening'),
  middlegame('Mittelspiel', 'Middlegame'),
  endgame('Endspiel', 'Endgame');

  const GamePhase(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

GamePhase phaseOf(ChessPosition p) {
  if (materialOf(p) <= 26) return GamePhase.endgame;
  if (p.fullmoveNumber <= 10) return GamePhase.opening;
  return GamePhase.middlegame;
}

/// Ein Wert in der Datenleiste des Coaches.
class StatChip {
  const StatChip(this.label, this.value, this.tone);
  final String label;
  final String value;
  final CoachTone tone;
}

int _materialAll(ChessPosition p, PieceColor c) {
  var m = 0;
  for (var s = 0; s < 64; s++) {
    final pc = p.pieceAt(s);
    if (pc != null && pc.color == c && pc.type != PieceType.king) m += pieceValue(pc.type);
  }
  return m;
}

String _signed(int v) => ltr(v > 0 ? '+$v' : '$v');

/// Zahlen zur Stellung aus Sicht von [me]: Material, Entwicklung, König,
/// ungedeckte Figuren, Beweglichkeit. Alles direkt vom Brett abgelesen.
List<StatChip> positionStats(ChessPosition p, PieceColor me) {
  final out = <StatChip>[];
  final mine = _materialAll(p, me), theirs = _materialAll(p, me.opposite);
  final d = mine - theirs;
  out.add(StatChip(tx('Material', 'Material'),
      d == 0 ? tx('gleich', 'equal') : '${_signed(d)} ${tx(d.abs() == 1 ? 'Bauer' : 'Bauern', d.abs() == 1 ? 'pawn' : 'pawns')}',
      d > 0 ? CoachTone.good : d < 0 ? CoachTone.bad : CoachTone.info));
  if (p.fullmoveNumber <= 15) {
    final home = me == PieceColor.white ? 0 : 7;
    var undeveloped = 0;
    for (var f = 0; f < 8; f++) {
      final pc = p.pieceAt(squareOf(f, home));
      if (pc != null && pc.color == me && (pc.type == PieceType.knight || pc.type == PieceType.bishop)) undeveloped++;
    }
    out.add(StatChip(tx('Entwickelt', 'Developed'), '${4 - undeveloped}/4',
        undeveloped <= 1 ? CoachTone.good : undeveloped >= 3 && p.fullmoveNumber >= 7 ? CoachTone.warn : CoachTone.info));
  }
  final k = p.kingSquare(me);
  if (k != null && materialOf(p) > 26) {
    final home = me == PieceColor.white ? 0 : 7;
    final f = fileOf(k);
    final safe = rankOf(k) == home && (f >= 6 || f <= 2);
    out.add(StatChip(tx('König', 'King'),
        safe ? tx('sicher', 'safe') : f >= 3 && f <= 4 ? tx('in der Mitte', 'in the centre') : tx('offen', 'exposed'),
        safe ? CoachTone.good : p.fullmoveNumber >= 10 ? CoachTone.warn : CoachTone.info));
  }
  final myLoose = loosePieces(p, me).where((l) => l.piece.type != PieceType.pawn).length;
  final theirLoose = loosePieces(p, me.opposite).where((l) => l.piece.type != PieceType.pawn).length;
  out.add(StatChip(tx('Bedroht', 'Hanging'), '$myLoose',
      myLoose == 0 ? CoachTone.good : CoachTone.bad));
  out.add(StatChip(tx('Ziele', 'Targets'), '$theirLoose',
      theirLoose > 0 ? CoachTone.good : CoachTone.info));
  final myMoves = _mobility(p, me), theirMoves = _mobility(p, me.opposite);
  if (myMoves != null && theirMoves != null) {
    out.add(StatChip(tx('Züge', 'Moves'), '$myMoves : $theirMoves',
        myMoves >= theirMoves ? CoachTone.good : CoachTone.info));
  }
  return out;
}

int? _mobility(ChessPosition p, PieceColor c) {
  if (p.sideToMove == c) return p.legalMoves.length;
  final parts = p.toFen().split(' ');
  if (parts.length < 4) return null;
  parts[1] = c == PieceColor.white ? 'w' : 'b';
  parts[3] = '-';
  try {
    final q = ChessPosition.fromFen(parts.join(' '));
    if (q.isInCheck(c.opposite)) return null;
    return q.legalMoves.length;
  } catch (_) {
    return null;
  }
}

/// Erklärung der Datenleiste (für „Was bedeuten die Zahlen?“).
String statsLegend() => tx(
    'Material: wie viele Bauern du mehr oder weniger hast (Springer und Läufer = 3, Turm = 5, Dame = 9). '
        'Entwickelt: wie viele Springer und Läufer schon mitspielen. König: ob er schon sicher steht. '
        'Bedroht: deine Figuren, die ich gerade gewinnen kann. Ziele: meine Figuren, die du angreifen kannst. '
        'Züge: wie viele Züge du hast und wie viele ich habe – mehr Züge heißt mehr Spielraum.',
    'Material: how many pawns you are up or down (knight and bishop = 3, rook = 5, queen = 9). '
        'Developed: how many knights and bishops are already in play. King: whether it is safe. '
        'Hanging: your pieces I can win right now. Targets: my pieces you can attack. '
        'Moves: how many moves you have and how many I have – more moves means more freedom.');

/// Ein bewerteter Zug in der laufenden Trainingspartie.
class MoveLog {
  const MoveLog({
    required this.moveNo,
    required this.played,
    required this.quality,
    required this.winBefore,
    required this.winAfter,
    required this.phase,
    this.kind,
    this.better,
    this.fen,
  });
  final int moveNo;
  final String played;
  final MoveQuality quality;
  final int winBefore;
  final int winAfter;
  final GamePhase phase;
  final ErrorKind? kind;
  final String? better;
  final String? fen;

  int get drop => max(0, winBefore - winAfter);

  /// Genauigkeit eines Zuges nach der verbreiteten Formel (0–100).
  double get accuracy => (103.1668 * exp(-0.04354 * drop) - 3.1669).clamp(0, 100).toDouble();
}

/// Sammelt die Züge der Trainingspartie für den Bericht.
class CoachGameLog {
  CoachGameLog._();
  static final Map<int, MoveLog> _moves = {};

  static void reset() => _moves.clear();

  static void add(MoveLog m) {
    _moves.removeWhere((k, _) => k >= m.moveNo);
    _moves[m.moveNo] = m;
  }

  static List<MoveLog> get moves => [for (final k in (_moves.keys.toList()..sort())) _moves[k]!];

  static CoachReport? report() => moves.isEmpty ? null : CoachReport.of(moves);
}

/// Ausführliche Auswertung einer Partie.
class CoachReport {
  CoachReport._(this.moves);
  factory CoachReport.of(List<MoveLog> m) => CoachReport._(List.unmodifiable(m));

  final List<MoveLog> moves;

  int count(MoveQuality q) => moves.where((m) => m.quality == q).length;
  int get good => moves.where((m) => m.quality.index <= MoveQuality.good.index).length;

  double _acc(Iterable<MoveLog> l) {
    if (l.isEmpty) return 0;
    // Harmonischer Einschlag: grobe Fehler zählen stärker als im reinen Schnitt.
    final mean = l.map((m) => m.accuracy).reduce((a, b) => a + b) / l.length;
    final harm = l.length / l.map((m) => 1 / max(1.0, m.accuracy)).reduce((a, b) => a + b);
    return (mean + harm) / 2;
  }

  int get accuracy => _acc(moves).round();

  /// Genauigkeit je Partieabschnitt (nur Abschnitte mit Zügen).
  Map<GamePhase, int> get phaseAccuracy => {
        for (final ph in GamePhase.values)
          if (moves.any((m) => m.phase == ph)) ph: _acc(moves.where((m) => m.phase == ph)).round(),
      };

  Map<GamePhase, int> get phaseErrors => {
        for (final ph in GamePhase.values)
          if (moves.any((m) => m.phase == ph))
            ph: moves.where((m) => m.phase == ph && m.quality.index >= MoveQuality.mistake.index).length,
      };

  /// Fehlerarten, häufigste zuerst.
  List<MapEntry<ErrorKind, int>> get kinds {
    final c = <ErrorKind, int>{};
    for (final m in moves) {
      if (m.kind != null && m.quality.index >= MoveQuality.inaccuracy.index) c[m.kind!] = (c[m.kind!] ?? 0) + 1;
    }
    return c.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Die (bis zu drei) Züge, die am meisten Gewinnchance gekostet haben.
  List<MoveLog> get keyMoments =>
      (moves.where((m) => m.drop >= 8).toList()..sort((a, b) => b.drop.compareTo(a.drop))).take(3).toList()
        ..sort((a, b) => a.moveNo.compareTo(b.moveNo));

  int get bestStreak {
    var best = 0, cur = 0;
    for (final m in moves) {
      cur = m.quality.index <= MoveQuality.good.index ? cur + 1 : 0;
      best = max(best, cur);
    }
    return best;
  }

  /// Gewinnchance nach jedem Zug (für die Kurve).
  List<int> get curve => [if (moves.isNotEmpty) moves.first.winBefore, for (final m in moves) m.winAfter];

  /// Der Zug, ab dem die Partie gekippt ist (Gewinnchance fiel unter 50 %
  /// und kam nicht mehr zurück) – oder null.
  MoveLog? get turningPoint {
    for (var i = 0; i < moves.length; i++) {
      final m = moves[i];
      if (m.winBefore >= 45 && m.winAfter < 40 && moves.skip(i).every((x) => x.winAfter < 50)) return m;
    }
    return null;
  }

  /// Bester Abschnitt / schwächster Abschnitt in Worten.
  String verdict() {
    final pa = phaseAccuracy;
    final parts = <String>[];
    final a = accuracy;
    parts.add(a >= 85
        ? tx('Sehr genau gespielt!', 'Very accurate play!')
        : a >= 70
            ? tx('Ordentlich gespielt, mit ein paar Lücken.', 'Decent play with a few gaps.')
            : a >= 50
                ? tx('Gute Ansätze, aber zu viele teure Fehler.', 'Good ideas, but too many costly mistakes.')
                : tx('Schwierige Partie – genau daraus lernst du am meisten.', 'A tough game – exactly the kind you learn most from.'));
    if (pa.length >= 2) {
      final sorted = pa.entries.toList()..sort((x, y) => y.value.compareTo(x.value));
      parts.add(tx('Am stärksten warst du in: ${sorted.first.key.label} (${sorted.first.value} %). '
              'Am meisten Luft nach oben: ${sorted.last.key.label} (${sorted.last.value} %).',
          'You were strongest in: ${sorted.first.key.label} (${sorted.first.value}%). '
              'Most room to improve: ${sorted.last.key.label} (${sorted.last.value}%).'));
    }
    final k = kinds;
    if (k.isNotEmpty) {
      parts.add(tx('Häufigste Fehlerart: ${k.first.key.label} (${k.first.value}×).',
          'Most common error: ${k.first.key.label} (${k.first.value}×).'));
    }
    return parts.join(' ');
  }

  /// Ein konkreter Trainingsauftrag für die nächste Partie.
  String nextGoal() {
    final k = kinds;
    if (k.isEmpty) {
      return tx('Ziel für die nächste Partie: wieder ohne groben Fehler bleiben und eine Taktik selbst finden.',
          'Goal for the next game: stay blunder-free again and find a tactic yourself.');
    }
    return switch (k.first.key) {
      ErrorKind.hangsMoved || ErrorKind.missedThreat || ErrorKind.dropsDefence => tx(
          'Ziel für die nächste Partie: Vor jedem Zug 3 Sekunden „Sicherheits-Check“ – Was greift er an? Ist meine Figur auf dem neuen Feld gedeckt?',
          'Goal for the next game: before every move take 3 seconds for a safety check – what is attacked? Is my piece defended on its new square?'),
      ErrorKind.allowsMate => tx('Ziel für die nächste Partie: Nach jedem meiner Züge zuerst deinen König anschauen.',
          'Goal for the next game: after each of my moves look at your king first.'),
      ErrorKind.allowsFork => tx('Ziel für die nächste Partie: Achte auf meine Springer – welche zwei Figuren könnten sie gleichzeitig treffen?',
          'Goal for the next game: watch my knights – which two pieces could they hit at once?'),
      ErrorKind.missedMate || ErrorKind.missedWin => tx('Ziel für die nächste Partie: Vor jedem Zug kurz alle Schachgebote und Schlagzüge prüfen.',
          'Goal for the next game: before every move check all checks and captures.'),
      ErrorKind.positional => tx('Ziel für die nächste Partie: Bringe jede Figur auf ein aktives Feld, bevor du angreifst.',
          'Goal for the next game: put every piece on an active square before you attack.'),
    };
  }

  /// Kurzform zum Speichern im Lernverlauf.
  Map<String, dynamic> toSummary(DateTime when) => {
        'd': when.toIso8601String().substring(0, 10),
        'a': accuracy,
        'n': moves.length,
        'b': count(MoveQuality.blunder),
        'm': count(MoveQuality.mistake),
        'i': count(MoveQuality.inaccuracy),
        'k': {for (final e in kinds) e.key.name: e.value},
      };
}
