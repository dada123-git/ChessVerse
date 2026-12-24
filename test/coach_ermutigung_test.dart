import 'dart:math';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/features/coach/coach_analyst.dart';
import 'package:chessverse/features/coach/coach_service.dart';
import 'package:chessverse/features/coach/coaches.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppStrings.current = const StringsDe();
    CoachSession.reset();
  });

  test('Überraschungs-Lob bei starkem Taktikzug', () {
    final p = CoachSession.react(
        seed: 9, quality: MoveQuality.best, evalAfter: 300, tactic: true, friendly: true, rnd: Random(1));
    expect(p, isNotNull);
    expect(p!.text, anyOf(contains('erwartet'), contains('zugetraut'), contains('gerechnet')));
  });

  test('Serie guter Züge wird gelobt', () {
    CoachSession.record(3, MoveQuality.good, 20);
    CoachSession.record(5, MoveQuality.best, 30);
    final p = CoachSession.react(
        seed: 7, quality: MoveQuality.good, evalAfter: 30, tactic: false, friendly: true, rnd: Random(2));
    expect(p!.text, contains('3 gute Züge in Folge'));
  });

  test('Nach Fehler: Ermutigung, danach Lob fürs Fangen', () {
    final bad = CoachSession.react(
        seed: 5, quality: MoveQuality.mistake, evalAfter: -150, tactic: false, friendly: true, rnd: Random(3));
    expect(bad!.label, 'Kopf hoch');
    CoachSession.record(5, MoveQuality.mistake, -150);
    final back = CoachSession.react(
        seed: 7, quality: MoveQuality.good, evalAfter: -120, tactic: false, friendly: true, rnd: Random(3));
    expect(back!.label, 'Lob');
  });

  test('Merksätze wiederholen sich nicht sofort', () {
    final seen = <String>{};
    for (var s = 3; s < 23; s += 2) {
      seen.add(CoachSession.lesson(
              seed: s, hanging: false, missedMate: false, kingSafety: false, earlyQueen: false,
              opening: false, capture: false, endgame: false, good: true)
          .text);
    }
    expect(seen.length, 10);
  });

  test('Schlussworte enthalten die Bilanz', () {
    CoachSession.record(3, MoveQuality.good, 20);
    CoachSession.record(5, MoveQuality.blunder, -500);
    final t = coachComment(Persona.emma, CoachMoment.loss);
    expect(t, contains('1 guter Zug'));
    expect(t, contains('1 Fehler'));
  });
}
