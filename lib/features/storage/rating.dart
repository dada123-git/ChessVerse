/// Spielstärke-Wert (Elo-ähnlich) und Level.
///
/// Die Wertungen der Computer-Stufen sind grobe Schätzungen, nicht gegen
/// Menschen gemessen. Sie dienen nur dazu, Fortschritt sichtbar zu machen.
library;

import 'dart:math';

const int kStartRating = 1200;

/// Geschätzte Spielstärke der Computer-Stufen 1–9.
const Map<int, int> kComputerRating = {
  1: 400,
  2: 600,
  3: 800,
  4: 1000,
  5: 1200,
  6: 1400,
  7: 1650,
  8: 1900,
  9: 2100,
};

/// Neue Wertung nach einer Partie. [score] = 1 Sieg, 0.5 Remis, 0 Niederlage.
int nextRating(int rating, int opponent, double score, {int k = 32}) {
  final expected = 1 / (1 + pow(10, (opponent - rating) / 400));
  return max(100, (rating + k * (score - expected)).round());
}

/// Erfahrungspunkte für eine beendete Partie.
int xpFor(double? score) => switch (score) {
  1 => 30,
  0.5 => 15,
  _ => 10,
};

/// Level aus Erfahrungspunkten: Level 2 ab 100 XP, danach je Level 50 mehr.
int levelForXp(int xp) {
  var level = 1;
  var need = 100;
  var left = xp;
  while (left >= need) {
    left -= need;
    level++;
    need += 50;
  }
  return level;
}

/// XP, die im aktuellen Level schon gesammelt sind, und XP bis zum nächsten.
(int, int) levelProgress(int xp) {
  var need = 100;
  var left = xp;
  while (left >= need) {
    left -= need;
    need += 50;
  }
  return (left, need);
}
