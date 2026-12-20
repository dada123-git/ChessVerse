/// Erzeugt Schachrätsel mit der eigenen ChessRegent-Engine.
///
/// Die Engine spielt Partien gegen sich selbst (mit absichtlichen Fehlern)
/// und sucht Stellungen, in denen es genau einen klar besten Zug gibt:
/// Matt in 1–3 oder ein deutlicher Materialgewinn. Die Rätsel sind damit
/// eigenes Werk (keine fremde Datenbank, keine Lizenzfragen).
///
/// Aufruf im Projektordner (dauert je nach Zeit-Angabe einige Minuten):
///   dart run tool/make_puzzles.dart <Sekunden> <Startwert> <Ausgabe.json>
/// Danach mehrere Ausgaben zusammenführen:
///   dart run tool/make_puzzles.dart merge assets/puzzles/puzzles.json a.json b.json …
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/engine/chess_engine.dart';

const _analyse = EngineLevel(
  number: 0,
  name: 'Analyse',
  nameEn: 'Analysis',
  description: '',
  descriptionEn: '',
  maxDepth: 8,
  timeMs: 110,
  noise: 0,
  randomMoveChance: 0,
);

const _check = EngineLevel(
  number: 0,
  name: 'Prüfung',
  nameEn: 'Check',
  description: '',
  descriptionEn: '',
  maxDepth: 6,
  timeMs: 70,
  noise: 0,
  randomMoveChance: 0,
);

const _mateBound = ChessEngine.mateScore - 1000;

/// Matt in wie vielen eigenen Zügen? (null = kein Matt)
int? mateIn(int score) =>
    score > _mateBound ? (ChessEngine.mateScore - score + 1) ~/ 2 : null;

final engine = ChessEngine(random: Random(1));

Future<int> scoreOf(ChessPosition p, EngineLevel level) async {
  if (p.isCheckmate) return -ChessEngine.mateScore;
  if (p.legalMoves.isEmpty) return 0;
  final r = await engine.findMove(p, level);
  return r?.score ?? 0;
}

/// Bewertung aller Züge aus Sicht der ziehenden Seite, beste zuerst.
Future<List<(ChessMove, int)>> rankMoves(ChessPosition p) async {
  final out = <(ChessMove, int)>[];
  for (final m in p.legalMoves) {
    final child = p.after(m);
    var s = -(await scoreOf(child, _check));
    if (s > _mateBound) s -= 1; // ein Halbzug weiter weg
    out.add((m, s));
  }
  out.sort((a, b) => b.$2.compareTo(a.$2));
  return out;
}

class Puzzle {
  Puzzle(this.fen, this.last, this.moves, this.rating, this.themes);
  final String fen;
  final String? last;
  final List<String> moves;
  final int rating;
  final List<String> themes;

  Map<String, Object?> toJson() => {
        'fen': fen,
        if (last != null) 'last': last,
        'moves': moves,
        'rating': rating,
        'themes': themes,
      };
}

/// Prüft eine Mattaufgabe und baut die Lösung. null = nicht eindeutig.
Future<Puzzle?> buildMate(ChessPosition start, String? last, int n) async {
  final moves = <String>[];
  var p = start;
  for (var step = n; step >= 1; step--) {
    final ranked = await rankMoves(p);
    final best = ranked.first;
    if (mateIn(best.$2) != step) return null;
    // Letzter Zug: jedes Matt zählt. Davor muss der Zug eindeutig sein.
    if (step > 1 && ranked.length > 1) {
      final second = mateIn(ranked[1].$2);
      if (second != null && second <= step + 1) return null;
    }
    if (step == n && ranked.length > 1 && n == 1) {
      // Matt in 1 mit mehreren Mattzügen ist zu leicht/mehrdeutig.
      if (mateIn(ranked[1].$2) == 1) return null;
    }
    moves.add(best.$1.uci);
    p = p.after(best.$1);
    if (step == 1) break;
    final reply = await engine.findMove(p, _analyse);
    if (reply == null) return null;
    moves.add(reply.move.uci);
    p = p.after(reply.move);
  }
  if (!p.isCheckmate) return null;
  final first = start.legalMoves.firstWhere((m) => m.uci == moves.first);
  final quiet = first.captured == null;
  final check = start.after(first).isInCheck(start.sideToMove.opposite);
  var rating = switch (n) { 1 => 750, 2 => 1250, _ => 1650 };
  if (!check) rating += 150;
  if (quiet) rating += 80;
  return Puzzle(start.toFen(), last, moves, rating, ['mate$n']);
}

/// Prüft eine Taktikaufgabe (Materialgewinn). null = nicht eindeutig.
Future<Puzzle?> buildTactic(ChessPosition start, String? last) async {
  final moves = <String>[];
  var p = start;
  for (var step = 0; step < 3; step++) {
    final ranked = await rankMoves(p);
    if (ranked.length < 2) break;
    final best = ranked.first, second = ranked[1];
    final unique = best.$2 >= 220 && best.$2 - second.$2 >= 220 && second.$2 <= 180;
    if (!unique) {
      if (step == 0) return null;
      // Nach dem Gegenzug kein eindeutiger Zug mehr: Rätsel endet davor.
      moves.removeLast();
      break;
    }
    if (mateIn(best.$2) != null) return null; // gehört zu den Mattaufgaben
    // Folgezüge nur, wenn sie wirklich etwas holen (kein bloßes Wegziehen).
    final gives = best.$1.captured != null ||
        best.$1.promotion != null ||
        p.after(best.$1).isInCheck(p.sideToMove.opposite);
    if (step > 0 && !gives) {
      moves.removeLast();
      break;
    }
    moves.add(best.$1.uci);
    p = p.after(best.$1);
    if (p.legalMoves.isEmpty) break;
    final reply = await engine.findMove(p, _analyse);
    if (reply == null) break;
    moves.add(reply.move.uci);
    p = p.after(reply.move);
  }
  if (moves.isEmpty) return null;
  if (moves.length.isEven) moves.removeLast();
  final playerMoves = (moves.length + 1) ~/ 2;
  final first = start.legalMoves.firstWhere((m) => m.uci == moves.first);
  final check = start.after(first).isInCheck(start.sideToMove.opposite);
  final themes = <String>[];
  if (playerMoves == 1 && first.captured != null) {
    themes.add('hanging');
  } else if (check) {
    themes.add('check');
  } else {
    themes.add('material');
  }
  if (moves.any((u) => u.length == 5)) themes.add('promotion');
  var rating = 850 + 250 * (playerMoves - 1);
  if (first.captured == null) rating += 250;
  if (!check) rating += 60;
  return Puzzle(start.toFen(), last, moves, rating.clamp(600, 2200), themes);
}

const _players = [3, 4, 5, 6]; // Stufen der Selbstpartien (mit Fehlern)

Future<void> generate(int seconds, int seed, String out) async {
  final rnd = Random(seed);
  final found = <String, Puzzle>{};
  final clock = Stopwatch()..start();
  var games = 0;
  while (clock.elapsed.inSeconds < seconds) {
    games++;
    var p = ChessPosition.initial();
    final history = <ChessPosition>[p];
    // Eröffnung: ein paar zufällige, aber vernünftige Züge.
    final openingPlies = 2 + rnd.nextInt(6);
    String? last;
    int? prevScore; // Bewertung vor dem letzten Zug, Sicht des Gegners
    for (var ply = 0; ply < 110 && p.legalMoves.isNotEmpty; ply++) {
      if (clock.elapsed.inSeconds >= seconds) break;
      if (p.isInsufficientMaterial || p.halfmoveClock >= 100) break;
      if (ply >= 10) {
        final a = await engine.findMove(p, _analyse);
        if (a == null) break;
        final n = mateIn(a.score);
        final key = p.toFen().split(' ').take(4).join(' ');
        if (!found.containsKey(key)) {
          Puzzle? pz;
          if (n != null && n <= 3 && (prevScore == null || prevScore > -_mateBound)) {
            pz = await buildMate(p, last, n);
          } else if (n == null &&
              a.score >= 250 &&
              prevScore != null &&
              -prevScore <= 120) {
            pz = await buildTactic(p, last);
          }
          // Einfache „Figur schlagen“-Rätsel gibt es schon genug.
          if (pz != null &&
              Platform.environment['SKIP_HANGING'] == '1' &&
              pz.themes.first == 'hanging' &&
              rnd.nextDouble() < 0.85) {
            pz = null;
          }
          if (pz != null) {
            found[key] = pz;
            // Zwischenstand sichern (falls der Lauf abgebrochen wird).
            File(out).writeAsStringSync(
                jsonEncode([for (final x in found.values) x.toJson()]));
            stdout.writeln('[$seed] ${found.length} ${pz.themes} ${pz.rating} '
                '${pz.fen} ${pz.moves.join(' ')}');
          }
        }
        prevScore = a.score;
      }
      // Zug der Selbstpartie
      ChessMove move;
      if (ply < openingPlies) {
        final r = await engine.findMove(p, EngineLevel.all[2]);
        move = r!.move;
      } else if (rnd.nextDouble() < 0.18) {
        // Absichtlicher Fehler: zufälliger Zug (daraus entstehen Rätsel).
        move = p.legalMoves[rnd.nextInt(p.legalMoves.length)];
      } else {
        final lvl = EngineLevel.all[_players[rnd.nextInt(_players.length)]];
        final r = await engine.findMove(p, lvl,
            history: history, thinkTime: ThinkTime.short, maxTimeMs: 60);
        if (r == null) break;
        move = r.move;
      }
      last = move.uci;
      p = p.after(move);
      history.add(p);
      if (ply < 10) prevScore = null;
    }
  }
  File(out).writeAsStringSync(
      jsonEncode([for (final pz in found.values) pz.toJson()]));
  stdout.writeln('[$seed] fertig: ${found.length} Rätsel aus $games Partien');
}

void merge(String out, List<String> inputs) {
  final seen = <String>{};
  final all = <Map<String, Object?>>[];
  for (final f in inputs) {
    for (final e in (jsonDecode(File(f).readAsStringSync()) as List)) {
      final m = (e as Map).cast<String, Object?>();
      final key = (m['fen']! as String).split(' ').take(4).join(' ');
      if (seen.add(key)) all.add(m);
    }
  }
  // Vorhandene IDs bleiben (Statistik hängt daran), neue bekommen die nächste Nummer.
  var next = 0;
  for (final m in all) {
    final n = int.tryParse(((m['id'] as String?) ?? '').replaceFirst('cv', '')) ?? 0;
    if (n > next) next = n;
  }
  final ids = <String>{};
  for (var i = 0; i < all.length; i++) {
    final id = all[i]['id'] as String?;
    if (id != null && ids.add(id)) continue;
    final fresh = 'cv${(++next).toString().padLeft(4, '0')}';
    ids.add(fresh);
    all[i] = {'id': fresh, ...all[i]..remove('id')};
  }
  all.sort((a, b) => (a['rating']! as int).compareTo(b['rating']! as int));
  File(out)
    ..createSync(recursive: true)
    ..writeAsStringSync('${const JsonEncoder.withIndent(null).convert(all)}\n');
  final count = <String, int>{};
  for (final m in all) {
    final t = (m['themes']! as List).first as String;
    count[t] = (count[t] ?? 0) + 1;
  }
  stdout.writeln('${all.length} Rätsel: $count');
}

Future<void> main(List<String> args) async {
  if (args.first == 'merge') {
    merge(args[1], args.sublist(2));
    return;
  }
  await generate(int.parse(args[0]), int.parse(args[1]), args[2]);
}
