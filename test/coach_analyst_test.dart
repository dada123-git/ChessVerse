import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/coach/coach_analyst.dart';
import 'package:chessverse/features/coach/coach_elo.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:flutter_test/flutter_test.dart';

ChessMove mv(ChessPosition p, String uci) =>
    p.legalMoves.firstWhere((m) => m.uci == uci);

void main() {
  final engine = ChessEngine();
  Future<EngineResult?> best(ChessPosition p) => engine.findMove(p, kAnalysisLevel, maxTimeMs: 300);

  test('Ungedeckte Figur wird erkannt', () {
    // Weißer Springer e5 hängt (Dame d6 greift an, nichts deckt).
    final p = ChessPosition.fromFen('rnb1kbnr/ppp2ppp/3q4/4N3/8/8/PPPP1PPP/RNBQKB1R w KQkq - 0 4');
    final loose = loosePieces(p, PieceColor.white);
    expect(loose.map((l) => squareName(l.square)), contains('e5'));
  });

  test('Patzer: Dame einstellen -> Korrektur angeboten, konkrete Gefahr', () async {
    final p = ChessPosition.fromFen('rnbqkbnr/ppp2ppp/3p4/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 3');
    final played = mv(p, 'd1h5');
    final b = await best(p);
    // Schlechter Zug: Dame nach g4, wo der Läufer c8 sie schlägt.
    final bad = mv(p, 'd1g4');
    final after = p.after(bad);
    final r = await best(after);
    final fb = reviewMove(before: p, played: bad, best: b, reply: r, studentElo: 600, friendly: true);
    expect(fb.quality, MoveQuality.blunder);
    expect(fb.offerCorrection, isTrue);
    expect(fb.headline, contains('Fehler'));
    expect(fb.spoken, contains('Dame'));
    expect(fb.points.any((x) => x.text.contains('Dame')), isTrue);
    expect(played.uci, 'd1h5');
  });

  test('Guter Zug: Lob mit Begründung', () async {
    final p = ChessPosition.initial();
    final m = mv(p, 'g1f3');
    final b = await best(p);
    final r = await best(p.after(m));
    final fb = reviewMove(before: p, played: m, best: b, reply: r, studentElo: 600, friendly: true);
    expect(fb.tone, anyOf(CoachTone.good, CoachTone.info));
    expect(fb.headline, isNotEmpty);
  });

  test('Hinweise in 4 Stufen', () async {
    // Weiß kann die ungedeckte Dame auf d5 schlagen.
    final p = ChessPosition.fromFen('rnb1kbnr/ppp2ppp/8/3q4/8/2N5/PPPP1PPP/R1BQKBNR w KQkq - 0 4');
    final b = (await best(p))!;
    expect(b.move.uci, 'c3d5');
    expect(hintFor(p, b, 1).text, isNotEmpty);
    expect(hintFor(p, b, 2).mark, b.move.from);
    expect(hintFor(p, b, 3).arrow, b.move);
    expect(hintFor(p, b, 4).text, contains('d5'));
  });

  test('Trainer-Elo 100–2000 ergibt Engine-Stufen', () {
    for (final e in kCoachElos) {
      final l = coachEngineLevel(e.elo);
      expect(l.number, inInclusiveRange(1, 9));
    }
    expect(coachEngineLevel(100).randomMoveChance, greaterThan(0.5));
    expect(coachEngineLevel(2000).randomMoveChance, 0);
  });

  test('Eigener Zug wird erklärt', () {
    final p = ChessPosition.fromFen('r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3');
    final m = mv(p, 'f1c4');
    expect(explainOwnMove(p, m), isNotNull);
    final castle = ChessPosition.fromFen('r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 4 4');
    expect(explainOwnMove(castle, mv(castle, 'e1g1')), contains('Rochade'));
  });

  test('Coach sagt an, was jetzt zu tun ist', () async {
    // Weißer Springer e5 wird von der Dame angegriffen.
    final p = ChessPosition.fromFen('rnb1kbnr/ppp2ppp/3q4/4N3/8/8/PPPP1PPP/RNBQKB1R w KQkq - 0 4');
    final b = await best(p);
    final a = adviceFor(p, b, null, studentElo: 600);
    expect(a, contains('e5'));
    final start = adviceFor(ChessPosition.initial(), null, null, studentElo: 300);
    expect(start, contains('Zentrum'));
  });

  test('Unentwickelte Figuren werden richtig gezählt (Springer/Läufer)', () {
    // Weiß: Springer b1 entwickelt (c3), Springer g1, Läufer c1 und f1 zu Hause.
    final p = ChessPosition.fromFen('rnbqkbnr/pppp1ppp/8/4p3/4P3/2N5/PPPP1PPP/R1BQKBNR w KQkq - 0 3');
    final t = undevelopedText(p, PieceColor.white);
    expect(t, contains('1 Springer (g1)'));
    expect(t, contains('2 Läufer (c1, f1)'));
    // Schwarz: alles zu Hause.
    final b = undevelopedText(p, PieceColor.black);
    expect(b, contains('2 Springer (b8, g8)'));
    expect(b, contains('2 Läufer (c8, f8)'));
  });
}
