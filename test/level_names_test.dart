import 'package:chessverse/features/coach/coach_elo.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Jede Computer-Stufe hat einen eigenen Rangnamen', () {
    final ranks = EngineLevel.all.map((l) => l.nameDe.split(' · ').last).toList();
    expect(ranks, [
      'Royal Holz', 'Royal Eisen', 'Royal Copper', 'Royal Bronze', 'Royal Silver',
      'Royal Gold', 'Royal Platinum', 'Royal Emerald', 'Royal Diamond',
    ]);
    expect(ranks.toSet().length, ranks.length);
    final en = EngineLevel.all.map((l) => l.nameEn.split(' · ').last).toSet();
    expect(en.length, ranks.length);
  });

  test('Jede Coach-Stufe hat einen eigenen Rangnamen', () {
    final names = kCoachElos.map((e) => e.label).toList();
    expect(names.toSet().length, names.length);
    expect(names.first, 'Royal Holz');
    expect(names.last, 'Royal Diamond');
  });
}
