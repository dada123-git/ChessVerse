import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/features/academy/academy_model.dart';
import 'package:chessverse/features/academy/academy_service.dart';
import 'package:chessverse/features/academy/placement.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/puzzles/puzzle.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  final puzzles = [
    for (final j in jsonDecode(File('assets/puzzles/puzzles.json').readAsStringSync()) as List)
      Puzzle.fromJson((j as Map).cast<String, Object?>())
  ];

  test('Test: 2 Fragen + 10 Brett-Aufgaben, immer schwerer, Züge gültig', () {
    final steps = placementSteps(puzzles);
    expect(steps, hasLength(12));
    expect(steps.take(2).every((s) => s.step is QuizStep), isTrue);
    final ratings = [for (final s in steps.skip(2)) s.rating!];
    for (var i = 1; i < ratings.length; i++) {
      expect(ratings[i], greaterThanOrEqualTo(ratings[i - 1]));
    }
    expect(ratings.last, greaterThanOrEqualTo(1500));
    for (final s in steps.skip(2)) {
      final t = s.step as TaskStep;
      final g = ChessGame(ChessPosition.fromFen(t.fen));
      for (final m in t.moves) {
        if (m.mate) break;
        final u = m.accept.first;
        expect(g.play(parseSquare(u.substring(0, 2)), parseSquare(u.substring(2, 4))), isNotNull);
        final r = m.reply;
        if (r != null) {
          expect(g.play(parseSquare(r.substring(0, 2)), parseSquare(r.substring(2, 4))), isNotNull);
        }
      }
    }
  });

  test('Schätzung steigt mit gelösten Aufgaben', () {
    List<(int, bool)> res(int solved) =>
        [for (var i = 0; i < 10; i++) (kPlacementTiers[i], i < solved)];
    final a = estimatePlacementElo(res(2));
    final b = estimatePlacementElo(res(6));
    final c = estimatePlacementElo(res(10));
    expect(a, lessThan(b));
    expect(b, lessThan(c));
    expect(pathForElo(a), 'beginner');
    expect(pathForElo(c), 'advanced');
  });

  test('Nur einmal: Wiederholung ändert nichts', () async {
    final store = MemoryStore();
    final s = AcademyService(store);
    await s.finishPlacement(6, {}, elo: 1150, total: 10);
    expect(s.placementDone, isTrue);
    await s.finishPlacement(10, {}, elo: 1900, total: 10);
    final t = AcademyService(store);
    await t.load();
    expect(t.placementElo, 1150);
    expect(t.placementScore, 6);
    expect(t.placementPath, 'improver');
  });
}
