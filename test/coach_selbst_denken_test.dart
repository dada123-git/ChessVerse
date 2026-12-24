import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/coach/coach_analyst.dart';
import 'package:chessverse/features/coach/coach_elo.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppStrings.current = const StringsDe();
    CoachSession.reset();
  });
  final engine = ChessEngine();
  Future<EngineResult?> best(ChessPosition p) => engine.findMove(p, kAnalysisLevel, maxTimeMs: 300);

  test('Fehler: besserer Zug wird nicht sofort verraten, nur auf Wunsch', () async {
    final p = ChessPosition.fromFen('rnbqkbnr/ppp2ppp/3p4/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 3');
    final bad = p.legalMoves.firstWhere((m) => m.uci == 'd1g4');
    final b = await best(p);
    final r = await best(p.after(bad));
    final fb = reviewMove(before: p, played: bad, best: b, reply: r, studentElo: 600, friendly: true, seed: 5);
    final bestWords = moveWords(p, b!.move);
    expect(fb.headline, isNot(contains(bestWords)));
    expect(fb.points.any((x) => x.text.contains(bestWords)), isFalse);
    expect(fb.spoken, isNot(contains(bestWords)));
    expect(fb.hiddenBetter!.text, contains(bestWords));
  });

  test('Nur grobe Fehler halten die Partie an', () async {
    final p = ChessPosition.initial();
    final m = p.legalMoves.firstWhere((x) => x.uci == 'a2a3');
    final fb = reviewMove(before: p, played: m, best: await best(p), reply: await best(p.after(m)),
        studentElo: 600, friendly: true, seed: 1);
    expect(fb.offerCorrection, isFalse);
  });

  test('Wenig Hilfe: keine Hinweise auf eigene Chancen', () async {
    // Weiß kann die ungedeckte Dame auf d5 schlagen.
    final p = ChessPosition.fromFen('rnb1kbnr/ppp2ppp/8/3q4/8/2N5/PPPP1PPP/R1BQKBNR w KQkq - 0 4');
    final b = await best(p);
    expect(adviceFor(p, b, null, studentElo: 600), isNotNull);
    expect(adviceFor(p, b, null, studentElo: 600, fewHints: true), isNull);
  });

  test('Allgemeine Tipps nicht bei jedem Zug', () {
    final p = ChessPosition.fromFen('rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2');
    expect(adviceFor(p, null, null, studentElo: 600), isNull);
  });
}
