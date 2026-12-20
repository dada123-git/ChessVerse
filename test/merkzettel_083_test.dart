import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/puzzles/puzzle.dart';
import 'package:chessverse/features/puzzles/puzzle_explain.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Computerstufen heißen nach Elo und Rang', () {
    for (final l in EngineLevel.all) {
      expect(l.name, contains('Elo'));
      expect(l.name, isNot(contains('Vereins')));
      expect(l.name, isNot(contains('Experte')));
    }
  });

  test('Rätsel-Erklärung: Matt in 1 und falscher Zug', () {
    const p = Puzzle(
      id: 'm1',
      fen: '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1',
      moves: ['a1a8'],
      rating: 800,
      themes: [PuzzleTheme.mate1],
    );
    final lines = explainSolution(p);
    expect(lines.first.good, isTrue);
    expect(lines.first.move, 'Ta8#');
    expect(lines.first.text, contains('Schachmatt'));
    expect(lines.first.text, contains('Grundreihenmatt'));
    final pos = p.start;
    final wrong = pos.legalMoves.firstWhere((m) => m.uci == 'a1a7');
    final best = pos.legalMoves.firstWhere((m) => m.uci == 'a1a8');
    final hidden = explainWrong(pos, wrong, best, mateExpected: true, revealBest: false);
    expect(hidden.join(' '), isNot(contains('Ta8')));
    final full = explainWrong(pos, wrong, best, mateExpected: true);
    expect(full.last, contains('Ta8'));
  });

  test('Rätsel-Erklärung: Gabel wird benannt, Alternativen erklärt', () {
    const p = Puzzle(
      id: 'f',
      fen: 'r3k3/8/8/3N4/8/8/8/4K3 w - - 0 1',
      moves: ['d5c7'],
      rating: 900,
      themes: [PuzzleTheme.fork],
    );
    final first = explainSolution(p).first;
    expect(first.text, contains('Gabel'));
    expect(first.text, contains('Schach'));
    expect(explainAlternatives(p), isA<List>());
  });

  testWidgets('Tischmodus dreht nur die Figuren der oberen Seite', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(
          width: 400,
          child: ChessBoard(
            position: ChessPosition.initial(),
            selected: null,
            lastMove: null,
            onSquareTap: (_) {},
            onDragStart: (_) {},
            onDrop: (_, _) {},
            turnedColor: PieceColor.black,
          ),
        ),
      ),
    ));
    final turned = t.widgetList<PieceView>(find.byType(PieceView)).where((v) => v.turned);
    expect(turned, hasLength(16));
    expect(turned.every((v) => v.piece.color == PieceColor.black), isTrue);
    expect(find.byType(RotatedBox), findsWidgets);
    expect(GameSettings.fromJson(
            const GameSettings(mode: GameMode.local, tableMode: true).toJson())
        .tableMode, isTrue);
  });

  test('Analyse schrittweise: 3 Stufen, Abbrechen behält Ergebnis', () async {
    final s = AnalysisService(MemoryStore());
    final g = replayGame(ChessPosition.initialFen, ['e2e4', 'e7e5', 'g1f3', 'b8c6']);
    s.request('x', g, stepwise: true);
    expect(s.progressOf('x')!.stages, 3);
    expect(s.progressOf('x')!.stage, 1);
    while (s.analysisFor('x', g) == null) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    // Erstes Ergebnis steht, Stufe 2 läuft oder wartet.
    expect(s.progressOf('x')?.stage, 2);
    s.cancel('x');
    await s.idle();
    expect(s.analysisFor('x', g), isNotNull);
    expect(s.isDeep('x'), isFalse);
  });

  test('Fehler sind je Spieler getrennt', () async {
    final s = AnalysisService(MemoryStore());
    final g = replayGame(ChessPosition.initialFen, ['f2f3', 'e7e5', 'g2g4', 'd8h4']);
    s.request('n', g, msPerPosition: 80);
    await s.idle();
    final a = s.analysisFor('n', g)!;
    expect(a.summary(PieceColor.white).errors, isNotEmpty);
    expect(a.summary(PieceColor.black).errors, isEmpty);
  });
}
