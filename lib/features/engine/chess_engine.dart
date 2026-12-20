/// Eigene Schach-Engine von ChessRegent (keine Fremd-Engine, kein Stockfish).
///
/// Suche: Principal-Variation-Search (Alpha-Beta) mit Iterative Deepening
/// und Zeitlimit, Transpositionstabelle (Zobrist), Nullzug-Pruning,
/// Late-Move-Reductions, Schach-Verlängerung, Ruhesuche, Zugsortierung
/// (Tabellenzug, MVV-LVA, Killer- und History-Heuristik), Wiederholung = Remis.
/// Bewertung: Material, Positionstabellen (Mittel-/Endspiel überblendet),
/// Läuferpaar, Bauernstruktur (Doppel-, isolierte und Freibauern),
/// Türme auf offenen Linien, Mobilität, Königssicherheit (Bauernschild).
///
/// Die Suche gibt nach jedem Zug an der Wurzel die Kontrolle kurz an die
/// Oberfläche zurück. So bleibt die App auch im Browser bedienbar, wo es
/// keine echten Hintergrund-Threads (Isolates) gibt.
library;

import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import '../board/chess_position.dart';
import 'antichess_engine.dart';
import 'search_board.dart';
import '../../core/l10n/strings.dart';

/// Eine Schwierigkeitsstufe des Computergegners.
/// Ein „Ausrutscher“ verliert aus Sicht der Stufe höchstens so viel
/// (Hundertstel-Bauern).
const kSlipMargin = 250;

class EngineLevel {
  const EngineLevel({
    required this.number,
    required String name,
    required this.nameEn,
    this.title = '',
    this.titleEn = '',
    required String description,
    required this.descriptionEn,
    required this.maxDepth,
    required this.timeMs,
    required this.noise,
    required this.randomMoveChance,
    this.quiescence = true,
  })  : nameDe = name,
        descriptionDe = description;

  final int number;
  final String nameDe;
  final String nameEn;
  final String descriptionDe;
  final String descriptionEn;

  /// Charakter des Gegners (z. B. „Der Draufgänger“).
  final String title;
  final String titleEn;
  String get persona => tx(title, titleEn);

  /// Name und Beschreibung in der eingestellten Sprache.
  String get name => tx(nameDe, nameEn);
  String get description => tx(descriptionDe, descriptionEn);

  /// Maximale Suchtiefe in Halbzügen.
  final int maxDepth;

  /// Bedenkzeit pro Zug in Millisekunden (Obergrenze, bei „Normal“).
  final int timeMs;

  /// Zufälliger Fehler in der Bewertung (Hundertstel-Bauern).
  final int noise;

  /// Wahrscheinlichkeit für einen komplett zufälligen Zug.
  final double randomMoveChance;

  /// Schlagabfolgen zu Ende rechnen (sonst übersieht er einfache Rückschläge).
  final bool quiescence;

  static const List<EngineLevel> all = [
    EngineLevel(
      number: 1,
      name: '300 Elo · Royal Holz',
      nameEn: '300 Elo · Royal Wood',
      description: 'Übersieht noch viel und probiert gern aus. Ideal für die ersten Partien.',
      descriptionEn: 'Still misses a lot and likes to experiment. Ideal for your first games.',
      maxDepth: 1,
      timeMs: 200,
      noise: 300,
      randomMoveChance: 0.45,
      quiescence: false,
    ),
    EngineLevel(
      number: 2,
      name: '600 Elo · Royal Eisen',
      nameEn: '600 Elo · Royal Iron',
      description: 'Greift gern an, lässt aber öfter Figuren stehen.',
      descriptionEn: 'Likes to attack but often leaves pieces hanging.',
      maxDepth: 2,
      timeMs: 300,
      noise: 120,
      randomMoveChance: 0.20,
    ),
    EngineLevel(
      number: 3,
      name: '900 Elo · Royal Copper',
      nameEn: '900 Elo · Royal Copper',
      description: 'Schlägt jede ungedeckte Figur, denkt 3 Halbzüge voraus.',
      descriptionEn: 'Grabs every loose piece, thinks 3 plies ahead.',
      maxDepth: 3,
      timeMs: 500,
      noise: 70,
      randomMoveChance: 0.10,
    ),
    EngineLevel(
      number: 4,
      name: '1200 Elo · Royal Bronze',
      nameEn: '1200 Elo · Royal Bronze',
      description: 'Spielt ruhig und sicher, rechnet 3 Halbzüge voraus.',
      descriptionEn: 'Plays calm and safe, calculates 3 plies ahead.',
      maxDepth: 3,
      timeMs: 1000,
      noise: 25,
      randomMoveChance: 0.0,
    ),
    EngineLevel(
      number: 5,
      name: '1450 Elo · Royal Silver',
      nameEn: '1450 Elo · Royal Silver',
      description: 'Baut die Stellung geduldig auf und patzt kaum.',
      descriptionEn: 'Builds the position patiently and rarely blunders.',
      maxDepth: 5,
      timeMs: 1800,
      noise: 8,
      randomMoveChance: 0.0,
    ),
    EngineLevel(
      number: 6,
      name: '1550 Elo · Royal Gold',
      nameEn: '1550 Elo · Royal Gold',
      description: 'Sucht den Königsangriff und rechnet 6 Halbzüge tief.',
      descriptionEn: 'Hunts the king and calculates 6 plies deep.',
      maxDepth: 6,
      timeMs: 3000,
      noise: 0,
      randomMoveChance: 0.0,
    ),
    EngineLevel(
      number: 7,
      name: '1750 Elo · Royal Platinum',
      nameEn: '1750 Elo · Royal Platinum',
      description: 'Findet Kombinationen bis 8 Halbzüge tief.',
      descriptionEn: 'Finds combinations up to 8 plies deep.',
      maxDepth: 8,
      timeMs: 4000,
      noise: 0,
      randomMoveChance: 0.0,
    ),
    EngineLevel(
      number: 8,
      name: '1850 Elo · Royal Emerald',
      nameEn: '1850 Elo · Royal Emerald',
      description: 'Volle Rechentiefe, bis zu 6 Sekunden je Zug.',
      descriptionEn: 'Full depth, up to 6 seconds per move.',
      maxDepth: 64,
      timeMs: 6000,
      noise: 0,
      randomMoveChance: 0.0,
    ),
    EngineLevel(
      number: 9,
      name: '1950 Elo · Royal Diamond',
      nameEn: '1950 Elo · Royal Diamond',
      description: 'Volle Stärke ohne Gnade, bis zu 12 Sekunden je Zug.',
      descriptionEn: 'Full strength, no mercy, up to 12 seconds per move.',
      maxDepth: 64,
      timeMs: 12000,
      noise: 0,
      randomMoveChance: 0.0,
    ),
  ];
}

/// Wählbare Bedenkzeit (Faktor auf die Zeit der Stufe).
enum ThinkTime {
  short('Kurz', 'Short', 0.5),
  normal('Normal', 'Normal', 1),
  long('Lang', 'Long', 2.5);

  const ThinkTime(this._de, this._en, this.factor);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
  final double factor;
}

/// Ergebnis einer Suche.
class EngineResult {
  const EngineResult(this.move, this.score, this.depth, this.nodes);

  final ChessMove move;

  /// Bewertung aus Sicht der ziehenden Seite (Hundertstel-Bauern).
  final int score;
  final int depth;
  final int nodes;
}

class _Timeout implements Exception {}

class ChessEngine {
  ChessEngine({Random? random}) : _random = random ?? Random();

  final Random _random;
  AntichessEngine? _antichess;

  static const int mateScore = 30000;
  static const int _inf = 32000;
  static const int _mateBound = mateScore - 1000;

  // Transpositionstabelle (2^19 Einträge, ca. 8 MB)
  static const int _ttBits = 19;
  static const int _ttMask = (1 << _ttBits) - 1;
  final Int32List _ttKey = Int32List(1 << _ttBits);
  final Int32List _ttMove = Int32List(1 << _ttBits);
  final Int32List _ttScore = Int32List(1 << _ttBits);
  final Int8List _ttDepth = Int8List(1 << _ttBits);
  final Int8List _ttFlag = Int8List(1 << _ttBits); // 1 exakt, 2 ≥, 3 ≤

  final Int32List _killers = Int32List((maxPly + 8) * 2);
  final Int32List _history = Int32List(2 * 64 * 64);
  final Int32List _scoreBuf = Int32List(256 * (maxPly + 8));

  // Zugfolge, die gerade auf dem Brett liegt (für Abbruch mitten in der Suche).
  final List<int> _line = List.filled(1024, 0);
  final List<bool> _lineNull = List.filled(1024, false);

  late SearchBoard _b;
  late Stopwatch _clock;
  late int _deadlineMs;
  late bool _useQuiescence;
  int _nodes = 0;
  bool Function() _isCancelled = _never;

  static bool _never() => false;

  /// Sucht einen Zug. [history] = bisherige Stellungen der Partie (für die
  /// Erkennung von Wiederholungen). Gibt null zurück, wenn es keinen Zug gibt
  /// oder abgebrochen wurde.
  Future<EngineResult?> findMove(
    ChessPosition position,
    EngineLevel level, {
    List<ChessPosition> history = const [],
    ThinkTime thinkTime = ThinkTime.normal,
    int? maxTimeMs,
    bool Function()? isCancelled,
  }) async {
    // Räuberschach hat eigene Regeln und Ziele: eigene Suche.
    if (position.antichess) {
      return (_antichess ??= AntichessEngine(random: _random)).findMove(
          position, level,
          history: history,
          thinkTime: thinkTime,
          maxTimeMs: maxTimeMs,
          isCancelled: isCancelled);
    }
    final legal = position.legalMoves;
    if (legal.isEmpty) return null;
    _isCancelled = isCancelled ?? _never;

    // „Ausrutscher“: statt eines völlig zufälligen Zuges wählt die Stufe
    // einen der Züge, die ihr selbst noch vernünftig erscheinen. So spielt
    // sie gleichmäßig schwächer, ohne zwischen perfekt und absurd zu springen.
    final slip = level.randomMoveChance > 0 &&
        _random.nextDouble() < level.randomMoveChance;

    _b = SearchBoard.fromPosition(position);
    for (final p in history) {
      if (identical(p, position) || _b.histLen > 900) continue;
      final hb = SearchBoard.fromPosition(p);
      _b.histLo[_b.histLen] = hb.keyLo;
      _b.histHi[_b.histLen] = hb.keyHi;
      _b.histLen++;
    }
    _clock = Stopwatch()..start();
    _deadlineMs = (level.timeMs * thinkTime.factor).round();
    // Mit Schachuhr: nie mehr Zeit nehmen, als die Uhr hergibt.
    if (maxTimeMs != null && maxTimeMs < _deadlineMs) {
      _deadlineMs = max(50, maxTimeMs);
    }
    _useQuiescence = level.quiescence;
    _nodes = 0;
    _killers.fillRange(0, _killers.length, 0);
    for (var i = 0; i < _history.length; i++) {
      _history[i] >>= 3;
    }

    // Wurzelzüge (nur legale)
    final end = _b.generate(0);
    var rootMoves = <int>[];
    for (var i = 0; i < end; i++) {
      final m = _b.moveBuf[i];
      if (_b.make(m)) {
        _b.unmake(m);
        rootMoves.add(m);
      }
    }
    final noise = {
      for (final m in rootMoves)
        m: level.noise == 0
            ? 0
            : _random.nextInt(2 * level.noise + 1) - level.noise,
    };
    rootMoves = _sortedRoot(rootMoves);

    int? best;
    var bestScore = 0;
    var bestDepth = 0;
    var lastScores = <int, int>{};

    for (var depth = 1; depth <= level.maxDepth; depth++) {
      int? depthBest;
      var alpha = -_inf;
      final scores = <int, int>{};
      var previousBestDone = false;
      try {
        for (var i = 0; i < rootMoves.length; i++) {
          final m = rootMoves[i];
          _make(m);
          int score;
          if (level.noise > 0 || i == 0) {
            score =
                -_search(depth - 1, -_inf, -(alpha - 2 * level.noise), 1, true);
          } else {
            score = -_search(depth - 1, -alpha - 1, -alpha, 1, true);
            if (score > alpha) {
              score = -_search(depth - 1, -_inf, -alpha, 1, true);
            }
          }
          _b.unmake(m);
          score += noise[m]!;
          scores[m] = score;
          if (score > alpha) {
            alpha = score;
            depthBest = m;
          }
          if (i == 0) previousBestDone = true;
          // Oberfläche kurz atmen lassen
          await Future<void>.delayed(Duration.zero);
          if (_isCancelled()) return null;
          if (depth > 1 && _clock.elapsedMilliseconds > _deadlineMs) {
            throw _Timeout();
          }
        }
      } on _Timeout {
        // Unterbrochen: Brett zurücksetzen und das Ergebnis der letzten
        // vollständigen Tiefe nehmen. Wurde der bisher beste Zug schon neu
        // berechnet, gilt der neue beste Zug dieser Tiefe.
        while (_b.ply > 0) {
          final i = _b.ply - 1;
          if (_lineNull[i]) {
            _b.unmakeNull();
          } else {
            _b.unmake(_line[i]);
          }
        }
        if (depthBest != null && (best == null || previousBestDone)) {
          best = depthBest;
          bestScore = alpha;
          bestDepth = depth;
        }
        best ??= rootMoves.first;
        break;
      }
      if (_isCancelled()) return null;
      depthBest ??= rootMoves.first;
      best = depthBest;
      bestScore = alpha;
      bestDepth = depth;
      lastScores = scores;
      rootMoves = [depthBest, ...rootMoves.where((m) => m != depthBest)];
      if (alpha.abs() > _mateBound) break; // Matt gefunden
      if (_clock.elapsedMilliseconds > _deadlineMs * 0.55) break;
    }

    var chosen = best!;
    if (slip && lastScores.isNotEmpty) {
      final ok = [
        for (final e in lastScores.entries)
          if (e.key != chosen && e.value >= bestScore - kSlipMargin) e.key
      ];
      if (ok.isNotEmpty) chosen = ok[_random.nextInt(ok.length)];
    }
    final move = moveFlags(chosen) & flagCastle != 0
        ? legal.firstWhere((m) =>
            m.isCastling && m.castleKingSide == ((moveTo(chosen) & 7) == 6))
        : legal.firstWhere((m) =>
            m.from == moveFrom(chosen) &&
            m.to == moveTo(chosen) &&
            _promoCode(m.promotion) == movePromo(chosen));
    return EngineResult(move, bestScore, bestDepth, _nodes);
  }

  static int _promoCode(PieceType? t) => switch (t) {
        PieceType.knight => knight,
        PieceType.bishop => bishop,
        PieceType.rook => rook,
        PieceType.queen => queen,
        _ => 0,
      };

  List<int> _sortedRoot(List<int> moves) {
    final idx = _b.keyLo & _ttMask;
    final ttMove = _ttKey[idx] == _b.keyHi ? _ttMove[idx] : 0;
    int rank(int m) {
      if (m == ttMove) return 1 << 24;
      final cap = _b.capturedBy(m);
      return cap == 0 ? 0 : 1000 + _value[pieceType(cap)];
    }

    return [...moves]..sort((a, b) => rank(b) - rank(a));
  }

  bool _make(int m) {
    final i = _b.ply;
    if (!_b.make(m)) return false;
    _line[i] = m;
    _lineNull[i] = false;
    return true;
  }

  int _search(int depth, int alpha, int beta, int ply, bool allowNull) {
    _nodes++;
    if ((_nodes & 2047) == 0 &&
        (_clock.elapsedMilliseconds > _deadlineMs || _isCancelled())) {
      throw _Timeout();
    }
    final b = _b;
    final pvNode = beta - alpha > 1;

    if (b.halfmove >= 100 || b.isRepetition()) return 0;
    if (ply >= maxPly) return _evaluate(b);

    // Matt-Distanz: bessere Matts als schon gefundene gibt es hier nicht.
    if (alpha < -mateScore + ply) alpha = -mateScore + ply;
    if (beta > mateScore - ply - 1) beta = mateScore - ply - 1;
    if (alpha >= beta) return alpha;

    final inCheck = b.inCheck();
    if (inCheck) depth++; // Schach-Verlängerung
    if (depth <= 0) {
      return _useQuiescence ? _quiesce(alpha, beta, ply, 0) : _evaluate(b);
    }

    // Transpositionstabelle
    final idx = b.keyLo & _ttMask;
    var ttMove = 0;
    if (_ttKey[idx] == b.keyHi && _ttFlag[idx] != 0) {
      ttMove = _ttMove[idx];
      if (!pvNode && _ttDepth[idx] >= depth) {
        var s = _ttScore[idx];
        if (s > _mateBound) s -= ply;
        if (s < -_mateBound) s += ply;
        final f = _ttFlag[idx];
        if (f == 1 || (f == 2 && s >= beta) || (f == 3 && s <= alpha)) {
          return s;
        }
      }
    }

    if (!pvNode && !inCheck) {
      final staticEval = _evaluate(b);
      // Deutlich über beta -> abschneiden (Reverse Futility).
      if (depth <= 3 && staticEval - 120 * depth >= beta) return staticEval;
      // Nullzug: selbst mit einem Zug weniger noch über beta?
      if (allowNull &&
          depth >= 3 &&
          staticEval >= beta &&
          b.hasPieces(b.side)) {
        final r = depth >= 6 ? 3 : 2;
        _lineNull[b.ply] = true;
        b.makeNull();
        final s = -_search(depth - 1 - r, -beta, -beta + 1, ply + 1, false);
        b.unmakeNull();
        if (s >= beta) return beta;
      }
    }

    final start = ply * 256;
    final end = b.generate(start);
    _scoreMoves(start, end, ttMove, ply);

    final alphaOrig = alpha;
    var bestMove = 0;
    var bestScore = -_inf;
    var legal = 0;

    for (var i = start; i < end; i++) {
      final m = _pickNext(i, end);
      final quiet = b.capturedBy(m) == 0 && movePromo(m) == 0;
      if (!_make(m)) continue;
      legal++;

      int score;
      if (legal == 1) {
        score = -_search(depth - 1, -beta, -alpha, ply + 1, true);
      } else {
        // Späte, ruhige Züge erst flacher prüfen (LMR).
        var reduction = 0;
        if (depth >= 3 && legal > 3 && quiet && !inCheck) {
          reduction = legal > 10 ? 2 : 1;
          if (pvNode) reduction--;
        }
        score =
            -_search(depth - 1 - reduction, -alpha - 1, -alpha, ply + 1, true);
        if (score > alpha && reduction > 0) {
          score = -_search(depth - 1, -alpha - 1, -alpha, ply + 1, true);
        }
        if (score > alpha && score < beta) {
          score = -_search(depth - 1, -beta, -alpha, ply + 1, true);
        }
      }
      b.unmake(m);

      if (score > bestScore) {
        bestScore = score;
        bestMove = m;
      }
      if (score > alpha) {
        alpha = score;
        if (alpha >= beta) {
          if (quiet) {
            final k = ply * 2;
            if (_killers[k] != m) {
              _killers[k + 1] = _killers[k];
              _killers[k] = m;
            }
            _history[(b.side * 64 + moveFrom(m)) * 64 + moveTo(m)] +=
                depth * depth;
          }
          break;
        }
      }
    }

    if (legal == 0) return inCheck ? -mateScore + ply : 0;

    var stored = bestScore;
    if (stored > _mateBound) stored += ply;
    if (stored < -_mateBound) stored -= ply;
    _ttKey[idx] = b.keyHi;
    _ttMove[idx] = bestMove;
    _ttScore[idx] = stored;
    _ttDepth[idx] = depth;
    _ttFlag[idx] = bestScore >= beta
        ? 2
        : bestScore > alphaOrig
            ? 1
            : 3;
    return bestScore;
  }

  int _quiesce(int alpha, int beta, int ply, int qDepth) {
    _nodes++;
    if ((_nodes & 2047) == 0 && _clock.elapsedMilliseconds > _deadlineMs) {
      throw _Timeout();
    }
    final b = _b;
    final standPat = _evaluate(b);
    if (standPat >= beta) return standPat;
    if (standPat > alpha) alpha = standPat;
    if (qDepth > 10 || ply >= maxPly) return alpha;

    final start = ply * 256;
    final end = b.generate(start, capturesOnly: true);
    _scoreMoves(start, end, 0, ply);
    for (var i = start; i < end; i++) {
      final m = _pickNext(i, end);
      // Delta-Pruning: selbst der Gewinn der Figur reicht nicht.
      if (movePromo(m) == 0 &&
          standPat + _value[pieceType(b.capturedBy(m))] + 200 < alpha) {
        continue;
      }
      if (!_make(m)) continue;
      final score = -_quiesce(-beta, -alpha, ply + 1, qDepth + 1);
      b.unmake(m);
      if (score >= beta) return score;
      if (score > alpha) alpha = score;
    }
    return alpha;
  }

  void _scoreMoves(int start, int end, int ttMove, int ply) {
    final b = _b;
    final k = ply * 2;
    for (var i = start; i < end; i++) {
      final m = b.moveBuf[i];
      int s;
      if (m == ttMove) {
        s = 1 << 30;
      } else {
        final cap = b.capturedBy(m);
        if (cap != 0 || movePromo(m) != 0) {
          s = (1 << 28) +
              _value[pieceType(cap)] * 10 -
              _value[pieceType(b.board[moveFrom(m)])] ~/ 10 +
              (movePromo(m) == queen ? 9000 : 0);
        } else if (m == _killers[k]) {
          s = (1 << 27) + 2;
        } else if (m == _killers[k + 1]) {
          s = (1 << 27) + 1;
        } else {
          s = min(
              _history[(b.side * 64 + moveFrom(m)) * 64 + moveTo(m)], 1 << 26);
        }
      }
      _scoreBuf[i] = s;
    }
  }

  /// Sucht den am besten bewerteten Zug ab [i] und tauscht ihn nach vorn.
  int _pickNext(int i, int end) {
    final buf = _b.moveBuf;
    var best = i;
    for (var j = i + 1; j < end; j++) {
      if (_scoreBuf[j] > _scoreBuf[best]) best = j;
    }
    if (best != i) {
      final m = buf[i];
      buf[i] = buf[best];
      buf[best] = m;
      final s = _scoreBuf[i];
      _scoreBuf[i] = _scoreBuf[best];
      _scoreBuf[best] = s;
    }
    return buf[i];
  }

  // ---------------------------------------------------------------------------
  // Bewertung
  // ---------------------------------------------------------------------------

  static const List<int> _value = [0, 100, 320, 330, 500, 900, 0];

  /// Statische Bewertung einer Stellung (für Tests und Anzeige),
  /// aus Sicht der Seite, die am Zug ist.
  static int evaluate(ChessPosition pos) =>
      _evaluate(SearchBoard.fromPosition(pos));

  static final Int8List _pawnFiles = Int8List(16);
  static final Int8List _pawnMinRank = Int8List(16);
  static final Int8List _pawnMaxRank = Int8List(16);

  static int _evaluate(SearchBoard b) {
    final board = b.board;
    var mg = 0, eg = 0, phase = 0;
    var bishopsW = 0, bishopsB = 0, piecesW = 0, piecesB = 0;
    var heavy = false;

    // Bauern-Übersicht pro Farbe und Linie
    for (var i = 0; i < 16; i++) {
      _pawnFiles[i] = 0;
      _pawnMinRank[i] = 8;
      _pawnMaxRank[i] = -1;
    }
    var pawns = 0;
    for (var sq = 0; sq < 64; sq++) {
      final p = board[sq];
      if (p != 0 && pieceType(p) == pawn) {
        final i = pieceColor(p) * 8 + (sq & 7);
        final r = sq >> 3;
        _pawnFiles[i]++;
        pawns++;
        if (r < _pawnMinRank[i]) _pawnMinRank[i] = r;
        if (r > _pawnMaxRank[i]) _pawnMaxRank[i] = r;
      }
    }

    for (var sq = 0; sq < 64; sq++) {
      final p = board[sq];
      if (p == 0) continue;
      final t = pieceType(p);
      final c = pieceColor(p);
      final sign = c == white ? 1 : -1;
      final f = sq & 7, r = sq >> 3;
      final idx = c == white ? (7 - r) * 8 + f : r * 8 + f;
      switch (t) {
        case pawn:
          mg += sign * (100 + _pawnMg[idx]);
          eg += sign * (120 + _pawnEg[idx]);
          final left = f > 0 ? _pawnFiles[c * 8 + f - 1] : 0;
          final right = f < 7 ? _pawnFiles[c * 8 + f + 1] : 0;
          if (left == 0 && right == 0) {
            // isolierter Bauer
            mg -= sign * 12;
            eg -= sign * 18;
          }
          final o = (c ^ 1) * 8;
          var passed = true;
          for (var ff = max(0, f - 1); ff <= min(7, f + 1); ff++) {
            if (c == white
                ? _pawnMaxRank[o + ff] > r
                : _pawnMinRank[o + ff] < r) {
              passed = false;
              break;
            }
          }
          if (passed) {
            final rel = c == white ? r : 7 - r;
            mg += sign * _passedMg[rel];
            eg += sign * _passedEg[rel];
          }
        case knight:
          if (c == white) {
            piecesW++;
          } else {
            piecesB++;
          }
          phase += 1;
          var mob = 0;
          for (final to in tables.knight[sq]) {
            final q = board[to];
            if (q == 0 || pieceColor(q) != c) mob++;
          }
          mg += sign * (320 + _knightT[idx] + 4 * (mob - 4));
          eg += sign * (300 + _knightT[idx] + 4 * (mob - 4));
        case bishop:
          if (c == white) {
            piecesW++;
            bishopsW++;
          } else {
            piecesB++;
            bishopsB++;
          }
          phase += 1;
          final mob = _slideMobility(board, sq, c, 4, 8);
          mg += sign * (330 + _bishopT[idx] + 5 * (mob - 6));
          eg += sign * (330 + _bishopT[idx] + 5 * (mob - 6));
        case rook:
          heavy = true;
          phase += 2;
          final mob = _slideMobility(board, sq, c, 0, 4);
          var bonus = 0;
          if (_pawnFiles[c * 8 + f] == 0) {
            bonus = _pawnFiles[(c ^ 1) * 8 + f] == 0 ? 25 : 12;
          }
          mg += sign * (500 + _rookT[idx] + bonus + 2 * (mob - 7));
          eg += sign * (520 + bonus + 4 * (mob - 7));
        case queen:
          heavy = true;
          phase += 4;
          final mob = _slideMobility(board, sq, c, 0, 8);
          mg += sign * (900 + _queenT[idx] + (mob - 13));
          eg += sign * (930 + _queenT[idx] + 2 * (mob - 13));
        case king:
          mg += sign * (_kingMid[idx] + _kingShield(board, sq, c));
          eg += sign * _kingEnd[idx];
      }
    }

    // Doppelbauern
    for (var i = 0; i < 16; i++) {
      if (_pawnFiles[i] > 1) {
        final sign = i < 8 ? 1 : -1;
        mg -= sign * 12 * (_pawnFiles[i] - 1);
        eg -= sign * 25 * (_pawnFiles[i] - 1);
      }
    }
    // Läuferpaar
    if (bishopsW >= 2) {
      mg += 30;
      eg += 50;
    }
    if (bishopsB >= 2) {
      mg -= 30;
      eg -= 50;
    }

    if (phase > 24) phase = 24;
    var score = (mg * phase + eg * (24 - phase)) ~/ 24;

    // Ohne Bauern, Türme, Damen und mit höchstens einer Leichtfigur je Seite
    // kann keiner gewinnen.
    if (pawns == 0 && !heavy && piecesW <= 1 && piecesB <= 1) score = 0;

    score += b.side == white ? 10 : -10; // Tempo der ziehenden Seite
    return b.side == white ? score : -score;
  }

  static int _slideMobility(Int8List board, int sq, int c, int d0, int d1) {
    var mob = 0;
    for (var d = d0; d < d1; d++) {
      for (final to in tables.rays[d][sq]) {
        final q = board[to];
        if (q == 0) {
          mob++;
        } else {
          if (pieceColor(q) != c) mob++;
          break;
        }
      }
    }
    return mob;
  }

  /// Bauernschild vor dem König (wirkt nur im Mittelspiel).
  static int _kingShield(Int8List board, int sq, int c) {
    final f = sq & 7, r = sq >> 3;
    final home = c == white ? r <= 1 : r >= 6;
    if (!home) return -20;
    final dir = c == white ? 1 : -1;
    final own = makePiece(pawn, c);
    var s = 0;
    for (var ff = max(0, f - 1); ff <= min(7, f + 1); ff++) {
      final r1 = r + dir, r2 = r + 2 * dir;
      if (r1 >= 0 && r1 < 8 && board[r1 * 8 + ff] == own) {
        s += 15;
      } else if (r2 >= 0 && r2 < 8 && board[r2 * 8 + ff] == own) {
        s += 7;
      } else {
        s -= 12; // Lücke im Schild
      }
    }
    return s;
  }

  static const List<int> _passedMg = [0, 5, 10, 15, 25, 40, 60, 0];
  static const List<int> _passedEg = [0, 10, 20, 35, 60, 100, 150, 0];

  // Tabellen aus Sicht von Weiß, erste Zeile = 8. Reihe.
  static const List<int> _pawnMg = [
    0, 0, 0, 0, 0, 0, 0, 0, //
    50, 50, 50, 50, 50, 50, 50, 50,
    10, 10, 20, 30, 30, 20, 10, 10,
    5, 5, 10, 25, 25, 10, 5, 5,
    0, 0, 0, 20, 20, 0, 0, 0,
    5, -5, -10, 0, 0, -10, -5, 5,
    5, 10, 10, -20, -20, 10, 10, 5,
    0, 0, 0, 0, 0, 0, 0, 0,
  ];
  static const List<int> _pawnEg = [
    0, 0, 0, 0, 0, 0, 0, 0, //
    80, 80, 80, 80, 80, 80, 80, 80,
    50, 50, 50, 50, 50, 50, 50, 50,
    30, 30, 30, 30, 30, 30, 30, 30,
    15, 15, 15, 15, 15, 15, 15, 15,
    5, 5, 5, 5, 5, 5, 5, 5,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
  ];
  static const List<int> _knightT = [
    -50, -40, -30, -30, -30, -30, -40, -50, //
    -40, -20, 0, 0, 0, 0, -20, -40,
    -30, 0, 10, 15, 15, 10, 0, -30,
    -30, 5, 15, 20, 20, 15, 5, -30,
    -30, 0, 15, 20, 20, 15, 0, -30,
    -30, 5, 10, 15, 15, 10, 5, -30,
    -40, -20, 0, 5, 5, 0, -20, -40,
    -50, -40, -30, -30, -30, -30, -40, -50,
  ];
  static const List<int> _bishopT = [
    -20, -10, -10, -10, -10, -10, -10, -20, //
    -10, 0, 0, 0, 0, 0, 0, -10,
    -10, 0, 5, 10, 10, 5, 0, -10,
    -10, 5, 5, 10, 10, 5, 5, -10,
    -10, 0, 10, 10, 10, 10, 0, -10,
    -10, 10, 10, 10, 10, 10, 10, -10,
    -10, 5, 0, 0, 0, 0, 5, -10,
    -20, -10, -10, -10, -10, -10, -10, -20,
  ];
  static const List<int> _rookT = [
    0, 0, 0, 0, 0, 0, 0, 0, //
    5, 10, 10, 10, 10, 10, 10, 5,
    -5, 0, 0, 0, 0, 0, 0, -5,
    -5, 0, 0, 0, 0, 0, 0, -5,
    -5, 0, 0, 0, 0, 0, 0, -5,
    -5, 0, 0, 0, 0, 0, 0, -5,
    -5, 0, 0, 0, 0, 0, 0, -5,
    0, 0, 0, 5, 5, 0, 0, 0,
  ];
  static const List<int> _queenT = [
    -20, -10, -10, -5, -5, -10, -10, -20, //
    -10, 0, 0, 0, 0, 0, 0, -10,
    -10, 0, 5, 5, 5, 5, 0, -10,
    -5, 0, 5, 5, 5, 5, 0, -5,
    0, 0, 5, 5, 5, 5, 0, -5,
    -10, 5, 5, 5, 5, 5, 0, -10,
    -10, 0, 5, 0, 0, 0, 0, -10,
    -20, -10, -10, -5, -5, -10, -10, -20,
  ];
  static const List<int> _kingMid = [
    -30, -40, -40, -50, -50, -40, -40, -30, //
    -30, -40, -40, -50, -50, -40, -40, -30,
    -30, -40, -40, -50, -50, -40, -40, -30,
    -30, -40, -40, -50, -50, -40, -40, -30,
    -20, -30, -30, -40, -40, -30, -30, -20,
    -10, -20, -20, -20, -20, -20, -20, -10,
    20, 20, 0, 0, 0, 0, 20, 20,
    20, 30, 10, 0, 0, 10, 30, 20,
  ];
  static const List<int> _kingEnd = [
    -50, -40, -30, -20, -20, -30, -40, -50, //
    -30, -20, -10, 0, 0, -10, -20, -30,
    -30, -10, 20, 30, 30, 20, -10, -30,
    -30, -10, 30, 40, 40, 30, -10, -30,
    -30, -10, 30, 40, 40, 30, -10, -30,
    -30, -10, 20, 30, 30, 20, -10, -30,
    -30, -30, 0, 0, 0, 0, -30, -30,
    -50, -30, -30, -30, -30, -30, -30, -50,
  ];
}
