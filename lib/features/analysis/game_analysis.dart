/// Auswertung einer Partie: Bewertung je Stellung, Einstufung je Zug,
/// Genauigkeit je Spieler und kurze Erklärungen in einfacher Sprache.
///
/// Gespeichert werden nur die Rohdaten der Engine ([PositionEval]); alles
/// andere wird daraus jederzeit gleich berechnet.
library;

import 'dart:math';

import '../board/chess_position.dart';
import '../../core/l10n/strings.dart';
import '../library/library_content.dart';
import '../puzzles/motifs.dart';
import 'pgn_import.dart';

/// Ergebnis der Engine für eine Stellung.
class PositionEval {
  const PositionEval(this.scoreWhite, this.bestUci, {this.depth = 0});

  /// Bewertung aus Sicht von Weiß in Hundertstel-Bauern.
  /// Matt: ±(30000 − Halbzüge bis Matt).
  final int scoreWhite;

  /// Bester Zug (Koordinaten, z. B. "g1f3"); null, wenn es keinen Zug gibt.
  final String? bestUci;
  final int depth;

  List<Object?> toJson() => [scoreWhite, bestUci, depth];

  factory PositionEval.fromJson(List<Object?> j) => PositionEval(
    j[0] as int,
    j[1] as String?,
    depth: j.length > 2 ? j[2] as int : 0,
  );
}

const int kMateScore = 30000;
const int _mateBound = kMateScore - 1000;

bool isMateScore(int s) => s.abs() > _mateBound;

/// Matt in wie vielen Zügen (positiv: Weiß setzt matt).
int? mateIn(int scoreWhite) {
  if (!isMateScore(scoreWhite)) return null;
  final plies = kMateScore - scoreWhite.abs();
  final moves = (plies + 1) ~/ 2;
  return scoreWhite > 0 ? moves : -moves;
}

/// Gewinnchance für Weiß in Prozent (0–100), wie bei Lichess.
double winPercent(int scoreWhite) {
  if (isMateScore(scoreWhite)) return scoreWhite > 0 ? 100 : 0;
  final cp = scoreWhite.clamp(-1500, 1500);
  return 50 + 50 * (2 / (1 + exp(-0.00368208 * cp)) - 1);
}

/// Bewertung als Text aus Sicht von Weiß, z. B. "+1,2", "−0,4", "#3", "−#2".
String formatEval(int scoreWhite) {
  final m = mateIn(scoreWhite);
  if (m != null) return m > 0 ? '#$m' : '−#${-m}';
  final dec = isEnglish ? '.' : ',';
  final v = (scoreWhite / 100).abs().toStringAsFixed(1).replaceAll('.', dec);
  if (scoreWhite.abs() < 5) return '0${dec}0';
  return scoreWhite > 0 ? '+$v' : '−$v';
}

enum MoveClass {
  brilliant('Glanzzug', 'Masterstroke', '!!'),
  great('Starker Zug', 'Strong move', '!'),
  best('Bester Zug', 'Top move', ''),
  excellent('Sehr guter Zug', 'Very good move', ''),
  good('Guter Zug', 'Solid move', ''),
  book('Theoriezug', 'Theory move', ''),
  inaccuracy('Ungenauigkeit', 'Inaccuracy', '?!'),
  mistake('Fehler', 'Mistake', '?'),
  miss('Verpasste Chance', 'Missed chance', '(?)'),
  blunder('Grober Fehler', 'Blunder', '??');

  const MoveClass(this._de, this._en, this.symbol);
  final String _de;
  final String _en;
  final String symbol;
  String get label => tx(_de, _en);

  bool get isError => index >= MoveClass.inaccuracy.index;

  /// Bester oder noch besser (zählt für den Bonus).
  bool get isTop => index <= MoveClass.best.index;

  /// Kurze Erklärung der Einstufung.
  String get meaning => switch (this) {
        brilliant => tx('Ein starkes Opfer, das sich lohnt.', 'A strong sacrifice that pays off.'),
        great => tx('Der einzige gute Zug in einer kritischen Lage.',
            'The only good move in a critical moment.'),
        best => tx('Der Zug, den auch der Computer wählt.', 'The move the computer chooses too.'),
        excellent => tx('Fast so gut wie der beste Zug.', 'Almost as good as the best move.'),
        good => tx('Ein ordentlicher Zug, es gab etwas Besseres.',
            'A decent move, there was something better.'),
        book => tx('Ein bekannter Eröffnungszug.', 'A known opening move.'),
        inaccuracy => tx('Kleiner Nachteil, nicht schlimm.', 'Small disadvantage, not serious.'),
        mistake => tx('Spürbarer Nachteil.', 'A clear disadvantage.'),
        miss => tx('Hier war ein großer Gewinn möglich.', 'A big gain was possible here.'),
        blunder => tx('Ein Zug, der viel kostet.', 'A move that costs a lot.'),
      };
}

const _pieceNameDe = {
  PieceType.pawn: 'Bauer',
  PieceType.knight: 'Springer',
  PieceType.bishop: 'Läufer',
  PieceType.rook: 'Turm',
  PieceType.queen: 'Dame',
  PieceType.king: 'König',
};
const _pieceNameEn = {
  PieceType.pawn: 'Pawn',
  PieceType.knight: 'Knight',
  PieceType.bishop: 'Bishop',
  PieceType.rook: 'Rook',
  PieceType.queen: 'Queen',
  PieceType.king: 'King',
};

/// Zug in einfachen Worten, Notation in Klammern,
/// z. B. „Springer schlägt auf f7 (Sxf7)“.
String plainMove(ChessPosition before, ChessMove m, [String? sanText]) {
  final piece = before.pieceAt(m.from);
  final n = sanText ?? san(before.copy().notation(m));
  if (piece == null) return n;
  final name = tx(_pieceNameDe[piece.type]!, _pieceNameEn[piece.type]!);
  final to = squareName(m.to);
  final String text;
  if (m.isCastling) {
    text = m.castleKingSide ? tx('Kurze Rochade', 'Castles short') : tx('Lange Rochade', 'Castles long');
  } else if (m.captured != null || m.isEnPassant) {
    text = tx('$name schlägt auf $to', '$name takes on $to');
  } else {
    text = tx('$name nach $to', '$name to $to');
  }
  final promo = m.promotion == null
      ? ''
      : tx(' und wird ${_pieceNameDe[m.promotion]!}', ' and becomes a ${_pieceNameEn[m.promotion]!.toLowerCase()}');
  return '$text$promo ($n)';
}

/// Taktische Motive in einfacher Sprache.
String motifText(String motif) => switch (motif) {
      'fork' => tx('Gabel: Eine Figur greift zwei Ziele gleichzeitig an.',
          'Fork: one piece attacks two targets at once.'),
      'pin' => tx('Fesselung: Die angegriffene Figur darf nicht weg, sonst fällt etwas Wertvolleres dahinter.',
          'Pin: the attacked piece cannot move, or something more valuable behind it falls.'),
      'skewer' => tx('Spieß: Die wertvolle Figur muss weg, dahinter fällt eine andere.',
          'Skewer: the valuable piece must move, and the one behind it falls.'),
      'discoveredAttack' => tx('Abzugsangriff: Eine Figur zieht weg und öffnet die Linie einer anderen.',
          'Discovered attack: one piece moves away and opens the line of another.'),
      'doubleCheck' => tx('Doppelschach: Zwei Figuren geben gleichzeitig Schach – nur der König kann ziehen.',
          'Double check: two pieces give check at once – only the king can move.'),
      'backRankMate' => tx('Grundreihenmatt: Der König steckt hinter den eigenen Bauern fest.',
          'Back-rank mate: the king is stuck behind its own pawns.'),
      'smotheredMate' => tx('Ersticktes Matt: Der König ist von eigenen Figuren eingesperrt.',
          'Smothered mate: the king is boxed in by its own pieces.'),
      _ => '',
    };

Set<String>? _bookCache;

/// Bekannte Eröffnungszüge aus der Bibliothek (UCI-Folgen ab Grundstellung).
Set<String> get _book => _bookCache ??= () {
      final out = <String>{};
      for (final o in openings) {
        try {
          final g = importGame(o.moves).game;
          final ucis = <String>[];
          for (final m in g.moves) {
            ucis.add(m.move.uci);
            out.add(ucis.join(' '));
          }
        } catch (_) {}
      }
      return out;
    }();

/// Ist [ucis] (ab Grundstellung) eine bekannte Eröffnungsfolge?
bool isBookLine(List<String> ucis) => _book.contains(ucis.join(' '));

/// Art des Fehlers (für Erklärung und Statistik).
enum MistakeKind {
  none('—', '—'),
  missedMate('Matt übersehen', 'Missed mate'),
  allowsMate('Matt zugelassen', 'Allowed mate'),
  hangsPiece('Figur eingestellt', 'Hung a piece'),
  missedCapture('Schlagchance verpasst', 'Missed a capture'),
  positional('Stellung verschlechtert', 'Weakened position');

  const MistakeKind(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

const _pieceAccusativeDe = {
  PieceType.pawn: 'den Bauern',
  PieceType.knight: 'den Springer',
  PieceType.bishop: 'den Läufer',
  PieceType.rook: 'den Turm',
  PieceType.queen: 'die Dame',
  PieceType.king: 'den König',
};

const _pieceEn = {
  PieceType.pawn: 'the pawn',
  PieceType.knight: 'the knight',
  PieceType.bishop: 'the bishop',
  PieceType.rook: 'the rook',
  PieceType.queen: 'the queen',
  PieceType.king: 'the king',
};

String _piece(PieceType t) => tx(_pieceAccusativeDe[t]!, _pieceEn[t]!);

const _pieceValue = {
  PieceType.pawn: 1,
  PieceType.knight: 3,
  PieceType.bishop: 3,
  PieceType.rook: 5,
  PieceType.queen: 9,
  PieceType.king: 0,
};

/// Auswertung eines einzelnen Zuges.
class MoveAnalysis {
  MoveAnalysis({
    required this.ply,
    required this.mover,
    required this.played,
    required this.playedSan,
    required this.best,
    required this.bestSan,
    required this.evalBefore,
    required this.evalAfter,
    required this.winDrop,
    required this.accuracy,
    required this.moveClass,
    required this.kind,
    required this.explanation,
  });

  /// Halbzug-Index (0 = erster Zug der Partie).
  final int ply;
  final PieceColor mover;
  final ChessMove played;
  final String playedSan;
  final ChessMove? best;
  final String? bestSan;

  /// Bewertungen (Sicht Weiß) vor und nach dem Zug.
  final int evalBefore;
  final int evalAfter;

  /// Verlust an Gewinnchance für den Ziehenden in Prozentpunkten.
  final double winDrop;

  /// Genauigkeit dieses Zuges 0–100.
  final double accuracy;
  final MoveClass moveClass;
  final MistakeKind kind;
  final String explanation;
}

/// Zusammenfassung je Spieler.
class PlayerSummary {
  PlayerSummary(this.color, this.moves);

  final PieceColor color;
  final List<MoveAnalysis> moves;

  /// Durchschnittliche Genauigkeit in Prozent (0–100).
  double get accuracy => moves.isEmpty
      ? 100
      : moves.map((m) => m.accuracy).reduce((a, b) => a + b) / moves.length;

  int count(MoveClass c) => moves.where((m) => m.moveClass == c).length;

  /// Eigene Fehler (Ungenauigkeit bis grober Fehler).
  List<MoveAnalysis> get errors => [for (final m in moves) if (m.moveClass.isError) m];

  int get missedMates => moves.where((m) => m.kind == MistakeKind.missedMate).length;
  int get missedMaterial => moves.where((m) => m.kind == MistakeKind.missedCapture).length;
  int get hungPieces => moves.where((m) => m.kind == MistakeKind.hangsPiece).length;

  /// Persönliche Zusammenfassung in einfachen Worten.
  String get personalSummary {
    if (moves.isEmpty) return '';
    final acc = accuracy.round();
    final top = moves.where((m) => m.moveClass.isTop).length;
    final big = count(MoveClass.blunder) + count(MoveClass.mistake);
    final parts = <String>[
      acc >= 90
          ? tx('Sehr stark gespielt: $acc % Genauigkeit.', 'Very strong play: $acc % accuracy.')
          : acc >= 75
              ? tx('Solide Partie mit $acc % Genauigkeit.', 'A solid game with $acc % accuracy.')
              : tx('$acc % Genauigkeit – hier steckt noch viel drin.',
                  '$acc % accuracy – there is a lot of room to grow.'),
      tx('$top ${top == 1 ? 'Zug war' : 'Züge waren'} so gut wie der Computer.',
          '$top ${top == 1 ? 'move was' : 'moves were'} as good as the computer.'),
      if (big > 0)
        tx('$big ${big == 1 ? 'Zug hat' : 'Züge haben'} viel gekostet.',
            '$big ${big == 1 ? 'move' : 'moves'} cost a lot.'),
      if (missedMates > 0)
        tx('Du hast $missedMates× ein Matt übersehen.', 'You missed a mate $missedMates×.'),
      if (hungPieces > 0)
        tx('$hungPieces× stand danach eine Figur ungeschützt.', '$hungPieces× a piece was left hanging.'),
      if (missedMaterial > 0)
        tx('$missedMaterial× war Material zu gewinnen.', '$missedMaterial× material was there to win.'),
      if (hungPieces > 0)
        tx('Tipp: Frag dich vor jedem Zug: „Was greift mein Gegner danach an?“',
            'Tip: before each move ask: "What does my opponent attack after this?"')
      else if (missedMates + missedMaterial > 0)
        tx('Tipp: Suche zuerst nach Schachs, Schlagzügen und Drohungen.',
            'Tip: look for checks, captures and threats first.')
      else if (big == 0)
        tx('Weiter so – probier als Nächstes eine höhere Stufe.', 'Keep it up – try a higher level next.'),
    ];
    return parts.join(' ');
  }
}

class GameAnalysis {
  GameAnalysis._(this.game, this.evals, this.moves);

  final ChessGame game;

  /// Eine Bewertung je Stellung (Startstellung + nach jedem Zug).
  final List<PositionEval> evals;
  final List<MoveAnalysis> moves;

  PlayerSummary summary(PieceColor c) =>
      PlayerSummary(c, moves.where((m) => m.mover == c).toList());

  /// Schlüsselmomente: die Züge mit den größten Ausschlägen (max. [n]).
  List<MoveAnalysis> keyMoments({int n = 4}) {
    final list = [
      for (final m in moves)
        if (m.moveClass.isError || m.moveClass == MoveClass.brilliant || m.moveClass == MoveClass.great) m
    ]..sort((a, b) => b.winDrop.compareTo(a.winDrop));
    final top = list.take(n).toList()..sort((a, b) => a.ply.compareTo(b.ply));
    return top;
  }

  /// Erzeugt die Auswertung aus den Rohdaten der Engine.
  factory GameAnalysis.fromEvals(ChessGame game, List<PositionEval> evals) {
    final positions = game.positions;
    final played = game.moves;
    assert(evals.length == positions.length);
    final result = <MoveAnalysis>[];
    final standardStart = positions.first.toFen() == ChessPosition.initial().toFen();
    final ucis = <String>[];
    var inBook = standardStart;
    for (var i = 0; i < played.length && i + 1 < evals.length; i++) {
      ucis.add(played[i].move.uci);
      inBook = inBook && isBookLine(ucis);
      result.add(
        _analyseMove(
          i,
          positions[i],
          positions[i + 1],
          played[i],
          evals[i],
          evals[i + 1],
          book: inBook,
          prevDrop: i == 0 ? 0 : result[i - 1].winDrop,
        ),
      );
    }
    return GameAnalysis._(game, evals, result);
  }

  static ChessMove? _fromUci(ChessPosition p, String? uci) {
    if (uci == null) return null;
    for (final m in p.legalMoves) {
      if (m.uci == uci) return m;
    }
    return null;
  }

  static MoveAnalysis _analyseMove(
    int ply,
    ChessPosition before,
    ChessPosition after,
    PlayedMove played,
    PositionEval e0,
    PositionEval e1, {
    bool book = false,
    double prevDrop = 0,
  }) {
    final mover = before.sideToMove;
    final sign = mover == PieceColor.white ? 1 : -1;
    final best = _fromUci(before, e0.bestUci);
    final isBest = best != null && best.uci == played.move.uci;

    // Gewinnchance aus Sicht des Ziehenden vor/nach dem Zug.
    double win(int s) =>
        mover == PieceColor.white ? winPercent(s) : 100 - winPercent(s);
    // Ist der gespielte Zug der beste, zählt er nie als Fehler.
    final drop = isBest
        ? 0.0
        : max(0.0, win(e0.scoreWhite) - win(e1.scoreWhite));
    final accuracy = (103.1668 * exp(-0.04354 * drop) - 3.1669)
        .clamp(0.0, 100.0)
        .toDouble();

    final winBefore = win(e0.scoreWhite);
    final winAfter = win(e1.scoreWhite);
    var cls = isBest || drop < 1
        ? MoveClass.best
        : drop < 2.5
        ? MoveClass.excellent
        : drop < 5
        ? MoveClass.good
        : drop < 10
        ? MoveClass.inaccuracy
        : drop < 15
        ? MoveClass.mistake
        : MoveClass.blunder;
    if (cls == MoveClass.best) {
      // Brillant: echtes Opfer (Figur steht danach angegriffen und ist mehr
      // wert als das Geschlagene), Stellung bleibt gut.
      final moved = before.pieceAt(played.move.from);
      final gained = played.move.captured == null ? 0 : _pieceValue[played.move.captured!.type]!;
      final value = moved == null ? 0 : _pieceValue[moved.type]!;
      final afterPos = after;
      final attacked = moved != null &&
          moved.type != PieceType.pawn &&
          moved.type != PieceType.king &&
          afterPos.legalMoves.any((r) => r.to == played.move.to) &&
          value - gained >= 2;
      if (attacked && winAfter >= 50 && winBefore < 97 && !afterPos.isCheckmate) {
        cls = MoveClass.brilliant;
      } else if (prevDrop >= 10 && winBefore - 50 >= 0 && winBefore < 90) {
        // Den Fehler des Gegners sofort bestraft: einziger starker Zug.
        cls = MoveClass.great;
      }
    }
    if (book && !cls.isError) cls = MoveClass.book;

    final bestSan = best == null ? null : san(before.copy().notation(best));
    final bestPlain = best == null ? '' : plainMove(before, best, bestSan);
    final motifs = best == null ? const <String>[] : motifsOfMove(before, best);
    final playedMotifs = motifsOfMove(before, played.move);
    final opponent = mover.opposite.label;
    var kind = MistakeKind.none;
    String text;

    final mateForMover = mateIn(e0.scoreWhite);
    final mateAfter = mateIn(e1.scoreWhite);
    final reply = _fromUci(after, e1.bestUci);
    final replyVictim = reply == null ? null : after.pieceAt(reply.to);

    if (after.isCheckmate) {
      text = tx('Schachmatt!', 'Checkmate!');
    } else if (cls == MoveClass.best) {
      text = mateForMover != null && mateForMover * sign > 0
          ? tx('Stark! Dieser Zug führt zum Matt in ${mateForMover.abs()}.',
              'Strong! This move leads to mate in ${mateForMover.abs()}.')
          : playedMotifs.isNotEmpty
              ? tx('Bester Zug. ', 'Best move. ') + motifText(playedMotifs.first)
              : tx('Bester Zug.', 'Best move.');
    } else if (cls == MoveClass.good) {
      text = tx('Guter Zug. Etwas genauer war: $bestPlain.',
          'Good move. Slightly more precise was: $bestPlain.');
    } else if (mateForMover != null &&
        mateForMover * sign > 0 &&
        (mateAfter == null || mateAfter * sign < 0)) {
      kind = MistakeKind.missedMate;
      text = tx('Hier gab es ein Matt in ${mateForMover.abs()}: $bestPlain.',
          'There was a mate in ${mateForMover.abs()}: $bestPlain.');
    } else if (mateAfter != null && mateAfter * sign < 0) {
      kind = MistakeKind.allowsMate;
      final n = mateAfter.abs();
      text = tx(
          'Danach kann $opponent in $n ${n == 1 ? 'Zug' : 'Zügen'} '
              'mattsetzen. Besser war: $bestPlain.',
          'Now $opponent can mate in $n. Better was: $bestPlain.');
    } else if (replyVictim != null &&
        replyVictim.color == mover &&
        _pieceValue[replyVictim.type]! >= 1 &&
        cls.index >= MoveClass.mistake.index) {
      kind = MistakeKind.hangsPiece;
      text = tx(
          'Danach kann $opponent ${_piece(replyVictim.type)} '
              'auf ${squareName(reply!.to)} schlagen. Besser war: $bestPlain.',
          'Now $opponent can take ${_piece(replyVictim.type)} '
              'on ${squareName(reply.to)}. Better was: $bestPlain.');
    } else if (best != null &&
        before.pieceAt(best.to) != null &&
        before.pieceAt(best.to)!.color != mover &&
        played.move.to != best.to) {
      kind = MistakeKind.missedCapture;
      final victim = before.pieceAt(best.to)!;
      text = tx(
          'Verpasst: $bestPlain hätte ${_piece(victim.type)} '
              'auf ${squareName(best.to)} gewonnen.',
          'Missed: $bestPlain would have won ${_piece(victim.type)} '
              'on ${squareName(best.to)}.');
    } else {
      kind = MistakeKind.positional;
      text = tx(
          'Die Stellung wird schlechter '
              '(${formatEval(e0.scoreWhite)} → ${formatEval(e1.scoreWhite)}). '
              'Besser war: $bestPlain.',
          'The position gets worse '
              '(${formatEval(e0.scoreWhite)} → ${formatEval(e1.scoreWhite)}). '
              'Better was: $bestPlain.');
    }
    // Verpasste Chance: großer Gewinn war möglich, die Stellung bleibt aber ok.
    if ((kind == MistakeKind.missedMate || kind == MistakeKind.missedCapture) &&
        cls.index >= MoveClass.mistake.index &&
        winAfter >= 40) {
      cls = MoveClass.miss;
    }
    if (cls.isError && motifs.isNotEmpty) {
      final t = motifText(motifs.first);
      if (t.isNotEmpty) text = '$text ${tx('Idee', 'Idea')} – $t';
    }
    if (cls == MoveClass.book) {
      text = tx('Bekannter Eröffnungszug.', 'Known opening move.');
    } else if (cls == MoveClass.brilliant) {
      text = tx('Glanzzug! Ein mutiges Opfer, das sich lohnt.', 'Masterstroke! A bold sacrifice that pays off.');
    } else if (cls == MoveClass.great) {
      text = tx('Starker Zug! ${mover.label} bestraft den Fehler der Gegenseite sofort.',
          'Great! ${mover.label} punishes the opponent\'s mistake right away.');
    }

    return MoveAnalysis(
      ply: ply,
      mover: mover,
      played: played.move,
      playedSan: played.notation,
      best: best,
      bestSan: bestSan,
      evalBefore: e0.scoreWhite,
      evalAfter: e1.scoreWhite,
      winDrop: drop,
      accuracy: accuracy,
      moveClass: cls,
      kind: kind,
      explanation: text,
    );
  }
}
