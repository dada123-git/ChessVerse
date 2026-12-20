/// Spielstärke eines Trainers: Jeder Trainer ist auf jeder Elo-Stufe
/// spielbar (100–2000). Die Persönlichkeit bleibt, nur die Rechenstärke
/// der Engine wird angepasst.
library;

import '../../core/l10n/strings.dart';
import '../engine/chess_engine.dart';
import '../storage/rating.dart';

/// Wählbare Elo-Stufe für Trainerpartien.
class CoachElo {
  const CoachElo(this.elo, this._de, this._en);
  final int elo;
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

const kCoachElos = <CoachElo>[
  CoachElo(100, 'Royal Bronze', 'Royal Bronze'),
  CoachElo(300, 'Royal Bronze', 'Royal Bronze'),
  CoachElo(500, 'Royal Bronze', 'Royal Bronze'),
  CoachElo(800, 'Royal Bronze', 'Royal Bronze'),
  CoachElo(1000, 'Royal Copper', 'Royal Copper'),
  CoachElo(1200, 'Royal Silver', 'Royal Silver'),
  CoachElo(1500, 'Royal Gold', 'Royal Gold'),
  CoachElo(1800, 'Royal Emerald', 'Royal Emerald'),
  CoachElo(2000, 'Royal Diamond', 'Royal Diamond'),
];

CoachElo coachEloFor(int elo) => kCoachElos.reduce(
    (a, b) => (a.elo - elo).abs() <= (b.elo - elo).abs() ? a : b);

/// Nächste normale Computerstufe (für Wertung und Speichern).
int nearestComputerLevel(int elo) {
  var best = 1;
  for (final e in kComputerRating.entries) {
    if ((e.value - elo).abs() < (kComputerRating[best]! - elo).abs()) best = e.key;
  }
  return best;
}

/// Engine-Einstellungen für eine Trainer-Elo.
EngineLevel coachEngineLevel(int elo) {
  final all = EngineLevel.all;
  EngineLevel custom(int depth, int ms, int noise, double random, bool q) => EngineLevel(
        number: nearestComputerLevel(elo),
        name: coachEloFor(elo)._de,
        nameEn: coachEloFor(elo)._en,
        description: '',
        descriptionEn: '',
        maxDepth: depth,
        timeMs: ms,
        noise: noise,
        randomMoveChance: random,
        quiescence: q,
      );
  if (elo <= 150) return custom(1, 150, 450, 0.75, false);
  if (elo <= 350) return all[0];
  if (elo <= 550) return custom(2, 250, 180, 0.30, false);
  if (elo <= 850) return custom(2, 300, 110, 0.18, true);
  if (elo <= 1050) return custom(3, 500, 70, 0.08, true);
  if (elo <= 1250) return all[3];
  if (elo <= 1550) return all[4];
  if (elo <= 1850) return all[6];
  if (elo <= 1900) return all[7];
  return all[8]; // 2000 -> stärkste Stufe (ca. 1950 Elo)
}

/// Analyse-Stufe für Kommentare und Hinweise (immer volle Genauigkeit,
/// unabhängig von der Gegnerstärke).
const kAnalysisLevel = EngineLevel(
  number: 6,
  name: 'Analyse',
  nameEn: 'Analysis',
  description: '',
  descriptionEn: '',
  maxDepth: 64,
  timeMs: 700,
  noise: 0,
  randomMoveChance: 0,
);
