/// Fortschritt in der Schachakademie speichern.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../puzzles/puzzle.dart';
import '../puzzles/puzzle_service.dart';
import '../storage/key_value_store.dart';
import 'academy_content.dart';
import 'placement.dart';
import 'academy_model.dart';

/// Bestandene Kursprüfung = App-Zertifikat.
class Certificate {
  const Certificate(this.courseId, this.percent, this.date);
  final String courseId;
  final int percent;
  final DateTime date;

  Map<String, Object?> toJson() =>
      {'course': courseId, 'percent': percent, 'date': date.toIso8601String()};

  factory Certificate.fromJson(Map<String, Object?> j) => Certificate(
        j['course']! as String,
        (j['percent']! as num).toInt(),
        DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime(2026),
      );
}

class AcademyService extends ChangeNotifier {
  AcademyService(this._store);

  static AcademyService instance = AcademyService(MemoryStore());
  static const keyAcademy = 'chessverse.academy.v1';

  final KeyValueStore _store;

  /// Lektion → bestes Ergebnis in Prozent.
  final Map<String, int> lessons = {};

  /// Lektion → Datum (JJJJ-MM-TT) des letzten Abschlusses.
  final Map<String, String> lessonDates = {};

  /// Kurs → bestes Prüfungsergebnis in Prozent.
  final Map<String, int> exams = {};
  final Map<String, Certificate> certificates = {};

  /// Thema → [richtig, gesamt] aus Lektionen, Prüfungen und Test.
  final Map<String, List<int>> topics = {};

  int? placementScore;
  String? placementPath;

  /// Geschätzte Spielstärke aus dem ersten (gültigen) Einstufungstest.
  int? placementElo;
  int? placementTotal;
  String? placementDate;

  /// Einstufungstest schon gemacht (gilt einmal pro Konto).
  bool get placementDone => placementScore != null;

  Future<void> load() async {
    try {
      final raw = await _store.read(keyAcademy);
      if (raw != null) {
        final j = (jsonDecode(raw) as Map).cast<String, Object?>();
        lessons.addAll((j['lessons'] as Map? ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())));
        lessonDates.addAll((j['lessonDates'] as Map? ?? const {})
            .map((k, v) => MapEntry(k as String, v as String)));
        exams.addAll((j['exams'] as Map? ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())));
        for (final c in j['certificates'] as List? ?? const []) {
          final cert = Certificate.fromJson((c as Map).cast<String, Object?>());
          certificates[cert.courseId] = cert;
        }
        topics.addAll((j['topics'] as Map? ?? const {}).map((k, v) => MapEntry(
            k as String, [for (final x in v as List) (x as num).toInt()])));
        placementScore = (j['placementScore'] as num?)?.toInt();
        placementPath = j['placementPath'] as String?;
        placementElo = (j['placementElo'] as num?)?.toInt();
        placementTotal = (j['placementTotal'] as num?)?.toInt();
        placementDate = j['placementDate'] as String?;
      }
    } catch (e) {
      debugPrint('Akademie-Fortschritt nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      await _store.write(
        keyAcademy,
        jsonEncode({
          'lessons': lessons,
          'lessonDates': lessonDates,
          'exams': exams,
          'certificates': [for (final c in certificates.values) c.toJson()],
          'topics': topics,
          'placementScore': placementScore,
          'placementPath': placementPath,
          'placementElo': placementElo,
          'placementTotal': placementTotal,
          'placementDate': placementDate,
        }),
      );
    } catch (e) {
      debugPrint('Akademie-Fortschritt nicht gespeichert: $e');
    }
  }

  void _addTopics(Map<Topic, List<int>> perTopic) {
    perTopic.forEach((t, v) {
      final s = topics.putIfAbsent(t.name, () => [0, 0]);
      s[0] += v[0];
      s[1] += v[1];
    });
  }

  static int percent(int correct, int total) =>
      total == 0 ? 100 : (100 * correct / total).round();

  Future<void> completeLesson(
      String lessonId, int correct, int total, Map<Topic, List<int>> perTopic,
      {DateTime? now}) async {
    final p = percent(correct, total);
    lessonDates[lessonId] = PuzzleService.dateKey(now ?? DateTime.now());
    lessons[lessonId] = (lessons[lessonId] ?? 0) > p ? lessons[lessonId]! : p;
    _addTopics(perTopic);
    notifyListeners();
    await _save();
  }

  /// Prüfung auswerten. Gibt true zurück, wenn bestanden.
  Future<bool> finishExam(Course course, int correct, int total,
      Map<Topic, List<int>> perTopic, {DateTime? now}) async {
    final p = percent(correct, total);
    exams[course.id] = (exams[course.id] ?? 0) > p ? exams[course.id]! : p;
    final passed = p >= course.passPercent;
    if (passed) {
      final old = certificates[course.id];
      if (old == null || old.percent < p) {
        certificates[course.id] =
            Certificate(course.id, p, now ?? DateTime.now());
      }
    }
    _addTopics(perTopic);
    notifyListeners();
    await _save();
    return passed;
  }

  /// Speichert das Ergebnis nur beim ersten Mal. Eine freiwillige
  /// Wiederholung ist eine Übung: nichts wird überschrieben.
  Future<String> finishPlacement(int score, Map<Topic, List<int>> perTopic,
      {int? elo, int? total, DateTime? now}) async {
    if (placementDone) return elo == null ? pathForPlacement(score) : pathForElo(elo);
    placementScore = score;
    placementElo = elo;
    placementTotal = total;
    placementPath = elo == null ? pathForPlacement(score) : pathForElo(elo);
    placementDate = (now ?? DateTime.now()).toIso8601String().substring(0, 10);
    _addTopics(perTopic);
    notifyListeners();
    await _save();
    return placementPath!;
  }

  /// Anteil erledigter Lektionen eines Kurses (0–1).
  double progress(Course c) =>
      c.lessons.isEmpty
          ? 0
          : c.lessons.where((l) => lessons.containsKey(l.id)).length /
              c.lessons.length;

  /// Erfolgsquote je Thema (Akademie + Rätsel). Nur Themen mit Daten.
  Map<Topic, double> topicRates() {
    final sum = <Topic, List<int>>{};
    void add(Topic t, int ok, int all) {
      final s = sum.putIfAbsent(t, () => [0, 0]);
      s[0] += ok;
      s[1] += all;
    }

    topics.forEach((k, v) {
      final t = Topic.values.where((x) => x.name == k).firstOrNull;
      if (t != null && v.length == 2) add(t, v[0], v[1]);
    });
    PuzzleService.instance.stats.byTheme.forEach((k, v) {
      if (v.length != 2) return;
      final theme = PuzzleTheme.parse(k);
      if (theme == PuzzleTheme.own) return;
      add(theme.isMate ? Topic.mate : Topic.tactics, v[0], v[1]);
    });
    return {
      for (final e in sum.entries)
        if (e.value[1] > 0) e.key: e.value[0] / e.value[1],
    };
  }

  /// Schwächen: Themen mit weniger als 75 % Erfolg (mind. 3 Versuche),
  /// schwächstes zuerst.
  List<Topic> weakTopics() {
    final rates = topicRates();
    final counts = <Topic, int>{};
    topics.forEach((k, v) {
      final t = Topic.values.where((x) => x.name == k).firstOrNull;
      if (t != null) counts[t] = (counts[t] ?? 0) + v[1];
    });
    PuzzleService.instance.stats.byTheme.forEach((k, v) {
      final theme = PuzzleTheme.parse(k);
      if (theme == PuzzleTheme.own) return;
      final t = theme.isMate ? Topic.mate : Topic.tactics;
      counts[t] = (counts[t] ?? 0) + v[1];
    });
    final weak = rates.entries
        .where((e) => e.value < 0.75 && (counts[e.key] ?? 0) >= 3)
        .toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return [for (final e in weak) e.key];
  }

  /// Lektionen zum Wiederholen: zu den schwachen Themen, nicht perfekt gelöst.
  List<Lesson> reviewLessons() {
    // Abwechselnd je Schwäche eine Lektion, damit jedes Thema vorkommt.
    final perTopic = [
      for (final t in weakTopics())
        [
          for (final p in learningPaths)
            for (final c in p.courses)
              for (final l in c.lessons)
                if (l.topic == t && (lessons[l.id] ?? 0) < 100) l,
        ],
    ];
    final out = <Lesson>[];
    for (var i = 0; out.length < 4; i++) {
      var any = false;
      for (final list in perTopic) {
        if (i < list.length && out.length < 4) {
          out.add(list[i]);
          any = true;
        }
      }
      if (!any) break;
    }
    return out;
  }

  Future<void> reset() async {
    lessons.clear();
    lessonDates.clear();
    exams.clear();
    certificates.clear();
    topics.clear();
    placementScore = null;
    placementPath = null;
    placementElo = null;
    placementTotal = null;
    placementDate = null;
    notifyListeners();
    await _store.remove(keyAcademy);
  }
}
