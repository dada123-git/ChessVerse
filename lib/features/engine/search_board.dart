/// Schnelles internes Brett nur für die Engine.
///
/// Anders als [ChessPosition] (gut lesbar, für die Oberfläche) arbeitet dieses
/// Brett mit Zahlen, macht Züge direkt und nimmt sie wieder zurück
/// (Make/Unmake) und führt einen Zobrist-Schlüssel mit (zwei 32-Bit-Hälften,
/// damit es auch im Browser exakt funktioniert).
/// Korrektheit wird mit Perft-Zahlen geprüft (test/chess_engine_test.dart).
library;

import 'dart:math';
import 'dart:typed_data';

import '../board/chess_position.dart';

// Figurencodes: Typ 1–6, +8 für Schwarz. 0 = leer.
const int pawn = 1, knight = 2, bishop = 3, rook = 4, queen = 5, king = 6;
const int white = 0, black = 1;

int pieceType(int p) => p & 7;
int pieceColor(int p) => p >> 3;
int makePiece(int type, int color) => type | (color << 3);

// Zug als Zahl: von (6 Bit) | nach (6 Bit) << 6 | Umwandlung (3 Bit) << 12
// | Flags << 15.
const int flagEp = 1, flagCastle = 2, flagDouble = 4;

int moveFrom(int m) => m & 63;
int moveTo(int m) => (m >> 6) & 63;
int movePromo(int m) => (m >> 12) & 7;
int moveFlags(int m) => m >> 15;
int encodeMove(int from, int to, [int promo = 0, int flags = 0]) =>
    from | (to << 6) | (promo << 12) | (flags << 15);

const int maxPly = 128;
const int _maxMoves = 256;

class _Tables {
  _Tables() {
    for (var sq = 0; sq < 64; sq++) {
      final f = sq % 8, r = sq ~/ 8;
      List<int> targets(List<List<int>> d) => [
            for (final x in d)
              if (f + x[0] >= 0 &&
                  f + x[0] < 8 &&
                  r + x[1] >= 0 &&
                  r + x[1] < 8)
                (r + x[1]) * 8 + f + x[0],
          ];
      knight.add(targets(const [
        [1, 2], [2, 1], [2, -1], [1, -2], //
        [-1, -2], [-2, -1], [-2, 1], [-1, 2],
      ]));
      king.add(targets(const [
        [1, 0], [-1, 0], [0, 1], [0, -1], //
        [1, 1], [1, -1], [-1, 1], [-1, -1],
      ]));
      // Felder, die ein Bauer der jeweiligen Farbe von sq aus angreift.
      pawnAttacks[white].add(targets(const [
        [-1, 1],
        [1, 1]
      ]));
      pawnAttacks[black].add(targets(const [
        [-1, -1],
        [1, -1]
      ]));
    }
    for (final d in dirs) {
      final perSquare = <List<int>>[];
      for (var sq = 0; sq < 64; sq++) {
        final ray = <int>[];
        var f = sq % 8 + d[0], r = sq ~/ 8 + d[1];
        while (f >= 0 && f < 8 && r >= 0 && r < 8) {
          ray.add(r * 8 + f);
          f += d[0];
          r += d[1];
        }
        perSquare.add(ray);
      }
      rays.add(perSquare);
    }
    final rnd = Random(20261211);
    int r32() => rnd.nextInt(1 << 16) << 16 | rnd.nextInt(1 << 16);
    for (var i = 0; i < 16 * 64; i++) {
      zPieceLo[i] = r32();
      zPieceHi[i] = r32();
    }
    for (var i = 0; i < 16; i++) {
      zCastleLo[i] = r32();
      zCastleHi[i] = r32();
    }
    for (var i = 0; i < 8; i++) {
      zEpLo[i] = r32();
      zEpHi[i] = r32();
    }
    zSideLo = r32();
    zSideHi = r32();
  }

  // Richtungen 0–3 gerade, 4–7 diagonal.
  static const dirs = [
    [0, 1], [0, -1], [1, 0], [-1, 0], //
    [1, 1], [-1, 1], [1, -1], [-1, -1],
  ];

  final List<List<int>> knight = [];
  final List<List<int>> king = [];
  final List<List<List<int>>> pawnAttacks = [[], []];
  final List<List<List<int>>> rays = [];
  final Int32List zPieceLo = Int32List(16 * 64);
  final Int32List zPieceHi = Int32List(16 * 64);
  final Int32List zCastleLo = Int32List(16);
  final Int32List zCastleHi = Int32List(16);
  final Int32List zEpLo = Int32List(8);
  final Int32List zEpHi = Int32List(8);
  late final int zSideLo;
  late final int zSideHi;
}

final _Tables tables = _Tables();

class SearchBoard {
  SearchBoard.fromPosition(ChessPosition p) {
    for (var sq = 0; sq < 64; sq++) {
      final piece = p.pieceAt(sq);
      if (piece == null) continue;
      final type = switch (piece.type) {
        PieceType.pawn => pawn,
        PieceType.knight => knight,
        PieceType.bishop => bishop,
        PieceType.rook => rook,
        PieceType.queen => queen,
        PieceType.king => king,
      };
      final color = piece.color == PieceColor.white ? white : black;
      board[sq] = makePiece(type, color);
      if (type == king) kingSq[color] = sq;
    }
    side = p.sideToMove == PieceColor.white ? white : black;
    castling = (p.castling[0] ? 1 : 0) |
        (p.castling[1] ? 2 : 0) |
        (p.castling[2] ? 4 : 0) |
        (p.castling[3] ? 8 : 0);
    ep = p.epSquare ?? -1;
    halfmove = p.halfmoveClock;
    for (var i = 0; i < 4; i++) {
      rookFiles[i] = p.rookFiles[i];
    }
    // Welche Felder beim Verlassen/Schlagen welche Rochaderechte löschen.
    castleMask.fillRange(0, 64, 15);
    castleMask[kingSq[white]] &= ~3;
    castleMask[kingSq[black]] &= ~12;
    for (var i = 0; i < 4; i++) {
      final sq = (i < 2 ? 0 : 56) + rookFiles[i];
      castleMask[sq] &= ~(1 << i);
    }
    _computeKey();
  }

  factory SearchBoard.fromFen(String fen) =>
      SearchBoard.fromPosition(ChessPosition.fromFen(fen));

  final Int8List board = Int8List(64);

  /// Linie der Rochadetürme [Weiß kurz, Weiß lang, Schwarz kurz, Schwarz lang].
  final Int8List rookFiles = Int8List(4);
  final Int8List castleMask = Int8List(64);
  final Int32List kingSq = Int32List(2);
  int side = white;
  int castling = 0;
  int ep = -1;
  int halfmove = 0;
  int keyLo = 0;
  int keyHi = 0;

  /// Anzahl gemachter Züge (für Rücknahme und Wiederholung).
  int ply = 0;

  // Rücknahme-Speicher
  final Int8List _uCaptured = Int8List(1024);
  final Int8List _uCastling = Int8List(1024);
  final Int8List _uEp = Int8List(1024);
  final Int32List _uHalf = Int32List(1024);
  final Int32List _uKeyLo = Int32List(1024);
  final Int32List _uKeyHi = Int32List(1024);

  /// Schlüssel-Verlauf für Wiederholungen (Index = ply + Vorgeschichte).
  final Int32List histLo = Int32List(2048);
  final Int32List histHi = Int32List(2048);
  int histLen = 0;

  /// Zugspeicher: pro Suchtiefe ein Block.
  final Int32List moveBuf = Int32List(_maxMoves * (maxPly + 8));

  void _computeKey() {
    var lo = 0, hi = 0;
    for (var sq = 0; sq < 64; sq++) {
      final p = board[sq];
      if (p != 0) {
        lo ^= tables.zPieceLo[p * 64 + sq];
        hi ^= tables.zPieceHi[p * 64 + sq];
      }
    }
    lo ^= tables.zCastleLo[castling];
    hi ^= tables.zCastleHi[castling];
    if (ep >= 0) {
      lo ^= tables.zEpLo[ep & 7];
      hi ^= tables.zEpHi[ep & 7];
    }
    if (side == black) {
      lo ^= tables.zSideLo;
      hi ^= tables.zSideHi;
    }
    keyLo = lo;
    keyHi = hi;
  }

  /// Merkt die aktuelle Stellung im Verlauf (vor jedem Zug aufrufen).
  void pushHistory() {
    histLo[histLen] = keyLo;
    histHi[histLen] = keyHi;
    histLen++;
  }

  /// War die aktuelle Stellung seit dem letzten Bauernzug/Schlagen schon da?
  bool isRepetition() {
    final stop = max(0, histLen - halfmove);
    for (var i = histLen - 2; i >= stop; i -= 2) {
      if (histLo[i] == keyLo && histHi[i] == keyHi) return true;
    }
    return false;
  }

  bool attacked(int sq, int by) {
    final b = board;
    // Bauern: Felder, von denen ein Bauer von [by] auf sq schlagen würde.
    final pawnPiece = makePiece(pawn, by);
    for (final s in tables.pawnAttacks[by ^ 1][sq]) {
      if (b[s] == pawnPiece) return true;
    }
    final n = makePiece(knight, by);
    for (final s in tables.knight[sq]) {
      if (b[s] == n) return true;
    }
    final k = makePiece(king, by);
    for (final s in tables.king[sq]) {
      if (b[s] == k) return true;
    }
    final q = makePiece(queen, by);
    final r = makePiece(rook, by);
    final bi = makePiece(bishop, by);
    for (var d = 0; d < 8; d++) {
      final slider = d < 4 ? r : bi;
      for (final s in tables.rays[d][sq]) {
        final p = b[s];
        if (p != 0) {
          if (p == q || p == slider) return true;
          break;
        }
      }
    }
    return false;
  }

  bool inCheck() => attacked(kingSq[side], side ^ 1);

  /// Erzeugt (pseudo-legale) Züge ab [start] in [moveBuf]; gibt das Ende zurück.
  int generate(int start, {bool capturesOnly = false}) {
    final b = board;
    final buf = moveBuf;
    var n = start;
    final us = side, them = side ^ 1;
    for (var from = 0; from < 64; from++) {
      final p = b[from];
      if (p == 0 || pieceColor(p) != us) continue;
      final t = pieceType(p);
      switch (t) {
        case pawn:
          final dir = us == white ? 8 : -8;
          final rank = from >> 3;
          final startRank = us == white ? 1 : 6;
          final promoRank = us == white ? 6 : 1;
          final one = from + dir;
          if (b[one] == 0) {
            if (rank == promoRank) {
              for (var pr = queen; pr >= knight; pr--) {
                if (capturesOnly && pr != queen) continue;
                buf[n++] = encodeMove(from, one, pr);
              }
            } else if (!capturesOnly) {
              buf[n++] = encodeMove(from, one);
              if (rank == startRank && b[one + dir] == 0) {
                buf[n++] = encodeMove(from, one + dir, 0, flagDouble);
              }
            }
          }
          for (final to in tables.pawnAttacks[us][from]) {
            final target = b[to];
            if (target != 0 && pieceColor(target) == them) {
              if (rank == promoRank) {
                for (var pr = queen; pr >= knight; pr--) {
                  buf[n++] = encodeMove(from, to, pr);
                }
              } else {
                buf[n++] = encodeMove(from, to);
              }
            } else if (to == ep) {
              buf[n++] = encodeMove(from, to, 0, flagEp);
            }
          }
        case knight:
          for (final to in tables.knight[from]) {
            final target = b[to];
            if (target == 0 ? !capturesOnly : pieceColor(target) == them) {
              buf[n++] = encodeMove(from, to);
            }
          }
        case king:
          for (final to in tables.king[from]) {
            final target = b[to];
            if (target == 0 ? !capturesOnly : pieceColor(target) == them) {
              buf[n++] = encodeMove(from, to);
            }
          }
          if (!capturesOnly) n = _castles(from, n);
        default:
          final d0 = t == bishop ? 4 : 0;
          final d1 = t == rook ? 4 : 8;
          for (var d = d0; d < d1; d++) {
            for (final to in tables.rays[d][from]) {
              final target = b[to];
              if (target == 0) {
                if (!capturesOnly) buf[n++] = encodeMove(from, to);
              } else {
                if (pieceColor(target) == them) buf[n++] = encodeMove(from, to);
                break;
              }
            }
          }
      }
    }
    return n;
  }

  int _castles(int from, int n) {
    final b = board;
    final us = side, them = side ^ 1;
    final base = us == white ? 0 : 56;
    if (from < base || from > base + 7) return n;
    final rookPiece = makePiece(rook, us);
    for (var k = 0; k < 2; k++) {
      final i = (us == white ? 0 : 2) + k;
      if (castling & (1 << i) == 0) continue;
      final rookFrom = base + rookFiles[i];
      if (b[rookFrom] != rookPiece) continue;
      final kingTo = base + (k == 0 ? 6 : 2);
      final rookTo = base + (k == 0 ? 5 : 3);
      var ok = true;
      var lo = min(from, kingTo), hi = max(from, kingTo);
      for (var sq = lo; sq <= hi && ok; sq++) {
        if (sq != from && sq != rookFrom && b[sq] != 0) ok = false;
      }
      final rlo = min(rookFrom, rookTo), rhi = max(rookFrom, rookTo);
      for (var sq = rlo; sq <= rhi && ok; sq++) {
        if (sq != from && sq != rookFrom && b[sq] != 0) ok = false;
      }
      for (var sq = lo; sq <= hi && ok; sq++) {
        if (attacked(sq, them)) ok = false;
      }
      if (ok) moveBuf[n++] = encodeMove(from, kingTo, 0, flagCastle);
    }
    return n;
  }

  void _xorPiece(int p, int sq) {
    keyLo ^= tables.zPieceLo[p * 64 + sq];
    keyHi ^= tables.zPieceHi[p * 64 + sq];
  }

  /// Geschlagene Figur des Zuges (vor dem Ausführen abfragen).
  int capturedBy(int m) {
    final f = moveFlags(m);
    if (f & flagCastle != 0) return 0;
    return f & flagEp != 0 ? makePiece(pawn, side ^ 1) : board[moveTo(m)];
  }

  /// Führt den Zug aus. Gibt false zurück (und nimmt ihn zurück), wenn der
  /// eigene König danach im Schach stünde.
  bool make(int m) {
    final from = moveFrom(m), to = moveTo(m), promo = movePromo(m);
    final flags = moveFlags(m);
    final b = board;
    final p = b[from];
    final us = side;
    final i = ply;

    pushHistory();
    _uCastling[i] = castling;
    _uEp[i] = ep;
    _uHalf[i] = halfmove;
    _uKeyLo[i] = keyLo;
    _uKeyHi[i] = keyHi;

    if (flags & flagCastle != 0) {
      final base = us == white ? 0 : 56;
      final kingSide = (to & 7) == 6;
      final rookFrom =
          base + rookFiles[(us == white ? 0 : 2) + (kingSide ? 0 : 1)];
      final rookTo = base + (kingSide ? 5 : 3);
      final r = b[rookFrom];
      _uCaptured[i] = 0;
      b[from] = 0;
      b[rookFrom] = 0;
      _xorPiece(p, from);
      _xorPiece(r, rookFrom);
      b[to] = p;
      b[rookTo] = r;
      _xorPiece(p, to);
      _xorPiece(r, rookTo);
      kingSq[us] = to;
      return _finishMake(m, from, to, p, 0, flags, us);
    }

    var captured = b[to];
    if (flags & flagEp != 0) {
      final capSq = to + (us == white ? -8 : 8);
      captured = b[capSq];
      b[capSq] = 0;
      _xorPiece(captured, capSq);
    } else if (captured != 0) {
      _xorPiece(captured, to);
    }
    _uCaptured[i] = captured;

    _xorPiece(p, from);
    b[from] = 0;
    final placed = promo != 0 ? makePiece(promo, us) : p;
    b[to] = placed;
    _xorPiece(placed, to);

    if (pieceType(p) == king) kingSq[us] = to;
    return _finishMake(m, from, to, p, captured, flags, us);
  }

  bool _finishMake(
      int m, int from, int to, int p, int captured, int flags, int us) {
    keyLo ^= tables.zCastleLo[castling];
    keyHi ^= tables.zCastleHi[castling];
    castling &= castleMask[from] & castleMask[to];
    keyLo ^= tables.zCastleLo[castling];
    keyHi ^= tables.zCastleHi[castling];

    if (ep >= 0) {
      keyLo ^= tables.zEpLo[ep & 7];
      keyHi ^= tables.zEpHi[ep & 7];
    }
    ep = flags & flagDouble != 0 ? (from + to) >> 1 : -1;
    if (ep >= 0) {
      keyLo ^= tables.zEpLo[ep & 7];
      keyHi ^= tables.zEpHi[ep & 7];
    }

    halfmove = (pieceType(p) == pawn || captured != 0) ? 0 : halfmove + 1;
    side ^= 1;
    keyLo ^= tables.zSideLo;
    keyHi ^= tables.zSideHi;
    ply++;

    if (attacked(kingSq[us], side)) {
      unmake(m);
      return false;
    }
    return true;
  }

  void unmake(int m) {
    ply--;
    histLen--;
    final i = ply;
    final from = moveFrom(m), to = moveTo(m), promo = movePromo(m);
    final flags = moveFlags(m);
    final b = board;
    side ^= 1;
    final us = side;
    if (flags & flagCastle != 0) {
      final base = us == white ? 0 : 56;
      final kingSide = (to & 7) == 6;
      final rookFrom =
          base + rookFiles[(us == white ? 0 : 2) + (kingSide ? 0 : 1)];
      final rookTo = base + (kingSide ? 5 : 3);
      final k = b[to];
      final r = b[rookTo];
      b[to] = 0;
      b[rookTo] = 0;
      b[from] = k;
      b[rookFrom] = r;
      kingSq[us] = from;
      castling = _uCastling[i];
      ep = _uEp[i];
      halfmove = _uHalf[i];
      keyLo = _uKeyLo[i];
      keyHi = _uKeyHi[i];
      return;
    }
    final moved = b[to];
    b[from] = promo != 0 ? makePiece(pawn, us) : moved;
    b[to] = 0;
    final captured = _uCaptured[i];
    if (flags & flagEp != 0) {
      b[to + (us == white ? -8 : 8)] = captured;
    } else {
      b[to] = captured;
    }
    if (pieceType(moved) == king) kingSq[us] = from;
    castling = _uCastling[i];
    ep = _uEp[i];
    halfmove = _uHalf[i];
    keyLo = _uKeyLo[i];
    keyHi = _uKeyHi[i];
  }

  void makeNull() {
    final i = ply;
    pushHistory();
    _uEp[i] = ep;
    _uHalf[i] = halfmove;
    _uKeyLo[i] = keyLo;
    _uKeyHi[i] = keyHi;
    if (ep >= 0) {
      keyLo ^= tables.zEpLo[ep & 7];
      keyHi ^= tables.zEpHi[ep & 7];
    }
    ep = -1;
    halfmove++;
    side ^= 1;
    keyLo ^= tables.zSideLo;
    keyHi ^= tables.zSideHi;
    ply++;
  }

  void unmakeNull() {
    ply--;
    histLen--;
    final i = ply;
    side ^= 1;
    ep = _uEp[i];
    halfmove = _uHalf[i];
    keyLo = _uKeyLo[i];
    keyHi = _uKeyHi[i];
  }

  /// Hat die ziehende Seite noch Figuren außer Bauern und König?
  bool hasPieces(int color) {
    for (var sq = 0; sq < 64; sq++) {
      final p = board[sq];
      if (p != 0 && pieceColor(p) == color) {
        final t = pieceType(p);
        if (t != pawn && t != king) return true;
      }
    }
    return false;
  }

  /// Zählt alle Zugfolgen bis [depth] (Prüfung der Zuggenerierung).
  int perft(int depth, [int bufStart = 0]) {
    if (depth == 0) return 1;
    final end = generate(bufStart);
    var count = 0;
    for (var i = bufStart; i < end; i++) {
      final m = moveBuf[i];
      if (!make(m)) continue;
      count += depth == 1 ? 1 : perft(depth - 1, end);
      unmake(m);
    }
    return count;
  }
}
