import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/engine/engine_protocol.dart';
import 'package:chessverse/features/engine/engine_runner.dart';
import 'package:chessverse/features/engine/engine_runner_native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Anfrage/Antwort für den Hintergrund gehen hin und zurück', () async {
    final game = ChessGame(ChessPosition.initial());
    game.play(parseSquare('e2'), parseSquare('e4'));
    final p = game.position;
    final request = encodeEngineRequest(
      p,
      EngineLevel.all[3],
      history: game.positions,
      thinkTime: ThinkTime.short,
      maxTimeMs: 300,
    );
    final response = await handleEngineRequest(ChessEngine(), request);
    final r = decodeEngineResponse(p, response);
    expect(r, isNotNull);
    expect(p.legalMoves.map((m) => m.uci), contains(r!.move.uci));
  });

  test('Chess960-Stellung übersteht die Übertragung', () async {
    final p = ChessPosition.chess960(100);
    final request = encodeEngineRequest(p, EngineLevel.all[2]);
    final response = await handleEngineRequest(ChessEngine(), request);
    final r = decodeEngineResponse(p, response)!;
    expect(p.legalMoves.map((m) => m.uci), contains(r.move.uci));
  });

  test('Fehler in der Anfrage werden gemeldet statt abzustürzen', () async {
    final response = await handleEngineRequest(ChessEngine(), '{kaputt');
    expect(
      () => decodeEngineResponse(ChessPosition.initial(), response),
      throwsStateError,
    );
  });

  test('In Tests rechnet die Engine direkt (kein Hintergrund-Thread)', () {
    expect(EngineRunner().mode, 'direkt');
  });

  test('Isolate findet Zug, Abbruch liefert null', () async {
    final runner = IsolateEngineRunner();
    final p = ChessPosition.initial();
    final r = await runner.findMove(
      p,
      EngineLevel.all[4],
      thinkTime: ThinkTime.short,
    );
    expect(r, isNotNull);
    final pending = runner.findMove(p, EngineLevel.all[8]);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    runner.cancel();
    expect(await pending, isNull);
    runner.dispose();
  });
}
