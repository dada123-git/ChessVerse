import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/features/board/chess_position.dart';

List<String> targets(ChessPosition p, String from) =>
    p.legalTargets(parseSquare(from)).map(squareName).toList()..sort();

ChessMove? mv(ChessPosition p, String from, String to, [PieceType? promo]) =>
    p.play(parseSquare(from), parseSquare(to), promotion: promo);

/// Spielt Züge in Koordinaten-Schreibweise ("e2e4 e7e5 ...").
ChessGame playGame(String uciMoves, [ChessGame? game]) {
  final g = game ?? ChessGame();
  for (final u in uciMoves.split(' ').where((s) => s.isNotEmpty)) {
    final promo = u.length > 4
        ? Piece.fromFenChar(u[4])!.type
        : null;
    final r = g.play(parseSquare(u.substring(0, 2)), parseSquare(u.substring(2, 4)),
        promotion: promo);
    expect(r, isNotNull, reason: 'Zug $u sollte erlaubt sein');
  }
  return g;
}

void main() {
  group('Perft (Anzahl aller Zugfolgen, bekannte Referenzwerte)', () {
    test('Startstellung bis Tiefe 4', () {
      final p = ChessPosition.initial();
      expect(p.perft(1), 20);
      expect(p.perft(2), 400);
      expect(p.perft(3), 8902);
      expect(p.perft(4), 197281);
    });

    test('„Kiwipete“ (Rochade, En passant, Umwandlung) bis Tiefe 3', () {
      final p = ChessPosition.fromFen(
          'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1');
      expect(p.perft(1), 48);
      expect(p.perft(2), 2039);
      expect(p.perft(3), 97862);
    });

    test('Endspiel-Stellung 3 bis Tiefe 4', () {
      final p = ChessPosition.fromFen('8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1');
      expect(p.perft(1), 14);
      expect(p.perft(2), 191);
      expect(p.perft(3), 2812);
      expect(p.perft(4), 43238);
    });

    test('Stellung 4 (Umwandlungen, Schach) bis Tiefe 3', () {
      final p = ChessPosition.fromFen(
          'r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1');
      expect(p.perft(1), 6);
      expect(p.perft(2), 264);
      expect(p.perft(3), 9467);
    });

    test('Stellung 5 bis Tiefe 3', () {
      final p = ChessPosition.fromFen(
          'rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ - 1 8');
      expect(p.perft(1), 44);
      expect(p.perft(2), 1486);
      expect(p.perft(3), 62379);
    });
  });

  group('Regeln', () {
    test('FEN hin und zurück', () {
      expect(ChessPosition.initial().toFen(), ChessPosition.initialFen);
    });

    test('Zugrecht, Schlagen, unerlaubte Züge', () {
      final p = ChessPosition.initial();
      expect(targets(p, 'e2'), ['e3', 'e4']);
      expect(targets(p, 'e7'), isEmpty);
      expect(mv(p, 'e2', 'e5'), isNull);
      expect(mv(p, 'e2', 'e4'), isNotNull);
      expect(mv(p, 'd7', 'd5'), isNotNull);
      expect(mv(p, 'e4', 'd5')!.captured,
          const Piece(PieceType.pawn, PieceColor.black));
    });

    test('Rochade kurz und lang, inkl. Turmbewegung', () {
      final p = ChessPosition.fromFen('r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1');
      expect(targets(p, 'e1'), containsAll(['g1', 'c1']));
      expect(mv(p, 'e1', 'g1')!.isCastling, isTrue);
      expect(p.pieceAt(parseSquare('f1')),
          const Piece(PieceType.rook, PieceColor.white));
      expect(p.pieceAt(parseSquare('h1')), isNull);
      expect(mv(p, 'e8', 'c8')!.isCastling, isTrue);
      expect(p.pieceAt(parseSquare('d8')),
          const Piece(PieceType.rook, PieceColor.black));
      expect(p.castling, [false, false, false, false]);
    });

    test('Keine Rochade aus dem Schach, durch Schach oder nach Königszug', () {
      // Läufer auf b4 gibt Schach -> keine Rochade
      var p = ChessPosition.fromFen('4k3/8/8/8/1b6/8/8/R3K2R w KQ - 0 1');
      expect(targets(p, 'e1'), isNot(contains('g1')));
      // Turm auf f8 deckt f1 -> kurze Rochade verboten, lange erlaubt
      p = ChessPosition.fromFen('4kr2/8/8/8/8/8/8/R3K2R w KQ - 0 1');
      expect(targets(p, 'e1'), isNot(contains('g1')));
      expect(targets(p, 'e1'), contains('c1'));
      // König zieht hin und zurück -> Rechte weg
      p = ChessPosition.fromFen('4k3/8/8/8/8/8/8/R3K2R w KQ - 0 1');
      mv(p, 'e1', 'e2');
      mv(p, 'e8', 'e7');
      mv(p, 'e2', 'e1');
      mv(p, 'e7', 'e8');
      expect(targets(p, 'e1'), isNot(contains('g1')));
    });

    test('En passant nur direkt nach dem Doppelschritt', () {
      final g = playGame('e2e4 a7a6 e4e5 d7d5');
      final p = g.position;
      expect(targets(p, 'e5'), contains('d6'));
      final m = mv(p.copy(), 'e5', 'd6')!;
      expect(m.isEnPassant, isTrue);
      final after = p.copy()..play(parseSquare('e5'), parseSquare('d6'));
      expect(after.pieceAt(parseSquare('d5')), isNull);
      // Einen Zug später nicht mehr möglich
      playGame('b1c3 a6a5', g);
      expect(targets(g.position, 'e5'), isNot(contains('d6')));
    });

    test('Bauernumwandlung mit Auswahl', () {
      final p = ChessPosition.fromFen('7k/P7/8/8/8/8/8/K7 w - - 0 1');
      expect(p.isPromotion(parseSquare('a7'), parseSquare('a8')), isTrue);
      final m = mv(p, 'a7', 'a8', PieceType.knight)!;
      expect(m.promotion, PieceType.knight);
      expect(p.pieceAt(parseSquare('a8')),
          const Piece(PieceType.knight, PieceColor.white));
    });

    test('Gefesselte Figur darf nicht ziehen', () {
      final p = ChessPosition.fromFen('k3r3/8/8/8/8/8/4N3/4K3 w - - 0 1');
      expect(targets(p, 'e2'), isEmpty);
    });

    test('Notation auf Deutsch', () {
      final g = playGame('e2e4 e7e5 g1f3 b8c6 f1c4 g8f6 e1g1 f8c5 f3e5');
      expect(g.moves.map((m) => m.notation).join(' '),
          'e4 e5 Sf3 Sc6 Lc4 Sf6 0-0 Lc5 Sxe5');
    });
  });

  group('Partie-Ende', () {
    test('Schachmatt (Narrenmatt)', () {
      final g = playGame('f2f3 e7e5 g2g4 d8h4');
      expect(g.outcome!.reason, GameEndReason.checkmate);
      expect(g.outcome!.winner, PieceColor.black);
      expect(g.outcome!.result, '0–1');
      expect(g.lastMove!.notation, 'Dh4#');
      // Nach dem Matt sind keine Züge mehr möglich
      expect(g.play(parseSquare('a2'), parseSquare('a3')), isNull);
    });

    test('Patt', () {
      final g = ChessGame(
          ChessPosition.fromFen('7k/8/6Q1/8/8/8/8/K7 w - - 0 1'));
      expect(g.outcome, isNull);
      g.play(parseSquare('g6'), parseSquare('f7'));
      expect(g.outcome!.reason, GameEndReason.stalemate);
      expect(g.outcome!.winner, isNull);
    });

    test('Ungenügendes Material', () {
      bool insufficient(String fen) =>
          ChessPosition.fromFen(fen).isInsufficientMaterial;
      expect(insufficient('8/8/4k3/8/8/3K4/8/8 w - - 0 1'), isTrue); // K-K
      expect(insufficient('8/8/4k3/8/8/3KB3/8/8 w - - 0 1'), isTrue); // K+L
      expect(insufficient('8/8/4k3/8/8/3KN3/8/8 w - - 0 1'), isTrue); // K+S
      expect(insufficient('8/8/3bk3/8/8/3KB3/8/8 w - - 0 1'),
          isTrue); // Läufer gleichfarbig (d6, e3)
      expect(insufficient('8/8/2b1k3/8/8/3KB3/8/8 w - - 0 1'),
          isFalse); // Läufer verschiedenfarbig (c6, e3)
      expect(insufficient('8/8/4k3/8/8/3KP3/8/8 w - - 0 1'), isFalse);
      // Schlagen bis K-K beendet die Partie
      final g = ChessGame(
          ChessPosition.fromFen('8/8/4k3/8/8/3K4/4q3/8 w - - 0 1'));
      g.play(parseSquare('d3'), parseSquare('e2'));
      expect(g.outcome!.reason, GameEndReason.insufficientMaterial);
    });

    test('Dreifache Stellungswiederholung', () {
      final g = playGame('g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1');
      expect(g.outcome, isNull);
      playGame('f6g8', g);
      expect(g.outcome, isNull); // nur beanspruchbar
      expect(g.claimDraw(), isTrue);
      expect(g.outcome!.reason, GameEndReason.repetition);
    });

    test('50-Züge-Regel', () {
      final g = ChessGame(
          ChessPosition.fromFen('8/8/4k3/8/8/3KR3/8/8 w - - 99 80'));
      expect(g.outcome, isNull);
      g.play(parseSquare('e3'), parseSquare('h3'));
      expect(g.outcome, isNull); // nur beanspruchbar
      expect(g.claimDraw(), isTrue);
      expect(g.outcome!.reason, GameEndReason.fiftyMoves);
    });

    test('Zurücknehmen nach Matt setzt die Partie fort', () {
      final g = playGame('f2f3 e7e5 g2g4 d8h4');
      g.undo();
      expect(g.outcome, isNull);
      expect(g.position.sideToMove, PieceColor.black);
    });
  });

  group('Chess960', () {
    test('Nr. 518 ist die normale Grundstellung', () {
      expect(ChessPosition.chess960BackRank(518).join(), 'rnbqkbnr');
    });

    test('Alle 960 Startstellungen sind gültig und verschieden', () {
      final seen = <String>{};
      for (var n = 0; n < 960; n++) {
        final r = ChessPosition.chess960BackRank(n);
        seen.add(r.join());
        final king = r.indexOf('k');
        final rooks = [for (var f = 0; f < 8; f++) if (r[f] == 'r') f];
        final bishops = [for (var f = 0; f < 8; f++) if (r[f] == 'b') f];
        expect(rooks.first < king && king < rooks.last, isTrue);
        expect(bishops[0].isEven != bishops[1].isEven, isTrue);
        expect(ChessPosition.chess960(n).perft(1), greaterThan(0));
      }
      expect(seen.length, 960);
    });

    test('Perft wie in Referenztabellen (Chess960)', () {
      final p = ChessPosition.fromFen(
          'bqnb1rkr/pp3ppp/3ppn2/2p5/5P2/P2P4/NPP1P1PP/BQ1BNRKR w HFhf - 2 9');
      expect(p.chess960, isTrue);
      expect(p.perft(1), 21);
      expect(p.perft(2), 528);
      expect(p.perft(3), 12189);
    });

    test('960-Rochade: König zieht auf den Turm, landet auf g1/c1', () {
      // König b1, Türme a1 und h1, alles frei
      final p = ChessPosition.fromFen(
          '1k5r/8/8/8/8/8/8/RK5R w HAh - 0 1', chess960: true);
      final short = p.play(parseSquare('b1'), parseSquare('h1'))!;
      expect(short.isCastling, isTrue);
      expect(p.pieceAt(parseSquare('g1')),
          const Piece(PieceType.king, PieceColor.white));
      expect(p.pieceAt(parseSquare('f1')),
          const Piece(PieceType.rook, PieceColor.white));
      expect(p.pieceAt(parseSquare('h1')), isNull);
      expect(p.castling[1], isFalse);
    });

    test('960-Rochade, wenn der König schon auf g1 steht', () {
      final p = ChessPosition.fromFen(
          'k7/8/8/8/8/8/8/5RKR w H - 0 1', chess960: true);
      // Turm h1 -> f1 geht nicht, weil f1 besetzt ist
      expect(p.legalMoves.where((m) => m.isCastling), isEmpty);
      final q = ChessPosition.fromFen(
          'k7/8/8/8/8/8/8/6KR w H - 0 1', chess960: true);
      final m = q.play(parseSquare('g1'), parseSquare('h1'))!;
      expect(m.isCastling, isTrue);
      expect(q.pieceAt(parseSquare('g1')),
          const Piece(PieceType.king, PieceColor.white));
      expect(q.pieceAt(parseSquare('f1')),
          const Piece(PieceType.rook, PieceColor.white));
    });

    test('Normale Partie: FEN unverändert', () {
      expect(ChessPosition.initial().chess960, isFalse);
      expect(ChessPosition.initial().toFen(), ChessPosition.initialFen);
    });
  });
}
