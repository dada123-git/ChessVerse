import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/features/analysis/pgn_import.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/coach/coach_analyst.dart';
import 'package:chessverse/features/coach/coach_service.dart';
import 'package:chessverse/features/coach/coaches.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppStrings.current = const StringsDe();
    CoachSession.reset();
  });

  test('Coach erkennt die Italienische Partie und nennt sie nur einmal', () {
    final pos = importGame('1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5').game.position;
    expect(CoachSession.openingAt(pos)?.id, 'italian');
    final n = CoachSession.openingNote(pos, me: true);
    expect(n!.text, contains('Italienische Partie'));
    expect(CoachSession.openingNote(pos, me: true), isNull);
  });

  test('Coach-Zug in eine Eröffnung wird erklärt', () {
    final g = importGame('1. e4 e5 2. Nf3 Nc6 3. Bc4').game;
    final before = g.position;
    final m = before.legalMoves.firstWhere((x) => x.uci == 'f8c5');
    expect(explainOwnMove(before, m), contains('Italienische Partie'));
  });

  test('Einsteiger: jede Figurenart wird einmal erklärt', () {
    expect(CoachSession.pieceBasics(3, PieceType.knight)!.text, contains('L'));
    expect(CoachSession.pieceBasics(5, PieceType.knight), isNull);
    expect(CoachSession.pieceBasics(7, PieceType.bishop)!.text, contains('schräg'));
  });

  test('Schlussworte nennen die wichtigste Lehre der Partie', () {
    CoachSession.record(3, MoveQuality.blunder, -400, weak: {Weakness.hangingPiece});
    CoachSession.record(5, MoveQuality.mistake, -500, weak: {Weakness.hangingPiece});
    final t = coachComment(Persona.leo, CoachMoment.loss);
    expect(t, contains('Ungeschützte Figuren'));
  });
}
