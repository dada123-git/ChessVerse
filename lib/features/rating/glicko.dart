/// Glicko-1-Wertung nach Mark Glickman („The Glicko system“, 1995).
///
/// Jede Wertung hat zwei Zahlen: die Elo-Zahl ([GlickoValue.rating]) und die
/// Unsicherheit ([GlickoValue.rd], „Rating Deviation“). Neue Spieler starten
/// mit 1200 ± 350. Je mehr Partien, desto kleiner die Unsicherheit und desto
/// ruhiger die Wertung. Wer lange nicht spielt, bekommt wieder mehr
/// Unsicherheit (Inaktivität).
///
/// Chess.com nutzt ebenfalls Glicko. Die genauen Einstellungen dort sind
/// nicht öffentlich; die Werte hier sind eigene, dokumentierte Entscheidungen:
/// - Start 1200, RD 350 (Vorgabe).
/// - Kleinste RD 45 (die Wertung bleibt immer etwas beweglich).
/// - Inaktivität: RD wächst um c = 11 pro Tag (RD² + c² · Tage). Nach etwa
///   einem Jahr ohne Partie ist die Wertung wieder „vorläufig“.
/// - Vorläufig bei weniger als 10 Partien oder RD über 150 (Vorgabe).
library;

import 'dart:math';

const double kGlickoStart = 1200;
const double kGlickoStartRd = 350;
const double kGlickoMinRd = 45;

/// Zuwachs der Unsicherheit pro Tag ohne Partie.
const double kGlickoDailyC = 11;

/// Ab hier gilt eine Wertung als bestätigt.
const int kProvisionalGames = 10;
const double kProvisionalRd = 150;

const double _q = 0.0057564627324851; // ln(10) / 400

/// Eine Wertung mit Unsicherheit.
class GlickoValue {
  const GlickoValue(this.rating, this.rd);

  static const start = GlickoValue(kGlickoStart, kGlickoStartRd);

  final double rating;
  final double rd;

  int get rounded => rating.round();

  /// Unsicherheit nach [days] Tagen ohne Partie.
  GlickoValue afterInactivity(double days) {
    if (days <= 0) return this;
    final grown = sqrt(rd * rd + kGlickoDailyC * kGlickoDailyC * days);
    return GlickoValue(rating, min(kGlickoStartRd, grown));
  }

  @override
  String toString() => '${rating.toStringAsFixed(1)} ± ${rd.toStringAsFixed(1)}';
}

double _g(double rd) => 1 / sqrt(1 + 3 * _q * _q * rd * rd / (pi * pi));

/// Erwartetes Ergebnis (0–1) von [me] gegen [opponent].
double glickoExpected(GlickoValue me, GlickoValue opponent) =>
    1 / (1 + pow(10, -_g(opponent.rd) * (me.rating - opponent.rating) / 400));

/// Neue Wertung nach einer Partie. [score] = 1 Sieg, 0.5 Remis, 0 Niederlage.
///
/// [me] sollte die Inaktivität schon enthalten ([GlickoValue.afterInactivity]).
GlickoValue glickoUpdate(GlickoValue me, GlickoValue opponent, double score) {
  final g = _g(opponent.rd);
  final e = glickoExpected(me, opponent);
  final d2 = 1 / (_q * _q * g * g * e * (1 - e));
  final denom = 1 / (me.rd * me.rd) + 1 / d2;
  final rating = me.rating + _q / denom * g * (score - e);
  final rd = sqrt(1 / denom);
  return GlickoValue(rating, max(kGlickoMinRd, rd));
}

/// Mehrere Partien in einem Wertungszeitraum gemeinsam (wie im Original-
/// Beispiel von Glickman). Die App wertet jede Partie einzeln; diese
/// Funktion dient zum Nachprüfen der Formeln.
GlickoValue glickoUpdateMany(
  GlickoValue me,
  List<(GlickoValue opponent, double score)> games,
) {
  if (games.isEmpty) return me;
  var d2inv = 0.0;
  var sum = 0.0;
  for (final (o, s) in games) {
    final g = _g(o.rd);
    final e = glickoExpected(me, o);
    d2inv += _q * _q * g * g * e * (1 - e);
    sum += g * (s - e);
  }
  final denom = 1 / (me.rd * me.rd) + d2inv;
  return GlickoValue(
    me.rating + _q / denom * sum,
    max(kGlickoMinRd, sqrt(1 / denom)),
  );
}
