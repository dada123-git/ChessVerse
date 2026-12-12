/// Inhalte der Schachakademie (eigene Texte, eigene Stellungen).
///
/// Alles wird bei jedem Aufruf neu gebaut, damit die Sprache stimmt.
/// Jede Stellung und jeder Zug wird in test/academy_test.dart geprüft.
library;

import '../../core/l10n/strings.dart';
import 'academy_model.dart';

const _start = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
const _e4e5 = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';
const _italian0 =
    'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3';
const _italian1 =
    'r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4';
const _scholar =
    'r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4';
const _scholarDefend =
    'r1bqkbnr/pppp1ppp/2n5/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 3 3';
const _fools =
    'rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq g3 0 2';
const _backRank = '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1';
const _backRank2 = '6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1';
const _twoRooks = '7k/R7/8/8/8/8/8/1R4K1 w - - 0 1';
const _queenMate = 'k7/8/1K6/8/8/8/8/7Q w - - 0 1';
const _queenMate2 = '7k/8/6K1/8/8/8/8/Q7 w - - 0 1';
const _rookMate = '4k3/R7/4K3/8/8/8/8/8 w - - 0 1';
const _rookMate2 = '7k/8/6K1/8/8/8/8/R7 w - - 0 1';
const _knightFork = 'r3k3/8/8/1N6/8/8/8/4K3 w - - 0 1';
const _pawnFork = '4k3/8/8/2r1r3/8/3P4/8/6K1 w - - 0 1';
const _pinKnight = '4k3/3n4/8/8/8/8/8/4KB2 w - - 0 1';
const _pinQueen = '3k4/8/8/3q4/8/8/8/R3K3 w - - 0 1';
const _skewer = '4q3/8/8/8/4k3/8/8/R5K1 w - - 0 1';
const _square = '4k3/8/8/7p/3K4/8/8/8 w - - 0 1';
const _openFile = 'r4rk1/pp3ppp/2p5/8/8/2P5/PP3PPP/R4RK1 w - - 0 1';

String get _bestMove => tx('Finde den besten Zug.', 'Find the best move.');

// ── Pfad 1: Anfänger ───────────────────────────────────────────────────

Lesson get _boardAndPieces => Lesson(
      id: 'a1-board',
      title: tx('Brett und Figuren', 'Board and pieces'),
      summary: tx('Wie das Brett aufgebaut ist und was die Figuren wert sind.',
          'How the board is set up and what the pieces are worth.'),
      topic: Topic.rules,
      steps: [
        InfoStep(
          tx('Das Schachbrett', 'The chessboard'),
          tx(
            'Das Brett hat 64 Felder: 8 Linien (a bis h) und 8 Reihen (1 bis 8). '
                'Rechts unten liegt immer ein helles Feld. Weiß beginnt.',
            'The board has 64 squares: 8 files (a to h) and 8 ranks (1 to 8). '
                'The bottom right square is always light. White moves first.',
          ),
          fen: _start,
        ),
        InfoStep(
          tx('Was die Figuren wert sind', 'What the pieces are worth'),
          tx(
            'Bauer = 1 Punkt, Springer = 3, Läufer = 3, Turm = 5, Dame = 9. '
                'Der König ist unbezahlbar: Wird er mattgesetzt, ist die Partie vorbei.',
            'Pawn = 1 point, knight = 3, bishop = 3, rook = 5, queen = 9. '
                'The king is priceless: if it is checkmated, the game is over.',
          ),
        ),
        QuizStep(
          tx('Wie viele Punkte ist ein Turm wert?',
              'How many points is a rook worth?'),
          ['3', '5', '9'],
          1,
          explanation: tx('Ein Turm ist 5 Punkte wert.', 'A rook is worth 5 points.'),
          topic: Topic.rules,
        ),
        QuizStep(
          tx('Was ist mehr wert: zwei Springer oder eine Dame?',
              'Which is worth more: two knights or a queen?'),
          [tx('Zwei Springer', 'Two knights'), tx('Eine Dame', 'A queen'),
            tx('Gleich viel', 'The same')],
          1,
          explanation: tx('Zwei Springer sind 6 Punkte, eine Dame 9.',
              'Two knights are 6 points, a queen is 9.'),
          topic: Topic.rules,
        ),
      ],
    );

Lesson get _howPiecesMove => Lesson(
      id: 'a1-moves',
      title: tx('Wie die Figuren ziehen', 'How the pieces move'),
      summary: tx('Turm, Läufer, Springer, Dame und Bauer in Aktion.',
          'Rook, bishop, knight, queen and pawn in action.'),
      topic: Topic.rules,
      steps: [
        InfoStep(
          tx('Der Turm', 'The rook'),
          tx('Der Turm zieht gerade: beliebig weit nach vorne, hinten und zur Seite.',
              'The rook moves in straight lines: any distance forwards, backwards or sideways.'),
          fen: '4k3/8/8/8/8/8/8/R3K3 w - - 0 1',
          show: 'a1a8',
        ),
        TaskStep(
          tx('Ziehe den Turm ganz nach oben auf a8.', 'Move the rook all the way up to a8.'),
          '4k3/8/8/8/8/8/8/R3K3 w - - 0 1',
          const [TaskMove(['a1a8'])],
          success: tx('Genau! Und der schwarze König steht jetzt im Schach.',
              'Exactly! And the black king is now in check.'),
          topic: Topic.rules,
        ),
        TaskStep(
          tx('Der Läufer zieht schräg. Schlage den Springer.',
              'The bishop moves diagonally. Capture the knight.'),
          '4k3/8/8/6n1/8/8/8/2B1K3 w - - 0 1',
          const [TaskMove(['c1g5'])],
          success: tx('Richtig, schräg über vier Felder.',
              'Right, diagonally across four squares.'),
          topic: Topic.rules,
        ),
        TaskStep(
          tx('Der Springer springt im „L“: zwei Felder gerade, eins zur Seite. Schlage den Turm.',
              'The knight jumps in an "L": two squares straight, one to the side. Capture the rook.'),
          '4k3/8/4r3/8/3N4/8/8/4K3 w - - 0 1',
          const [TaskMove(['d4e6'])],
          success: tx('Super! Der Springer darf als einzige Figur über andere springen.',
              'Great! The knight is the only piece that can jump over others.'),
          topic: Topic.rules,
        ),
        TaskStep(
          tx('Die Dame zieht wie Turm und Läufer zusammen. Schlage den Turm.',
              'The queen moves like a rook and bishop combined. Capture the rook.'),
          '4k3/8/8/7r/8/8/8/3QK3 w - - 0 1',
          const [TaskMove(['d1h5'])],
          success: tx('Richtig! Die Dame ist die stärkste Figur.',
              'Right! The queen is the strongest piece.'),
          topic: Topic.rules,
        ),
        TaskStep(
          tx('Der Bauer zieht gerade, schlägt aber schräg. Schlage den Bauern.',
              'The pawn moves straight but captures diagonally. Capture the pawn.'),
          '4k3/8/8/3p4/4P3/8/8/4K3 w - - 0 1',
          const [TaskMove(['e4d5'])],
          success: tx('Genau, Bauern schlagen schräg nach vorne.',
              'Exactly, pawns capture diagonally forwards.'),
          topic: Topic.rules,
        ),
      ],
    );

Lesson get _checkAndMate => Lesson(
      id: 'a1-check',
      title: tx('Schach und Matt', 'Check and checkmate'),
      summary: tx('Was Schach bedeutet und wie man mattsetzt.',
          'What check means and how to checkmate.'),
      topic: Topic.mate,
      steps: [
        InfoStep(
          tx('Schach', 'Check'),
          tx(
            'Greift eine Figur den König an, steht er im Schach. Dann gibt es drei '
                'Möglichkeiten: den König wegziehen, eine Figur dazwischenstellen '
                'oder den Angreifer schlagen. Geht nichts davon, ist es Matt.',
            'If a piece attacks the king, it is in check. There are three ways out: '
                'move the king, put a piece in between or capture the attacker. '
                'If none of these works, it is checkmate.',
          ),
        ),
        QuizStep(
          tx('Was hilft NICHT gegen ein Schach?', 'What does NOT help against a check?'),
          [
            tx('Den König wegziehen', 'Moving the king'),
            tx('Eine Figur dazwischenstellen', 'Blocking with a piece'),
            tx('Den Angreifer schlagen', 'Capturing the attacker'),
            tx('Einen anderen Bauern ziehen', 'Moving another pawn'),
          ],
          3,
          explanation: tx('Ein beliebiger anderer Zug lässt den König im Schach – das ist nicht erlaubt.',
              'Any other move leaves the king in check – that is not allowed.'),
          topic: Topic.rules,
        ),
        TaskStep(
          tx('Setze mit dem Turm matt.', 'Checkmate with the rook.'),
          _backRank,
          const [TaskMove.mate()],
          success: tx('Matt! Die eigenen Bauern versperren dem König die Flucht.',
              'Checkmate! The king\'s own pawns block its escape.'),
          hint: tx('Der König kann nicht nach vorne.', 'The king cannot move forwards.'),
          topic: Topic.mate,
        ),
        TaskStep(
          tx('Setze mit der Dame matt.', 'Checkmate with the queen.'),
          _queenMate,
          const [TaskMove.mate()],
          success: tx('Matt! König und Dame arbeiten zusammen.',
              'Checkmate! King and queen work together.'),
          topic: Topic.mate,
        ),
      ],
    );

Lesson get _specialMoves => Lesson(
      id: 'a1-special',
      title: tx('Sonderzüge', 'Special moves'),
      summary: tx('Rochade, Umwandlung und Schlagen im Vorbeigehen.',
          'Castling, promotion and en passant.'),
      topic: Topic.rules,
      steps: [
        InfoStep(
          tx('Die Rochade', 'Castling'),
          tx(
            'Einmal pro Partie dürfen König und Turm gemeinsam ziehen: Der König geht '
                'zwei Felder zur Seite, der Turm springt über ihn. Das bringt den König '
                'in Sicherheit. Zum Rochieren ziehst du einfach den König zwei Felder.',
            'Once per game the king and rook may move together: the king goes two '
                'squares sideways and the rook jumps over it. This keeps the king safe. '
                'To castle, simply move the king two squares.',
          ),
        ),
        TaskStep(
          tx('Mach die kurze Rochade.', 'Castle kingside.'),
          'r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R w KQkq - 0 1',
          const [TaskMove(['e1g1'])],
          success: tx('Sehr gut, der König steht jetzt sicher auf g1.',
              'Very good, the king is now safe on g1.'),
          hint: tx('Ziehe den König zwei Felder nach rechts.', 'Move the king two squares to the right.'),
          topic: Topic.rules,
        ),
        TaskStep(
          tx('Erreicht ein Bauer die letzte Reihe, wird er umgewandelt. Mach eine Dame daraus.',
              'When a pawn reaches the last rank it is promoted. Make it a queen.'),
          '8/4P3/8/8/8/8/k7/4K3 w - - 0 1',
          const [TaskMove(['e7e8q'])],
          success: tx('Aus dem Bauern ist eine Dame geworden!', 'The pawn became a queen!'),
          topic: Topic.rules,
        ),
        TaskStep(
          tx('Schwarz hat gerade d7–d5 gezogen. Schlage im Vorbeigehen (en passant).',
              'Black just played d7–d5. Capture en passant.'),
          '4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 1',
          const [TaskMove(['e5d6'])],
          success: tx('Richtig! Das geht nur direkt nach dem Doppelschritt.',
              'Correct! This is only possible right after the double step.'),
          hint: tx('Dein Bauer schlägt schräg auf das Feld hinter dem schwarzen Bauern.',
              'Your pawn captures diagonally onto the square behind the black pawn.'),
          topic: Topic.rules,
        ),
      ],
    );

Lesson get _backRankLesson => Lesson(
      id: 'a2-backrank',
      title: tx('Grundreihenmatt', 'Back-rank mate'),
      summary: tx('Der häufigste Matt-Trick für Anfänger.', 'The most common mating trick for beginners.'),
      topic: Topic.mate,
      steps: [
        InfoStep(
          tx('Eingesperrter König', 'A trapped king'),
          tx(
            'Steht der König hinter seinen eigenen Bauern und keine Figur schützt '
                'die Grundreihe, reicht ein Turm oder eine Dame zum Matt.',
            'If the king sits behind its own pawns and nothing guards the back rank, '
                'one rook or queen is enough to mate.',
          ),
          fen: _backRank2,
          show: 'd1d8',
        ),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _backRank2, const [TaskMove.mate()],
            success: tx('Matt auf der Grundreihe!', 'Back-rank mate!'), topic: Topic.mate),
        TaskStep(
          tx('Zwei Türme: Einer sperrt, einer setzt matt.', 'Two rooks: one blocks, one mates.'),
          _twoRooks,
          const [TaskMove.mate()],
          success: tx('Die Treppe aus zwei Türmen – ein klassisches Mattbild.',
              'The two-rook ladder – a classic mating pattern.'),
          topic: Topic.mate,
        ),
        QuizStep(
          tx('Wie schützt du dich selbst vor dem Grundreihenmatt?',
              'How do you protect yourself against a back-rank mate?'),
          [
            tx('Ein „Luftloch“ ziehen, z. B. h2–h3', 'Make "luft", e.g. h2–h3'),
            tx('Die Dame tauschen', 'Trade the queens'),
            tx('Gar nicht', 'You cannot'),
          ],
          0,
          explanation: tx('Ein Bauernzug vor dem König schafft ein Fluchtfeld.',
              'A pawn move in front of the king creates an escape square.'),
          topic: Topic.mate,
        ),
      ],
    );

Lesson get _queenKingLesson => Lesson(
      id: 'a2-queen',
      title: tx('Matt mit der Dame', 'Mate with the queen'),
      summary: tx('König und Dame setzen gemeinsam matt.', 'King and queen mate together.'),
      topic: Topic.mate,
      steps: [
        InfoStep(
          tx('Teamarbeit', 'Teamwork'),
          tx(
            'Die Dame allein kann nicht mattsetzen. Dein König muss ihr helfen und '
                'die Fluchtfelder decken. Achtung: Nimm dem König nicht alle Züge, '
                'ohne Schach zu geben – das wäre Patt (unentschieden)!',
            'The queen cannot mate alone. Your king must help by covering the escape '
                'squares. Careful: do not take away all the king\'s moves without giving '
                'check – that would be stalemate (a draw)!',
          ),
        ),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _queenMate2, const [TaskMove.mate()],
            success: tx('Matt! Dein König deckt g7 und h7.', 'Checkmate! Your king covers g7 and h7.'),
            topic: Topic.mate),
        QuizStep(
          tx('Was ist ein Patt?', 'What is stalemate?'),
          [
            tx('Der König steht im Schach und kann nicht ziehen', 'The king is in check and cannot move'),
            tx('Wer am Zug ist, hat keinen legalen Zug, steht aber nicht im Schach',
                'The side to move has no legal move but is not in check'),
            tx('Beide haben nur noch den König', 'Both sides only have their king'),
          ],
          1,
          explanation: tx('Patt bedeutet unentschieden – trotz Übermacht!',
              'Stalemate means a draw – despite a big advantage!'),
          topic: Topic.endgame,
        ),
      ],
    );

Lesson get _scholarLesson => Lesson(
      id: 'a2-scholar',
      title: tx('Das Schäfermatt', 'Scholar\'s mate'),
      summary: tx('Ein schnelles Matt – und wie man es verhindert.',
          'A quick mate – and how to stop it.'),
      topic: Topic.opening,
      steps: [
        InfoStep(
          tx('Angriff auf f7', 'Attack on f7'),
          tx(
            'Das Feld f7 wird am Anfang nur vom König geschützt. Dame und Läufer '
                'können es zusammen angreifen.',
            'At the start, f7 is only protected by the king. Queen and bishop can '
                'attack it together.',
          ),
          fen: _scholar,
          show: 'h5f7',
        ),
        TaskStep(tx('Schwarz hat Sf6 gespielt. Setze matt.', 'Black played Nf6. Checkmate.'),
            _scholar, const [TaskMove(['h5f7'])],
            success: tx('Schäfermatt!', 'Scholar\'s mate!'), topic: Topic.mate),
        TaskStep(
          tx('Jetzt bist du Schwarz. Verteidige f7 und greife die Dame an.',
              'Now you are Black. Defend f7 and attack the queen.'),
          _scholarDefend,
          const [TaskMove(['g7g6'])],
          success: tx('Genau! g6 hält das Matt auf und verjagt die Dame.',
              'Exactly! g6 stops the mate and chases the queen away.'),
          hint: tx('Ein Bauernzug greift die Dame an.', 'A pawn move attacks the queen.'),
          topic: Topic.opening,
        ),
      ],
    );

Course get _courseBasics => Course(
      id: 'basics',
      title: tx('Die Grundlagen', 'The basics'),
      subtitle: tx('Figuren, Züge, Schach und Matt', 'Pieces, moves, check and mate'),
      lessons: [_boardAndPieces, _howPiecesMove, _checkAndMate, _specialMoves],
      exam: [
        QuizStep(
          tx('Wie viele Punkte ist ein Läufer wert?', 'How many points is a bishop worth?'),
          ['1', '3', '5'],
          1,
          explanation: tx('Läufer und Springer sind je 3 Punkte wert.',
              'Bishop and knight are worth 3 points each.'),
          topic: Topic.rules,
        ),
        TaskStep(tx('Schlage den Turm mit dem Springer.', 'Capture the rook with the knight.'),
            '4k3/8/4r3/8/3N4/8/8/4K3 w - - 0 1', const [TaskMove(['d4e6'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.rules),
        TaskStep(tx('Mach die kurze Rochade.', 'Castle kingside.'),
            'r3k2r/pppppppp/8/8/8/8/PPPPPPPP/R3K2R w KQkq - 0 1',
            const [TaskMove(['e1g1'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.rules),
        TaskStep(tx('Wandle in eine Dame um.', 'Promote to a queen.'),
            '8/4P3/8/8/8/8/k7/4K3 w - - 0 1', const [TaskMove(['e7e8q'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.rules),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _backRank, const [TaskMove.mate()],
            success: tx('Matt!', 'Checkmate!'), topic: Topic.mate),
      ],
    );

Course get _courseMates => Course(
      id: 'mates',
      title: tx('Erste Mattbilder', 'First mating patterns'),
      subtitle: tx('Grundreihe, Dame, Schäfermatt', 'Back rank, queen, scholar\'s mate'),
      lessons: [_backRankLesson, _queenKingLesson, _scholarLesson],
      exam: [
        TaskStep(tx('Setze matt.', 'Checkmate.'), _twoRooks, const [TaskMove.mate()],
            success: tx('Matt!', 'Checkmate!'), topic: Topic.mate),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _queenMate, const [TaskMove.mate()],
            success: tx('Matt!', 'Checkmate!'), topic: Topic.mate),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _scholar, const [TaskMove.mate()],
            success: tx('Matt!', 'Checkmate!'), topic: Topic.mate),
        TaskStep(tx('Du bist Schwarz. Setze matt.', 'You are Black. Checkmate.'), _fools,
            const [TaskMove.mate()],
            success: tx('Narrenmatt – das schnellste Matt überhaupt!',
                'Fool\'s mate – the fastest mate of all!'),
            topic: Topic.mate),
        QuizStep(
          tx('Was ist Patt?', 'What is stalemate?'),
          [tx('Ein Sieg', 'A win'), tx('Unentschieden', 'A draw'), tx('Eine Niederlage', 'A loss')],
          1,
          explanation: tx('Patt ist unentschieden.', 'Stalemate is a draw.'),
          topic: Topic.endgame,
        ),
      ],
    );

// ── Pfad 2: Aufsteiger ─────────────────────────────────────────────────

Lesson get _openingRules => Lesson(
      id: 'b1-rules',
      title: tx('Die drei Eröffnungsregeln', 'The three opening rules'),
      summary: tx('Zentrum, Entwicklung, Königssicherheit.', 'Centre, development, king safety.'),
      topic: Topic.opening,
      steps: [
        InfoStep(
          tx('Gut starten', 'A good start'),
          tx(
            '1. Besetze das Zentrum (e4, d4, e5, d5). 2. Entwickle Springer und Läufer. '
                '3. Bring den König mit der Rochade in Sicherheit. Ziehe nicht zweimal '
                'mit derselben Figur und hol die Dame nicht zu früh heraus.',
            '1. Control the centre (e4, d4, e5, d5). 2. Develop knights and bishops. '
                '3. Castle to keep the king safe. Do not move the same piece twice '
                'and do not bring the queen out too early.',
          ),
          fen: _start,
          show: 'e2e4',
        ),
        TaskStep(tx('Spiele einen guten ersten Zug ins Zentrum.', 'Play a good first move into the centre.'),
            _start, const [TaskMove(['e2e4', 'd2d4'])],
            success: tx('Gut! Ein Bauer im Zentrum macht Platz für Läufer und Dame.',
                'Good! A pawn in the centre makes room for the bishop and queen.'),
            topic: Topic.opening),
        TaskStep(tx('Entwickle eine Leichtfigur Richtung Zentrum.', 'Develop a minor piece towards the centre.'),
            _e4e5, const [TaskMove(['g1f3', 'b1c3', 'f1c4', 'f1b5'])],
            success: tx('Richtig, Figuren gehören früh ins Spiel.', 'Right, pieces belong in the game early.'),
            hint: tx('Springer oder Läufer – nicht die Dame.', 'Knight or bishop – not the queen.'),
            topic: Topic.opening),
        QuizStep(
          tx('Warum sollte die Dame nicht zu früh ziehen?', 'Why should the queen not come out too early?'),
          [
            tx('Kleinere Figuren können sie mit Tempo angreifen', 'Smaller pieces can attack it and gain time'),
            tx('Das ist verboten', 'It is not allowed'),
            tx('Sie ist zu langsam', 'It is too slow'),
          ],
          0,
          explanation: tx('Der Gegner entwickelt sich, während deine Dame flüchten muss.',
              'Your opponent develops while your queen has to run.'),
          topic: Topic.opening,
        ),
      ],
    );

Lesson get _italianLesson => Lesson(
      id: 'b1-italian',
      title: tx('Die Italienische Partie', 'The Italian Game'),
      summary: tx('Eine klassische Eröffnung Schritt für Schritt.', 'A classic opening step by step.'),
      topic: Topic.opening,
      steps: [
        InfoStep(
          tx('1.e4 e5 2.Sf3 Sc6', '1.e4 e5 2.Nf3 Nc6'),
          tx('Beide Seiten haben einen Bauern im Zentrum und einen Springer entwickelt. '
                  'Jetzt zielt der weiße Läufer auf f7.',
              'Both sides have a pawn in the centre and a knight developed. '
                  'Now the white bishop aims at f7.'),
          fen: _italian0,
          show: 'f1c4',
        ),
        TaskStep(tx('Spiele den Zug der Italienischen Partie.', 'Play the move of the Italian Game.'),
            _italian0, const [TaskMove(['f1c4'])],
            success: tx('Lc4 – das ist die Italienische Partie.', 'Bc4 – that is the Italian Game.'),
            hint: tx('Der Läufer zielt auf f7.', 'The bishop aims at f7.'),
            topic: Topic.opening),
        TaskStep(tx('Schwarz hat Lc5 gespielt. Bring deinen König in Sicherheit.',
                'Black played Bc5. Get your king to safety.'),
            _italian1, const [TaskMove(['e1g1'])],
            success: tx('Rochade! Jetzt sind alle Eröffnungsregeln erfüllt.',
                'Castled! Now all opening rules are fulfilled.'),
            topic: Topic.opening),
      ],
    );

Lesson get _openingTraps => Lesson(
      id: 'b1-traps',
      title: tx('Eröffnungsfallen', 'Opening traps'),
      summary: tx('Nicht reinfallen – und selbst zuschlagen.', 'Do not fall for them – and strike yourself.'),
      topic: Topic.opening,
      steps: [
        InfoStep(
          tx('Das Narrenmatt', 'Fool\'s mate'),
          tx('Nach 1.f3 e5 2.g4 ist der weiße König schutzlos. Bauernzüge vor dem '
                  'eigenen König sind am Anfang gefährlich.',
              'After 1.f3 e5 2.g4 the white king is defenceless. Pawn moves in front '
                  'of your own king are dangerous early on.'),
          fen: _fools,
          show: 'd8h4',
        ),
        TaskStep(tx('Du bist Schwarz. Setze matt.', 'You are Black. Checkmate.'), _fools,
            const [TaskMove.mate()],
            success: tx('Matt nach nur zwei Zügen!', 'Mate after only two moves!'), topic: Topic.mate),
        QuizStep(
          tx('Welcher Bauernzug schwächt den König am Anfang besonders?',
              'Which pawn move weakens the king most early on?'),
          ['e2–e4', 'f2–f3', 'd2–d4'],
          1,
          explanation: tx('f3 öffnet die Diagonale h4–e1 zum König.',
              'f3 opens the h4–e1 diagonal towards the king.'),
          topic: Topic.opening,
        ),
      ],
    );

Course get _courseOpening => Course(
      id: 'opening',
      title: tx('Eröffnungen', 'Openings'),
      subtitle: tx('Prinzipien, Italienisch, Fallen', 'Principles, Italian, traps'),
      lessons: [_openingRules, _italianLesson, _openingTraps],
      exam: [
        TaskStep(tx('Spiele einen guten ersten Zug.', 'Play a good first move.'), _start,
            const [TaskMove(['e2e4', 'd2d4'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.opening),
        TaskStep(tx('Entwickle eine Leichtfigur.', 'Develop a minor piece.'), _e4e5,
            const [TaskMove(['g1f3', 'b1c3', 'f1c4', 'f1b5'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.opening),
        TaskStep(tx('Bring den König in Sicherheit.', 'Get your king to safety.'), _italian1,
            const [TaskMove(['e1g1'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.opening),
        TaskStep(tx('Verteidige f7 und greife die Dame an.', 'Defend f7 and attack the queen.'),
            _scholarDefend, const [TaskMove(['g7g6'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.opening),
        QuizStep(
          tx('Was gehört NICHT zu den Eröffnungsregeln?', 'Which is NOT an opening rule?'),
          [
            tx('Zentrum besetzen', 'Control the centre'),
            tx('Früh mit der Dame angreifen', 'Attack early with the queen'),
            tx('Rochieren', 'Castle'),
          ],
          1,
          explanation: tx('Die Dame kommt erst später ins Spiel.', 'The queen comes into play later.'),
          topic: Topic.opening,
        ),
      ],
    );

Lesson get _forkLesson => Lesson(
      id: 'b2-fork',
      title: tx('Die Gabel', 'The fork'),
      summary: tx('Eine Figur greift zwei Ziele gleichzeitig an.', 'One piece attacks two targets at once.'),
      topic: Topic.tactics,
      steps: [
        InfoStep(
          tx('Zwei Ziele auf einmal', 'Two targets at once'),
          tx('Bei einer Gabel greift eine Figur zwei gegnerische Figuren an. Der Gegner '
                  'kann nur eine retten. Springer sind die besten Gabel-Spezialisten.',
              'In a fork, one piece attacks two enemy pieces. The opponent can only save '
                  'one. Knights are the best fork specialists.'),
          fen: _knightFork,
          show: 'b5c7',
        ),
        TaskStep(
          tx('Gabel König und Turm – und hol dir dann den Turm.',
              'Fork the king and rook – then take the rook.'),
          _knightFork,
          const [TaskMove(['b5c7'], reply: 'e8e7'), TaskMove(['c7a8'])],
          success: tx('Gabel! Der König musste weg, der Turm ist deiner.',
              'Fork! The king had to move, the rook is yours.'),
          topic: Topic.tactics,
        ),
        TaskStep(tx('Auch Bauern können gabeln. Greife beide Türme an.',
                'Pawns can fork too. Attack both rooks.'),
            _pawnFork, const [TaskMove(['d3d4'])],
            success: tx('Bauerngabel! Ein Turm geht verloren.', 'Pawn fork! One rook will be lost.'),
            topic: Topic.tactics),
      ],
    );

Lesson get _pinLesson => Lesson(
      id: 'b2-pin',
      title: tx('Die Fesselung', 'The pin'),
      summary: tx('Eine Figur kann nicht ziehen, weil dahinter der König steht.',
          'A piece cannot move because the king stands behind it.'),
      topic: Topic.tactics,
      steps: [
        InfoStep(
          tx('Gefesselt', 'Pinned'),
          tx('Steht hinter einer angegriffenen Figur der König, darf sie nicht wegziehen. '
                  'Sie ist gefesselt und oft verloren.',
              'If the king stands behind an attacked piece, it may not move away. It is '
                  'pinned and often lost.'),
          fen: _pinKnight,
          show: 'f1b5',
        ),
        TaskStep(tx('Fessle den Springer an den König.', 'Pin the knight to the king.'),
            _pinKnight, const [TaskMove(['f1b5'])],
            success: tx('Der Springer darf nicht mehr ziehen.', 'The knight can no longer move.'),
            topic: Topic.tactics),
        TaskStep(tx('Fessle die Dame an den König.', 'Pin the queen to the king.'), _pinQueen,
            const [TaskMove(['a1d1'])],
            success: tx('Die Dame ist gefesselt. Schlägt sie den Turm, nimmt dein König zurück.',
                'The queen is pinned. If it takes the rook, your king recaptures.'),
            topic: Topic.tactics),
      ],
    );

Lesson get _skewerLesson => Lesson(
      id: 'b2-skewer',
      title: tx('Der Spieß', 'The skewer'),
      summary: tx('Erst den König angreifen, dann die Figur dahinter schlagen.',
          'Attack the king first, then take the piece behind it.'),
      topic: Topic.tactics,
      steps: [
        InfoStep(
          tx('Umgekehrte Fesselung', 'A reverse pin'),
          tx('Beim Spieß steht die wertvollere Figur vorne. Sie muss ausweichen und gibt '
                  'die Figur dahinter frei.',
              'In a skewer the more valuable piece is in front. It must move and exposes '
                  'the piece behind it.'),
          fen: _skewer,
          show: 'a1e1',
        ),
        TaskStep(
          tx('Gib Schach und gewinne die Dame.', 'Give check and win the queen.'),
          _skewer,
          const [TaskMove(['a1e1'], reply: 'e4d5'), TaskMove(['e1e8'])],
          success: tx('Spieß! Die Dame gehört dir.', 'Skewer! The queen is yours.'),
          topic: Topic.tactics,
        ),
      ],
    );

Course get _courseTactics => Course(
      id: 'tactics',
      title: tx('Taktische Motive', 'Tactical motifs'),
      subtitle: tx('Gabel, Fesselung, Spieß', 'Fork, pin, skewer'),
      lessons: [_forkLesson, _pinLesson, _skewerLesson],
      exam: [
        TaskStep(_bestMove, _knightFork,
            const [TaskMove(['b5c7'], reply: 'e8e7'), TaskMove(['c7a8'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        TaskStep(_bestMove, _pawnFork, const [TaskMove(['d3d4'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        TaskStep(_bestMove, _pinQueen, const [TaskMove(['a1d1'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        TaskStep(_bestMove, _skewer,
            const [TaskMove(['a1e1'], reply: 'e4d5'), TaskMove(['e1e8'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        QuizStep(
          tx('Welche Figur ist die beste Gabel-Figur?', 'Which piece is the best at forking?'),
          [tx('Springer', 'Knight'), tx('Turm', 'Rook'), tx('König', 'King')],
          0,
          explanation: tx('Der Springer greift in acht Richtungen an und lässt sich nicht blockieren.',
              'The knight attacks in eight directions and cannot be blocked.'),
          topic: Topic.tactics,
        ),
      ],
    );

// ── Pfad 3: Fortgeschritten ────────────────────────────────────────────

Lesson get _squareLesson => Lesson(
      id: 'c1-square',
      title: tx('Die Quadratregel', 'The rule of the square'),
      summary: tx('Holt der König den Bauern noch ein?', 'Can the king still catch the pawn?'),
      topic: Topic.endgame,
      steps: [
        InfoStep(
          tx('Das Quadrat', 'The square'),
          tx('Zeichne gedanklich ein Quadrat vom Bauern bis zur Umwandlungsreihe. '
                  'Kann der König mit seinem Zug in dieses Quadrat treten, holt er den '
                  'Bauern ein.',
              'Imagine a square from the pawn to the promotion rank. If the king can step '
                  'into this square on its move, it catches the pawn.'),
          fen: _square,
        ),
        TaskStep(tx('Halte den schwarzen Bauern auf.', 'Stop the black pawn.'), _square,
            const [TaskMove(['d4e3', 'd4e4', 'd4e5'])],
            success: tx('Der König steht im Quadrat und holt den Bauern ein.',
                'The king is inside the square and will catch the pawn.'),
            hint: tx('Geh in Richtung h-Linie.', 'Head towards the h-file.'),
            topic: Topic.endgame),
        QuizStep(
          tx('Ein Bauer braucht noch 4 Züge zur Umwandlung, der König 5 bis zum '
                  'Umwandlungsfeld. Der Bauer ist am Zug. Was passiert?',
              'A pawn needs 4 more moves to promote, the king needs 5 to reach the '
                  'promotion square. The pawn side is to move. What happens?'),
          [tx('Der König holt ihn ein', 'The king catches it'),
            tx('Der Bauer wird zur Dame', 'The pawn queens')],
          1,
          explanation: tx('Der König ist zu langsam.', 'The king is too slow.'),
          topic: Topic.endgame,
        ),
      ],
    );

Lesson get _oppositionLesson => Lesson(
      id: 'c1-opposition',
      title: tx('Opposition', 'Opposition'),
      summary: tx('Wenn die Könige sich gegenüberstehen.', 'When the kings face each other.'),
      topic: Topic.endgame,
      steps: [
        InfoStep(
          tx('Wer muss ausweichen?', 'Who has to give way?'),
          tx('Stehen die Könige mit einem Feld Abstand gegenüber, muss der König am Zug '
                  'zur Seite gehen. Die andere Seite „hat die Opposition“ und kann '
                  'vorbeiziehen. Im Bauernendspiel entscheidet das oft über Sieg oder Remis.',
              'If the kings face each other with one square between them, the king to '
                  'move must step aside. The other side "has the opposition" and can get '
                  'past. In pawn endings this often decides between a win and a draw.'),
          fen: '4k3/8/4K3/4P3/8/8/8/8 b - - 0 1',
        ),
        QuizStep(
          tx('Weiß: König e6, Bauer e5. Schwarz: König e8, Schwarz ist am Zug. Wer hat die Opposition?',
              'White: king e6, pawn e5. Black: king e8, Black to move. Who has the opposition?'),
          [tx('Weiß', 'White'), tx('Schwarz', 'Black')],
          0,
          explanation: tx('Schwarz muss ausweichen, der weiße König kommt nach d7 oder f7 – Weiß gewinnt.',
              'Black must give way, the white king reaches d7 or f7 – White wins.'),
          topic: Topic.endgame,
        ),
        QuizStep(
          tx('Wo steht der König im Bauernendspiel am besten?', 'Where is the king best placed in a pawn ending?'),
          [tx('Vor seinem Bauern', 'In front of its pawn'), tx('Hinter seinem Bauern', 'Behind its pawn'),
            tx('In der Ecke', 'In the corner')],
          0,
          explanation: tx('Vor dem Bauern macht der König ihm den Weg frei.',
              'In front of the pawn the king clears the way.'),
          topic: Topic.endgame,
        ),
      ],
    );

Lesson get _rookMateLesson => Lesson(
      id: 'c1-rookmate',
      title: tx('Matt mit dem Turm', 'Mate with the rook'),
      summary: tx('König und Turm gegen König.', 'King and rook against king.'),
      topic: Topic.endgame,
      steps: [
        InfoStep(
          tx('Den König an den Rand drängen', 'Push the king to the edge'),
          tx('Mit König und Turm drängst du den gegnerischen König Schritt für Schritt an '
                  'den Rand. Stehen sich die Könige gegenüber, setzt der Turm auf der '
                  'Randreihe matt.',
              'With king and rook you push the enemy king to the edge step by step. '
                  'When the kings face each other, the rook mates on the edge.'),
          fen: _rookMate,
          show: 'a7a8',
        ),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _rookMate, const [TaskMove.mate()],
            success: tx('Matt! Dein König deckt d7, e7 und f7.', 'Checkmate! Your king covers d7, e7 and f7.'),
            topic: Topic.endgame),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _rookMate2, const [TaskMove.mate()],
            success: tx('Matt in der Ecke!', 'Mate in the corner!'), topic: Topic.endgame),
      ],
    );

Course get _courseEndgame => Course(
      id: 'endgame',
      title: tx('Endspiel-Grundlagen', 'Endgame basics'),
      subtitle: tx('Quadratregel, Opposition, Turmmatt', 'Rule of the square, opposition, rook mate'),
      lessons: [_squareLesson, _oppositionLesson, _rookMateLesson],
      exam: [
        TaskStep(tx('Halte den Bauern auf.', 'Stop the pawn.'), _square,
            const [TaskMove(['d4e3', 'd4e4', 'd4e5'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _rookMate, const [TaskMove.mate()],
            success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _rookMate2, const [TaskMove.mate()],
            success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _queenMate2, const [TaskMove.mate()],
            success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
        QuizStep(
          tx('Wer am Zug ist und die Könige stehen sich gegenüber …', 'If the kings face each other, the side to move …'),
          [tx('… muss ausweichen', '… must give way'), tx('… gewinnt immer', '… always wins')],
          0,
          explanation: tx('Das ist die Opposition.', 'That is the opposition.'),
          topic: Topic.endgame,
        ),
      ],
    );

Lesson get _activePieces => Lesson(
      id: 'c2-active',
      title: tx('Aktive Türme', 'Active rooks'),
      summary: tx('Türme gehören auf offene Linien.', 'Rooks belong on open files.'),
      topic: Topic.middlegame,
      steps: [
        InfoStep(
          tx('Offene Linien', 'Open files'),
          tx('Eine Linie ohne Bauern heißt offen. Ein Turm dort kontrolliert die ganze '
                  'Linie und kann bis in die gegnerische Stellung eindringen.',
              'A file without pawns is called open. A rook there controls the whole file '
                  'and can invade the enemy position.'),
          fen: _openFile,
          show: 'f1d1',
        ),
        TaskStep(tx('Stelle einen Turm auf eine offene Linie.', 'Put a rook on an open file.'),
            _openFile, const [TaskMove(['a1d1', 'f1d1', 'a1e1', 'f1e1'])],
            success: tx('Genau, der Turm wird aktiv.', 'Exactly, the rook becomes active.'),
            topic: Topic.middlegame),
        QuizStep(
          tx('Wo ist ein Turm meistens am stärksten?', 'Where is a rook usually strongest?'),
          [tx('Auf einer offenen Linie', 'On an open file'), tx('In der Ecke', 'In the corner'),
            tx('Hinter eigenen Bauern', 'Behind its own pawns')],
          0,
          explanation: tx('Offene Linien geben dem Turm Reichweite.', 'Open files give the rook range.'),
          topic: Topic.middlegame,
        ),
      ],
    );

Lesson get _pawnStructure => Lesson(
      id: 'c2-pawns',
      title: tx('Bauernstruktur', 'Pawn structure'),
      summary: tx('Isolani, Doppelbauer und Freibauer.', 'Isolated, doubled and passed pawns.'),
      topic: Topic.middlegame,
      steps: [
        InfoStep(
          tx('Starke und schwache Bauern', 'Strong and weak pawns'),
          tx('Ein Isolani hat keine Nachbarbauern auf den Nebenlinien und ist schwer zu '
                  'schützen. Doppelbauern stehen hintereinander. Ein Freibauer hat keinen '
                  'gegnerischen Bauern mehr vor sich – er will zur Dame werden.',
              'An isolated pawn has no friendly pawns on the neighbouring files and is hard '
                  'to protect. Doubled pawns stand one behind the other. A passed pawn has no '
                  'enemy pawns in front of it – it wants to become a queen.'),
        ),
        QuizStep(
          tx('Wie heißt ein Bauer ohne eigene Bauern auf den Nebenlinien?',
              'What is a pawn without friendly pawns on the neighbouring files called?'),
          [tx('Isolani', 'Isolated pawn'), tx('Freibauer', 'Passed pawn'), tx('Doppelbauer', 'Doubled pawn')],
          0,
          explanation: tx('Der Isolani kann nicht von anderen Bauern gedeckt werden.',
              'The isolated pawn cannot be protected by other pawns.'),
          topic: Topic.middlegame,
        ),
        QuizStep(
          tx('Was ist ein Freibauer?', 'What is a passed pawn?'),
          [
            tx('Ein Bauer, den kein gegnerischer Bauer mehr aufhalten kann', 'A pawn no enemy pawn can stop'),
            tx('Ein Bauer, der schon gezogen hat', 'A pawn that has already moved'),
            tx('Ein ungedeckter Bauer', 'An unprotected pawn'),
          ],
          0,
          explanation: tx('Freibauern sind im Endspiel oft entscheidend.', 'Passed pawns are often decisive in the endgame.'),
          topic: Topic.middlegame,
        ),
      ],
    );

Lesson get _planLesson => Lesson(
      id: 'c2-plan',
      title: tx('Einen Plan finden', 'Finding a plan'),
      summary: tx('Was tun, wenn es keine Taktik gibt?', 'What to do when there are no tactics?'),
      topic: Topic.middlegame,
      steps: [
        InfoStep(
          tx('Drei Fragen', 'Three questions'),
          tx('1. Was will mein Gegner? 2. Welche meiner Figuren steht am schlechtesten – '
                  'und wie verbessere ich sie? 3. Wo hat der Gegner Schwächen? '
                  'Wenn du Material mehr hast: Figuren tauschen, nicht Bauern.',
              '1. What does my opponent want? 2. Which of my pieces is worst placed – and '
                  'how can I improve it? 3. Where are my opponent\'s weaknesses? '
                  'When you are ahead in material: trade pieces, not pawns.'),
        ),
        QuizStep(
          tx('Du hast eine Figur mehr. Was ist meistens richtig?', 'You are a piece up. What is usually right?'),
          [tx('Figuren tauschen', 'Trade pieces'), tx('Alles verteidigen und abwarten', 'Defend everything and wait'),
            tx('Die Dame opfern', 'Sacrifice the queen')],
          0,
          explanation: tx('Je weniger Figuren, desto stärker wirkt dein Vorteil.',
              'The fewer pieces, the bigger your advantage becomes.'),
          topic: Topic.middlegame,
        ),
      ],
    );

Course get _courseMiddlegame => Course(
      id: 'middlegame',
      title: tx('Mittelspiel-Pläne', 'Middlegame plans'),
      subtitle: tx('Aktive Türme, Bauernstruktur, Pläne', 'Active rooks, pawn structure, plans'),
      lessons: [_activePieces, _pawnStructure, _planLesson],
      exam: [
        TaskStep(tx('Aktiviere einen Turm.', 'Activate a rook.'), _openFile,
            const [TaskMove(['a1d1', 'f1d1', 'a1e1', 'f1e1'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.middlegame),
        QuizStep(
          tx('Was ist ein Isolani?', 'What is an isolated pawn?'),
          [tx('Ein Bauer ohne Nachbarbauern', 'A pawn without neighbours'), tx('Ein Freibauer', 'A passed pawn')],
          0,
          explanation: tx('Richtig.', 'Correct.'),
          topic: Topic.middlegame,
        ),
        QuizStep(
          tx('Du liegst vorne. Was tauschst du?', 'You are ahead. What do you trade?'),
          [tx('Figuren', 'Pieces'), tx('Bauern', 'Pawns')],
          0,
          explanation: tx('Figuren tauschen, Bauern behalten.', 'Trade pieces, keep pawns.'),
          topic: Topic.middlegame,
        ),
        TaskStep(_bestMove, _pinQueen, const [TaskMove(['a1d1'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        TaskStep(_bestMove, _backRank2, const [TaskMove.mate()],
            success: tx('Richtig.', 'Correct.'), topic: Topic.mate),
      ],
    );

// ── Neu in 0.23: Sicher spielen, Mehr Taktik, Endspiel-Technik 2 ──────

const _hanging = '4k3/8/8/3n4/8/8/8/3QK3 w - - 0 1';
const _attacked = '4k3/pppp4/8/8/2p5/1B6/PPP5/4K3 w - - 0 1';
const _checkCapture = '4k3/8/8/8/8/8/3q4/4K3 w - - 0 1';
const _checkBlock = '4k3/4r3/8/8/8/8/3B1P2/4K2R w - - 0 1';
const _discCheck = '4k3/8/8/7q/4B3/8/8/4R1K1 w - - 0 1';
const _discQueen = '8/k3q3/8/8/8/4B3/8/4R1K1 w - - 0 1';
const _doubleCheck = '3rkb2/3p1p2/8/8/4N3/8/8/4R1K1 w - - 0 1';
const _smothered = '6rk/6pp/8/6N1/8/8/8/6K1 w - - 0 1';
const _ladder = '6k1/8/1R6/8/8/8/8/R5K1 w - - 0 1';
const _promote = '8/4P3/8/8/8/k7/8/4K3 w - - 0 1';
const _queenRook = '6k1/R7/8/8/8/8/8/1Q4K1 w - - 0 1';

Lesson get _hangingLesson => Lesson(
      id: 'a3-hanging',
      title: tx('Hängende Figuren', 'Hanging pieces'),
      summary: tx('Ungedeckte Figuren erkennen und schlagen.', 'Spot and take undefended pieces.'),
      topic: Topic.tactics,
      steps: [
        InfoStep(
          tx('Was heißt „hängen“?', 'What does “hanging” mean?'),
          tx('Eine Figur hängt, wenn sie angegriffen und von keiner eigenen Figur gedeckt ist. '
                  'Dann kannst du sie einfach schlagen. Frag dich vor jedem Zug: '
                  'Hängt bei mir etwas? Hängt beim Gegner etwas?',
              'A piece is hanging when it is attacked and no friendly piece defends it. Then you '
                  'can simply take it. Before every move ask yourself: is anything of mine '
                  'hanging? Is anything of theirs hanging?'),
          fen: _hanging,
          show: 'd1d5',
        ),
        TaskStep(tx('Schlage die ungedeckte Figur.', 'Take the undefended piece.'), _hanging,
            const [TaskMove(['d1d5'])],
            success: tx('Gratis-Springer! Niemand konnte zurückschlagen.',
                'A free knight! Nobody could take back.'),
            hint: tx('Die Dame zieht gerade nach oben.', 'The queen moves straight up.'),
            topic: Topic.tactics),
        QuizStep(
          tx('Wann darfst du eine Figur ohne Sorge schlagen?',
              'When can you take a piece without worry?'),
          [
            tx('Wenn sie niemand deckt', 'When nobody defends it'),
            tx('Immer, wenn es geht', 'Whenever you can'),
            tx('Nur mit dem König', 'Only with the king'),
          ],
          0,
          explanation: tx('Ist die Figur gedeckt, wird zurückgeschlagen. Rechne den Tausch nach.',
              'If the piece is defended, it will be taken back. Count the trade.'),
          topic: Topic.tactics,
        ),
      ],
    );

Lesson get _attackedLesson => Lesson(
      id: 'a3-attacked',
      title: tx('Angegriffene Figur retten', 'Saving an attacked piece'),
      summary: tx('Wegziehen, decken oder den Angreifer schlagen.',
          'Move away, defend it or take the attacker.'),
      topic: Topic.tactics,
      steps: [
        InfoStep(
          tx('Drei Möglichkeiten', 'Three options'),
          tx('Wird deine Figur angegriffen, kannst du sie wegziehen, sie decken oder – am '
                  'besten – den Angreifer schlagen. Hier greift der Bauer c4 deinen Läufer an.',
              'If your piece is attacked, you can move it away, defend it or – best of all – '
                  'take the attacker. Here the pawn on c4 attacks your bishop.'),
          fen: _attacked,
        ),
        TaskStep(tx('Rette den Läufer und gewinne dabei etwas.',
                'Save the bishop and win something too.'),
            _attacked, const [TaskMove(['b3c4'])],
            success: tx('Der Angreifer ist weg und du hast einen Bauern mehr.',
                'The attacker is gone and you are a pawn up.'),
            hint: tx('Wer greift an? Kannst du ihn schlagen?', 'Who is attacking? Can you take it?'),
            topic: Topic.tactics),
        QuizStep(
          tx('Was ist meist die beste Antwort auf einen Angriff?',
              'What is usually the best answer to an attack?'),
          [
            tx('Den Angreifer schlagen, wenn es sicher geht', 'Take the attacker if it is safe'),
            tx('Die Figur stehen lassen', 'Leave the piece where it is'),
            tx('Den König bewegen', 'Move the king'),
          ],
          0,
          explanation: tx('Wer den Angreifer schlägt, verteidigt und gewinnt zugleich.',
              'Taking the attacker defends and wins material at the same time.'),
          topic: Topic.tactics,
        ),
      ],
    );

Lesson get _checkAnswersLesson => Lesson(
      id: 'a3-check',
      title: tx('Drei Antworten auf Schach', 'Three answers to check'),
      summary: tx('Schlagen, dazwischenziehen oder ausweichen.', 'Capture, block or move away.'),
      topic: Topic.rules,
      steps: [
        InfoStep(
          tx('S – D – A', 'C – B – M'),
          tx('Gegen ein Schach gibt es genau drei Antworten: den Angreifer Schlagen, eine Figur '
                  'Dazwischenziehen oder mit dem König Ausweichen. Prüfe sie in dieser '
                  'Reihenfolge.',
              'There are exactly three answers to a check: Capture the attacker, Block with a '
                  'piece, or Move the king. Check them in this order.'),
          fen: _checkCapture,
          show: 'e1d2',
        ),
        TaskStep(tx('Die Dame gibt Schach. Schlag sie!', 'The queen gives check. Take it!'),
            _checkCapture, const [TaskMove(['e1d2'])],
            success: tx('Der König darf schlagen, weil die Dame ungedeckt war.',
                'The king may capture because the queen was undefended.'),
            topic: Topic.rules),
        TaskStep(tx('Der Turm gibt Schach. Zieh eine Figur dazwischen.',
                'The rook gives check. Block it with a piece.'),
            _checkBlock, const [TaskMove(['d2e3'])],
            success: tx('Geblockt – und der Bauer f2 deckt deinen Läufer.',
                'Blocked – and the pawn on f2 defends your bishop.'),
            hint: tx('Der Läufer kann auf die e-Linie.', 'The bishop can step onto the e-file.'),
            topic: Topic.rules),
      ],
    );

Course get _courseSafety => Course(
      id: 'safety',
      title: tx('Sicher spielen', 'Playing safely'),
      subtitle: tx('Nichts mehr einstellen', 'Stop losing pieces'),
      lessons: [_hangingLesson, _attackedLesson, _checkAnswersLesson],
      exam: [
        TaskStep(_bestMove, _hanging, const [TaskMove(['d1d5'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        TaskStep(_bestMove, _attacked, const [TaskMove(['b3c4'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        TaskStep(_bestMove, _checkCapture, const [TaskMove(['e1d2'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.rules),
        TaskStep(_bestMove, _checkBlock, const [TaskMove(['d2e3'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.rules),
        QuizStep(
          tx('Welche Antwort auf Schach gibt es NICHT?', 'Which is NOT an answer to check?'),
          [
            tx('Den Angreifer schlagen', 'Capture the attacker'),
            tx('Selbst Schach geben', 'Give check yourself'),
            tx('Mit dem König ausweichen', 'Move the king'),
          ],
          1,
          explanation: tx('Ein eigenes Schach hebt das Schach nicht auf.',
              'Giving check yourself does not end the check.'),
          topic: Topic.rules,
        ),
      ],
    );

Lesson get _discoveredLesson => Lesson(
      id: 'b3-discovered',
      title: tx('Der Abzugsangriff', 'The discovered attack'),
      summary: tx('Eine Figur zieht weg und gibt eine andere frei.',
          'One piece moves away and unleashes another.'),
      topic: Topic.tactics,
      steps: [
        InfoStep(
          tx('Der Vorhang geht auf', 'The curtain opens'),
          tx('Steht deine Figur vor deinem eigenen Turm, Läufer oder deiner Dame, kann sie '
                  'wegziehen und dabei selbst etwas angreifen. Dann gibt es zwei Drohungen '
                  'auf einmal. Gibt die hintere Figur Schach, heißt das Abzugsschach.',
              'If your piece stands in front of your own rook, bishop or queen, it can move '
                  'away and attack something itself. That makes two threats at once. If the '
                  'piece behind gives check, it is called a discovered check.'),
          fen: _discCheck,
          show: 'e4f3',
        ),
        TaskStep(
            tx('Zieh den Läufer mit Abzugsschach weg und greif dabei die Dame an.',
                'Move the bishop with discovered check and attack the queen.'),
            _discCheck, const [TaskMove(['e4f3', 'e4g6'])],
            success: tx('Schwarz muss das Schach abwehren – danach holst du die Dame.',
                'Black must deal with the check – then you take the queen.'),
            hint: tx('Der Turm e1 zielt auf den König.', 'The rook on e1 is aiming at the king.'),
            topic: Topic.tactics),
        TaskStep(
            tx('Gib mit dem Läufer Schach. Der Turm dahinter trifft die Dame.',
                'Give check with the bishop. The rook behind it hits the queen.'),
            _discQueen, const [TaskMove(['e3d4', 'e3f2', 'e3b6'])],
            success: tx('Der König muss reagieren, und Txe7 gewinnt die Dame.',
                'The king must respond, and Rxe7 wins the queen.'),
            topic: Topic.tactics),
      ],
    );

Lesson get _doubleCheckLesson => Lesson(
      id: 'b3-doublecheck',
      title: tx('Das Doppelschach', 'The double check'),
      summary: tx('Zwei Figuren geben gleichzeitig Schach.', 'Two pieces give check at once.'),
      topic: Topic.mate,
      steps: [
        InfoStep(
          tx('Nur der König darf ziehen', 'Only the king may move'),
          tx('Beim Doppelschach greifen zwei Figuren den König gleichzeitig an. Schlagen oder '
                  'Dazwischenziehen hilft nicht – der König muss weg. Kann er nicht, ist es matt.',
              'In a double check two pieces attack the king at the same time. Capturing or '
                  'blocking does not help – the king must move. If it cannot, it is mate.'),
          fen: _doubleCheck,
          show: 'e4f6',
        ),
        TaskStep(tx('Setze mit einem Doppelschach matt.', 'Checkmate with a double check.'),
            _doubleCheck, const [TaskMove.mate()],
            success: tx('Springer und Turm geben zugleich Schach – matt!',
                'Knight and rook give check together – mate!'),
            hint: tx('Der Springer zieht weg und gibt selbst Schach.',
                'The knight moves away and gives check itself.'),
            topic: Topic.mate),
        QuizStep(
          tx('Wie verteidigt man sich gegen Doppelschach?', 'How do you defend against a double check?'),
          [
            tx('Nur mit einem Königszug', 'Only with a king move'),
            tx('Durch Dazwischenziehen', 'By blocking'),
            tx('Durch Schlagen einer Figur', 'By capturing one piece'),
          ],
          0,
          explanation: tx('Zwei Angreifer kann man nicht gleichzeitig schlagen oder blocken.',
              'You cannot capture or block two attackers at once.'),
          topic: Topic.mate,
        ),
      ],
    );

Lesson get _smotheredLesson => Lesson(
      id: 'b3-smothered',
      title: tx('Das erstickte Matt', 'The smothered mate'),
      summary: tx('Der König wird von den eigenen Figuren eingesperrt.',
          'The king is trapped by its own pieces.'),
      topic: Topic.mate,
      steps: [
        InfoStep(
          tx('Kein Platz zum Atmen', 'No room to breathe'),
          tx('Steht der König in der Ecke und ist von eigenen Figuren umzingelt, reicht ein '
                  'einziger Springer zum Matt. Springer kann man nicht blockieren.',
              'If the king sits in the corner surrounded by its own pieces, a single knight is '
                  'enough to mate. Knights cannot be blocked.'),
          fen: _smothered,
          show: 'g5f7',
        ),
        TaskStep(tx('Setze mit dem Springer matt.', 'Checkmate with the knight.'), _smothered,
            const [TaskMove.mate()],
            success: tx('Ersticktes Matt! Der König kann nirgendwohin.',
                'Smothered mate! The king has nowhere to go.'),
            topic: Topic.mate),
      ],
    );

Course get _courseTactics2 => Course(
      id: 'tactics2',
      title: tx('Mehr Taktik', 'More tactics'),
      subtitle: tx('Abzug, Doppelschach, ersticktes Matt',
          'Discovered attack, double check, smothered mate'),
      lessons: [_discoveredLesson, _doubleCheckLesson, _smotheredLesson],
      exam: [
        TaskStep(_bestMove, _discCheck, const [TaskMove(['e4f3', 'e4g6'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        TaskStep(_bestMove, _discQueen, const [TaskMove(['e3d4', 'e3f2', 'e3b6'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _doubleCheck, const [TaskMove.mate()],
            success: tx('Richtig.', 'Correct.'), topic: Topic.mate),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _smothered, const [TaskMove.mate()],
            success: tx('Richtig.', 'Correct.'), topic: Topic.mate),
        QuizStep(
          tx('Was ist ein Abzugsschach?', 'What is a discovered check?'),
          [
            tx('Eine Figur zieht weg und eine andere gibt Schach', 'One piece moves and another gives check'),
            tx('Ein Schach durch den König', 'A check by the king'),
            tx('Ein Schach, das man nicht abwehren kann', 'A check that cannot be stopped'),
          ],
          0,
          explanation: tx('Die wegziehende Figur ist frei für eine zweite Drohung.',
              'The moving piece is free to make a second threat.'),
          topic: Topic.tactics,
        ),
      ],
    );

Lesson get _ladderLesson => Lesson(
      id: 'c3-ladder',
      title: tx('Das Treppenmatt', 'The ladder mate'),
      summary: tx('Zwei Türme schieben den König zum Rand.', 'Two rooks push the king to the edge.'),
      topic: Topic.endgame,
      steps: [
        InfoStep(
          tx('Abwechselnd absperren', 'Take turns cutting off'),
          tx('Ein Turm sperrt eine Reihe ab, der andere gibt auf der nächsten Reihe Schach. '
                  'So geht es Stufe für Stufe bis zum Rand – wie eine Treppe.',
              'One rook cuts off a rank, the other gives check on the next rank. Step by step '
                  'the king goes to the edge – like a ladder.'),
          fen: _ladder,
          show: 'a1a7',
        ),
        TaskStep(
          tx('Sperr die 7. Reihe ab und setze dann matt.', 'Cut off the 7th rank, then mate.'),
          _ladder,
          const [TaskMove(['a1a7', 'b6b7'], reply: 'g8f8'), TaskMove.mate()],
          success: tx('Treppenmatt! Ein Turm sperrt, der andere setzt matt.',
              'Ladder mate! One rook cuts off, the other mates.'),
          topic: Topic.endgame,
        ),
        TaskStep(tx('Dame und Turm: Setze matt.', 'Queen and rook: checkmate.'), _queenRook,
            const [TaskMove.mate()],
            success: tx('Der Turm sperrt die 7. Reihe, die Dame setzt matt.',
                'The rook cuts off the 7th rank, the queen mates.'),
            topic: Topic.endgame),
      ],
    );

Lesson get _promoteLesson => Lesson(
      id: 'c3-promote',
      title: tx('Bauern umwandeln', 'Promoting pawns'),
      summary: tx('Aus einem Bauern wird eine Dame.', 'A pawn becomes a queen.'),
      topic: Topic.endgame,
      steps: [
        InfoStep(
          tx('Die letzte Reihe', 'The last rank'),
          tx('Erreicht ein Bauer die letzte Reihe, wird er in eine Dame, einen Turm, Läufer '
                  'oder Springer umgewandelt. Fast immer nimmst du die Dame.',
              'When a pawn reaches the last rank, it turns into a queen, rook, bishop or knight. '
                  'You almost always pick the queen.'),
          fen: _promote,
          show: 'e7e8q',
        ),
        TaskStep(tx('Mach aus dem Bauern eine Dame.', 'Turn the pawn into a queen.'), _promote,
            const [TaskMove(['e7e8q'])],
            success: tx('Neue Dame! Jetzt gewinnst du leicht.', 'A new queen! Now you win easily.'),
            topic: Topic.endgame),
        QuizStep(
          tx('Wo gehört der Turm bei einem Freibauern hin?', 'Where does the rook belong with a passed pawn?'),
          [
            tx('Hinter den Freibauern', 'Behind the passed pawn'),
            tx('Vor den Freibauern', 'In front of the passed pawn'),
            tx('In die Ecke', 'In the corner'),
          ],
          0,
          explanation: tx('Hinter dem Bauern wird der Turm mit jedem Bauernzug stärker – '
                  'egal ob eigener oder gegnerischer Bauer.',
              'Behind the pawn the rook gets stronger with every pawn move – whether it is your '
                  'pawn or the opponent’s.'),
          topic: Topic.endgame,
        ),
      ],
    );

Lesson get _keySquaresLesson => Lesson(
      id: 'c3-keysquares',
      title: tx('König vor den Bauern', 'King in front of the pawn'),
      summary: tx('Mit König und Bauer gegen König gewinnen.', 'Winning with king and pawn against king.'),
      topic: Topic.endgame,
      steps: [
        InfoStep(
          tx('Der König führt', 'The king leads'),
          tx('Mit König und Bauer gegen König gilt: Der König geht vor dem Bauern her. Erreicht '
                  'er die Felder zwei Reihen vor dem Bauern (die Schlüsselfelder), gewinnt er '
                  'fast immer.',
              'With king and pawn against king: the king walks in front of the pawn. If it '
                  'reaches the squares two ranks in front of the pawn (the key squares), it '
                  'almost always wins.'),
          fen: '8/8/8/3k4/8/3K4/3P4/8 w - - 0 1',
        ),
        QuizStep(
          tx('Was solltest du mit König und Bauer zuerst tun?', 'What should you do first with king and pawn?'),
          [
            tx('Den König vor den Bauern bringen', 'Bring the king in front of the pawn'),
            tx('Den Bauern sofort losschicken', 'Push the pawn right away'),
            tx('Den König in der Ecke lassen', 'Leave the king in the corner'),
          ],
          0,
          explanation: tx('Der Bauer allein wird abgefangen. Der König bahnt ihm den Weg.',
              'The pawn on its own gets caught. The king clears its path.'),
          topic: Topic.endgame,
        ),
        QuizStep(
          tx('Ein Randbauer (a- oder h-Linie) gegen einen König in der Ecke ist oft …',
              'A rook’s pawn (a- or h-file) against a king in the corner is often …'),
          [tx('Remis', 'a draw'), tx('leicht gewonnen', 'an easy win')],
          0,
          explanation: tx('Der Verteidiger bleibt in der Ecke und wird patt gesetzt oder hält.',
              'The defender stays in the corner and either holds or gets stalemated.'),
          topic: Topic.endgame,
        ),
      ],
    );

Course get _courseEndgame2 => Course(
      id: 'endgame2',
      title: tx('Endspiel-Technik 2', 'Endgame technique 2'),
      subtitle: tx('Treppenmatt, Umwandlung, König vor Bauer',
          'Ladder mate, promotion, king in front'),
      lessons: [_ladderLesson, _promoteLesson, _keySquaresLesson],
      exam: [
        TaskStep(tx('Setze in zwei Zügen matt.', 'Mate in two.'), _ladder,
            const [TaskMove(['a1a7', 'b6b7'], reply: 'g8f8'), TaskMove.mate()],
            success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
        TaskStep(tx('Setze matt.', 'Checkmate.'), _queenRook, const [TaskMove.mate()],
            success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
        TaskStep(_bestMove, _promote, const [TaskMove(['e7e8q'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
        TaskStep(tx('Halte den Bauern auf.', 'Stop the pawn.'), _square,
            const [TaskMove(['d4e3', 'd4e4', 'd4e5'])],
            success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
        QuizStep(
          tx('Wo steht der Turm beim Freibauern am besten?', 'Where is the rook best placed with a passed pawn?'),
          [tx('Dahinter', 'Behind it'), tx('Davor', 'In front of it')],
          0,
          explanation: tx('Türme gehören hinter Freibauern.', 'Rooks belong behind passed pawns.'),
          topic: Topic.endgame,
        ),
      ],
    );

/// Alle Lernpfade in der Reihenfolge Anfänger → Fortgeschritten.
List<LearningPath> get learningPaths => [
      LearningPath(
        id: 'beginner',
        title: tx('Anfänger', 'Beginner'),
        description: tx('Regeln, erste Mattbilder und sicheres Spielen.', 'Rules, first mating patterns and safe play.'),
        courses: [_courseBasics, _courseMates, _courseSafety],
      ),
      LearningPath(
        id: 'improver',
        title: tx('Aufsteiger', 'Improver'),
        description: tx('Gute Eröffnungen und die wichtigsten Taktiken.',
            'Good openings and the most important tactics.'),
        courses: [_courseOpening, _courseTactics, _courseTactics2],
      ),
      LearningPath(
        id: 'advanced',
        title: tx('Fortgeschritten', 'Advanced'),
        description: tx('Endspiel-Technik und Pläne im Mittelspiel.',
            'Endgame technique and middlegame plans.'),
        courses: [_courseEndgame, _courseMiddlegame, _courseEndgame2],
      ),
    ];

/// Einstufungstest: wird schrittweise schwerer.
List<LessonStep> get placementTest => [
      QuizStep(
        tx('Wie viele Punkte ist eine Dame wert?', 'How many points is a queen worth?'),
        ['5', '9', '12'],
        1,
        explanation: tx('Die Dame ist 9 Punkte wert.', 'The queen is worth 9 points.'),
        topic: Topic.rules,
      ),
      TaskStep(tx('Setze matt.', 'Checkmate.'), _backRank, const [TaskMove.mate()],
          success: tx('Richtig.', 'Correct.'), topic: Topic.mate),
      TaskStep(tx('Setze matt.', 'Checkmate.'), _scholar, const [TaskMove.mate()],
          success: tx('Richtig.', 'Correct.'), topic: Topic.mate),
      TaskStep(_bestMove, _italian1, const [TaskMove(['e1g1', 'c2c3', 'd2d3', 'b1c3'])],
          success: tx('Richtig.', 'Correct.'), topic: Topic.opening),
      TaskStep(_bestMove, _knightFork,
          const [TaskMove(['b5c7'], reply: 'e8e7'), TaskMove(['c7a8'])],
          success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
      TaskStep(_bestMove, _skewer,
          const [TaskMove(['a1e1'], reply: 'e4d5'), TaskMove(['e1e8'])],
          success: tx('Richtig.', 'Correct.'), topic: Topic.tactics),
      TaskStep(tx('Halte den Bauern auf.', 'Stop the pawn.'), _square,
          const [TaskMove(['d4e3', 'd4e4', 'd4e5'])],
          success: tx('Richtig.', 'Correct.'), topic: Topic.endgame),
      QuizStep(
        tx('Was ist ein Freibauer?', 'What is a passed pawn?'),
        [
          tx('Ein Bauer, den kein gegnerischer Bauer mehr aufhalten kann', 'A pawn no enemy pawn can stop'),
          tx('Ein Bauer am Rand', 'A pawn on the edge'),
          tx('Ein gedeckter Bauer', 'A protected pawn'),
        ],
        0,
        explanation: tx('Richtig.', 'Correct.'),
        topic: Topic.middlegame,
      ),
    ];

/// Empfohlener Lernpfad nach dem Einstufungstest (Punkte von 8).
String pathForPlacement(int score) => score <= 3
    ? 'beginner'
    : score <= 6
        ? 'improver'
        : 'advanced';

Course? courseById(String id) {
  for (final p in learningPaths) {
    for (final c in p.courses) {
      if (c.id == id) return c;
    }
  }
  return null;
}
