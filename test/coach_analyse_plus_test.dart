import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/coach/coach_analyst.dart';
import 'package:chessverse/features/coach/coach_elo.dart';
import 'package:chessverse/features/coach/coach_insight.dart';
import 'package:chessverse/features/coach/coach_report_view.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    AppStrings.current = const StringsDe();
    CoachSession.reset();
    CoachGameLog.reset();
  });
  final engine = ChessEngine();
  Future<EngineResult?> best(ChessPosition p) => engine.findMove(p, kAnalysisLevel, maxTimeMs: 300);

  Future<CoachFeedback> review(String fen, String uci) async {
    final p = ChessPosition.fromFen(fen);
    final m = p.legalMoves.firstWhere((x) => x.uci == uci);
    return reviewMove(before: p, played: m, best: await best(p), reply: await best(p.after(m)),
        studentElo: 800, friendly: true, seed: 5);
  }

  test('Dame auf ein angegriffenes Feld = Figur eingestellt, Feld rot', () async {
    // Dg4 wird vom Läufer c8 geschlagen.
    final fb = await review('rnbqkbnr/ppp2ppp/3p4/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 3', 'd1g4');
    expect(fb.kind, ErrorKind.hangsMoved);
    expect(fb.dangerSquare, squareOf(6, 3));
    expect(fb.points.any((p) => p.label.contains('Figur eingestellt')), isTrue);
    // Der bessere Zug steht trotzdem nicht in der Erklärung.
    expect(fb.points.any((p) => p.label.startsWith('Fehlerart') && p.text.contains('nach')), isFalse);
  });

  test('Angegriffene Figur nicht gerettet = Drohung übersehen', () async {
    // Springer f3 wird vom Bauern e4 angegriffen; Weiß zieht a3.
    final fb = await review('rnbqkbnr/pppp1ppp/8/8/4p3/5N2/PPPPPPPP/RNBQKB1R w KQkq - 0 3', 'a2a3');
    expect(fb.kind, ErrorKind.missedThreat);
    expect(fb.dangerSquare, squareOf(5, 2));
  });

  test('Guter Zug hat keine Fehlerart', () async {
    final fb = await review(ChessPosition.initial().toFen(), 'e2e4');
    expect(fb.kind, isNull);
  });

  test('Datenleiste zählt Material und bedrohte Figuren', () {
    // Weiß hat einen Springer mehr, der Springer auf f3 ist bedroht.
    final p = ChessPosition.fromFen('r1bqkbnr/pppp1ppp/8/8/4p3/5N2/PPPPPPPP/RNBQKB1R w KQkq - 0 3');
    final s = positionStats(p, PieceColor.white);
    expect(s.firstWhere((c) => c.label == 'Material').value, '+3 Bauern');
    expect(s.firstWhere((c) => c.label == 'Bedroht').value, '1');
    expect(s.any((c) => c.label == 'Züge'), isTrue);
  });

  MoveLog log(int no, MoveQuality q, int before, int after, {ErrorKind? k, GamePhase ph = GamePhase.opening}) =>
      MoveLog(moveNo: no, played: 'Zug $no', quality: q, winBefore: before, winAfter: after, phase: ph, kind: k, better: 'Besser $no');

  test('Bericht: Genauigkeit, Abschnitte, Fehlerarten, Schlüsselmomente, Wendepunkt', () {
    CoachGameLog.add(log(1, MoveQuality.best, 52, 52));
    CoachGameLog.add(log(3, MoveQuality.good, 52, 50));
    CoachGameLog.add(log(5, MoveQuality.blunder, 55, 20, k: ErrorKind.hangsMoved, ph: GamePhase.middlegame));
    CoachGameLog.add(log(7, MoveQuality.mistake, 25, 12, k: ErrorKind.hangsMoved, ph: GamePhase.middlegame));
    CoachGameLog.add(log(9, MoveQuality.good, 12, 11, ph: GamePhase.endgame));
    final r = CoachGameLog.report()!;
    expect(r.moves.length, 5);
    expect(r.count(MoveQuality.blunder), 1);
    expect(r.accuracy, inInclusiveRange(1, 99));
    expect(r.phaseAccuracy[GamePhase.opening]!, greaterThan(r.phaseAccuracy[GamePhase.middlegame]!));
    expect(r.kinds.first.key, ErrorKind.hangsMoved);
    expect(r.kinds.first.value, 2);
    expect(r.keyMoments.first.moveNo, 5);
    expect(r.turningPoint?.moveNo, 5);
    expect(r.bestStreak, 2);
    expect(r.verdict(), contains('Figur eingestellt'));
    expect(r.nextGoal(), contains('Sicherheits-Check'));
    expect(r.toSummary(DateTime(2026, 12, 24))['k'], {'hangsMoved': 2});
    // Zurücknehmen: späterer Eintrag ersetzt alles ab dieser Zugnummer.
    CoachGameLog.add(log(5, MoveQuality.good, 55, 54, ph: GamePhase.middlegame));
    expect(CoachGameLog.moves.length, 3);
  });

  testWidgets('Bericht zeigt besseren Zug erst nach Antippen', (t) async {
    CoachGameLog.add(log(1, MoveQuality.good, 52, 50));
    CoachGameLog.add(log(3, MoveQuality.blunder, 50, 15, k: ErrorKind.allowsFork, ph: GamePhase.middlegame));
    await t.pumpWidget(MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: CoachReportView(report: CoachGameLog.report()!, previousAccuracy: 70)))));
    expect(find.byKey(const Key('coach_report')), findsOneWidget);
    expect(find.textContaining('Gabel zugelassen'), findsWidgets);
    expect(find.textContaining('Besser war'), findsNothing);
    await t.tap(find.byKey(const Key('coach_moment_3')));
    await t.pump();
    expect(find.textContaining('Besser war: Besser 3'), findsOneWidget);
  });
}
