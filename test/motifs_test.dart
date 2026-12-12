import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/features/puzzles/motifs.dart';
import 'package:chessverse/features/puzzles/puzzle.dart';
import 'package:chessverse/features/puzzles/puzzle_service.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  test('Springergabel auf König und Turm', () {
    // Weißer Springer d5-c7+ gabelt König e8 und Turm a8.
    expect(classifyPuzzle('r3k3/8/8/3N4/8/8/8/4K3 w - - 0 1', ['d5c7']), contains('fork'));
  });

  test('Fesselung: Läufer fesselt Springer an den König', () {
    expect(classifyPuzzle('4k3/8/2n5/8/8/8/8/4KB2 w - - 0 1', ['f1b5']), contains('pin'));
  });

  test('Spieß: Turm greift König an, dahinter die Dame', () {
    expect(classifyPuzzle('8/8/8/8/1k2q3/8/8/R5K1 w - - 0 1', ['a1a4']), contains('skewer'));
  });

  test('Abzugsangriff: Läufer zieht weg, Turm greift Dame an', () {
    expect(classifyPuzzle('3qk3/8/8/8/8/8/3B4/3RK3 w - - 0 1', ['d2g5']),
        contains('discoveredAttack'));
  });

  test('Grundreihenmatt', () {
    expect(classifyPuzzle('6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1', ['a1a8']).first, 'backRankMate');
  });

  test('Ersticktes Matt', () {
    expect(classifyPuzzle('6rk/6pp/8/6N1/8/8/8/6K1 w - - 0 1', ['g5f7']).first, 'smotheredMate');
  });

  test('Ruhiger Zug ohne Motiv', () {
    expect(classifyPuzzle('4k3/8/8/8/8/8/4P3/4K3 w - - 0 1', ['e2e4']), isEmpty);
  });

  test('Motiv-Filter findet passende Rätsel', () {
    const fork = Puzzle(id: 'f', fen: 'r3k3/8/8/1N6/8/8/8/4K3 w - - 0 1', moves: ['b5c7'],
        rating: 1000, themes: [PuzzleTheme.fork, PuzzleTheme.material]);
    const mate = Puzzle(id: 'm', fen: '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1', moves: ['a1a8'],
        rating: 900, themes: [PuzzleTheme.mate1, PuzzleTheme.backRankMate]);
    final s = PuzzleService(MemoryStore(), puzzles: [fork, mate]);
    expect(s.count(PuzzleFilter.fork), 1);
    expect(s.count(PuzzleFilter.backRankMate), 1);
    expect(s.count(PuzzleFilter.pin), 0);
    expect(s.next(filter: PuzzleFilter.fork)?.id, 'f');
    expect(s.count(PuzzleFilter.tactics), 1);
    expect(PuzzleTheme.parse('discoveredAttack'), PuzzleTheme.discoveredAttack);
  });
}
