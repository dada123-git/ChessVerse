/// Auswertung einer Partie: Bewertung je Stellung, Einstufung je Zug,
/// Genauigkeit je Spieler und kurze Erklärungen in einfacher Sprache.
///
/// Gespeichert werden nur die Rohdaten der Engine ([PositionEval]); alles
/// andere wird daraus jederzeit gleich berechnet.
library;

import 'dart:math';

import '../board/chess_position.dart';
import '../../core/l10n/strings.dart';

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
  best('Bester Zug', 'Best move', '★'),
  good('Gut', 'Good', '✓'),
  inaccuracy('Ungenau', 'Inaccuracy', '?!'),
  mistake('Fehler', 'Mistake', '?'),
  blunder('Patzer', 'Blunder', '??');

  const MoveClass(this._de, this._en, this.symbol);
  final String _de;
  final String _en;
  final String symbol;
  String get label => tx(_de, _en);

  bool get isError => index >= MoveClass.inaccuracy.index;
}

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
}

class GameAnalysis {
  GameAnalysis._(this.game, this.evals, this.moves);

  final ChessGame game;

  /// Eine Bewertung je Stellung (Startstellung + nach jedem Zug).
  final List<PositionEval> evals;
  final List<MoveAnalysis> moves;

  PlayerSummary summary(PieceColor c) =>
      PlayerSummary(c, moves.where((m) => m.mover == c).toList());

  /// Erzeugt die Auswertung aus den Rohdaten der Engine.
  factory GameAnalysis.fromEvals(ChessGame game, List<PositionEval> evals) {
    final positions = game.positions;
    final played = game.moves;
    assert(evals.length == positions.length);
    final result = <MoveAnalysis>[];
    for (var i = 0; i < played.length && i + 1 < evals.length; i++) {
      result.add(
        _analyseMove(
          i,
          positions[i],
          positions[i + 1],
          played[i],
          evals[i],
          evals[i + 1],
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
    PositionEval e1,
  ) {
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

    final cls = isBest || drop < 1
        ? MoveClass.best
        : drop < 5
        ? MoveClass.good
        : drop < 10
        ? MoveClass.inaccuracy
        : drop < 15
        ? MoveClass.mistake
        : MoveClass.blunder;

    final bestSan = best == null ? null : san(before.copy().notation(best));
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
          : tx('Bester Zug.', 'Best move.');
    } else if (cls == MoveClass.good) {
      text = tx('Guter Zug. Etwas genauer war $bestSan.',
          'Good move. $bestSan was slightly more precise.');
    } else if (mateForMover != null &&
        mateForMover * sign > 0 &&
        (mateAfter == null || mateAfter * sign < 0)) {
      kind = MistakeKind.missedMate;
      text = tx('Hier gab es ein Matt in ${mateForMover.abs()}: $bestSan.',
          'There was a mate in ${mateForMover.abs()}: $bestSan.');
    } else if (mateAfter != null && mateAfter * sign < 0) {
      kind = MistakeKind.allowsMate;
      final n = mateAfter.abs();
      text = tx(
          'Danach kann $opponent in $n ${n == 1 ? 'Zug' : 'Zügen'} '
              'mattsetzen. Besser war $bestSan.',
          'Now $opponent can mate in $n. $bestSan was better.');
    } else if (replyVictim != null &&
        replyVictim.color == mover &&
        _pieceValue[replyVictim.type]! >= 1 &&
        cls.index >= MoveClass.mistake.index) {
      kind = MistakeKind.hangsPiece;
      text = tx(
          'Danach kann $opponent ${_piece(replyVictim.type)} '
              'auf ${squareName(reply!.to)} schlagen. Besser war $bestSan.',
          'Now $opponent can take ${_piece(replyVictim.type)} '
              'on ${squareName(reply.to)}. $bestSan was better.');
    } else if (best != null &&
        before.pieceAt(best.to) != null &&
        before.pieceAt(best.to)!.color != mover &&
        played.move.to != best.to) {
      kind = MistakeKind.missedCapture;
      final victim = before.pieceAt(best.to)!;
      text = tx(
          'Verpasst: Mit $bestSan war ${_piece(victim.type)} '
              'auf ${squareName(best.to)} zu gewinnen.',
          'Missed: $bestSan would have won ${_piece(victim.type)} '
              'on ${squareName(best.to)}.');
    } else {
      kind = MistakeKind.positional;
      text = tx(
          'Die Stellung wird schlechter '
              '(${formatEval(e0.scoreWhite)} → ${formatEval(e1.scoreWhite)}). '
              'Besser war $bestSan.',
          'The position gets worse '
              '(${formatEval(e0.scoreWhite)} → ${formatEval(e1.scoreWhite)}). '
              '$bestSan was better.');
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
