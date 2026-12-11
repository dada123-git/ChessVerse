import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/analysis/game_analysis.dart';
import 'package:chessverse/features/analysis/pgn_import.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/engine/engine_runner.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:chessverse/features/storage/pgn.dart';

/// Zufallspartien: prüft, dass Speichern, Fortsetzen, PGN-Export und
/// -Import immer genau dieselbe Partie ergeben (normal und Chess960).
ChessGame randomGame(Random r, {int? n960, int maxPlies = 140}) {
  final game = ChessGame(
      n960 == null ? ChessPosition.initial() : ChessPosition.chess960(n960));
  for (var i = 0; i < maxPlies && game.outcome == null; i++) {
    final moves = game.position.legalMoves;
    // Rochaden und Umwandlungen bevorzugen, damit sie oft vorkommen
    final special =
        moves.where((m) => m.isCastling || m.promotion != null).toList();
    final m = special.isNotEmpty && r.nextInt(3) == 0
        ? special[r.nextInt(special.length)]
        : moves[r.nextInt(moves.length)];
    expect(game.play(m.from, m.to, promotion: m.promotion), isNotNull);
  }
  return game;
}

void checkRoundTrips(ChessGame game, {required bool is960}) {
  final start = game.positions.first.toFen();
  final ucis = [for (final m in game.moves) m.move.uci];

  // 1) FEN jeder Stellung wieder einlesen: gleiche erlaubte Züge
  for (final p in game.positions) {
    final back = ChessPosition.fromFen(p.toFen(), chess960: is960);
    expect(back.toFen(), p.toFen());
    expect({for (final m in back.legalMoves) m.uci},
        {for (final m in p.legalMoves) m.uci},
        reason: p.toFen());
  }

  // 2) Fortsetzen (UCI-Züge nachspielen)
  final replay = replayGame(start, ucis, chess960: is960);
  expect(replay.moves.length, ucis.length);
  expect(replay.position.toFen(), game.position.toFen());

  // 3) PGN-Export und -Import
  final pgn = buildPgn(
    game: game,
    white: 'A "Test"',
    black: r'B\C',
    date: DateTime(2026, 12, 11),
    outcome: game.outcome,
  );
  final imported = importGame(pgn);
  expect([for (final m in imported.game.moves) m.move.uci], ucis,
      reason: pgn);
  expect(imported.game.positions.first.chess960, is960);
}

void main() {
  test('Zufallspartien (normal): Speichern, Fortsetzen, PGN', () {
    final r = Random(11);
    var castles = 0, promos = 0;
    for (var g = 0; g < 60; g++) {
      final game = randomGame(r);
      castles += game.moves.where((m) => m.move.isCastling).length;
      promos += game.moves.where((m) => m.move.promotion != null).length;
      checkRoundTrips(game, is960: false);
    }
    expect(castles, greaterThan(10));
    expect(promos, greaterThan(5));
  });

  test('Zufallspartien (Chess960): Speichern, Fortsetzen, PGN', () {
    final r = Random(960);
    var castles = 0;
    for (var g = 0; g < 80; g++) {
      final game = randomGame(r, n960: r.nextInt(960));
      castles += game.moves.where((m) => m.move.isCastling).length;
      checkRoundTrips(game, is960: true);
    }
    expect(castles, greaterThan(10));
  });

  test('Alle 960 Startstellungen sind gültig und eindeutig', () {
    final fens = <String>{};
    for (var n = 0; n < 960; n++) {
      final p = ChessPosition.chess960(n);
      // 16 Bauernzüge plus Springerzüge (Springer in der Ecke: nur 1).
      // Bei König f1 + Turm g1 ist die Rochade sofort erlaubt.
      final pawns = p.legalMoves
          .where((m) => p.pieceAt(m.from)!.type == PieceType.pawn)
          .length;
      expect(pawns, 16, reason: 'Nr. $n');
      expect(p.legalMoves.length, inInclusiveRange(18, 22), reason: 'Nr. $n');
      fens.add(p.toFen().split(' ').first);
    }
    expect(fens.length, 960);
    // Nr. 518 ist die normale Grundstellung
    expect(ChessPosition.chess960(518).toFen().split(' ').first,
        ChessPosition.initialFen.split(' ').first);
  });

  test('Chess960-Partie mit Rochade lässt sich analysieren', () async {
    // Suche eine kurze Zufallspartie mit Rochade
    final r = Random(3);
    ChessGame? game;
    while (game == null) {
      final g = randomGame(r, n960: r.nextInt(960), maxPlies: 30);
      if (g.moves.any((m) => m.move.isCastling)) game = g;
    }
    final runner = EngineRunner();
    final evals = await evaluateGame(game, runner, msPerPosition: 20);
    runner.dispose();
    expect(evals, isNotNull);
    expect(evals!.length, game.positions.length);
    final analysis = GameAnalysis.fromEvals(game, evals);
    expect(analysis.moves.length, game.moves.length);
  });
}
