import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/features/board/chess_position.dart';

ChessGame _shuffle(int times) {
  final g = ChessGame();
  for (var i = 0; i < times; i++) {
    g.play(parseSquare('g1'), parseSquare('f3'));
    g.play(parseSquare('g8'), parseSquare('f6'));
    g.play(parseSquare('f3'), parseSquare('g1'));
    g.play(parseSquare('f6'), parseSquare('g8'));
  }
  return g;
}

void main() {
  test('Dreifach: nur beanspruchbar, fünffach: automatisch', () {
    final g = _shuffle(2);
    expect(g.repetitionCount, 3);
    expect(g.outcome, isNull);
    expect(g.claimableDraw, GameEndReason.repetition);
    final h = _shuffle(4);
    expect(h.outcome?.reason, GameEndReason.fivefold);
    expect(g.claimDraw(), isTrue);
    expect(g.outcome?.reason, GameEndReason.repetition);
  });

  test('50 Züge beanspruchbar, 75 automatisch', () {
    final a = ChessGame(ChessPosition.fromFen('4k3/8/8/8/8/8/8/R3K3 w - - 100 80'));
    expect(a.outcome, isNull);
    expect(a.claimableDraw, GameEndReason.fiftyMoves);
    final b = ChessGame(ChessPosition.fromFen('4k3/8/8/8/8/8/8/R3K3 w - - 150 80'));
    expect(b.outcome?.reason, GameEndReason.seventyFiveMoves);
  });

  test('König + Bauer ist kein Remis', () {
    final g = ChessGame(ChessPosition.fromFen('4k3/8/8/8/8/8/4P3/4K3 w - - 0 1'));
    expect(g.outcome, isNull);
  });

  test('Zeit: Remis nur, wenn Matt unmöglich', () {
    // Springer gegen König + Dame: Remis
    var g = ChessGame(ChessPosition.fromFen('4k3/4q3/8/8/8/8/8/1N2K3 w - - 0 1'));
    g.flag(PieceColor.black);
    expect(g.outcome?.reason, GameEndReason.timeoutDraw);
    // Springer gegen König + Bauer: Matt möglich -> Gewinn
    g = ChessGame(ChessPosition.fromFen('4k3/4p3/8/8/8/8/8/1N2K3 w - - 0 1'));
    g.flag(PieceColor.black);
    expect(g.outcome?.reason, GameEndReason.timeout);
    // Nur König: Remis
    g = ChessGame(ChessPosition.fromFen('4k3/4q3/8/8/8/8/8/4K3 w - - 0 1'));
    g.flag(PieceColor.black);
    expect(g.outcome?.reason, GameEndReason.timeoutDraw);
  });
}
