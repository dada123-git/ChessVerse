/// Erkennt taktische Motive in Rätseln (Gabel, Fesselung, Spieß, Abzug,
/// Doppelschach, Grundreihenmatt, ersticktes Matt).
///
/// Wird beim Erzeugen der Rätsel benutzt (tool/classify_puzzles.dart) und in
/// Tests. Alles mit der eigenen Schach-Logik, ohne fremde Bibliotheken.
library;

import '../board/chess_position.dart';

const _value = {
  PieceType.pawn: 1,
  PieceType.knight: 3,
  PieceType.bishop: 3,
  PieceType.rook: 5,
  PieceType.queen: 9,
  PieceType.king: 100,
};

int pieceValue(PieceType t) => _value[t]!;

const _knight = [(1, 2), (2, 1), (2, -1), (1, -2), (-1, -2), (-2, -1), (-2, 1), (-1, 2)];
const _kingDirs = [(1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)];
const _straight = [(1, 0), (-1, 0), (0, 1), (0, -1)];
const _diagonal = [(1, 1), (1, -1), (-1, 1), (-1, -1)];

List<(int, int)> _rays(PieceType t) => switch (t) {
      PieceType.rook => _straight,
      PieceType.bishop => _diagonal,
      PieceType.queen => _kingDirs,
      _ => const [],
    };

bool _on(int f, int r) => f >= 0 && f < 8 && r >= 0 && r < 8;

/// Felder, die die Figur auf [sq] angreift (Schlagfelder).
List<int> attacksFrom(ChessPosition p, int sq) {
  final piece = p.pieceAt(sq);
  if (piece == null) return const [];
  final f = fileOf(sq), r = rankOf(sq);
  final out = <int>[];
  switch (piece.type) {
    case PieceType.pawn:
      final dir = piece.color == PieceColor.white ? 1 : -1;
      for (final df in const [-1, 1]) {
        if (_on(f + df, r + dir)) out.add(squareOf(f + df, r + dir));
      }
    case PieceType.knight:
      for (final (df, dr) in _knight) {
        if (_on(f + df, r + dr)) out.add(squareOf(f + df, r + dr));
      }
    case PieceType.king:
      for (final (df, dr) in _kingDirs) {
        if (_on(f + df, r + dr)) out.add(squareOf(f + df, r + dr));
      }
    default:
      for (final (df, dr) in _rays(piece.type)) {
        var ff = f + df, rr = r + dr;
        while (_on(ff, rr)) {
          final s = squareOf(ff, rr);
          out.add(s);
          if (p.pieceAt(s) != null) break;
          ff += df;
          rr += dr;
        }
      }
  }
  return out;
}

/// Alle Figuren von [by], die [target] angreifen.
List<int> attackersOf(ChessPosition p, int target, PieceColor by) => [
      for (var sq = 0; sq < 64; sq++)
        if (p.pieceAt(sq)?.color == by && attacksFrom(p, sq).contains(target)) sq,
    ];

bool _defended(ChessPosition p, int sq, PieceColor owner) => attackersOf(p, sq, owner).isNotEmpty;

/// Motive eines Spielerzugs [m] in Stellung [before] (beste zuerst).
List<String> motifsOfMove(ChessPosition before, ChessMove m) {
  final me = before.sideToMove;
  final them = me.opposite;
  final after = before.after(m);
  final moved = after.pieceAt(m.to);
  if (moved == null) return const [];
  final out = <String>[];
  final king = after.kingSquare(them);

  // Doppelschach
  if (king != null && attackersOf(after, king, me).length >= 2) out.add('doubleCheck');

  // Schlägt der Zug schon eine Figur, ist das Material der eigentliche Grund
  // (keine Gabel/Fesselung, nur „Figur gewinnen“).
  final grabs = m.captured != null && pieceValue(m.captured!.type) >= 3;

  // Gabel: die gezogene Figur greift zwei lohnende Ziele an.
  final myValue = pieceValue(moved.type);
  var targets = 0;
  for (final t in attacksFrom(after, m.to)) {
    final victim = after.pieceAt(t);
    if (victim == null || victim.color != them) continue;
    final v = pieceValue(victim.type);
    if (victim.type == PieceType.king ||
        v > myValue ||
        (v >= 3 && !_defended(after, t, them))) {
      targets++;
    }
  }
  final safe = !_defended(after, m.to, them) ||
      attackersOf(after, m.to, them).every((a) => pieceValue(after.pieceAt(a)!.type) >= myValue);
  if (targets >= 2 && safe && !grabs) out.add('fork');

  // Abzug: eine ANDERE eigene Figur greift jetzt ein lohnendes Ziel an,
  // weil die gezogene Figur aus dem Weg ist.
  var discovered = false;
  for (var sq = 0; sq < 64 && !discovered; sq++) {
    final piece = after.pieceAt(sq);
    if (sq == m.to || piece == null || piece.color != me || _rays(piece.type).isEmpty) continue;
    for (final t in attacksFrom(after, sq)) {
      final victim = after.pieceAt(t);
      if (victim == null || victim.color != them) continue;
      if (victim.type != PieceType.king && pieceValue(victim.type) < 3) continue;
      if (!attacksFrom(before, sq).contains(t) && _between(sq, t).contains(m.from)) {
        discovered = true;
        break;
      }
    }
  }
  if (discovered) out.add('discoveredAttack');

  // Fesselung und Spieß: die gezogene Linienfigur „durchleuchtet“ zwei Gegner.
  for (final (df, dr) in grabs ? const <(int, int)>[] : _rays(moved.type)) {
    final line = _lineFrom(after, m.to, df, dr, 2);
    if (line.length < 2) continue;
    final a = after.pieceAt(line[0])!, b = after.pieceAt(line[1])!;
    if (a.color != them || b.color != them) continue;
    final va = pieceValue(a.type), vb = pieceValue(b.type);
    if (vb > va && va >= 3 && va < myValue + 3 && !out.contains('pin')) {
      out.add('pin');
    } else if (va > vb && vb >= 3 && (a.type == PieceType.king || va > myValue) &&
        !out.contains('skewer')) {
      out.add('skewer');
    }
  }
  return out;
}

/// Die ersten [n] Figuren auf einer Linie ab [from] (ohne [from]).
List<int> _lineFrom(ChessPosition p, int from, int df, int dr, int n) {
  final out = <int>[];
  var f = fileOf(from) + df, r = rankOf(from) + dr;
  while (_on(f, r) && out.length < n) {
    final s = squareOf(f, r);
    if (p.pieceAt(s) != null) out.add(s);
    f += df;
    r += dr;
  }
  return out;
}

/// Felder zwischen zwei Feldern auf einer Linie (leer, wenn keine Linie).
List<int> _between(int a, int b) {
  final df = (fileOf(b) - fileOf(a)).sign, dr = (rankOf(b) - rankOf(a)).sign;
  final dx = (fileOf(b) - fileOf(a)).abs(), dy = (rankOf(b) - rankOf(a)).abs();
  if (!(dx == 0 || dy == 0 || dx == dy)) return const [];
  final out = <int>[];
  var f = fileOf(a) + df, r = rankOf(a) + dr;
  while (squareOf(f, r) != b) {
    out.add(squareOf(f, r));
    f += df;
    r += dr;
  }
  return out;
}

/// Mattbild nach dem letzten Zug: Grundreihenmatt oder ersticktes Matt.
String? mateMotif(ChessPosition beforeLast, ChessMove last) {
  final after = beforeLast.after(last);
  if (!after.isCheckmate) return null;
  final loser = after.sideToMove;
  final king = after.kingSquare(loser)!;
  final piece = after.pieceAt(last.to)!;
  // Erstickt: Springer setzt matt, alle Nachbarfelder vom eigenen Lager besetzt.
  if (piece.type == PieceType.knight) {
    final f = fileOf(king), r = rankOf(king);
    final blocked = _kingDirs
        .where((d) => _on(f + d.$1, r + d.$2))
        .every((d) => after.pieceAt(squareOf(f + d.$1, r + d.$2))?.color == loser);
    if (blocked) return 'smotheredMate';
  }
  // Grundreihe: König auf der eigenen Grundreihe, Matt durch Turm/Dame auf dieser Reihe.
  final home = loser == PieceColor.white ? 0 : 7;
  if (rankOf(king) == home &&
      rankOf(last.to) == home &&
      (piece.type == PieceType.rook || piece.type == PieceType.queen)) {
    return 'backRankMate';
  }
  return null;
}

/// Motive eines ganzen Rätsels: Start-FEN und UCI-Lösung (Spieler zuerst).
List<String> classifyPuzzle(String fen, List<String> moves) {
  var p = ChessPosition.fromFen(fen);
  final found = <String>[];
  for (var i = 0; i < moves.length; i++) {
    final m = p.legalMoves.where((x) => x.uci == moves[i]).firstOrNull;
    if (m == null) break;
    if (i.isEven) {
      for (final t in motifsOfMove(p, m)) {
        if (!found.contains(t)) found.add(t);
      }
      if (i == moves.length - 1) {
        final mm = mateMotif(p, m);
        if (mm != null && !found.contains(mm)) found.insert(0, mm);
      }
    }
    p = p.after(m);
  }
  // Reihenfolge nach Wichtigkeit.
  const order = [
    'smotheredMate', 'backRankMate', 'doubleCheck', 'fork', 'discoveredAttack', 'skewer', 'pin'
  ];
  found.sort((a, b) => order.indexOf(a).compareTo(order.indexOf(b)));
  return found;
}
