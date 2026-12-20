/// Computergegner für Räuberschach (Antichess).
///
/// Eigene, einfache Suche direkt auf [ChessPosition]: Alpha-Beta mit
/// Iterative Deepening und Zeitlimit. Weil Schlagen Pflicht ist, werden
/// erzwungene Schlagfolgen am Ende weitergerechnet (sonst übersieht er,
/// dass ein Schlagzug eine Kette von Pflicht-Schlägen auslöst).
///
/// Bewertung: Wer weniger Figuren hat, steht besser. Wer am Zug ist und
/// nicht mehr ziehen kann (keine Figuren oder blockiert), hat gewonnen.
library;

import 'dart:async';
import 'dart:math';

import '../board/chess_position.dart';
import 'chess_engine.dart';

class AntichessEngine {
  AntichessEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const int winScore = 30000;
  static const int _inf = 32000;

  /// Höchstens so lange rechnet er pro Zug (auch auf hohen Stufen),
  /// damit niemand lange warten muss.
  static const int maxThinkMs = 4000;

  late Stopwatch _clock;
  late int _deadlineMs;
  int _nodes = 0;
  bool Function() _isCancelled = _never;
  final Set<String> _seen = {};

  static bool _never() => false;

  Future<EngineResult?> findMove(
    ChessPosition position,
    EngineLevel level, {
    List<ChessPosition> history = const [],
    ThinkTime thinkTime = ThinkTime.normal,
    int? maxTimeMs,
    bool Function()? isCancelled,
  }) async {
    final legal = position.legalMoves;
    if (legal.isEmpty) return null;
    _isCancelled = isCancelled ?? _never;
    _nodes = 0;
    _clock = Stopwatch()..start();
    _deadlineMs = min((level.timeMs * thinkTime.factor).round(), maxThinkMs);
    if (maxTimeMs != null && maxTimeMs < _deadlineMs) {
      _deadlineMs = max(50, maxTimeMs);
    }
    _seen
      ..clear()
      ..addAll([
        for (final p in history)
          if (!identical(p, position) && p.antichess) _key(p),
      ]);

    // Nur ein Zug möglich (häufig wegen Schlagpflicht): sofort ziehen.
    if (legal.length == 1) {
      return EngineResult(legal.first, evaluate(position), 0, 1);
    }

    final slip = level.randomMoveChance > 0 &&
        _random.nextDouble() < level.randomMoveChance;
    final noise = {
      for (final m in legal)
        m: level.noise == 0
            ? 0
            : _random.nextInt(2 * level.noise + 1) - level.noise,
    };

    var rootMoves = List.of(legal)..shuffle(_random);
    ChessMove? best;
    var bestScore = 0;
    var bestDepth = 0;
    var lastScores = <ChessMove, int>{};
    final maxDepth = level.maxDepth.clamp(1, 12);

    for (var depth = 1; depth <= maxDepth; depth++) {
      ChessMove? depthBest;
      var alpha = -_inf;
      final scores = <ChessMove, int>{};
      var timedOut = false;
      for (var i = 0; i < rootMoves.length; i++) {
        final m = rootMoves[i];
        final int score;
        try {
          score = -_search(position.after(m), depth - 1, -_inf, -alpha, 1) +
              noise[m]!;
        } on _Timeout {
          timedOut = true;
          break;
        }
        scores[m] = score;
        if (score > alpha) {
          alpha = score;
          depthBest = m;
        }
        // Oberfläche kurz atmen lassen
        await Future<void>.delayed(Duration.zero);
        if (_isCancelled()) return null;
        if (depth > 1 && _clock.elapsedMilliseconds > _deadlineMs) {
          timedOut = true;
          break;
        }
      }
      if (_isCancelled()) return null;
      if (timedOut) {
        // Angefangene Tiefe nur übernehmen, wenn der bisher beste Zug
        // schon neu berechnet wurde.
        if (depthBest != null && (best == null || scores.containsKey(best))) {
          best = depthBest;
          bestScore = alpha;
          bestDepth = depth;
        }
        break;
      }
      depthBest ??= rootMoves.first;
      best = depthBest;
      bestScore = alpha;
      bestDepth = depth;
      lastScores = scores;
      rootMoves = [depthBest, ...rootMoves.where((m) => m != depthBest)];
      if (alpha.abs() > winScore - 1000) break; // Sieg/Niederlage sicher
      if (_clock.elapsedMilliseconds > _deadlineMs * 0.55) break;
    }

    var chosen = best ?? rootMoves.first;
    if (slip && lastScores.isNotEmpty) {
      final ok = [
        for (final e in lastScores.entries)
          if (e.key != chosen && e.value >= bestScore - kSlipMargin) e.key
      ];
      if (ok.isNotEmpty) chosen = ok[_random.nextInt(ok.length)];
    }
    return EngineResult(chosen, bestScore, bestDepth, _nodes);
  }

  static String _key(ChessPosition p) => p.repetitionKey;

  int _search(ChessPosition pos, int depth, int alpha, int beta, int ply) {
    _nodes++;
    if ((_nodes & 1023) == 0 && _clock.elapsedMilliseconds > _deadlineMs * 1.25) {
      throw _Timeout();
    }
    final moves = pos.legalMoves;
    // Wer nicht mehr ziehen kann, gewinnt (früher gewinnen ist besser).
    if (moves.isEmpty) return winScore - ply;
    if (pos.halfmoveClock >= 100) return 0;

    if (depth <= 0) {
      // Erzwungene Schlagfolgen zu Ende rechnen, sonst Stellung bewerten.
      if (!pos.mustCapture || depth < -8) return evaluate(pos);
    }

    final key = _key(pos);
    if (_seen.contains(key)) return 0; // Wiederholung = Remis
    _seen.add(key);
    var best = -_inf;
    try {
      for (final m in _ordered(pos, moves)) {
        final score = -_search(pos.after(m), depth - 1, -beta, -alpha, ply + 1);
        if (score > best) best = score;
        if (score > alpha) alpha = score;
        if (alpha >= beta) break;
      }
    } finally {
      _seen.remove(key);
    }
    return best;
  }

  /// Einfache Zugsortierung: zuerst Züge, nach denen der Gegner schlagen
  /// muss (das ist im Räuberschach meist gut), dann der Rest.
  static List<ChessMove> _ordered(ChessPosition pos, List<ChessMove> moves) {
    if (moves.length < 2) return moves;
    final forcing = <ChessMove>[], rest = <ChessMove>[];
    for (final m in moves) {
      (pos.after(m).mustCapture ? forcing : rest).add(m);
    }
    return [...forcing, ...rest];
  }

  /// Bewertung aus Sicht der Seite am Zug (Hundertstel).
  static int evaluate(ChessPosition pos) {
    final me = pos.sideToMove;
    final mine = pos.pieceCount(me);
    final theirs = pos.pieceCount(me.opposite);
    if (mine == 0) return winScore;
    var score = 100 * (theirs - mine);
    // Viele eigene Zugmöglichkeiten helfen, Schlagpflichten auszuweichen.
    score += 2 * min(pos.legalMoves.length, 20);
    return score;
  }
}

class _Timeout implements Exception {}
