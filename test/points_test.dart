import 'dart:convert';

import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:chessverse/features/storage/rating.dart';
import 'package:flutter_test/flutter_test.dart';

Future<GameRecord> _record(AppData d, String id, String result,
        {int level = 5, PieceColor human = PieceColor.white}) =>
    d.recordFinished(
      id: id,
      settings: GameSettings(
        mode: GameMode.computer,
        computerLevel: level,
        humanColor: human,
      ),
      startFen: ChessPosition.initialFen,
      moves: const [],
      pgn: '',
      result: result,
      reason: 'checkmate',
      startedAt: DateTime(2026, 12, 11),
    );

/// ChessRegent-Wertung (ab 0.13.0).
void main() {
  group('Formel', () {
    test('Am Anfang viel Plus, später weniger', () {
      final start = pointsFor(points: 0, elo: 1200, level: 5, score: 1);
      final later = pointsFor(points: 1500, elo: 1200, level: 5, score: 1);
      expect(start, greaterThan(later));
      expect(start, greaterThanOrEqualTo(50));
    });

    test('Am Anfang wenig Minus, später mehr', () {
      final start = pointsFor(points: 0, elo: 1200, level: 5, score: 0);
      final later = pointsFor(points: 1500, elo: 1200, level: 5, score: 0);
      expect(start, lessThan(0));
      expect(start.abs(), lessThan(later.abs()));
      // Plus deutlich größer als Minus am Anfang.
      expect(pointsFor(points: 0, elo: 1200, level: 5, score: 1),
          greaterThan(5 * start.abs()));
    });

    test('Starker Gegner bringt mehr als schwacher', () {
      final weak = pointsFor(points: 300, elo: 1200, level: 1, score: 1);
      final strong = pointsFor(points: 300, elo: 1200, level: 8, score: 1);
      expect(strong, greaterThan(3 * weak));
      expect(weak, greaterThan(0));
      expect(pointsFor(points: 300, elo: 1200, level: 5, score: 0.5),
          greaterThan(0));
    });

    test('Bonus für Genauigkeit und beste Züge', () {
      expect(bonusFor(accuracy: 50, bestMoves: 0), 0);
      expect(bonusFor(accuracy: 92, bestMoves: 12), 8 + 4);
      expect(bonusFor(accuracy: 85, bestMoves: 40), 5 + 6);
    });
  });

  group('AppData', () {
    test('Wertung startet bei 0 und fällt nie unter 0', () async {
      final d = AppData(MemoryStore());
      expect(d.points, 0);
      final loss = await _record(d, 'a', '0-1');
      expect(loss.pointsDelta, lessThan(0));
      expect(d.points, 0);
      final win = await _record(d, 'b', '1-0');
      expect(d.points, win.pointsDelta);
      expect(d.pointsTimeline(), [0, win.pointsDelta]);
    });

    test('Bonus kommt dazu und wird gespeichert', () async {
      final store = MemoryStore();
      final d = AppData(store);
      final win = await _record(d, 'a', '1-0');
      await d.setBonus('a', 7);
      expect(d.points, win.pointsDelta! + 7);
      final e = AppData(store);
      await e.load();
      expect(e.points, win.pointsDelta! + 7);
      expect(e.history.first.bonus, 7);
    });

    test('Alte Partien ohne Wertung werden nachgerechnet', () async {
      final store = MemoryStore();
      final d = AppData(store);
      await _record(d, 'a', '1-0');
      await _record(d, 'b', '1-0', level: 7);
      await _record(d, 'c', '0-1');
      final expected = d.points;
      // Wie vor Version 0.13.0: ohne pointsDelta speichern.
      final old = [
        for (final r in d.history)
          r.toJson()
            ..remove('pointsDelta')
            ..remove('bonus'),
      ];
      final store2 = MemoryStore({AppData.keyHistory: jsonEncode(old)});
      final e = AppData(store2);
      await e.load();
      expect(e.points, expected);
      expect(e.history.every((r) => r.pointsDelta != null), isTrue);
      expect(store2.data[AppData.keyHistory], contains('pointsDelta'));
    });
  });
}
