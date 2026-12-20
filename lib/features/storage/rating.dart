/// ChessRegent-Wertung, Spielstärke-Schätzung (Elo-ähnlich) und Level.
///
/// Sichtbar ist die **ChessRegent-Wertung**: Sie startet bei 0. Am Anfang
/// gibt es viel Plus und wenig Minus, mit steigender Wertung wird es
/// schwerer. Siege gegen starke Computer-Stufen bringen mehr. Nach der
/// Analyse gibt es einen Bonus für hohe Genauigkeit und beste Züge.
///
/// Intern läuft weiter eine Elo-Schätzung (Start 1200). Sie bestimmt, ob
/// ein Gegner für dich stark oder schwach ist.
///
/// Die Wertungen der Computer-Stufen sind grobe Schätzungen, nicht gegen
/// Menschen gemessen. Sie dienen nur dazu, Fortschritt sichtbar zu machen.
library;

import 'dart:math';

const int kStartRating = 1200;

/// Spielstärke der Computer-Stufen 1–9 (kalibriert in 0.69).
///
/// Messung: Selbstspiel benachbarter Stufen, je 24 Partien aus 12 Eröffnungen
/// mit Farbwechsel (test_tour/calibrate.dart). Ergebnis: Stufen 1–5 liegen
/// sehr weit auseinander (Stufe 2 schlägt 1 mit 22,5/24, 3–5 gewinnen fast
/// alles), 5 gegen 6 nur ca. 75 Punkte, 6 gegen 7 ca. 210 Punkte.
/// Selbstspiel übertreibt Abstände gegenüber Menschen etwa um das Doppelte,
/// darum gestaucht. Anker: Stufe 1 (fast die Hälfte Zufallszüge) = 300.
/// Stufen 8/9 unterscheiden sich nur in der Bedenkzeit (+ ca. 100 je
/// Verdopplung). Es bleibt eine Schätzung, nicht gegen Menschen gemessen.
const Map<int, int> kComputerRating = {
  1: 300,
  2: 600,
  3: 900,
  4: 1200,
  5: 1450,
  6: 1550,
  7: 1750,
  8: 1850,
  9: 1950,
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

/// Start der ChessRegent-Wertung.
const int kStartPoints = 0;

/// Plus-Faktor: 2,0 bei 0 Punkten, 1,0 bei 1000, sinkt bis 0,6 (ab 2000).
double gainFactor(int points) => points < 1000
    ? 2.0 - points / 1000
    : max(0.6, 1.0 - (points - 1000) / 2500);

/// Minus-Faktor: 0,25 bei 0 Punkten, volles Minus ab 1500.
double lossFactor(int points) => min(1.0, 0.25 + points / 2000);

/// Änderung der ChessRegent-Wertung nach einer Partie gegen Stufe [level].
/// [points] = Wertung vorher, [elo] = Elo-Schätzung vorher,
/// [score] = 1 Sieg, 0.5 Remis, 0 Niederlage.
int pointsFor({
  required int points,
  required int elo,
  required int level,
  required double score,
}) {
  final opponent = kComputerRating[level] ?? kStartRating;
  if (score > 0) {
    // Starker Gegner (für dich) = mehr Plus, schwacher = weniger.
    final rel = (1 + (opponent - elo) / 800).clamp(0.3, 1.8);
    final base = (10 + 4 * level) * (score == 1 ? 1.0 : 0.4);
    return max(1, (base * gainFactor(points) * rel).round());
  }
  // Niederlage gegen einen schwachen Gegner kostet mehr.
  final rel = (1 + (elo - opponent) / 800).clamp(0.5, 1.8);
  return -((8 + 2 * level) * lossFactor(points) * rel).round();
}

/// Bonus für starke Züge: hohe Genauigkeit und viele beste Züge.
int bonusFor({required double accuracy, required int bestMoves}) {
  final acc = accuracy >= 90
      ? 8
      : accuracy >= 80
          ? 5
          : accuracy >= 70
              ? 2
              : 0;
  return acc + min(6, bestMoves ~/ 3);
}
