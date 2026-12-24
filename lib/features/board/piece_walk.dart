/// Laufende Figuren: Weg und Haltung einer Figur, die Feld für Feld zum Ziel
/// geht, statt direkt hinzugleiten. Der Springer geht sein L in drei
/// Schritten. Reine Rechnung ohne Widgets.
library;

import 'dart:math';
import 'dart:ui' show Offset;

import '../settings/app_settings.dart';
import 'chess_position.dart';

/// Haltung einer laufenden Figur zu einem Zeitpunkt.
///
/// Lage auf dem Brett in Feldern; alles andere aus Sicht der Figur (aufrecht,
/// Standfläche unten), damit gedrehte Bretter gleich aussehen.
class WalkPose {
  const WalkPose(this.file, this.rank,
      {this.lift = 0, this.lean = 0, this.stretch = 1, this.facing = 1});

  /// Position der Standfläche in Feldern (mit Nachkommastellen).
  final double file;
  final double rank;

  /// Höhe über dem Brett (Anteil der Feldgröße).
  final double lift;

  /// Neigung in Radiant, positiv = nach rechts.
  final double lean;

  /// Streckung in der Höhe: über 1 im Sprung, unter 1 beim Aufsetzen.
  final double stretch;

  /// 1 = wie gezeichnet, -1 = gespiegelt. Die Springer aller Sätze schauen
  /// nach links; läuft einer nach rechts, dreht er sich um.
  final double facing;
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

/// Stellen auf [path], an denen eine andere Figur aus [board] steht. Darüber
/// setzt der Springer hinweg, statt mitten auf ihr zu landen.
Set<int> occupiedSteps(List<int> path, List<Piece?> board) => {
      for (var i = 1; i < path.length - 1; i++)
        if (board[path[i]] != null) i,
    };

/// Dauer für [steps] Schritte beim Lauf-Tempo [tempo] (0.5 bis 2). Lange
/// Wege werden zügiger gegangen: höchstens 0,85 s, gemütlich 1,7 s.
Duration walkDuration(int steps, double tempo) {
  const per = 230, cap = 850;
  // Ein einzelner Schritt braucht etwas mehr Zeit, damit man ihn sieht.
  return Duration(
      milliseconds: (min(cap, per * steps + per ~/ 2) / tempo).round());
}

/// Wie oft die Figur beim Fortschritt [t] schon aufgesetzt hat
/// (für die Schritt-Klänge).
int footfalls(List<int> path, double t, {Set<int> occupied = const {}}) {
  final steps = path.length - 1;
  final reached = t >= 1 ? steps : (_progress(t) * steps).floor();
  var n = 0;
  for (var i = 1; i <= reached; i++) {
    if (!occupied.contains(i)) n++;
  }
  return n;
}

/// Weicher Verlauf von 0 nach 1.
double _smooth(double x) {
  final c = x.clamp(0.0, 1.0);
  return c * c * (3 - 2 * c);
}

/// Zurückgelegter Anteil: anlaufen, gleichmäßig gehen, sanft anhalten.
double _progress(double t) {
  const a = 0.22, b = 0.3; // Anteil zum Anlaufen und Anhalten
  const v = 1 / (1 - (a + b) / 2);
  if (t < a) return v * t * t / (2 * a);
  if (t <= 1 - b) return v * (t - a / 2);
  final rest = 1 - t;
  return 1 - v * rest * rest / (2 * b);
}

/// Punkt und Richtung auf dem Weg nach [s] Schritten. Ecken werden rund
/// genommen, damit die Figur einen Bogen läuft statt abzuknicken.
(Offset, Offset) _along(List<int> path, double s) {
  Offset at(int i) =>
      Offset(fileOf(path[i]).toDouble(), rankOf(path[i]).toDouble());
  final last = path.length - 1;
  final k = s.round();
  if (k > 0 && k < last) {
    // Bogen von der Feldgrenze vor bis zur Feldgrenze nach Feld k.
    final c = at(k);
    final a = Offset.lerp(at(k - 1), c, 0.5)!;
    final b = Offset.lerp(c, at(k + 1), 0.5)!;
    final u = s - k + 0.5;
    final p = a * ((1 - u) * (1 - u)) + c * (2 * u * (1 - u)) + b * (u * u);
    return (p, (c - a) * (2 * (1 - u)) + (b - c) * (2 * u));
  }
  final i = min(s.floor(), last - 1);
  return (Offset.lerp(at(i), at(i + 1), s - i)!, at(i + 1) - at(i));
}

/// Umdrehen: von 1 nach -1. Die ganz schmalen Zwischenbilder fallen weg,
/// sonst sähe die Figur kurz aus wie ein Blatt Papier von der Seite.
double _turn(double x) {
  final f = 1 - 2 * _smooth(x);
  return f >= 0 ? max(f, 0.6) : min(f, -0.6);
}

/// Haltung auf dem Weg [path] beim Fortschritt [t] (0 bis 1).
///
/// [motion]: Beim Laufen galoppiert der Springer ([knight]) mit einem flachen
/// Sprung je Feld, alle anderen schreiten ruhig. Beim Hüpfen springt jede
/// Figur, beim Schleichen bleibt jede geduckt am Boden. [swing] verstärkt oder
/// dämpft das. Über die Stellen [occupied] setzt der Springer hinweg.
/// [turns]: Der Springer schaut in Laufrichtung. [mirrored]: Höhere Linien
/// liegen aus Sicht der Figur links (Brett oder Figur gedreht).
WalkPose walkPose(List<int> path, double t,
    {PieceMotion motion = PieceMotion.walk,
    double swing = 1,
    bool knight = false,
    bool turns = true,
    bool mirrored = false,
    Set<int> occupied = const {}}) {
  final steps = path.length - 1;
  if (steps <= 0 || t <= 0 || t >= 1) {
    final sq = t <= 0 ? path.first : path.last;
    return WalkPose(fileOf(sq).toDouble(), rankOf(sq).toDouble());
  }
  final s = _progress(t) * steps;
  final (p, direction) = _along(path, s);
  final right = mirrored ? -direction.dx : direction.dx;
  // Am Anfang und Ende steht die Figur wieder gerade.
  final awake = swing * _smooth(t / 0.15) * _smooth((1 - t) / 0.15);

  final net = fileOf(path.last) - fileOf(path.first);
  final turnRound = knight && turns && (mirrored ? -net : net) > 0;
  final facing = turnRound ? _turn(t / 0.1) * -_turn((1 - t) / 0.1) : 1.0;

  if (motion == PieceMotion.sneak) {
    // Zusammenziehen und strecken, einmal je Feld.
    final creep = (1 - cos(2 * pi * s)) / 2;
    return WalkPose(p.dx, p.dy,
        lean: awake * 0.06 * right,
        stretch: 1 - awake * (0.05 + 0.09 * creep),
        facing: facing);
  }
  if (motion != PieceMotion.hop && !knight) {
    final pace = (1 - cos(2 * pi * s)) / 2;
    return WalkPose(p.dx, p.dy,
        lift: awake * (0.03 + 0.035 * pace), lean: awake * 0.07 * right);
  }
  var start = min(s.floor(), steps - 1);
  while (occupied.contains(start)) {
    start--;
  }
  var land = s.floor() + 1;
  while (occupied.contains(land)) {
    land++;
  }
  final phase = pi * (s - start) / (land - start);
  final hop = sin(phase);
  final jump =
      (motion == PieceMotion.hop ? 0.24 : 0.14) + 0.18 * (land - start - 1);
  // Kopf hoch beim Absprung, runter beim Landen.
  final pitch = knight ? 0.1 * cos(phase) * facing : 0.0;
  return WalkPose(p.dx, p.dy,
      lift: awake * jump * hop,
      lean: awake * (0.05 * right + pitch * hop),
      stretch: 1 + awake * (0.1 * hop - 0.05),
      facing: facing);
}
