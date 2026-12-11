import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/engine/search_board.dart';

EngineLevel level(int n) => EngineLevel.all[n - 1];

void main() {
  group('Schnelles Engine-Brett (Perft-Referenzwerte)', () {
    int perft(String fen, int d) => SearchBoard.fromFen(fen).perft(d);
    test('Startstellung Tiefe 5', () {
      expect(perft(ChessPosition.initialFen, 5), 4865609);
    });
    test('Kiwipete Tiefe 4', () {
      expect(
          perft('r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1', 4),
          4085603);
    });
    test('Stellung 3 Tiefe 5', () {
      expect(perft('8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1', 5), 674624);
    });
    test('Stellung 4 Tiefe 4', () {
      expect(
          perft('r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1', 4),
          422333);
    });
    test('Stellung 5 Tiefe 4', () {
      expect(perft('rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8', 4),
          2103487);
    });
    test('Chess960-Stellungen (bekannte Referenzwerte)', () {
      expect(
          perft('bqnb1rkr/pp3ppp/3ppn2/2p5/5P2/P2P4/NPP1P1PP/BQ1BNRKR w HFhf - 2 9', 4),
          326672);
      expect(
          perft('2nnrbkr/p1qppppp/8/1ppb4/6PP/3PP3/PPP2P2/BQNNRBKR w HEhe - 1 9', 4),
          667366);
    });

    test('Chess960: Engine-Brett und Regel-Logik zählen gleich', () {
      // Zwei unabhängige Umsetzungen müssen dieselben Zahlen liefern.
      for (final n in [0, 87, 191, 333, 518, 600, 777, 959]) {
        final p = ChessPosition.chess960(n);
        expect(SearchBoard.fromPosition(p).perft(3), p.perft(3),
            reason: 'Startstellung $n');
      }
      final p = ChessPosition.fromFen(
          'b1q1rrkb/pppppppp/3nn3/8/P7/1PPP4/4PPPP/BQNNRKRB w GE - 1 9');
      expect(SearchBoard.fromPosition(p).perft(3), p.perft(3));
    });

    test('Zobrist-Schlüssel stimmt nach Zug und Rücknahme', () {
      final b = SearchBoard.fromFen(
          'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1');
      final lo = b.keyLo, hi = b.keyHi;
      final end = b.generate(0);
      for (var i = 0; i < end; i++) {
        final m = b.moveBuf[i];
        if (b.make(m)) b.unmake(m);
        expect(b.keyLo, lo);
        expect(b.keyHi, hi);
      }
    });
  });

  test('Es gibt 9 Stufen, aufsteigend sortiert', () {
    expect(EngineLevel.all.length, 9);
    for (var i = 1; i < 9; i++) {
      expect(EngineLevel.all[i].maxDepth,
          greaterThanOrEqualTo(EngineLevel.all[i - 1].maxDepth));
    }
  });

  test('Bewertung der Grundstellung ist ausgeglichen', () {
    // Nur der kleine Anzugsvorteil (Tempo) für die ziehende Seite.
    expect(ChessEngine.evaluate(ChessPosition.initial()), 10);
  });

  test('Jede Stufe liefert einen erlaubten Zug', () async {
    final p = ChessPosition.initial();
    for (final l in EngineLevel.all.take(6)) {
      final r = await ChessEngine(random: Random(1)).findMove(p, l,
          thinkTime: ThinkTime.short);
      expect(r, isNotNull);
      expect(p.legalMoves, contains(r!.move));
    }
  });

  test('Findet Grundreihenmatt in 1 (ab Stufe 4)', () async {
    final p = ChessPosition.fromFen('6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1');
    for (final n in [4, 5, 6]) {
      final r = await ChessEngine(random: Random(2)).findMove(p, level(n));
      expect(r!.move.uci, 'a1a8', reason: 'Stufe $n');
    }
  });

  test('Gewinnt die Dame gegen einen Springer (Stufe 4)', () async {
    final p = ChessPosition.fromFen(
        'rnb1kbnr/pppp1ppp/8/4p3/3qP3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 0 1');
    final r = await ChessEngine(random: Random(3)).findMove(p, level(4));
    expect(r!.move.to, parseSquare('d4'));
  });

  test('Nimmt keine vergiftete Figur (Stufe 5 rechnet Rückschlag)', () async {
    // Turm d5 ist durch Bauern c6 gedeckt; Dxd5 verliert die Dame.
    final p = ChessPosition.fromFen('4k3/8/2p5/3r4/8/8/3Q4/4K3 w - - 0 1');
    final r = await ChessEngine(random: Random(4)).findMove(p, level(5));
    expect(r!.move.uci, isNot('d2d5'));
  });

  test('Findet das Schäfermatt auf höchster Stufe', () async {
    final p = ChessPosition.fromFen('r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4');
    final r = await ChessEngine(random: Random(5)).findMove(p, level(6));
    expect(r!.move.uci, 'h5f7');
    expect(r.score, greaterThan(ChessEngine.mateScore - 100));
  });

  test('Stufe 8 hält das Zeitlimit ein (Bedenkzeit kurz = 3 s)', () async {
    final p = ChessPosition.fromFen(
        'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1');
    final sw = Stopwatch()..start();
    final r = await ChessEngine()
        .findMove(p, level(8), thinkTime: ThinkTime.short);
    sw.stop();
    expect(r, isNotNull);
    expect(p.legalMoves, contains(r!.move));
    // ignore: avoid_print
    print('Stufe 8: Tiefe ${r.depth}, ${r.nodes} Knoten, ${sw.elapsedMilliseconds} ms');
    expect(sw.elapsedMilliseconds, lessThan(4000));
  });

  test('Erkennt Wiederholung aus der Partie als Remis', () async {
    // Schwarz steht klar auf Verlust; Weiß soll nicht in eine Wiederholung
    // ziehen, die er vermeiden kann. Wir prüfen nur, dass die Historie
    // verarbeitet wird und ein erlaubter Zug kommt.
    final g = ChessGame();
    for (final u in ['g1f3', 'g8f6', 'f3g1', 'f6g8', 'g1f3', 'g8f6', 'f3g1']) {
      g.play(parseSquare(u.substring(0, 2)), parseSquare(u.substring(2)));
    }
    final r = await ChessEngine(random: Random(7)).findMove(
        g.position, level(6),
        history: g.positions, thinkTime: ThinkTime.short);
    expect(g.position.legalMoves, contains(r!.move));
    // f6g8 würde sofort dreifache Wiederholung bedeuten -> Bewertung 0
    expect(r.score, greaterThanOrEqualTo(-50));
  });

  test('Findet Matt mit Damenopfer-Stellung (Stufe 6)', () async {
    // 1. Dd8+! Txd8 2. Txd8#
    final p = ChessPosition.fromFen('3r2k1/5ppp/8/8/8/8/5PPP/3QR1K1 w - - 0 1');
    final r = await ChessEngine(random: Random(6)).findMove(p, level(6));
    expect(r!.score, greaterThan(ChessEngine.mateScore - 100));
  });

  test('Abbrechen liefert null', () async {
    final r = await ChessEngine()
        .findMove(ChessPosition.initial(), level(6), isCancelled: () => true);
    expect(r, isNull);
  });
}
