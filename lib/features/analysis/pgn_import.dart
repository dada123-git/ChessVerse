/// Fremde Partien einlesen: PGN (mit oder ohne Kopfzeilen) oder FEN.
/// Akzeptiert englische (Nf3) und deutsche (Sf3) Notation.
library;

import '../board/chess_position.dart';
import '../../core/l10n/strings.dart';

class ImportedGame {
  ImportedGame(this.game, this.headers);

  final ChessGame game;
  final Map<String, String> headers;

  String get white => headers['White'] ?? tx('Weiß', 'White');
  String get black => headers['Black'] ?? tx('Schwarz', 'Black');
  String? get result => headers['Result'];
}

class ImportException implements Exception {
  ImportException(this.message);
  final String message;
  @override
  String toString() => message;
}

final _fenLike = RegExp(
  r'^\s*[pnbrqkPNBRQK1-8]+(/[pnbrqkPNBRQK1-8]+){7}\s+[wb]\b',
);
final _header = RegExp(r'^\s*\[(\w+)\s+"((?:[^"\\]|\\.)*)"\s*\]\s*$');
final _san = RegExp(
  r'^([KQRBNDTLS])?([a-h])?([1-8])?x?([a-h][1-8])(?:=?([QRBNDTLS]))?$',
);

const _pieceLetters = {
  'K': PieceType.king,
  'Q': PieceType.queen,
  'D': PieceType.queen,
  'R': PieceType.rook,
  'T': PieceType.rook,
  'B': PieceType.bishop,
  'L': PieceType.bishop,
  'N': PieceType.knight,
  'S': PieceType.knight,
};

/// Liest PGN- oder FEN-Text. Wirft [ImportException] mit einer
/// verständlichen Meldung, wenn etwas nicht passt.
ImportedGame importGame(String text) {
  final input = text.trim();
  if (input.isEmpty) throw ImportException(tx('Das Feld ist leer.', 'The field is empty.'));

  // Nur eine Stellung (FEN)?
  if (_fenLike.hasMatch(input) && !input.contains('\n')) {
    try {
      final p = ChessPosition.fromFen(input);
      _checkKings(p);
      return ImportedGame(ChessGame(p), {'FEN': input});
    } catch (e) {
      if (e is ImportException) rethrow;
      throw ImportException(tx('Die FEN-Stellung ist ungültig.', 'The FEN position is invalid.'));
    }
  }

  final headers = <String, String>{};
  final body = StringBuffer();
  for (final line in input.split(RegExp(r'\r?\n'))) {
    final m = _header.firstMatch(line);
    if (m != null) {
      headers[m.group(1)!] = m.group(2)!.replaceAll(r'\"', '"');
    } else {
      body.writeln(line);
    }
  }

  final chess960 = (headers['Variant'] ?? '').toLowerCase().contains('960');
  ChessPosition start;
  try {
    start = headers['FEN'] != null
        ? ChessPosition.fromFen(headers['FEN']!, chess960: chess960)
        : ChessPosition.initial();
  } catch (_) {
    throw ImportException(
      tx('Die Start-Stellung (FEN) ist ungültig.', 'The starting position (FEN) is invalid.'),
    );
  }
  _checkKings(start);
  final game = ChessGame(start);

  for (final token in _tokens(body.toString())) {
    final pos = game.position;
    final move = _findMove(pos, token);
    if (move == null) {
      final n = pos.fullmoveNumber;
      final dots = pos.sideToMove == PieceColor.white ? '.' : '...';
      throw ImportException(
        tx(
          'Zug „$token“ ($n$dots) passt nicht zur Stellung.',
          'Move "$token" ($n$dots) does not fit the position.',
        ),
      );
    }
    game.play(move.from, move.to, promotion: move.promotion);
  }
  if (game.moves.isEmpty && headers['FEN'] == null) {
    throw ImportException(tx('Keine Züge gefunden.', 'No moves found.'));
  }
  return ImportedGame(game, headers);
}

void _checkKings(ChessPosition p) {
  var w = 0, b = 0;
  for (var sq = 0; sq < 64; sq++) {
    final piece = p.pieceAt(sq);
    if (piece?.type == PieceType.king) {
      piece!.color == PieceColor.white ? w++ : b++;
    }
  }
  if (w != 1 || b != 1) {
    throw ImportException(
      tx('Jede Seite braucht genau einen König.', 'Each side needs exactly one king.'),
    );
  }
}

/// Zerlegt den Zugtext in einzelne Züge (ohne Nummern, Kommentare,
/// Varianten, Bewertungszeichen und Ergebnis).
List<String> _tokens(String text) {
  var s = text;
  s = s.replaceAll(RegExp(r'\{[^}]*\}'), ' '); // {Kommentare}
  s = s.replaceAll(RegExp(r';[^\n]*'), ' '); // ; Kommentare
  // (Varianten) – auch verschachtelt
  var prev = '';
  while (prev != s) {
    prev = s;
    s = s.replaceAll(RegExp(r'\([^()]*\)'), ' ');
  }
  s = s.replaceAll(RegExp(r'\$\d+'), ' '); // $1 usw.
  final out = <String>[];
  for (var t in s.split(RegExp(r'\s+'))) {
    if (t.isEmpty) continue;
    t = t.replaceFirst(RegExp(r'^\d+\.+'), ''); // "12." / "12..." / "1.e4"
    if (t.isEmpty) continue;
    if (const {'1-0', '0-1', '1/2-1/2', '½-½', '*'}.contains(t)) continue;
    t = t.replaceAll(RegExp(r'[+#!?]+$'), '');
    if (t.isEmpty) continue;
    out.add(t);
  }
  return out;
}

ChessMove? _findMove(ChessPosition pos, String token) {
  final legal = pos.legalMoves;
  final t = token.replaceAll('0', 'O');
  if (t == 'O-O' || t == 'O-O-O') {
    final kingSide = t == 'O-O';
    for (final m in legal) {
      if (m.isCastling && m.castleKingSide == kingSide) return m;
    }
    return null;
  }
  // Koordinaten-Schreibweise (e2e4, e7e8q)?
  final uci = RegExp(r'^([a-h][1-8])([a-h][1-8])([qrbn])?$').firstMatch(token);
  if (uci != null) {
    for (final m in legal) {
      if (m.uci == token) return m;
    }
  }
  final m = _san.firstMatch(token);
  if (m == null) return null;
  final type = m.group(1) == null ? PieceType.pawn : _pieceLetters[m.group(1)]!;
  final fromFile = m.group(2);
  final fromRank = m.group(3);
  final to = parseSquare(m.group(4)!);
  final promo = m.group(5) == null ? null : _pieceLetters[m.group(5)];
  final candidates = legal.where((mv) {
    if (mv.isCastling) return false;
    if (mv.to != to) return false;
    if (pos.pieceAt(mv.from)?.type != type) return false;
    if (fromFile != null && 'abcdefgh'[fileOf(mv.from)] != fromFile) {
      return false;
    }
    if (fromRank != null && '${rankOf(mv.from) + 1}' != fromRank) return false;
    if (mv.promotion != promo) return false;
    return true;
  }).toList();
  return candidates.length == 1 ? candidates.first : null;
}
