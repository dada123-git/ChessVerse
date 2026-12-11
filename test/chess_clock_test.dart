import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/features/board/chess_clock.dart';
import 'package:chessverse/features/board/chess_position.dart';

void main() {
  test('Einteilung der Zeitkontrollen', () {
    expect(const TimeControl(60, 0).category, ClockCategory.bullet);
    expect(const TimeControl(120, 1).category, ClockCategory.bullet);
    expect(const TimeControl(180, 2).category, ClockCategory.blitz);
    expect(const TimeControl(300, 0).category, ClockCategory.blitz);
    expect(const TimeControl(600, 0).category, ClockCategory.rapid);
    expect(const TimeControl(900, 10).category, ClockCategory.rapid);
    expect(const TimeControl(1800, 0).category, ClockCategory.classical);
    expect(const TimeControl(180, 2).label, '3+2');
  });

  test('Uhr: Zeit läuft nur für die Seite am Zug, Inkrement, Pause', () {
    var now = 0;
    final c = ChessClock(const TimeControl(60, 2), now: () => now);
    expect(c.timeLeft(PieceColor.white), 60000);
    c.start(PieceColor.black); // nach dem ersten Zug von Weiß
    now += 5000;
    expect(c.timeLeft(PieceColor.black), 55000);
    expect(c.timeLeft(PieceColor.white), 60000);
    c.onMove(PieceColor.black);
    expect(c.timeLeft(PieceColor.black), 57000); // +2 s Inkrement
    now += 10000;
    expect(c.timeLeft(PieceColor.white), 50000);
    c.pause();
    now += 30000;
    expect(c.timeLeft(PieceColor.white), 50000);
    c.resume();
    now += 50000;
    expect(c.flagged, PieceColor.white);
    expect(c.timeLeft(PieceColor.white), 0);
  });

  test('Anzeigeformat', () {
    expect(ChessClock.format(300000), '5:00');
    expect(ChessClock.format(59001), '1:00');
    expect(ChessClock.format(9400), '9.4');
    expect(ChessClock.format(3900000), '1:05:00');
  });

  test('Zeitüberschreitung: Sieg oder Remis bei zu wenig Material', () {
    final g = ChessGame();
    g.flag(PieceColor.white);
    expect(g.outcome!.winner, PieceColor.black);
    expect(g.outcome!.reason, GameEndReason.timeout);

    final g2 = ChessGame(ChessPosition.fromFen('8/8/4k3/4p3/8/3KN3/8/8 b - - 0 1'));
    g2.flag(PieceColor.black); // Weiß hat nur König + Springer
    expect(g2.outcome!.winner, isNull);
    expect(g2.outcome!.reason, GameEndReason.timeoutDraw);

    final g3 = ChessGame(ChessPosition.fromFen('8/8/4k3/8/8/3KR3/8/8 b - - 0 1'));
    g3.flag(PieceColor.black);
    expect(g3.outcome!.winner, PieceColor.white);
  });
}
