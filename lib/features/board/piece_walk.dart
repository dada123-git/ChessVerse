/// Laufende Figuren: Weg und Haltung einer Figur, die Feld für Feld zum Ziel
/// geht, statt direkt hinzugleiten. Der Springer geht sein L in drei
/// Schritten. Reine Rechnung ohne Widgets.
library;

import 'dart:math';
import 'dart:ui' show Offset;

import '../settings/app_settings.dart';
import 'chess_position.dart';

/// Haltung einer laufenden Figur zu einem Zeitpunkt.
class WalkPose {
  const WalkPose(this.file, this.rank, this.tilt, this.lift);

  /// Position in Feldern (Linie und Reihe, mit Nachkommastellen).
  final double file;
  final double rank;

  /// Neigung in Radiant: Die Figur wiegt sich von Schritt zu Schritt.
  final double tilt;

  /// Wie weit die Figur angehoben ist (Anteil der Feldgröße).
  final double lift;
}

/// Felder, über die eine Figur von [from] nach [to] geht, beide inklusive.
///
/// Gerade und schräge Wege gehen Feld für Feld. Der Springer nimmt von seinen
/// zwei L-Wegen den, auf dem weniger Figuren aus [board] im Weg stehen, sonst
/// zuerst die lange Seite.
List<int> walkPath(int from, int to, [List<Piece?>? board]) {
  final f0 = fileOf(from), r0 = rankOf(from);
  final df = fileOf(to) - f0, dr = rankOf(to) - r0;
  final af = df.abs(), ar = dr.abs();
  if (af == 0 && ar == 0) return [from];
  if (af == 0 || ar == 0 || af == ar) {
    final n = max(af, ar);
    return [
      for (var i = 0; i <= n; i++) squareOf(f0 + df.sign * i, r0 + dr.sign * i),
    ];
  }
  List<int> legs({required bool filesFirst}) => [
        from,
        if (filesFirst) ...[
          for (var i = 1; i <= af; i++) squareOf(f0 + df.sign * i, r0),
          for (var i = 1; i <= ar; i++) squareOf(f0 + df, r0 + dr.sign * i),
        ] else ...[
          for (var i = 1; i <= ar; i++) squareOf(f0, r0 + dr.sign * i),
          for (var i = 1; i <= af; i++) squareOf(f0 + df.sign * i, r0 + dr),
        ],
      ];
  final long = legs(filesFirst: af > ar);
  if (board == null) return long;
  final short = legs(filesFirst: af <= ar);
  int blocked(List<int> p) =>
      p.sublist(1, p.length - 1).where((s) => board[s] != null).length;
  return blocked(short) < blocked(long) ? short : long;
}

/// Dauer für [steps] Schritte. Lange Wege werden zügiger gegangen, damit
/// kein Zug länger als gut eine halbe Sekunde (langsam: 0,9 s) dauert.
Duration walkDuration(int steps, AnimationSpeed speed) {
  final (per, cap) = switch (speed) {
    AnimationSpeed.slow => (260, 900),
    AnimationSpeed.normal => (170, 600),
    AnimationSpeed.fast => (100, 350),
  };
  // Ein einzelner Schritt braucht etwas mehr Zeit, damit man ihn sieht.
  return Duration(milliseconds: min(cap, per * steps + per ~/ 2));
}

/// Haltung auf dem Weg [path] beim Fortschritt [t] (0 bis 1).
WalkPose walkPose(List<int> path, double t) {
  Offset at(int i) =>
      Offset(fileOf(path[i]).toDouble(), rankOf(path[i]).toDouble());
  final steps = path.length - 1;
  if (steps <= 0 || t >= 1) return WalkPose(at(steps).dx, at(steps).dy, 0, 0);
  final x = t.clamp(0.0, 1.0) * steps;
  final i = x.floor();
  final u = x - i;
  // Leichtes Abbremsen auf jedem Feld: So sieht man die einzelnen Schritte.
  final eased = u + 0.6 * (u * u * (3 - 2 * u) - u);
  final p = Offset.lerp(at(i), at(i + 1), eased)!;
  final swing = sin(pi * u);
  return WalkPose(p.dx, p.dy, (i.isEven ? 1 : -1) * 0.12 * swing, 0.07 * swing);
}
