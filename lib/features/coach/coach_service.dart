/// Persönlicher Trainer: Trainerpersönlichkeit, Ziele, Tages- und
/// Wochenplan, Second Chance. Alles regelbasiert, ohne KI-Dienst.
library;

import 'coach_analyst.dart';
import 'dart:convert';


import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../academy/academy_content.dart';
import '../academy/academy_model.dart';
import '../academy/academy_service.dart';
import '../analysis/analysis_service.dart';
import '../analysis/game_analysis.dart';
import '../board/chess_position.dart';
import '../puzzles/puzzle_service.dart';
import '../storage/app_data.dart';
import '../storage/key_value_store.dart';
import '../storage/models.dart';
import '../storage/rating.dart';
import 'chess_dna.dart';

/// Trainerpersönlichkeiten.
enum Persona {
  emma('Coach Emma', 'Coach Emma', 'sanft und geduldig', 'gentle and patient'),
  leo('Coach Leo', 'Coach Leo', 'freundlich und geduldig', 'friendly and patient'),
  sophie('Coach Sophie', 'Coach Sophie', 'fröhlich und klar', 'cheerful and clear'),
  vera('Meisterin Vera', 'Master Vera', 'streng und direkt', 'strict and direct'),
  bruno('Professor Bruno', 'Professor Bruno', 'witzig und neugierig', 'funny and curious'),
  nika('Nika', 'Nika', 'energiegeladen und mutig', 'energetic and bold'),
  ole('Ole', 'Ole', 'gelassen und aufmerksam', 'relaxed and attentive'),
  amara('Dr. Amara', 'Dr. Amara', 'analytisch und genau', 'analytical and precise'),
  henrik('Großmeister Henrik', 'Grandmaster Henrik', 'weise und geduldig', 'wise and patient');

  const Persona(this._de, this._en, this._sDe, this._sEn);
  final String _de;
  final String _en;
  final String _sDe;
  final String _sEn;
  String get label => tx(_de, _en);
  String get style => tx(_sDe, _sEn);

  String greeting(int done, int total) {
    final all = total > 0 && done >= total;
    return switch (this) {
      emma || leo || sophie || ole => all
          ? tx('Super, alles für heute geschafft! Ich bin stolz auf dich.',
              'Great, everything done for today! I am proud of you.')
          : done == 0
              ? tx('Schön, dass du da bist! Fangen wir gemütlich an.',
                  'Nice to see you! Let\'s start nice and easy.')
              : tx('Du bist auf einem guten Weg – $done von $total erledigt.',
                  'You are on a good path – $done of $total done.'),
      vera || amara => all
          ? tx('Plan erfüllt. Morgen geht es weiter.', 'Plan complete. We continue tomorrow.')
          : tx('$done von $total. Keine Ausreden – der Plan wartet.',
              '$done of $total. No excuses – the plan is waiting.'),
      bruno || nika || henrik => all
          ? tx('Alles erledigt! Selbst meine Bauern sind beeindruckt.',
              'All done! Even my pawns are impressed.')
          : tx('$done von $total erledigt. Ein Springer springt auch nicht von allein!',
              '$done of $total done. A knight does not jump by itself either!'),
    };
  }

  String tipFor(MistakeKind? kind) {
    final base = switch (kind) {
      MistakeKind.hangsPiece => tx(
          'Du stellst öfter Figuren ein. Frag dich vor jedem Zug: Was kann mein Gegner danach schlagen?',
          'You often hang pieces. Before every move ask: what can my opponent capture next?'),
      MistakeKind.allowsMate => tx(
          'Du übersiehst Mattdrohungen. Schau nach jedem gegnerischen Zug auf deinen König.',
          'You miss mating threats. After every opponent move, look at your king.'),
      MistakeKind.missedMate => tx(
          'Du lässt Matts aus. Suche immer zuerst nach Schachgeboten.',
          'You miss mates. Always look for checks first.'),
      MistakeKind.missedCapture => tx(
          'Du lässt Figuren stehen, die du schlagen könntest. Prüfe: Was ist ungedeckt?',
          'You leave pieces you could capture. Check: what is undefended?'),
      MistakeKind.positional => tx(
          'Deine Stellung wird manchmal schlechter ohne Grund. Entwickle Figuren, bevor du angreifst.',
          'Your position sometimes gets worse for no reason. Develop pieces before attacking.'),
      _ => tx('Spiel ein paar Partien gegen den Computer, dann kann ich dir gezielte Tipps geben.',
          'Play a few games against the computer, then I can give you targeted tips.'),
    };
    return switch (this) {
      emma || leo => base,
      sophie => '${tx('Kleiner Tipp: ', 'Little tip: ')}$base',
      vera => '${tx('Klare Ansage: ', 'Straight talk: ')}$base',
      bruno => '$base ${tx('Mein Großvater sagte immer: Erst denken, dann ziehen!', 'My grandfather always said: think first, then move!')}',
      nika => '${tx('Volle Kraft voraus – aber: ', 'Full speed ahead – but: ')}$base',
      ole => '${tx('Ganz ruhig. ', 'Stay calm. ')}$base',
      amara => '${tx('Meine Auswertung zeigt: ', 'My data shows: ')}$base',
      henrik => '$base ${tx('Ein alter Rat: Im Endspiel ist der König eine starke Figur.', 'Old advice: in the endgame the king is a strong piece.')}',
    };
  }
}

/// Persönliches Trainingsziel.
enum CoachGoal {
  rating500('Computer-Elo 1300 erreichen', 'Reach 1300 computer Elo'),
  rating1000('Computer-Elo 1500 erreichen', 'Reach 1500 computer Elo'),
  beginnerPath('Anfänger-Pfad abschließen', 'Complete the beginner path'),
  puzzles100('100 Rätsel lösen', 'Solve 100 puzzles');

  const CoachGoal(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);

  /// Fortschritt 0–1.
  double get progress {
    switch (this) {
      case rating500:
        return ((AppData.instance.rating - 1000) / 300).clamp(0, 1);
      case rating1000:
        return ((AppData.instance.rating - 1000) / 500).clamp(0, 1);
      case beginnerPath:
        final courses = learningPaths.first.courses;
        return courses
                .where((c) => AcademyService.instance.certificates.containsKey(c.id))
                .length /
            courses.length;
      case puzzles100:
        return (PuzzleService.instance.stats.solved / 100).clamp(0, 1);
    }
  }
}

/// Aufgabe im Tagesplan.
enum PlanKind { dailyPuzzle, puzzles, lesson, game, secondChance }

class PlanItem {
  const PlanItem(this.kind, this.title, this.subtitle, this.done,
      {this.count, this.filter, this.lesson, this.level, this.chance});
  final PlanKind kind;
  final String title;
  final String subtitle;
  final bool done;
  final int? count;
  final PuzzleFilter? filter;
  final Lesson? lesson;
  final int? level;
  final SecondChance? chance;
}

/// Wochenziel mit Fortschritt.
class WeekGoal {
  const WeekGoal(this.title, this.value, this.target);
  final String title;
  final int value;
  final int target;
  double get progress => (value / target).clamp(0, 1);
}

/// Kritischer Moment einer verlorenen Partie: nochmal spielen.
class SecondChance {
  const SecondChance({
    required this.record,
    required this.ply,
    required this.position,
    required this.history,
    required this.played,
    required this.best,
    required this.winDrop,
  });
  final GameRecord record;
  final int ply;
  final ChessPosition position;
  final List<ChessPosition> history;
  final String played;
  final String? best;
  final double winDrop;
  String get id => '${record.id}-$ply';
}

class CoachService extends ChangeNotifier {
  CoachService(this._store);

  static CoachService instance = CoachService(MemoryStore());
  static const keyCoach = 'chessverse.coach.v1';

  final KeyValueStore _store;
  Persona persona = Persona.leo;

  /// Trainer, die du schon in einer gewerteten Partie besiegt hast.
  final Set<String> beaten = {};

  Future<void> recordBeaten(Persona p) async {
    if (!beaten.add(p.name)) return;
    notifyListeners();
    await _save();
  }
  CoachGoal goal = CoachGoal.rating500;

  /// Wiederkehrende Schwächen aus Trainerpartien (Name → Anzahl).
  final Map<String, int> weakCounts = {};

  /// Zuletzt gewählte Trainer-Elo je Trainer.
  final Map<String, int> lastElo = {};

  /// „Wenig Hilfe“: Der Coach bewertet nur noch, gibt vor deinem Zug keine
  /// Tipps und hält nicht mehr an, damit du selbst denkst.
  bool fewHints = false;

  /// Kurzberichte der letzten Trainingspartien (neueste zuletzt, max. 30):
  /// d = Datum, a = Genauigkeit, n = Züge, b/m/i = grobe Fehler/Fehler/
  /// Ungenauigkeiten, k = Fehlerarten.
  final List<Map<String, dynamic>> reports = [];

  Future<void> recordReport(Map<String, dynamic> r, {bool replaceLast = false}) async {
    if (replaceLast && reports.isNotEmpty) reports.removeLast();
    reports.add(r);
    while (reports.length > 30) {
      reports.removeAt(0);
    }
    await _save();
    notifyListeners();
  }

  /// Durchschnittliche Genauigkeit der letzten [n] Partien (oder null).
  int? avgAccuracy({int n = 5, int skipLast = 0}) {
    final l = reports.reversed.skip(skipLast).take(n).map((r) => (r['a'] as num?)?.toInt()).whereType<int>().toList();
    if (l.isEmpty) return null;
    return (l.reduce((a, b) => a + b) / l.length).round();
  }

  /// Fehlerarten über alle gespeicherten Partien, häufigste zuerst.
  List<MapEntry<String, int>> errorKindTotals() {
    final c = <String, int>{};
    for (final r in reports) {
      final k = r['k'];
      if (k is Map) {
        k.forEach((key, v) => c['$key'] = (c['$key'] ?? 0) + ((v as num?)?.toInt() ?? 0));
      }
    }
    return c.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  Future<void> setFewHints(bool v) async {
    fewHints = v;
    notifyListeners();
    await _save();
  }

  Future<void> recordWeaknesses(Iterable<Weakness> w) async {
    if (w.isEmpty) return;
    for (final x in w) {
      weakCounts[x.name] = (weakCounts[x.name] ?? 0) + 1;
    }
    await _save();
  }

  Future<void> rememberElo(Persona p, int elo) async {
    lastElo[p.name] = elo;
    await _save();
  }

  /// Häufigste Schwäche (mindestens 2×), sonst null.
  Weakness? get topWeakness {
    Weakness? best;
    var n = 1;
    for (final w in Weakness.values) {
      final c = weakCounts[w.name] ?? 0;
      if (c > n) {
        n = c;
        best = w;
      }
    }
    return best;
  }

  /// Gespielte Second-Chance-Momente (ID → Datum).
  final Map<String, String> chancesPlayed = {};

  Future<void> load() async {
    try {
      final raw = await _store.read(keyCoach);
      if (raw != null) {
        final j = (jsonDecode(raw) as Map).cast<String, Object?>();
        persona = Persona.values.where((p) => p.name == j['persona']).firstOrNull ?? persona;
        beaten.addAll([for (final b in j['beaten'] as List? ?? const []) b as String]);
        goal = CoachGoal.values.where((g) => g.name == j['goal']).firstOrNull ?? goal;
        chancesPlayed.addAll((j['chances'] as Map? ?? const {})
            .map((k, v) => MapEntry(k as String, v as String)));
        weakCounts.addAll((j['weak'] as Map? ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())));
        lastElo.addAll((j['elo'] as Map? ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())));
        reports
          ..clear()
          ..addAll([
            for (final r in (j['reports'] as List? ?? const []))
              if (r is Map) Map<String, dynamic>.from(r),
          ]);
        fewHints = j['fewHints'] == true;
      }
    } catch (e) {
      debugPrint('Trainer-Daten nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      await _store.write(keyCoach, jsonEncode({
        'persona': persona.name,
        'beaten': beaten.toList(),
        'goal': goal.name,
        'chances': chancesPlayed,
        'weak': weakCounts,
        'elo': lastElo,
        'fewHints': fewHints,
        'reports': reports,
      }));
    } catch (e) {
      debugPrint('Trainer-Daten nicht gespeichert: $e');
    }
  }

  Future<void> setPersona(Persona p) async {
    persona = p;
    notifyListeners();
    await _save();
  }

  Future<void> setGoal(CoachGoal g) async {
    goal = g;
    notifyListeners();
    await _save();
  }

  Future<void> markChance(SecondChance c, {DateTime? now}) async {
    chancesPlayed[c.id] = PuzzleService.dateKey(now ?? DateTime.now());
    notifyListeners();
    await _save();
  }

  /// Kritische Momente aus verlorenen, analysierten Partien.
  List<SecondChance> secondChances({int limit = 10}) {
    final out = <SecondChance>[];
    for (final r in AppData.instance.history) {
      if (r.settings.mode != GameMode.computer || r.playerScore != 0) continue;
      final a = AnalysisService.instance.analysisOfRecord(r);
      if (a == null) continue;
      MoveAnalysis? worst;
      for (final m in a.moves) {
        if (m.mover != r.settings.humanColor || !m.moveClass.isError) continue;
        if (worst == null || m.winDrop > worst.winDrop) worst = m;
      }
      if (worst == null) continue;
      out.add(SecondChance(
        record: r,
        ply: worst.ply,
        position: a.game.positions[worst.ply],
        history: a.game.positions.sublist(0, worst.ply + 1),
        played: worst.playedSan,
        best: worst.bestSan,
        winDrop: worst.winDrop,
      ));
      if (out.length >= limit) break;
    }
    return out;
  }

  /// Passende Computer-Stufe: etwas stärker als die geschätzte Spielstärke.
  static int suggestedLevel() {
    final elo = AppData.instance.rating + 100;
    var best = 1;
    for (final e in kComputerRating.entries) {
      if ((e.value - elo).abs() < (kComputerRating[best]! - elo).abs()) best = e.key;
    }
    return best;
  }

  Lesson? _nextLesson() {
    final a = AcademyService.instance;
    final review = a.reviewLessons();
    if (review.isNotEmpty) return review.first;
    final pathId = a.placementPath ?? 'beginner';
    final paths = [
      ...learningPaths.where((p) => p.id == pathId),
      ...learningPaths.where((p) => p.id != pathId),
    ];
    for (final p in paths) {
      for (final c in p.courses) {
        for (final l in c.lessons) {
          if (!a.lessons.containsKey(l.id)) return l;
        }
      }
    }
    return null;
  }

  /// Tagesplan (3–5 Aufgaben), erledigt-Status aus den echten Daten.
  List<PlanItem> dayPlan({DateTime? now, DnaReport? dna}) {
    final today = now ?? DateTime.now();
    final key = PuzzleService.dateKey(today);
    final ps = PuzzleService.instance;
    final report = dna ?? computeDna();
    final items = <PlanItem>[];

    if (ps.puzzles.isNotEmpty) {
      items.add(PlanItem(
        PlanKind.dailyPuzzle,
        tx('Tagesrätsel lösen', 'Solve the daily puzzle'),
        tx('Jeden Tag ein neues', 'A new one every day'),
        ps.dailyResult(today) != null,
      ));
      final mateWeak = report.topMistake == MistakeKind.allowsMate ||
          report.topMistake == MistakeKind.missedMate;
      final count = (report.traits[Trait.tactics] ?? 50) < 50 ? 8 : 5;
      final solvedToday = ps.stats.days[key] ?? 0;
      items.add(PlanItem(
        PlanKind.puzzles,
        mateWeak
            ? tx('$count Mattaufgaben', '$count mate puzzles')
            : tx('$count Taktikrätsel', '$count tactics puzzles'),
        tx('Heute gelöst: $solvedToday', 'Solved today: $solvedToday'),
        solvedToday >= count,
        count: count,
        filter: mateWeak ? PuzzleFilter.mate1 : PuzzleFilter.tactics,
      ));
    }

    final lesson = _nextLesson();
    if (lesson != null) {
      items.add(PlanItem(
        PlanKind.lesson,
        tx('Lektion: ${lesson.title}', 'Lesson: ${lesson.title}'),
        lesson.summary,
        AcademyService.instance.lessonDates[lesson.id] == key,
        lesson: lesson,
      ));
    }

    final level = suggestedLevel();
    final playedToday = AppData.instance.history.any((r) =>
        r.settings.mode == GameMode.computer &&
        PuzzleService.dateKey(r.endedAt.toLocal()) == key);
    items.add(PlanItem(
      PlanKind.game,
      tx('Eine Partie gegen Stufe $level', 'One game against level $level'),
      tx('Passt zu deiner Spielstärke', 'Matches your playing strength'),
      playedToday,
      level: level,
    ));

    final chances = secondChances(limit: 3)
        .where((c) => !chancesPlayed.containsKey(c.id) || chancesPlayed[c.id] == key)
        .toList();
    if (chances.isNotEmpty) {
      final c = chances.first;
      items.add(PlanItem(
        PlanKind.secondChance,
        tx('Second Chance: Fehler wiedergutmachen', 'Second Chance: make up for a mistake'),
        tx('Du hast hier ${san(c.played)} gespielt', 'You played ${san(c.played)} here'),
        chancesPlayed[c.id] == key,
        chance: c,
      ));
    }
    return items;
  }

  /// Wochenziele (Montag bis Sonntag).
  List<WeekGoal> weekGoals({DateTime? now}) {
    final today = now ?? DateTime.now();
    // Kalendertage statt 24 Stunden (Zeitumstellung).
    final monday =
        DateTime(today.year, today.month, today.day - (today.weekday - 1));
    final days = {
      for (var i = 0; i < 7; i++)
        PuzzleService.dateKey(DateTime(monday.year, monday.month, monday.day + i)),
    };
    final games = AppData.instance.history
        .where((r) => days.contains(PuzzleService.dateKey(r.endedAt.toLocal())))
        .length;
    final ps = PuzzleService.instance.stats;
    final puzzles = [for (final d in days) ps.days[d] ?? 0].fold(0, (a, b) => a + b);
    final dailies = days.where((d) => ps.daily[d] != null).length;
    final lessons = AcademyService.instance.lessonDates.values
        .where(days.contains)
        .length;
    return [
      WeekGoal(tx('Partien', 'Games'), games, 5),
      WeekGoal(tx('Rätsel gelöst', 'Puzzles solved'), puzzles, 25),
      WeekGoal(tx('Lektionen', 'Lessons'), lessons, 3),
      WeekGoal(tx('Tagesrätsel', 'Daily puzzles'), dailies, 5),
    ];
  }
}
