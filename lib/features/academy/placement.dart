import 'dart:math';

import '../../core/l10n/strings.dart';
import '../puzzles/puzzle.dart';
import 'academy_content.dart';
import 'academy_model.dart';

/// Schwierigkeit der Praxisaufgaben im Einstufungstest (Rätsel-Wertung),
/// von leicht nach schwer.
const kPlacementTiers = [600, 750, 850, 1000, 1100, 1200, 1350, 1500, 1650, 1800];

/// Ein Schritt des Einstufungstests mit seiner Schwierigkeit
/// (null = Wissensfrage, zählt nicht für die Spielstärke).
class PlacementStep {
  const PlacementStep(this.step, this.rating);
  final LessonStep step;
  final int? rating;
}

/// Einstufungstest: 2 kurze Wissensfragen, dann 10 Aufgaben am Brett
/// (Matt, Taktik, Vorausrechnen über mehrere Züge), immer schwerer.
List<PlacementStep> placementSteps(List<Puzzle> puzzles) {
  final pool = [
    for (final p in puzzles)
      if (!p.chess960 && p.playedInGame == null && !p.themes.contains(PuzzleTheme.own))
        p
  ]..sort((a, b) => a.id.compareTo(b.id));
  final quiz = [
    for (final s in placementTest.whereType<QuizStep>()) PlacementStep(s, null)
  ];
  if (pool.length < kPlacementTiers.length) {
    // Ohne Rätsel (z. B. in Tests): bisherige Aufgaben.
    return [for (final s in placementTest) PlacementStep(s, s is QuizStep ? null : 1000)];
  }
  final used = <String>{};
  final tasks = <PlacementStep>[];
  PuzzleTheme? lastTheme;
  for (final tier in kPlacementTiers) {
    Puzzle? best;
    var bestScore = 1 << 30;
    for (final p in pool) {
      if (used.contains(p.id)) continue;
      // Nah an der Stufe, möglichst anderes Motiv als zuvor.
      final score = (p.rating - tier).abs() + (p.theme == lastTheme ? 120 : 0);
      if (score < bestScore) {
        bestScore = score;
        best = p;
      }
    }
    used.add(best!.id);
    lastTheme = best.theme;
    tasks.add(PlacementStep(puzzleTask(best), best.rating));
  }
  tasks.sort((a, b) => a.rating!.compareTo(b.rating!));
  return [...quiz, ...tasks];
}

bool _isMate(Puzzle p) => p.themes.any((t) =>
    t == PuzzleTheme.mate1 || t == PuzzleTheme.mate2 || t == PuzzleTheme.mate3);

/// Wandelt ein Rätsel in eine Brett-Aufgabe. Bei Matt-Aufgaben zählt
/// im letzten Zug jedes Matt (mehrere richtige Lösungen).
TaskStep puzzleTask(Puzzle p) {
  final mate = _isMate(p);
  final moves = <TaskMove>[];
  for (var i = 0; i < p.moves.length; i += 2) {
    final last = i + 2 >= p.moves.length;
    final reply = i + 1 < p.moves.length ? p.moves[i + 1] : null;
    moves.add(last && mate ? const TaskMove.mate() : TaskMove([p.moves[i]], reply: reply));
  }
  final prompt = mate
      ? tx('${p.theme.label}: Finde das Matt.', '${p.theme.label}: Find the mate.')
      : tx('Finde den besten Zug. Denk an die Antwort des Gegners.',
          'Find the best move. Think about your opponent\'s reply.');
  return TaskStep(prompt, p.fen, moves,
      success: tx('Richtig.', 'Correct.'), topic: mate ? Topic.mate : Topic.tactics);
}

/// Geschätzte Spielstärke aus den gelösten Aufgaben (Elo-Schritte,
/// beginnend bei 800). [results] = Paare (Schwierigkeit, gelöst).
int estimatePlacementElo(List<(int, bool)> results) {
  var est = 800.0;
  for (final (rating, ok) in results) {
    final expected = 1 / (1 + pow(10, (rating - est) / 400));
    est += 160 * ((ok ? 1 : 0) - expected);
  }
  return est.round().clamp(300, 2200);
}

/// Lernpfad zur geschätzten Spielstärke.
String pathForElo(int elo) => elo < 900
    ? 'beginner'
    : elo < 1400
        ? 'improver'
        : 'advanced';
