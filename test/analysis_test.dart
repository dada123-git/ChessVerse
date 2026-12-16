import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/analysis/game_analysis.dart';
import 'package:chessverse/features/analysis/pgn_import.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/engine/engine_runner.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:flutter_test/flutter_test.dart';

ChessGame _game(List<String> uci, [String fen = ChessPosition.initialFen]) =>
    replayGame(fen, uci);

Future<GameAnalysis> _analyse(ChessGame g, {int ms = 150}) async {
  final evals = await evaluateGame(g, EngineRunner(), msPerPosition: ms);
  return GameAnalysis.fromEvals(g, evals!);
}

void main() {
  test('Gewinnchance und Bewertungstext', () {
    expect(winPercent(0), closeTo(50, 0.01));
    expect(winPercent(300), greaterThan(70));
    expect(winPercent(-300), lessThan(30));
    expect(winPercent(kMateScore - 3), 100);
    expect(formatEval(123), '+1,2');
    expect(formatEval(-40), '−0,4');
    expect(formatEval(2), '0,0');
    expect(formatEval(kMateScore - 3), '#2');
    expect(formatEval(-(kMateScore - 1)), '−#1');
    expect(mateIn(kMateScore - 5), 3);
  });

  test('Narrenmatt: Weiß patzt, Schwarz setzt matt', () async {
    final a = await _analyse(_game(['f2f3', 'e7e5', 'g2g4', 'd8h4']));
    expect(a.moves, hasLength(4));
    final g4 = a.moves[2];
    expect(g4.moveClass, MoveClass.blunder);
    expect(g4.kind, MistakeKind.allowsMate);
    expect(g4.explanation, contains('Schwarz'));
    expect(g4.explanation, contains('mattsetzen'));
    final mate = a.moves[3];
    expect(mate.moveClass, MoveClass.best);
    expect(mate.explanation, 'Schachmatt!');
    expect(
      a.summary(PieceColor.black).accuracy,
      greaterThan(a.summary(PieceColor.white).accuracy),
    );
  });

  test('eingestellte Dame wird erkannt', () async {
    // Weiß stellt die Dame auf h5 ein, wo der Springer f6 sie schlägt.
    final a = await _analyse(_game(['e2e4', 'g8f6', 'd1h5', 'f6h5']), ms: 200);
    final qh5 = a.moves[2];
    expect(qh5.moveClass, MoveClass.blunder);
    expect(qh5.kind, MistakeKind.hangsPiece);
    expect(qh5.explanation, contains('die Dame auf h5'));
    expect(qh5.bestSan, isNotNull);
  });

  test('verpasstes Matt wird erkannt', () async {
    // Weiß: Dh5, Lc4; Matt mit Dxf7 möglich, Weiß spielt stattdessen a3.
    final g = _game(['e2e4', 'e7e5', 'f1c4', 'b8c6', 'd1h5', 'g8f6', 'a2a3']);
    final a = await _analyse(g, ms: 200);
    final a3 = a.moves.last;
    expect(a3.kind, MistakeKind.missedMate);
    expect(a3.bestSan, 'Dxf7#');
    expect(a3.moveClass.isError, isTrue);
  });

  test('Genauigkeit liegt zwischen 0 und 100', () async {
    final a = await _analyse(
      _game(['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1b5', 'a7a6']),
      ms: 100,
    );
    for (final c in PieceColor.values) {
      final acc = a.summary(c).accuracy;
      expect(acc, inInclusiveRange(0, 100));
    }
  });

  test('Dienst speichert Analyse und lädt sie wieder', () async {
    final store = MemoryStore();
    final s = AnalysisService(store);
    final g = _game(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
    s.request('x', g, msPerPosition: 80);
    expect(s.progress('x'), isNotNull);
    await s.idle();
    expect(s.has('x'), isTrue);
    expect(s.progress('x'), isNull);

    final s2 = AnalysisService(store);
    await s2.load();
    final a = s2.analysisFor('x', g);
    expect(a, isNotNull);
    expect(a!.moves[2].moveClass, MoveClass.blunder);
  });

  test('Gleiche Stellungen werden nicht neu gerechnet, gründlich ersetzt schnell', () async {
    final store = MemoryStore();
    final s = AnalysisService(store);
    final g = _game(['e2e4', 'e7e5', 'g1f3']);
    s.request('a', g, msPerPosition: 60);
    expect(s.progressOf('a')!.total, 4);
    await s.idle();
    final cached = s.cachedPositions;
    expect(cached, greaterThanOrEqualTo(3));
    final sw = Stopwatch()..start();
    s.request('b', g, msPerPosition: 60);
    await s.idle();
    expect(sw.elapsedMilliseconds, lessThan(150)); // alles aus dem Speicher
    expect(s.cachedPositions, cached);
    expect(s.isDeep('a'), isFalse);
    s.request('a', g, msPerPosition: 120, mode: AnalysisMode.deep);
    await s.idle();
    expect(s.isDeep('a'), isTrue);
    final s2 = AnalysisService(store);
    await s2.load();
    expect(s2.isDeep('a'), isTrue);
    expect(s2.cachedPositions, cached);
  });

  test('Abbrechen stoppt die Analyse', () async {
    final s = AnalysisService(MemoryStore());
    s.request('c', _game(['e2e4', 'e7e5', 'g1f3', 'b8c6']), msPerPosition: 200);
    s.cancel('c');
    await s.idle();
    expect(s.has('c'), isFalse);
    expect(s.progress('c'), isNull);
  });

  test('Fremdpartien werden nicht dauerhaft gespeichert', () async {
    final store = MemoryStore();
    final s = AnalysisService(store);
    s.request('fremd', _game(['e2e4']), msPerPosition: 50, persist: false);
    await s.idle();
    expect(s.has('fremd'), isTrue);
    expect(store.data[AnalysisService.keyAnalyses], isNull);
  });

  group('Import', () {
    test('PGN mit Kopfzeilen, Kommentaren und Varianten', () {
      const pgn = '''
[Event "Test"]
[White "Anna"]
[Black "Bernd"]
[Result "1-0"]

1. e4 {Königsbauer} e5 2. Nf3 (2. Bc4 Nf6) Nc6 3. Bb5 a6 \$1 4. Ba4 Nf6
5. O-O Be7 6. Re1 b5 7. Bb3 d6 8. c3 O-O 1-0
''';
      final g = importGame(pgn);
      expect(g.white, 'Anna');
      expect(g.black, 'Bernd');
      expect(g.game.moves, hasLength(16));
      expect(g.game.moves[8].notation, '0-0');
    });

    test('deutsche Notation und Umwandlung', () {
      final g = importGame('1. e4 d5 2. exd5 Sf6 3. Lb5+ Ld7');
      expect(g.game.moves.last.notation, 'Ld7');
      final p = importGame(
        '[FEN "8/P7/8/8/8/8/8/k6K w - - 0 1"]\n\n1. a8=Q+ Kb2',
      );
      expect(p.game.moves.first.move.promotion, PieceType.queen);
    });

    test('nur FEN', () {
      final g = importGame(
        'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3',
      );
      expect(g.game.moves, isEmpty);
      expect(g.game.position.sideToMove, PieceColor.white);
    });

    test('verständliche Fehlermeldungen', () {
      expect(() => importGame(''), throwsA(isA<ImportException>()));
      expect(
        () => importGame('1. e4 e5 2. Ke3'),
        throwsA(
          isA<ImportException>().having(
            (e) => e.message,
            'message',
            contains('Ke3'),
          ),
        ),
      );
      expect(
        () => importGame('8/8/8/8/8/8/8/8 w - - 0 1'),
        throwsA(isA<ImportException>()),
      );
    });

    test('Chess960 aus PGN', () {
      final start = ChessPosition.chess960(100);
      final g = importGame(
        '[Variant "Chess960"]\n[FEN "${start.toFen()}"]\n\n1. e4',
      );
      expect(g.game.position.chess960, isTrue);
    });
  });

  test('Einfache Sprache, Eröffnungszüge, Bericht', () async {
    final start = ChessPosition.initial();
    final nf3 = start.legalMoves.firstWhere((m) => m.uci == 'g1f3');
    expect(plainMove(start, nf3), 'Springer nach f3 (Sf3)');
    expect(isBookLine(['e2e4', 'e7e5', 'g1f3']), isTrue);
    expect(isBookLine(['g2g4', 'e7e5']), isFalse);
    final g = _game(['e2e4', 'e7e5', 'g1f3', 'b8c6']);
    final evals = await evaluateGame(g, EngineRunner(), msPerPosition: 60);
    final a = GameAnalysis.fromEvals(g, evals!);
    expect(a.moves.first.moveClass, MoveClass.book);
    expect(a.summary(PieceColor.white).personalSummary, isNotEmpty);
  });
}
