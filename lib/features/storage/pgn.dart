/// PGN (Portable Game Notation): Standardformat für Schachpartien.
/// Wird von allen Schachprogrammen und -seiten gelesen (englische Notation).
library;

import '../board/chess_position.dart';

const _germanToEnglish = {'D': 'Q', 'T': 'R', 'L': 'B', 'S': 'N', 'K': 'K'};

/// Deutsche Kurznotation ("Sf3", "e8=D+", "0-0") -> englische SAN
/// ("Nf3", "e8=Q+", "O-O").
String toEnglishSan(String german) {
  if (german.startsWith('0-0')) return german.replaceAll('0', 'O');
  var s = german;
  final first = _germanToEnglish[s[0]];
  if (first != null) s = first + s.substring(1);
  final eq = s.indexOf('=');
  if (eq >= 0 && eq + 1 < s.length) {
    final promo = _germanToEnglish[s[eq + 1]] ?? s[eq + 1];
    s = s.substring(0, eq + 1) + promo + s.substring(eq + 2);
  }
  return s;
}

String pgnResult(GameOutcome? outcome) => switch (outcome) {
  null => '*',
  GameOutcome(winner: null) => '1/2-1/2',
  GameOutcome(winner: PieceColor.white) => '1-0',
  _ => '0-1',
};

String _date(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}.${t.month.toString().padLeft(2, '0')}'
    '.${t.day.toString().padLeft(2, '0')}';

String _escape(String s) => s.replaceAll(r'\', r'\\').replaceAll('"', r'\"');

/// Baut eine PGN-Partie.
String buildPgn({
  required ChessGame game,
  required String white,
  required String black,
  required DateTime date,
  GameOutcome? outcome,
  int? timeBase,
  int? timeIncrement,
  String? result,
  String? site,
}) {
  final start = game.positions.first;
  result ??= pgnResult(outcome);
  final tags = <String, String>{
    'Event': 'ChessRegent',
    'Site': site ?? 'ChessRegent App',
    'Date': _date(date),
    'Round': '-',
    'White': white,
    'Black': black,
    'Result': result,
    if (start.chess960) 'Variant': 'Chess960',
    if (start.antichess) 'Variant': 'Antichess',
    if (start.chess960 ||
        (!start.antichess && start.toFen() != ChessPosition.initialFen)) ...{
      'SetUp': '1',
      'FEN': start.toFen(),
    },
    'TimeControl': timeBase == null ? '-' : '$timeBase+${timeIncrement ?? 0}',
    if (outcome != null)
      'Termination': switch (outcome.reason) {
        GameEndReason.timeout || GameEndReason.timeoutDraw => 'time forfeit',
        _ => 'normal',
      },
  };

  final buf = StringBuffer();
  tags.forEach((k, v) => buf.writeln('[$k "${_escape(v)}"]'));
  buf.writeln();

  final tokens = <String>[];
  var moveNo = start.fullmoveNumber;
  var whiteToMove = start.sideToMove == PieceColor.white;
  final moves = game.moves;
  for (var i = 0; i < moves.length; i++) {
    if (whiteToMove) {
      tokens.add('$moveNo.');
    } else if (i == 0) {
      tokens.add('$moveNo...');
    }
    tokens.add(toEnglishSan(moves[i].notation));
    if (!whiteToMove) moveNo++;
    whiteToMove = !whiteToMove;
  }
  tokens.add(result);

  var line = '';
  for (final t in tokens) {
    if (line.isNotEmpty && line.length + 1 + t.length > 79) {
      buf.writeln(line);
      line = t;
    } else {
      line = line.isEmpty ? t : '$line $t';
    }
  }
  buf.writeln(line);
  return buf.toString();
}
