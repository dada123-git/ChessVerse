/// Schachrätsel: Datenmodell und Ablauf einer Aufgabe (ohne Oberfläche).
library;

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';

/// Art eines Rätsels.
enum PuzzleTheme {
  mate1('Matt in 1', 'Mate in 1',
      'Setze den König mit einem einzigen Zug matt.',
      'Checkmate the king in a single move.'),
  mate2('Matt in 2', 'Mate in 2',
      'Finde die Zugfolge, die in zwei Zügen mattsetzt. Der Gegner verteidigt sich bestmöglich.',
      'Find the sequence that mates in two moves. Your opponent defends as well as possible.'),
  mate3('Matt in 3', 'Mate in 3',
      'Matt in drei Zügen. Denk an Schachgebote und daran, wohin der König fliehen kann.',
      'Mate in three moves. Think about checks and where the king can escape.'),
  hanging('Freie Figur', 'Hanging piece',
      'Eine gegnerische Figur ist ungeschützt. Finde den Zug, der sie gewinnt.',
      'An enemy piece is unprotected. Find the move that wins it.'),
  check('Taktik mit Schach', 'Tactic with check',
      'Ein Schachgebot leitet einen Materialgewinn ein.',
      'A check starts a combination that wins material.'),
  material('Material gewinnen', 'Win material',
      'Finde den Zug, der Material gewinnt. Er ist nicht unbedingt ein Schlagzug.',
      'Find the move that wins material. It is not necessarily a capture.'),
  promotion('Umwandlung', 'Promotion',
      'Ein Bauer kann zur Dame werden.',
      'A pawn can become a queen.'),
  fork('Gabel', 'Fork',
      'Eine Figur greift zwei gegnerische Figuren gleichzeitig an. Nur eine kann gerettet werden.',
      'One piece attacks two enemy pieces at once. Only one can be saved.'),
  pin('Fesselung', 'Pin',
      'Eine Figur darf nicht wegziehen, weil dahinter etwas Wertvolleres steht.',
      'A piece cannot move away because something more valuable stands behind it.'),
  skewer('Spieß', 'Skewer',
      'Eine wertvolle Figur wird angegriffen. Weicht sie aus, fällt die Figur dahinter.',
      'A valuable piece is attacked. When it moves away, the piece behind it falls.'),
  discoveredAttack('Abzugsangriff', 'Discovered attack',
      'Eine Figur zieht weg und gibt die Linie für eine andere frei, die nun angreift.',
      'One piece moves away and opens the line for another piece to attack.'),
  doubleCheck('Doppelschach', 'Double check',
      'Zwei Figuren geben gleichzeitig Schach. Der König muss ziehen.',
      'Two pieces give check at once. The king has to move.'),
  backRankMate('Grundreihenmatt', 'Back-rank mate',
      'Der König steht hinter seinen eigenen Bauern gefangen. Ein Turm oder die Dame setzt auf der Grundreihe matt.',
      'The king is trapped behind its own pawns. A rook or queen mates on the back rank.'),
  smotheredMate('Ersticktes Matt', 'Smothered mate',
      'Der König ist von eigenen Figuren eingesperrt. Ein Springer setzt matt.',
      'The king is boxed in by its own pieces. A knight delivers mate.'),
  own('Aus deiner Partie', 'From your game',
      'Diese Stellung stammt aus deiner Partie. Dort hast du einen schwächeren Zug gespielt. Finde den besseren.',
      'This position is from one of your games. You played a weaker move there. Find the better one.');

  const PuzzleTheme(this._de, this._en, this._hintDe, this._hintEn);
  final String _de;
  final String _en;
  final String _hintDe;
  final String _hintEn;

  String get label => tx(_de, _en);
  String get explanation => tx(_hintDe, _hintEn);

  bool get isMate =>
      this == mate1 || this == mate2 || this == mate3 || this == backRankMate || this == smotheredMate;

  /// Taktisches Motiv (für eigene Filter und Erklärungen).
  bool get isMotif => motifs.contains(this);
  static const motifs = [fork, pin, skewer, discoveredAttack, doubleCheck, backRankMate, smotheredMate];

  static PuzzleTheme parse(String name) => PuzzleTheme.values.firstWhere(
        (t) => t.name == name,
        orElse: () => PuzzleTheme.material,
      );
}

/// Ein Rätsel. [moves] sind UCI-Züge; der erste gehört dem Spieler, danach
/// abwechselnd Gegner und Spieler. Der letzte Zug ist immer ein Spielerzug.
class Puzzle {
  const Puzzle({
    required this.id,
    required this.fen,
    required this.moves,
    required this.rating,
    required this.themes,
    this.last,
    this.chess960 = false,
    this.playedInGame,
  });

  final String id;
  final String fen;

  /// Letzter Zug des Gegners vor der Aufgabe (nur zur Markierung).
  final String? last;
  final List<String> moves;
  final int rating;
  final List<PuzzleTheme> themes;
  final bool chess960;

  /// Bei Rätseln aus eigenen Partien: der Zug, der dort gespielt wurde.
  final String? playedInGame;

  PuzzleTheme get theme => themes.first;

  /// So viele Züge muss der Spieler finden.
  int get playerMoves => (moves.length + 1) ~/ 2;

  ChessPosition get start => ChessPosition.fromFen(fen, chess960: chess960);

  /// Seite, die das Rätsel löst.
  PieceColor get solver => start.sideToMove;

  factory Puzzle.fromJson(Map<String, Object?> j) => Puzzle(
        id: j['id']! as String,
        fen: j['fen']! as String,
        last: j['last'] as String?,
        moves: (j['moves']! as List).cast<String>(),
        rating: (j['rating']! as num).toInt(),
        themes: [
          for (final t in (j['themes'] as List? ?? const ['material']))
            PuzzleTheme.parse(t as String),
        ],
      );
}

/// Ergebnis eines Zugversuchs.
enum PuzzleStep {
  /// Richtig, der Gegner antwortet gleich.
  correct,

  /// Richtig und das Rätsel ist gelöst.
  solved,

  /// Falscher Zug (wird nicht ausgeführt).
  wrong,
}

/// Ablauf eines Rätsels: prüft Züge, spielt die Gegenzüge.
class PuzzleRun {
  PuzzleRun(this.puzzle) : position = puzzle.start;

  final Puzzle puzzle;
  ChessPosition position;

  /// Index des nächsten erwarteten Zugs in [Puzzle.moves].
  int index = 0;

  /// Zuletzt ausgeführter Zug (für die Markierung auf dem Brett).
  ChessMove? lastMove;

  /// Ausgeführte Züge (für die Animation).
  int moveCount = 0;

  /// Mindestens ein Fehler, Tipp oder die Lösung wurde benutzt.
  bool failed = false;
  bool usedHint = false;
  bool solved = false;

  /// Wartet ein Gegenzug darauf, gespielt zu werden?
  bool get opponentToMove => !solved && index.isOdd;

  ChessMove? _find(String uci) =>
      position.legalMoves.where((m) => m.uci == uci).firstOrNull;

  /// Der Zug, den der Spieler jetzt finden muss.
  ChessMove? get expected =>
      solved || opponentToMove ? null : _find(puzzle.moves[index]);

  bool get isLastPlayerMove => index == puzzle.moves.length - 1;

  void _apply(ChessMove m) {
    position = position.after(m);
    lastMove = m;
    moveCount++;
    index++;
  }

  /// Der Spieler zieht [move].
  PuzzleStep tryMove(ChessMove move) {
    final exp = expected;
    if (exp == null) return PuzzleStep.wrong;
    // Jedes Matt zählt, auch ein anderer als der vorgesehene Weg.
    final mates = position.after(move).isCheckmate;
    final ok = move == exp || mates;
    if (!ok) {
      failed = true;
      return PuzzleStep.wrong;
    }
    _apply(move);
    if (mates || index >= puzzle.moves.length) {
      solved = true;
      return PuzzleStep.solved;
    }
    return PuzzleStep.correct;
  }

  /// Spielt den Gegenzug (nach einer kurzen Pause in der Oberfläche).
  void playOpponent() {
    if (!opponentToMove) return;
    final m = _find(puzzle.moves[index]);
    if (m == null) {
      solved = true;
      return;
    }
    _apply(m);
  }

  /// Zeigt die restliche Lösung Zug für Zug. Gibt false zurück, wenn fertig.
  bool showNext() {
    if (solved) return false;
    failed = true;
    final m = _find(puzzle.moves[index]);
    if (m == null) {
      solved = true;
      return false;
    }
    _apply(m);
    if (index >= puzzle.moves.length) solved = true;
    return !solved;
  }
}
