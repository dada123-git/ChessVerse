/// Schachlogik von ChessRegent (eigene Umsetzung, ohne Zusatzpakete).
///
/// Vollständiges Regelwerk (Phase 6.3): alle Figurenzüge, Rochade,
/// En passant, Bauernumwandlung mit Auswahl, Schach, Matt, Patt,
/// 50-Züge-Regel, dreifache Stellungswiederholung, ungenügendes Material.
/// Geprüft mit Perft-Zahlen (siehe test/chess_position_test.dart).
library;

import 'dart:math';
import '../../core/l10n/strings.dart';

enum PieceType { king, queen, rook, bishop, knight, pawn }

enum PieceColor {
  white,
  black;

  PieceColor get opposite =>
      this == PieceColor.white ? PieceColor.black : PieceColor.white;

  String get label => this == PieceColor.white
      ? tx('Weiß', 'White')
      : tx('Schwarz', 'Black');
}

class Piece {
  const Piece(this.type, this.color);

  final PieceType type;
  final PieceColor color;

  /// FEN-Buchstabe: Großbuchstabe = Weiß.
  String get fenChar {
    const chars = {
      PieceType.king: 'k',
      PieceType.queen: 'q',
      PieceType.rook: 'r',
      PieceType.bishop: 'b',
      PieceType.knight: 'n',
      PieceType.pawn: 'p',
    };
    final c = chars[type]!;
    return color == PieceColor.white ? c.toUpperCase() : c;
  }

  static Piece? fromFenChar(String ch) {
    const types = {
      'k': PieceType.king,
      'q': PieceType.queen,
      'r': PieceType.rook,
      'b': PieceType.bishop,
      'n': PieceType.knight,
      'p': PieceType.pawn,
    };
    final t = types[ch.toLowerCase()];
    if (t == null) return null;
    return Piece(
        t, ch == ch.toUpperCase() ? PieceColor.white : PieceColor.black);
  }

  @override
  bool operator ==(Object other) =>
      other is Piece && other.type == type && other.color == color;

  @override
  int get hashCode => Object.hash(type, color);
}

/// Deutsche Figurenbuchstaben für die Zugnotation.
const Map<PieceType, String> kGermanLetter = {
  PieceType.king: 'K',
  PieceType.queen: 'D',
  PieceType.rook: 'T',
  PieceType.bishop: 'L',
  PieceType.knight: 'S',
  PieceType.pawn: '',
};

/// Feldnummer 0–63: 0 = a1, 7 = h1, 56 = a8, 63 = h8.
int squareOf(int file, int rank) => rank * 8 + file;
int fileOf(int square) => square % 8;
int rankOf(int square) => square ~/ 8;

/// z. B. 12 -> "e2"
String squareName(int square) =>
    '${'abcdefgh'[fileOf(square)]}${rankOf(square) + 1}';

/// z. B. "e2" -> 12
int parseSquare(String name) =>
    squareOf(name.codeUnitAt(0) - 97, int.parse(name.substring(1)) - 1);

class ChessMove {
  const ChessMove(
    this.from,
    this.to, {
    this.captured,
    this.promotion,
    this.isEnPassant = false,
    this.isCastling = false,
    this.castleKingSide = false,
  });

  final int from;
  final int to;
  final Piece? captured;
  final PieceType? promotion;
  final bool isEnPassant;
  final bool isCastling;

  /// Bei Rochade: kurze (true) oder lange (false) Rochade.
  final bool castleKingSide;

  /// Koordinaten-Schreibweise, z. B. "e2e4" oder "e7e8q".
  String get uci =>
      '${squareName(from)}${squareName(to)}'
      '${promotion == null ? '' : Piece(promotion!, PieceColor.black).fenChar}';

  @override
  bool operator ==(Object other) =>
      other is ChessMove &&
      other.from == from &&
      other.to == to &&
      other.promotion == promotion;

  @override
  int get hashCode => Object.hash(from, to, promotion);

  @override
  String toString() => uci;
}

class ChessPosition {
  ChessPosition._(
    this._board, {
    required this.sideToMove,
    required this.castling,
    required this.epSquare,
    required this.halfmoveClock,
    required this.fullmoveNumber,
    List<int>? rookFiles,
    this.chess960 = false,
    this.antichess = false,
  }) : rookFiles = rookFiles ?? [7, 0, 7, 0];

  static const String initialFen =
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';

  factory ChessPosition.initial() => ChessPosition.fromFen(initialFen);

  /// Startstellung für Räuberschach (normale Grundstellung, ohne Rochade).
  factory ChessPosition.antichessStart() =>
      ChessPosition.fromFen(initialFen, antichess: true);

  /// Chess960-Startstellung Nr. [number] (0–959, Nr. 518 = normale Grundstellung).
  factory ChessPosition.chess960(int number) {
    final rank = chess960BackRank(number);
    final row = rank.join();
    final fen = '$row/pppppppp/8/8/8/8/PPPPPPPP/${row.toUpperCase()} w '
        '${_shredder(rank, true)}${_shredder(rank, false)} - 0 1';
    return ChessPosition.fromFen(fen, chess960: true);
  }

  static String _shredder(List<String> rank, bool whiteSide) {
    final files = [for (var f = 0; f < 8; f++) if (rank[f] == 'r') f];
    final s = '${'ABCDEFGH'[files.last]}${'ABCDEFGH'[files.first]}';
    return whiteSide ? s : s.toLowerCase();
  }

  /// Grundreihe (Kleinbuchstaben) der Chess960-Stellung Nr. [number]
  /// nach der Scharnagl-Nummerierung.
  static List<String> chess960BackRank(int number) {
    final rank = List<String?>.filled(8, null);
    var n = number;
    rank[(n % 4) * 2 + 1] = 'b'; // Läufer auf hellem Feld
    n ~/= 4;
    rank[(n % 4) * 2] = 'b'; // Läufer auf dunklem Feld
    n ~/= 4;
    void placeOnEmpty(int index, String piece) {
      var count = -1;
      for (var f = 0; f < 8; f++) {
        if (rank[f] == null && ++count == index) {
          rank[f] = piece;
          return;
        }
      }
    }

    placeOnEmpty(n % 6, 'q');
    n ~/= 6;
    const knights = [
      [0, 1], [0, 2], [0, 3], [0, 4], [1, 2], //
      [1, 3], [1, 4], [2, 3], [2, 4], [3, 4],
    ];
    // Zweiten Springer zuerst setzen, damit sich die Indizes nicht verschieben.
    placeOnEmpty(knights[n][1], 'n');
    placeOnEmpty(knights[n][0], 'n');
    placeOnEmpty(0, 'r');
    placeOnEmpty(0, 'k');
    placeOnEmpty(0, 'r');
    return rank.cast<String>();
  }

  /// Stellung aus FEN-Text (Standard-Schreibweise für Schachstellungen).
  factory ChessPosition.fromFen(String fen,
      {bool chess960 = false, bool antichess = false}) {
    final parts = fen.trim().split(RegExp(r'\s+'));
    final board = List<Piece?>.filled(64, null);
    final rows = parts[0].split('/');
    for (var i = 0; i < 8; i++) {
      final rank = 7 - i;
      var file = 0;
      for (final ch in rows[i].split('')) {
        final n = int.tryParse(ch);
        if (n != null) {
          file += n;
        } else {
          board[squareOf(file, rank)] = Piece.fromFenChar(ch);
          file++;
        }
      }
    }
    final c = parts.length > 2 ? parts[2] : '-';
    final castling = [false, false, false, false];
    final rookFiles = [7, 0, 7, 0];
    var is960 = chess960;
    // Räuberschach kennt keine Rochade.
    for (final ch in antichess ? const <String>[] : c.split('')) {
      if (ch == '-') continue;
      final whiteSide = ch == ch.toUpperCase();
      final rank = whiteSide ? 0 : 7;
      final color = whiteSide ? PieceColor.white : PieceColor.black;
      final kingFile = [
        for (var f = 0; f < 8; f++)
          if (board[squareOf(f, rank)] == Piece(PieceType.king, color)) f
      ].firstOrNull;
      if (kingFile == null) continue;
      final rook = Piece(PieceType.rook, color);
      int? file;
      final upper = ch.toUpperCase();
      if (upper == 'K') {
        for (var f = 7; f > kingFile; f--) {
          if (board[squareOf(f, rank)] == rook) {
            file = f;
            break;
          }
        }
      } else if (upper == 'Q') {
        for (var f = 0; f < kingFile; f++) {
          if (board[squareOf(f, rank)] == rook) {
            file = f;
            break;
          }
        }
      } else {
        file = upper.codeUnitAt(0) - 65;
        is960 = true;
      }
      if (file == null || file < 0 || file > 7) continue;
      final index = (whiteSide ? 0 : 2) + (file > kingFile ? 0 : 1);
      castling[index] = true;
      rookFiles[index] = file;
      if (kingFile != 4 || (file != 0 && file != 7)) is960 = true;
    }
    return ChessPosition._(
      board,
      sideToMove: (parts.length > 1 && parts[1] == 'b')
          ? PieceColor.black
          : PieceColor.white,
      castling: castling,
      rookFiles: rookFiles,
      chess960: is960,
      antichess: antichess,
      epSquare:
          (parts.length > 3 && parts[3] != '-') ? parseSquare(parts[3]) : null,
      halfmoveClock: parts.length > 4 ? int.parse(parts[4]) : 0,
      fullmoveNumber: parts.length > 5 ? int.parse(parts[5]) : 1,
    );
  }

  /// Leeres Brett mit frei gesetzten Figuren (für Tests), ohne Rochaderechte.
  factory ChessPosition.custom(Map<String, Piece> pieces,
      {PieceColor sideToMove = PieceColor.white}) {
    final board = List<Piece?>.filled(64, null);
    pieces.forEach((sq, p) => board[parseSquare(sq)] = p);
    return ChessPosition._(board,
        sideToMove: sideToMove,
        castling: [false, false, false, false],
        epSquare: null,
        halfmoveClock: 0,
        fullmoveNumber: 1);
  }

  final List<Piece?> _board;
  PieceColor sideToMove;

  /// Rochaderechte: [Weiß kurz, Weiß lang, Schwarz kurz, Schwarz lang].
  final List<bool> castling;

  /// Linie des jeweiligen Rochadeturms (wichtig für Chess960).
  final List<int> rookFiles;

  /// Chess960-Partie? Dann wird zur Rochade der König auf den Turm gezogen.
  final bool chess960;

  /// Räuberschach (Antichess, „Schlagschach“): Schlagen ist Pflicht, der
  /// König ist eine normale Figur (kein Schach, kein Matt, darf geschlagen
  /// werden), keine Rochade, Bauern dürfen auch in einen König umwandeln.
  /// Wer keine Figuren mehr hat oder nicht mehr ziehen kann, GEWINNT.
  final bool antichess;

  /// Feld, auf dem gerade en passant geschlagen werden könnte.
  int? epSquare;

  /// Halbzüge seit dem letzten Bauernzug oder Schlagen (50-Züge-Regel).
  int halfmoveClock;
  int fullmoveNumber;

  Piece? pieceAt(int square) => _board[square];

  ChessPosition copy() => ChessPosition._(
        List.of(_board),
        sideToMove: sideToMove,
        castling: List.of(castling),
        rookFiles: List.of(rookFiles),
        chess960: chess960,
        antichess: antichess,
        epSquare: epSquare,
        halfmoveClock: halfmoveClock,
        fullmoveNumber: fullmoveNumber,
      );

  // ---------------------------------------------------------------------------
  // Züge
  // ---------------------------------------------------------------------------

  List<ChessMove>? _legalCache;

  /// Alle erlaubten Züge der Seite, die am Zug ist.
  List<ChessMove> get legalMoves => _legalCache ??= antichess
      ? _antichessMoves()
      : [
          for (final m in _pseudoMoves())
            if (!_leavesKingInCheck(m)) m,
        ];

  /// Räuberschach: Kann geschlagen werden, MUSS geschlagen werden.
  List<ChessMove> _antichessMoves() {
    final all = _pseudoMoves();
    final captures = [for (final m in all) if (m.captured != null) m];
    return captures.isNotEmpty ? captures : all;
  }

  /// Räuberschach: Gibt es gerade eine Schlagpflicht?
  bool get mustCapture =>
      antichess && legalMoves.isNotEmpty && legalMoves.first.captured != null;

  /// Anzahl der Figuren von [color] (alle, auch König).
  int pieceCount(PieceColor color) =>
      _board.where((p) => p != null && p.color == color).length;

  /// Erlaubte Zielfelder der Figur auf [from].
  List<int> legalTargets(int from) =>
      {for (final m in legalMoves) if (m.from == from) m.to}.toList();

  bool isLegal(int from, int to) =>
      legalMoves.any((m) => m.from == from && m.to == to);

  /// Ist der Zug von [from] nach [to] eine Bauernumwandlung?
  bool isPromotion(int from, int to) => legalMoves
      .any((m) => m.from == from && m.to == to && m.promotion != null);

  /// Führt einen Zug aus. Gibt null zurück, wenn er nicht erlaubt ist.
  /// Bei Umwandlung ohne Angabe wird eine Dame gewählt.
  ChessMove? play(int from, int to, {PieceType? promotion}) {
    ChessMove? move;
    for (final m in legalMoves) {
      if (m.from == from &&
          m.to == to &&
          (m.promotion == null ||
              m.promotion == (promotion ?? PieceType.queen))) {
        move = m;
        break;
      }
    }
    if (move == null) return null;
    _apply(move);
    return move;
  }

  /// Neue Stellung nach dem (erlaubten) Zug [m]; diese Stellung bleibt gleich.
  ChessPosition after(ChessMove m) => copy().._apply(m);

  /// Steht der König von [color] im Schach? (Im Räuberschach nie.)
  bool isInCheck(PieceColor color) {
    if (antichess) return false;
    final king = kingSquare(color);
    return king != null && isAttacked(king, color.opposite);
  }

  int? kingSquare(PieceColor color) {
    final i = _board.indexOf(Piece(PieceType.king, color));
    return i < 0 ? null : i;
  }

  /// Wird [square] von einer Figur der Farbe [by] angegriffen?
  bool isAttacked(int square, PieceColor by) {
    final f = fileOf(square), r = rankOf(square);

    Piece? at(int ff, int rr) =>
        (ff < 0 || ff > 7 || rr < 0 || rr > 7) ? null : _board[squareOf(ff, rr)];

    bool isPiece(Piece? p, PieceType t) =>
        p != null && p.color == by && p.type == t;

    // Bauern
    final pawnDir = by == PieceColor.white ? -1 : 1;
    if (isPiece(at(f - 1, r + pawnDir), PieceType.pawn) ||
        isPiece(at(f + 1, r + pawnDir), PieceType.pawn)) {
      return true;
    }
    // Springer
    for (final d in _knightDirs) {
      if (isPiece(at(f + d[0], r + d[1]), PieceType.knight)) return true;
    }
    // König
    for (final d in _kingDirs) {
      if (isPiece(at(f + d[0], r + d[1]), PieceType.king)) return true;
    }
    // Linien (Turm/Dame) und Diagonalen (Läufer/Dame)
    for (final d in _kingDirs) {
      final diagonal = d[0] != 0 && d[1] != 0;
      var ff = f + d[0], rr = r + d[1];
      while (ff >= 0 && ff < 8 && rr >= 0 && rr < 8) {
        final p = _board[squareOf(ff, rr)];
        if (p != null) {
          if (p.color == by &&
              (p.type == PieceType.queen ||
                  p.type == (diagonal ? PieceType.bishop : PieceType.rook))) {
            return true;
          }
          break;
        }
        ff += d[0];
        rr += d[1];
      }
    }
    return false;
  }

  bool _leavesKingInCheck(ChessMove m) {
    final test = copy().._apply(m);
    return test.isInCheck(sideToMove);
  }

  void _apply(ChessMove m) {
    final piece = _board[m.from]!;
    if (m.isCastling) {
      // König und Turm erst wegnehmen, dann setzen (in Chess960 können sich
      // Start- und Zielfelder überschneiden).
      final r = rankOf(m.from);
      final index = (piece.color == PieceColor.white ? 0 : 2) +
          (m.castleKingSide ? 0 : 1);
      final rookFrom = squareOf(rookFiles[index], r);
      final rook = _board[rookFrom];
      _board[m.from] = null;
      _board[rookFrom] = null;
      _board[squareOf(m.castleKingSide ? 6 : 2, r)] = piece;
      _board[squareOf(m.castleKingSide ? 5 : 3, r)] = rook;
    } else {
      _board[m.to] =
          m.promotion != null ? Piece(m.promotion!, piece.color) : piece;
      _board[m.from] = null;
    }

    if (m.isEnPassant) {
      _board[squareOf(fileOf(m.to), rankOf(m.from))] = null;
    }

    // Rochaderechte verlieren, wenn König/Turm zieht oder ein Turm geschlagen wird.
    if (piece.type == PieceType.king) {
      final i = piece.color == PieceColor.white ? 0 : 2;
      castling[i] = castling[i + 1] = false;
    }
    for (var i = 0; i < 4; i++) {
      final rookSq = squareOf(rookFiles[i], i < 2 ? 0 : 7);
      if (m.from == rookSq || m.to == rookSq) castling[i] = false;
    }

    epSquare = (piece.type == PieceType.pawn &&
            (rankOf(m.to) - rankOf(m.from)).abs() == 2)
        ? (m.from + m.to) ~/ 2
        : null;

    halfmoveClock = (piece.type == PieceType.pawn || m.captured != null)
        ? 0
        : halfmoveClock + 1;
    if (sideToMove == PieceColor.black) fullmoveNumber++;
    sideToMove = sideToMove.opposite;
    _legalCache = null;
  }

  List<ChessMove> _pseudoMoves() {
    final result = <ChessMove>[];
    final us = sideToMove;

    bool onBoard(int ff, int rr) => ff >= 0 && ff < 8 && rr >= 0 && rr < 8;

    for (var from = 0; from < 64; from++) {
      final piece = _board[from];
      if (piece == null || piece.color != us) continue;
      final f = fileOf(from), r = rankOf(from);

      void add(int to) {
        final target = _board[to];
        if (target == null || target.color != us) {
          result.add(ChessMove(from, to, captured: target));
        }
      }

      void slide(List<List<int>> dirs) {
        for (final d in dirs) {
          var ff = f + d[0], rr = r + d[1];
          while (onBoard(ff, rr)) {
            final to = squareOf(ff, rr);
            add(to);
            if (_board[to] != null) break;
            ff += d[0];
            rr += d[1];
          }
        }
      }

      switch (piece.type) {
        case PieceType.king:
          for (final d in _kingDirs) {
            if (onBoard(f + d[0], r + d[1])) add(squareOf(f + d[0], r + d[1]));
          }
          if (!antichess) _addCastling(from, result);
        case PieceType.knight:
          for (final d in _knightDirs) {
            if (onBoard(f + d[0], r + d[1])) add(squareOf(f + d[0], r + d[1]));
          }
        case PieceType.rook:
          slide(_straight);
        case PieceType.bishop:
          slide(_diagonal);
        case PieceType.queen:
          slide(_kingDirs);
        case PieceType.pawn:
          _addPawnMoves(from, piece, result);
      }
    }
    return result;
  }

  void _addPawnMoves(int from, Piece piece, List<ChessMove> result) {
    final f = fileOf(from), r = rankOf(from);
    final dir = piece.color == PieceColor.white ? 1 : -1;
    final startRank = piece.color == PieceColor.white ? 1 : 6;
    final lastRank = piece.color == PieceColor.white ? 7 : 0;

    void addPawn(int to, {Piece? captured, bool ep = false}) {
      if (rankOf(to) == lastRank) {
        for (final t in antichess
            ? const [
                PieceType.queen,
                PieceType.rook,
                PieceType.bishop,
                PieceType.knight,
                PieceType.king,
              ]
            : const [
                PieceType.queen,
                PieceType.rook,
                PieceType.bishop,
                PieceType.knight,
              ]) {
          result.add(ChessMove(from, to, captured: captured, promotion: t));
        }
      } else {
        result.add(ChessMove(from, to, captured: captured, isEnPassant: ep));
      }
    }

    final one = squareOf(f, r + dir);
    if (_board[one] == null) {
      addPawn(one);
      if (r == startRank && _board[squareOf(f, r + 2 * dir)] == null) {
        addPawn(squareOf(f, r + 2 * dir));
      }
    }
    for (final df in const [-1, 1]) {
      final ff = f + df;
      if (ff < 0 || ff > 7) continue;
      final to = squareOf(ff, r + dir);
      final target = _board[to];
      if (target != null && target.color != piece.color) {
        addPawn(to, captured: target);
      } else if (to == epSquare) {
        addPawn(to,
            captured: Piece(PieceType.pawn, piece.color.opposite), ep: true);
      }
    }
  }

  void _addCastling(int from, List<ChessMove> result) {
    final white = sideToMove == PieceColor.white;
    final r = white ? 0 : 7;
    if (rankOf(from) != r) return;
    final them = sideToMove.opposite;
    final rook = Piece(PieceType.rook, sideToMove);
    for (final kingSide in const [true, false]) {
      final index = (white ? 0 : 2) + (kingSide ? 0 : 1);
      if (!castling[index]) continue;
      final rookFrom = squareOf(rookFiles[index], r);
      if (_board[rookFrom] != rook) continue;
      final kingTo = squareOf(kingSide ? 6 : 2, r);
      final rookTo = squareOf(kingSide ? 5 : 3, r);
      // Alle Felder zwischen Start und Ziel von König und Turm frei
      // (außer König und Turm selbst).
      var free = true;
      for (final span in [
        [min(from, kingTo), max(from, kingTo)],
        [min(rookFrom, rookTo), max(rookFrom, rookTo)],
      ]) {
        for (var sq = span[0]; sq <= span[1]; sq++) {
          if (sq != from && sq != rookFrom && _board[sq] != null) free = false;
        }
      }
      if (!free) continue;
      // König darf nicht im Schach stehen, über kein bedrohtes Feld ziehen.
      var safe = true;
      for (var sq = min(from, kingTo); sq <= max(from, kingTo); sq++) {
        if (isAttacked(sq, them)) {
          safe = false;
          break;
        }
      }
      if (!safe) continue;
      result.add(ChessMove(from, chess960 ? rookFrom : kingTo,
          isCastling: true, castleKingSide: kingSide));
    }
  }

  // ---------------------------------------------------------------------------
  // Bewertung der Stellung
  // ---------------------------------------------------------------------------

  bool get isCheckmate => legalMoves.isEmpty && isInCheck(sideToMove);
  bool get isStalemate => legalMoves.isEmpty && !isInCheck(sideToMove);

  /// Kein Matt mehr möglich: K–K, K+L–K, K+S–K, oder nur Läufer
  /// auf Feldern derselben Farbe.
  bool get isInsufficientMaterial {
    // Räuberschach: Material reicht immer (es geht ums Loswerden).
    if (antichess) return false;
    final others = <int>[];
    for (var sq = 0; sq < 64; sq++) {
      final p = _board[sq];
      if (p != null && p.type != PieceType.king) others.add(sq);
    }
    if (others.isEmpty) return true;
    final types = others.map((sq) => _board[sq]!.type).toList();
    if (others.length == 1 &&
        (types[0] == PieceType.bishop || types[0] == PieceType.knight)) {
      return true;
    }
    if (types.every((t) => t == PieceType.bishop)) {
      final colors =
          others.map((sq) => (fileOf(sq) + rankOf(sq)).isEven).toSet();
      return colors.length == 1;
    }
    return false;
  }

  /// [side] kann mit keiner erlaubten Zugfolge mehr mattsetzen
  /// (gleiche Regeln wie lichess): nur König, König + Springer gegen
  /// König (+ Damen), oder nur gleichfarbige Läufer ohne Bauern/Springer.
  bool cannotMate(PieceColor side) {
    if (antichess) return false;
    var ownKnights = 0, ownBishops = 0, ownOther = 0;
    var oppNonKingNonQueen = 0, anyPawnOrKnight = false;
    final bishopColors = <bool>{};
    for (var sq = 0; sq < 64; sq++) {
      final p = _board[sq];
      if (p == null || p.type == PieceType.king) continue;
      if (p.type == PieceType.pawn || p.type == PieceType.knight) {
        anyPawnOrKnight = true;
      }
      if (p.type == PieceType.bishop) {
        bishopColors.add((fileOf(sq) + rankOf(sq)).isEven);
      }
      if (p.color == side) {
        switch (p.type) {
          case PieceType.knight:
            ownKnights++;
          case PieceType.bishop:
            ownBishops++;
          default:
            ownOther++;
        }
      } else if (p.type != PieceType.queen) {
        oppNonKingNonQueen++;
      }
    }
    if (ownOther > 0) return false;
    if (ownKnights > 0) {
      return ownKnights == 1 && ownBishops == 0 && oppNonKingNonQueen == 0;
    }
    if (ownBishops > 0) return bishopColors.length == 1 && !anyPawnOrKnight;
    return true;
  }

  /// Schlüssel für die Stellungswiederholung (Figuren, Zugrecht,
  /// Rochaderechte, mögliches En passant).
  String get repetitionKey {
    final epPossible = epSquare != null &&
        legalMoves.any((m) => m.isEnPassant);
    return '${_boardFen()} ${sideToMove == PieceColor.white ? 'w' : 'b'} '
        '${_castlingFen()} ${epPossible ? squareName(epSquare!) : '-'}';
  }

  String toFen() =>
      '${_boardFen()} ${sideToMove == PieceColor.white ? 'w' : 'b'} '
      '${_castlingFen()} ${epSquare == null ? '-' : squareName(epSquare!)} '
      '$halfmoveClock $fullmoveNumber';

  String _boardFen() {
    final sb = StringBuffer();
    for (var rank = 7; rank >= 0; rank--) {
      var empty = 0;
      for (var file = 0; file < 8; file++) {
        final p = _board[squareOf(file, rank)];
        if (p == null) {
          empty++;
        } else {
          if (empty > 0) sb.write(empty);
          empty = 0;
          sb.write(p.fenChar);
        }
      }
      if (empty > 0) sb.write(empty);
      if (rank > 0) sb.write('/');
    }
    return sb.toString();
  }

  String _castlingFen() {
    String sign(int i, String std) {
      if (!castling[i]) return '';
      if (!chess960) return std;
      final letter = 'ABCDEFGH'[rookFiles[i]];
      return i < 2 ? letter : letter.toLowerCase();
    }

    final s = '${sign(0, 'K')}${sign(1, 'Q')}${sign(2, 'k')}${sign(3, 'q')}';
    return s.isEmpty ? '-' : s;
  }

  /// Zug in deutscher Kurznotation, z. B. "Sf3", "exd5", "0-0", "e8=D+".
  /// Muss VOR dem Ausführen des Zuges aufgerufen werden.
  String notation(ChessMove m) {
    String text;
    final piece = _board[m.from]!;
    if (m.isCastling) {
      text = m.castleKingSide ? '0-0' : '0-0-0';
    } else if (piece.type == PieceType.pawn) {
      text = m.captured != null
          ? '${'abcdefgh'[fileOf(m.from)]}x${squareName(m.to)}'
          : squareName(m.to);
      if (m.promotion != null) text += '=${kGermanLetter[m.promotion]}';
    } else {
      // Mehrdeutigkeit auflösen (z. B. "Sbd2")
      final rivals = legalMoves.where((o) =>
          o.to == m.to &&
          o.from != m.from &&
          _board[o.from]!.type == piece.type);
      var dis = '';
      if (rivals.isNotEmpty) {
        final sameFile = rivals.any((o) => fileOf(o.from) == fileOf(m.from));
        final sameRank = rivals.any((o) => rankOf(o.from) == rankOf(m.from));
        if (!sameFile) {
          dis = 'abcdefgh'[fileOf(m.from)];
        } else if (!sameRank) {
          dis = '${rankOf(m.from) + 1}';
        } else {
          dis = squareName(m.from);
        }
      }
      text = '${kGermanLetter[piece.type]}$dis'
          '${m.captured != null ? 'x' : ''}${squareName(m.to)}';
    }
    final after = copy().._apply(m);
    if (after.isCheckmate) {
      text += '#';
    } else if (after.isInCheck(after.sideToMove)) {
      text += '+';
    }
    return text;
  }

  /// Anzahl der Zugfolgen bis Tiefe [depth] (zum Prüfen der Zuggenerierung).
  int perft(int depth) {
    if (depth == 0) return 1;
    final moves = legalMoves;
    if (depth == 1) return moves.length;
    var n = 0;
    for (final m in moves) {
      n += (copy().._apply(m)).perft(depth - 1);
    }
    return n;
  }

  static const _straight = [
    [1, 0], [-1, 0], [0, 1], [0, -1], //
  ];
  static const _diagonal = [
    [1, 1], [1, -1], [-1, 1], [-1, -1], //
  ];
  static const _kingDirs = [..._straight, ..._diagonal];
  static const _knightDirs = [
    [1, 2], [2, 1], [2, -1], [1, -2], //
    [-1, -2], [-2, -1], [-2, 1], [-1, 2],
  ];
}

// -----------------------------------------------------------------------------
// Partie (Zugfolge, Zurücknehmen, Partie-Ende)
// -----------------------------------------------------------------------------

enum GameEndReason {
  checkmate('Schachmatt', 'Checkmate'),
  stalemate('Patt', 'Stalemate'),
  fiftyMoves('50-Züge-Regel (beansprucht)', '50-move rule (claimed)'),
  repetition('Dreifache Stellungswiederholung (beansprucht)',
      'Threefold repetition (claimed)'),
  seventyFiveMoves('75-Züge-Regel', '75-move rule'),
  fivefold('Fünffache Stellungswiederholung', 'Fivefold repetition'),
  insufficientMaterial('Ungenügendes Material', 'Insufficient material'),
  antichessNoPieces('Alle Figuren losgeworden', 'All pieces given away'),
  antichessNoMoves('Kein Zug mehr möglich', 'No moves left'),
  timeout('Zeit abgelaufen', 'Time out'),
  timeoutDraw('Zeit abgelaufen, aber der Gegner kann nicht mattsetzen',
      'Time out, but the opponent cannot checkmate'),
  agreement('Remis vereinbart', 'Draw agreed'),
  resignation('Aufgabe', 'Resignation');

  const GameEndReason(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

class GameOutcome {
  const GameOutcome(this.reason, {this.winner});

  final GameEndReason reason;

  /// null = Remis
  final PieceColor? winner;

  String get title => winner == null
      ? tx('Remis', 'Draw')
      : winner == PieceColor.white
          ? tx('Weiß gewinnt', 'White wins')
          : tx('Schwarz gewinnt', 'Black wins');
  String get result => winner == null
      ? ltr('½–½')
      : ltr(winner == PieceColor.white ? '1–0' : '0–1');
}

class PlayedMove {
  const PlayedMove(this.move, this.notation);
  final ChessMove move;
  final String notation;
}

class ChessGame {
  ChessGame([ChessPosition? start])
      : _positions = [start ?? ChessPosition.initial()];

  final List<ChessPosition> _positions;
  final List<PlayedMove> _moves = [];

  ChessPosition get position => _positions.last;
  List<PlayedMove> get moves => List.unmodifiable(_moves);
  PlayedMove? get lastMove => _moves.isEmpty ? null : _moves.last;
  bool get canUndo => _moves.isNotEmpty;

  /// Alle bisherigen Stellungen der Partie (für die Engine).
  List<ChessPosition> get positions => List.unmodifiable(_positions);

  /// Stellungsschlüssel aller bisherigen Stellungen (für die Engine).
  List<String> get repetitionKeys =>
      [for (final p in _positions) p.repetitionKey];

  GameOutcome? _forced;

  /// Zeit von [loser] ist abgelaufen. Remis nur, wenn der Gegner mit
  /// keiner erlaubten Zugfolge mehr mattsetzen kann (FIDE 6.9).
  void flag(PieceColor loser) {
    if (outcome != null) return;
    final winner = loser.opposite;
    _forced = position.cannotMate(winner)
        ? const GameOutcome(GameEndReason.timeoutDraw)
        : GameOutcome(GameEndReason.timeout, winner: winner);
  }

  /// Wie oft die aktuelle Stellung schon auf dem Brett stand.
  int get repetitionCount {
    final key = position.repetitionKey;
    return _positions.where((q) => q.repetitionKey == key).length;
  }

  /// Remis kann beansprucht werden (dreifache Wiederholung oder 50 Züge
  /// ohne Schlagen und Bauernzug). Endet nicht von selbst.
  GameEndReason? get claimableDraw {
    if (outcome != null) return null;
    if (repetitionCount >= 3) return GameEndReason.repetition;
    if (position.halfmoveClock >= 100) return GameEndReason.fiftyMoves;
    return null;
  }

  /// Remis beanspruchen (nur wenn [claimableDraw] gesetzt ist).
  bool claimDraw() {
    final reason = claimableDraw;
    if (reason == null) return false;
    _forced = GameOutcome(reason);
    return true;
  }

  /// Beide Seiten einigen sich auf Remis.
  void agreeDraw() {
    if (outcome != null) return;
    _forced = const GameOutcome(GameEndReason.agreement);
  }

  /// [loser] gibt auf.
  void resign(PieceColor loser) {
    if (outcome != null) return;
    _forced = GameOutcome(GameEndReason.resignation, winner: loser.opposite);
  }

  /// Führt einen Zug aus (nur wenn erlaubt und die Partie noch läuft).
  PlayedMove? play(int from, int to, {PieceType? promotion}) {
    if (outcome != null) return null;
    final before = position;
    final after = before.copy();
    final notationBefore = before.copy();
    final move = after.play(from, to, promotion: promotion);
    if (move == null) return null;
    final played = PlayedMove(move, notationBefore.notation(move));
    _positions.add(after);
    _moves.add(played);
    return played;
  }

  void undo() {
    _forced = null;
    if (!canUndo) return;
    _positions.removeLast();
    _moves.removeLast();
  }

  /// Ergebnis, sobald die Partie vorbei ist, sonst null.
  GameOutcome? get outcome {
    if (_forced != null) return _forced;
    final p = position;
    if (p.antichess) {
      // Wer am Zug ist und nicht mehr ziehen kann, hat gewonnen.
      if (p.legalMoves.isEmpty) {
        return GameOutcome(
            p.pieceCount(p.sideToMove) == 0
                ? GameEndReason.antichessNoPieces
                : GameEndReason.antichessNoMoves,
            winner: p.sideToMove);
      }
    }
    if (p.isCheckmate) {
      return GameOutcome(GameEndReason.checkmate,
          winner: p.sideToMove.opposite);
    }
    if (p.isStalemate) return const GameOutcome(GameEndReason.stalemate);
    if (p.isInsufficientMaterial) {
      return const GameOutcome(GameEndReason.insufficientMaterial);
    }
    // Automatisch erst bei 75 Zügen bzw. fünffacher Wiederholung;
    // 50 Züge und dreifache Wiederholung muss ein Spieler beanspruchen.
    if (p.halfmoveClock >= 150) {
      return const GameOutcome(GameEndReason.seventyFiveMoves);
    }
    if (repetitionCount >= 5) {
      return const GameOutcome(GameEndReason.fivefold);
    }
    return null;
  }
}
