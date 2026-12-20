/// Erklärungen zu Rätseln: warum der Lösungszug richtig ist, warum ein
/// anderer Zug falsch oder schwächer ist und welches taktische Motiv
/// dahintersteckt. Alles mit der eigenen Schach-Logik, ohne Engine, damit
/// die Erklärung sofort da ist.
library;

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';
import '../coach/coach_analyst.dart' show loosePieces;
import 'motifs.dart';
import 'puzzle.dart';

/// Eine Zeile der Erklärung. [good] = Lösungszug, [opponent] = Antwort des
/// Gegners, sonst allgemeine Information.
class ExplainLine {
  const ExplainLine(this.text, {this.move, this.good = false, this.opponent = false});
  final String text;

  /// Zug in Anzeige-Notation (z. B. „Sf7+“), falls die Zeile zu einem Zug gehört.
  final String? move;
  final bool good;
  final bool opponent;
}

String _noun(PieceType t) => switch (t) {
      PieceType.pawn => tx('Bauer', 'pawn'),
      PieceType.knight => tx('Springer', 'knight'),
      PieceType.bishop => tx('Läufer', 'bishop'),
      PieceType.rook => tx('Turm', 'rook'),
      PieceType.queen => tx('Dame', 'queen'),
      PieceType.king => tx('König', 'king'),
    };

/// „den Springer“ / „die Dame“ / „den Bauern“ (Akkusativ).
String _acc(PieceType t) {
  if (isEnglish) return 'the ${_noun(t)}';
  return switch (t) {
    PieceType.queen => 'die Dame',
    PieceType.pawn => 'den Bauern',
    _ => 'den ${_noun(t)}',
  };
}

/// „der Springer“ / „die Dame“ (Nominativ).
String _nom(PieceType t) {
  if (isEnglish) return 'the ${_noun(t)}';
  return t == PieceType.queen ? 'die Dame' : 'der ${_noun(t)}';
}

String _mv(ChessPosition p, ChessMove m) => san(p.notation(m));

ChessMove? _uci(ChessPosition p, String uci) =>
    p.legalMoves.where((m) => m.uci == uci).firstOrNull;

/// Materialbilanz aus Sicht von [c] (Bauer 1, Leichtfigur 3, Turm 5, Dame 9).
int materialOf(ChessPosition p, PieceColor c) {
  var sum = 0;
  for (var s = 0; s < 64; s++) {
    final x = p.pieceAt(s);
    if (x == null || x.type == PieceType.king) continue;
    sum += x.color == c ? pieceValue(x.type) : -pieceValue(x.type);
  }
  return sum;
}

String _motifText(String motif, ChessPosition after, ChessMove m) {
  final piece = after.pieceAt(m.to);
  final who = piece == null ? '' : _nom(piece.type);
  switch (motif) {
    case 'fork':
      final targets = [
        for (final t in attacksFrom(after, m.to))
          if (after.pieceAt(t) != null &&
              after.pieceAt(t)!.color != piece?.color &&
              pieceValue(after.pieceAt(t)!.type) >= 3)
            '${_noun(after.pieceAt(t)!.type)} ${squareName(t)}'
      ];
      return tx(
          'Gabel: $who greift ${targets.join(' und ')} gleichzeitig an. Der Gegner kann nur eine Figur retten.',
          'Fork: $who attacks ${targets.join(' and ')} at once. Only one can be saved.');
    case 'pin':
      return tx(
          'Fesselung: Die angegriffene Figur darf nicht wegziehen, weil dahinter eine wertvollere Figur steht.',
          'Pin: the attacked piece cannot move away because a more valuable piece stands behind it.');
    case 'skewer':
      return tx(
          'Spieß: Die wertvolle Figur muss ausweichen, danach fällt die Figur dahinter.',
          'Skewer: the valuable piece has to move, then the piece behind it falls.');
    case 'discoveredAttack':
      return tx(
          'Abzug: Die gezogene Figur gibt eine Linie frei. Jetzt greifen zwei Figuren gleichzeitig an.',
          'Discovered attack: the moved piece opens a line, so two pieces attack at once.');
    case 'doubleCheck':
      return tx(
          'Doppelschach: Zwei Figuren geben Schach. Blocken oder Schlagen hilft nicht, der König muss ziehen.',
          'Double check: two pieces give check. Blocking or capturing does not help, the king must move.');
    case 'backRankMate':
      return tx(
          'Grundreihenmatt: Der König ist hinter den eigenen Bauern eingesperrt.',
          'Back-rank mate: the king is locked in behind its own pawns.');
    case 'smotheredMate':
      return tx(
          'Ersticktes Matt: Die eigenen Figuren nehmen dem König alle Fluchtfelder.',
          'Smothered mate: the king\'s own pieces take away all escape squares.');
  }
  return PuzzleTheme.parse(motif).explanation;
}

/// Begründung für einen einzelnen Zug des Lösers in [before].
String _whyGood(ChessPosition before, ChessMove m, {required bool last}) {
  final after = before.after(m);
  final me = before.sideToMove;
  final parts = <String>[];
  if (after.isCheckmate) {
    final mm = mateMotif(before, m);
    parts.add(tx('Schachmatt! Der König kann nicht mehr fliehen, nichts kann dazwischenziehen und der Angreifer kann nicht geschlagen werden.',
        'Checkmate! The king cannot escape, nothing can block and the attacker cannot be captured.'));
    if (mm != null) parts.add(_motifText(mm, after, m));
    return parts.join(' ');
  }
  final cap = m.captured;
  if (cap != null) {
    final defended = before.isAttacked(m.to, me.opposite);
    parts.add(defended
        ? tx('Schlägt ${_acc(cap.type)} – der Tausch lohnt sich.',
            'Captures ${_acc(cap.type)} – the trade pays off.')
        : tx('Schlägt ${_acc(cap.type)}, ${cap.type == PieceType.queen ? 'die' : 'der'} nicht gedeckt war.',
            'Takes ${_acc(cap.type)}, which was not defended.'));
  }
  if (m.promotion != null) {
    parts.add(tx('Der Bauer wird zur ${_noun(m.promotion!)}.',
        'The pawn becomes a ${_noun(m.promotion!)}.'));
  }
  if (after.isInCheck(after.sideToMove)) {
    parts.add(tx('Schach! Der Gegner muss zuerst seinen König retten und hat keine Zeit für eigene Pläne.',
        'Check! The opponent must save the king first and has no time for own plans.'));
  }
  for (final motif in motifsOfMove(before, m)) {
    parts.add(_motifText(motif, after, m));
  }
  if (parts.isEmpty) {
    parts.add(last
        ? tx('Ein ruhiger Zug, der eine Drohung aufstellt, gegen die es keine gute Verteidigung gibt.',
            'A quiet move that creates a threat with no good defence.')
        : tx('Bereitet den nächsten Schlag vor – achte auf die Antwort des Gegners.',
            'Prepares the next blow – watch the opponent\'s reply.'));
  }
  return parts.join(' ');
}

String _whyReply(ChessPosition before, ChessMove m) {
  final n = before.legalMoves.length;
  final after = before.after(m);
  if (n == 1) {
    return tx('Der einzige legale Zug.', 'The only legal move.');
  }
  if (before.isInCheck(before.sideToMove)) {
    return m.from == before.kingSquare(before.sideToMove)
        ? tx('Der König muss aus dem Schach.', 'The king has to get out of check.')
        : tx('Wehrt das Schach ab – die beste Verteidigung.',
            'Parries the check – the best defence.');
  }
  if (m.captured != null) {
    return tx('Schlägt zurück, sonst wäre noch mehr verloren.',
        'Takes back, otherwise even more would be lost.');
  }
  if (after.isInCheck(after.sideToMove)) {
    return tx('Ein Zwischenschach, das aber nichts rettet.',
        'An in-between check that does not save anything.');
  }
  return tx('Die zäheste Verteidigung.', 'The most stubborn defence.');
}

/// Komplette Lösung Schritt für Schritt mit Begründungen.
List<ExplainLine> explainSolution(Puzzle p) {
  final out = <ExplainLine>[];
  var pos = p.start;
  final solver = p.solver;
  final startMat = materialOf(pos, solver);
  for (var i = 0; i < p.moves.length; i++) {
    final m = _uci(pos, p.moves[i]);
    if (m == null) break;
    final txt = _mv(pos, m);
    if (i.isEven) {
      out.add(ExplainLine(_whyGood(pos, m, last: i == p.moves.length - 1),
          move: txt, good: true));
    } else {
      out.add(ExplainLine(_whyReply(pos, m), move: txt, opponent: true));
    }
    pos = pos.after(m);
  }
  if (pos.isCheckmate) {
    out.add(ExplainLine(tx('Ergebnis: Matt – die Partie ist gewonnen.',
        'Result: checkmate – the game is won.')));
  } else {
    final gain = materialOf(pos, solver) - startMat;
    if (gain > 0) {
      out.add(ExplainLine(tx(
          'Ergebnis: Du gewinnst $gain ${gain == 1 ? 'Bauerneinheit' : 'Bauerneinheiten'} Material.',
          'Result: you win $gain ${gain == 1 ? 'point' : 'points'} of material.')));
    }
  }
  return out;
}

/// Warum [wrong] schlechter ist als der Lösungszug [best] in [before].
///
/// Mit [revealBest] = false (Rätsel läuft noch) wird der Lösungszug nicht
/// verraten.
List<String> explainWrong(ChessPosition before, ChessMove wrong, ChessMove best,
    {bool mateExpected = false, bool revealBest = true}) {
  final out = <String>[];
  final me = before.sideToMove;
  final after = before.after(wrong);
  final w = _mv(before, wrong);

  if (after.isStalemate) {
    return [
      tx('$w ist Patt – der Gegner hat keinen Zug mehr, aber steht nicht im Schach. Das wäre nur Remis.',
          '$w is stalemate – the opponent has no move but is not in check. That is only a draw.')
    ];
  }

  // Lässt der Zug ein Matt zu?
  for (final r in after.legalMoves) {
    if (after.after(r).isCheckmate) {
      out.add(tx('Nach $w setzt der Gegner mit ${_mv(after, r)} matt.',
          'After $w the opponent mates with ${_mv(after, r)}.'));
      break;
    }
  }

  // Hängt danach eine eigene Figur, die vorher sicher war?
  if (out.isEmpty) {
    final before0 = {for (final l in loosePieces(before.after(best), me)) l.square};
    for (final l in loosePieces(after, me)) {
      if (pieceValue(l.piece.type) < 3 || before0.contains(l.square)) continue;
      out.add(tx(
          'Nach $w ist ${_nom(l.piece.type)} auf ${squareName(l.square)} ungeschützt: '
              'Der Gegner schlägt mit ${_mv(after, l.attacker)}.',
          'After $w ${_nom(l.piece.type)} on ${squareName(l.square)} is loose: '
              'the opponent takes with ${_mv(after, l.attacker)}.'));
      break;
    }
  }

  // Schlagzug, der eine gedeckte Figur mit einer wertvolleren schlägt.
  final cap = wrong.captured;
  final mover = before.pieceAt(wrong.from);
  if (cap != null && mover != null &&
      after.isAttacked(wrong.to, me.opposite) &&
      pieceValue(mover.type) > pieceValue(cap.type)) {
    out.add(tx(
        '$w schlägt zwar ${_acc(cap.type)}, aber das Feld ist gedeckt – du verlierst ${_acc(mover.type)} für weniger Material.',
        '$w takes ${_acc(cap.type)}, but the square is defended – you give up ${_acc(mover.type)} for less.'));
  }

  // Schach ohne Folgen.
  if (after.isInCheck(after.sideToMove) && !after.isCheckmate && out.isEmpty) {
    out.add(tx('$w gibt zwar Schach, aber der König entkommt und der Angriff verpufft.',
        '$w gives check, but the king escapes and the attack fizzles out.'));
  }

  if (out.isEmpty) {
    out.add(tx(
        '$w setzt den Gegner nicht unter Druck: Er hat Zeit, seine Figuren in Sicherheit zu bringen.',
        '$w puts no pressure on the opponent: there is time to bring the pieces to safety.'));
  }
  if (!revealBest) {
    if (mateExpected) {
      out.add(tx('Hier gibt es ein Matt – suche nach Schachgeboten.',
          'There is a mate here – look for checks.'));
    }
    return out;
  }
  final bestTxt = _mv(before, best);
  if (mateExpected) {
    out.add(tx('Damit verpasst du das Matt. Mit $bestTxt wäre der König nicht mehr zu retten.',
        'You miss the mate. With $bestTxt the king could not be saved.'));
  } else {
    final why = _whyGood(before, best, last: false);
    out.add(tx('Stärker ist $bestTxt: $why', 'Stronger is $bestTxt: $why'));
  }
  return out;
}

/// Naheliegende Alternativen in der Startstellung (andere Schach- und
/// Schlagzüge) und warum sie schwächer sind. Höchstens [max] Stück.
List<(String, List<String>)> explainAlternatives(Puzzle p, {int max = 3}) {
  final pos = p.start;
  final best = _uci(pos, p.moves.first);
  if (best == null) return const [];
  final cands = <ChessMove>[
    for (final m in pos.legalMoves)
      if (m != best && (m.captured != null || pos.after(m).isInCheck(pos.after(m).sideToMove))) m
  ];
  // Schlagzüge mit wertvoller Beute zuerst.
  cands.sort((a, b) => (b.captured == null ? 0 : pieceValue(b.captured!.type))
      .compareTo(a.captured == null ? 0 : pieceValue(a.captured!.type)));
  return [
    for (final m in cands.take(max))
      (_mv(pos, m), explainWrong(pos, m, best, mateExpected: p.theme.isMate)
          .where((s) => !s.startsWith(tx('Stärker ist', 'Stronger is')) &&
              !s.startsWith(tx('Damit verpasst', 'You miss')))
          .toList())
  ];
}
