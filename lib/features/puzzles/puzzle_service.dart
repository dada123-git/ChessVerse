/// Rätsel laden, auswählen und Fortschritt speichern.
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../analysis/analysis_service.dart';
import '../analysis/game_analysis.dart';
import '../storage/app_data.dart';
import '../storage/key_value_store.dart';
import '../storage/models.dart';
import '../rating/rating_book.dart';
import '../academy/academy_service.dart';
import '../../core/l10n/strings.dart';
import 'puzzle.dart';

/// Gespeicherter Rätsel-Fortschritt.
class PuzzleStats {
  PuzzleStats({
    this.rating = PuzzleService.startRating,
    this.bestRating = PuzzleService.startRating,
    this.solved = 0,
    this.failed = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.rushBest = 0,
    this.rushRuns = 0,
    Set<String>? attempted,
    Map<String, bool>? daily,
    Map<String, List<int>>? byTheme,
    List<int>? ratingHistory,
    Map<String, int>? days,
  })  : attempted = attempted ?? {},
        days = days ?? {},
        daily = daily ?? {},
        byTheme = byTheme ?? {},
        ratingHistory = ratingHistory ?? [];

  int rating;
  int bestRating;
  int solved;
  int failed;

  /// Richtig gelöste Rätsel in Folge (ohne Fehler, ohne Tipp).
  int streak;
  int bestStreak;

  /// Bestes Ergebnis der Zeit-Challenge (gelöste Rätsel in 3 Minuten).
  int rushBest;
  int rushRuns;

  /// IDs bereits versuchter Rätsel (nur der erste Versuch zählt für die Wertung).
  final Set<String> attempted;

  /// Tagesrätsel: Datum (JJJJ-MM-TT) → gelöst ohne Fehler?
  final Map<String, bool> daily;

  /// Je Rätselart: [gelöst, versucht].
  final Map<String, List<int>> byTheme;

  /// Verlauf der Rätselwertung (die letzten 200 Werte).
  final List<int> ratingHistory;

  /// Gelöste Rätsel je Tag (JJJJ-MM-TT), für Trainingspläne.
  final Map<String, int> days;

  int get attempts => solved + failed;

  Map<String, Object?> toJson() => {
        'rating': rating,
        'bestRating': bestRating,
        'solved': solved,
        'failed': failed,
        'streak': streak,
        'bestStreak': bestStreak,
        'rushBest': rushBest,
        'rushRuns': rushRuns,
        'attempted': attempted.toList(),
        'daily': daily,
        'byTheme': byTheme,
        'ratingHistory': ratingHistory,
        'days': days,
      };

  factory PuzzleStats.fromJson(Map<String, Object?> j) {
    int i(String k, int d) => (j[k] as num?)?.toInt() ?? d;
    return PuzzleStats(
      rating: i('rating', PuzzleService.startRating),
      bestRating: i('bestRating', PuzzleService.startRating),
      solved: i('solved', 0),
      failed: i('failed', 0),
      streak: i('streak', 0),
      bestStreak: i('bestStreak', 0),
      rushBest: i('rushBest', 0),
      rushRuns: i('rushRuns', 0),
      attempted: {...(j['attempted'] as List? ?? const []).cast<String>()},
      daily: (j['daily'] as Map? ?? const {}).cast<String, bool>(),
      byTheme: {
        for (final e in (j['byTheme'] as Map? ?? const {}).entries)
          e.key as String: [
            for (final x in e.value as List) (x as num).toInt(),
          ],
      },
      ratingHistory: [
        for (final x in (j['ratingHistory'] as List? ?? const []))
          (x as num).toInt(),
      ],
      days: (j['days'] as Map? ?? const {})
          .map((k, v) => MapEntry(k as String, (v as num).toInt())),
    );
  }
}

/// Auswahl für das Training.
enum PuzzleFilter {
  all,
  mate1,
  mate2,
  mate3,
  tactics,
  fork,
  pin,
  skewer,
  discoveredAttack,
  backRankMate;

  /// Motiv-Filter: passendes Thema (sonst null).
  PuzzleTheme? get motif => switch (this) {
        fork => PuzzleTheme.fork,
        pin => PuzzleTheme.pin,
        skewer => PuzzleTheme.skewer,
        discoveredAttack => PuzzleTheme.discoveredAttack,
        backRankMate => PuzzleTheme.backRankMate,
        _ => null,
      };
}

class PuzzleService extends ChangeNotifier {
  PuzzleService(this._store, {List<Puzzle>? puzzles, Random? random})
      : _random = random ?? Random(),
        _puzzles = puzzles;

  /// Der Dienst der laufenden App. In Tests austauschbar.
  static PuzzleService instance = PuzzleService(MemoryStore(), puzzles: []);

  static const keyStats = 'chessverse.puzzles.v1';
  static const asset = 'assets/puzzles/puzzles.json';
  static const startRating = 1000;

  final KeyValueStore _store;
  final Random _random;
  List<Puzzle>? _puzzles;
  PuzzleStats _stats = PuzzleStats();

  PuzzleStats get stats => _stats;
  List<Puzzle> get puzzles => _puzzles ?? const [];

  /// Anzahl der Rätsel für einen Filter.
  int count(PuzzleFilter f) => puzzles.where((p) => matches(p, f)).length;

  /// Lädt die mitgelieferten Rätsel und den gespeicherten Fortschritt.
  Future<void> load() async {
    if (_puzzles == null) {
      try {
        final raw = await rootBundle.loadString(asset);
        _puzzles = [
          for (final e in jsonDecode(raw) as List)
            Puzzle.fromJson((e as Map).cast<String, Object?>()),
        ];
      } catch (e) {
        debugPrint('Rätsel nicht lesbar: $e');
        _puzzles = [];
      }
    }
    try {
      final raw = await _store.read(keyStats);
      if (raw != null) {
        _stats = PuzzleStats.fromJson(
          (jsonDecode(raw) as Map).cast<String, Object?>(),
        );
      }
    } catch (e) {
      debugPrint('Rätsel-Fortschritt nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      await _store.write(keyStats, jsonEncode(_stats.toJson()));
    } catch (e) {
      debugPrint('Rätsel-Fortschritt nicht gespeichert: $e');
    }
  }

  static bool matches(Puzzle p, PuzzleFilter f) => switch (f) {
        PuzzleFilter.all => true,
        PuzzleFilter.mate1 => p.theme == PuzzleTheme.mate1,
        PuzzleFilter.mate2 => p.theme == PuzzleTheme.mate2,
        PuzzleFilter.mate3 => p.theme == PuzzleTheme.mate3,
        PuzzleFilter.tactics => !p.theme.isMate,
        _ => p.themes.contains(f.motif),
      };

  /// Nächstes Rätsel nahe an der eigenen Wertung (noch nicht versucht,
  /// wenn möglich). [target] überschreibt die Zielwertung (Zeit-Challenge).
  Puzzle? next({
    PuzzleFilter filter = PuzzleFilter.all,
    int? target,
    Set<String> exclude = const {},
  }) {
    final pool = puzzles
        .where((p) => matches(p, filter) && !exclude.contains(p.id))
        .toList();
    if (pool.isEmpty) return null;
    final fresh = pool.where((p) => !_stats.attempted.contains(p.id)).toList();
    final from = fresh.isNotEmpty ? fresh : pool;
    final goal = target ?? _stats.rating;
    from.sort((a, b) =>
        (a.rating - goal).abs().compareTo((b.rating - goal).abs()));
    final take = min(6, from.length);
    return from[_random.nextInt(take)];
  }

  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Tagesrätsel: für alle gleich, wechselt jeden Tag.
  /// Spielstärke für das Tagesrätsel: Computer-Elo (ab 5 Partien),
  /// sonst Einstufungstest, sonst Rätsel-Wertung.
  int playerElo() {
    final c = AppData.instance.ratings[RatingCategory.computer];
    if (c.games >= 5) return c.rating;
    final placed = AcademyService.instance.placementElo;
    if (placed != null) return placed;
    if (c.games > 0) return c.rating;
    return _stats.rating;
  }

  /// Schwierigkeitsstufe des Tagesrätsels zur Elo.
  static DailyTier tierFor(int elo) => elo < 900
      ? DailyTier.simple
      : elo < 1400
          ? DailyTier.combination
          : elo < 1800
              ? DailyTier.deep
              : DailyTier.master;

  /// Tagesrätsel passend zur Spielstärke: unter 900 Matt in 1 und einfache
  /// Schläge, bis 1400 Kombinationen über 2–3 Züge, bis 1800 längere
  /// Varianten, darüber die schwersten (Opfer, lange Mattführungen).
  Puzzle? daily([DateTime? now, int? elo]) {
    if (puzzles.isEmpty) return null;
    final tier = tierFor(elo ?? playerElo());
    bool fits(Puzzle p) {
      if (p.chess960 || p.playedInGame != null) return false;
      final n = p.moves.length;
      return switch (tier) {
        DailyTier.simple => n == 1 && p.rating <= 950,
        DailyTier.combination => (n == 3 || p.themes.contains(PuzzleTheme.mate2)) &&
            p.rating >= 850 && p.rating <= 1400,
        DailyTier.deep => n >= 3 && p.rating >= 1150 && p.rating <= 1750,
        DailyTier.master => (n >= 5 || p.rating >= 1600),
      };
    }
    var list = puzzles.where(fits).toList();
    if (list.length < 5) {
      final goal = tier.goal;
      list = List.of(puzzles)
        ..sort((a, b) => (a.rating - goal).abs().compareTo((b.rating - goal).abs()));
      list = list.take(40).toList();
    }
    list.sort((a, b) => a.id.compareTo(b.id));
    final d = now ?? DateTime.now();
    final day = DateTime.utc(d.year, d.month, d.day)
            .difference(DateTime.utc(2026))
            .inDays;
    // Streuen, damit nicht nacheinander ähnliche Rätsel kommen.
    return list[(day * 7919) % list.length];
  }

  bool? dailyResult([DateTime? now]) =>
      _stats.daily[dateKey(now ?? DateTime.now())];

  /// Tagesrätsel in Folge gelöst (heute oder gestern beginnend).
  int dailyStreak([DateTime? now]) {
    var d = now ?? DateTime.now();
    if (_stats.daily[dateKey(d)] == null) {
      d = DateTime(d.year, d.month, d.day - 1);
    }
    var n = 0;
    while (_stats.daily[dateKey(d)] != null) {
      n++;
      // Kalendertage statt 24 Stunden (Zeitumstellung).
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  /// Ergebnis eines Rätsels speichern. Wertung nur beim ersten Versuch.
  /// Gibt die Änderung der Wertung zurück (0, wenn nicht gewertet).
  Future<int> record(
    Puzzle p, {
    required bool success,
    bool daily = false,
    bool rated = true,
    DateTime? now,
  }) async {
    final s = _stats;
    var delta = 0;
    final first = !s.attempted.contains(p.id);
    if (rated && first) {
      final expected = 1 / (1 + pow(10, (p.rating - s.rating) / 400));
      final k = s.attempts < 20 ? 40 : 24;
      delta = (k * ((success ? 1 : 0) - expected)).round();
      s.rating = max(400, s.rating + delta);
      s.bestRating = max(s.bestRating, s.rating);
      s.ratingHistory.add(s.rating);
      if (s.ratingHistory.length > 200) s.ratingHistory.removeAt(0);
    }
    s.attempted.add(p.id);
    if (success) {
      final day = dateKey(now ?? DateTime.now());
      s.days[day] = (s.days[day] ?? 0) + 1;
      if (s.days.length > 120) s.days.remove((s.days.keys.toList()..sort()).first);
      s.solved++;
      s.streak++;
      s.bestStreak = max(s.bestStreak, s.streak);
    } else {
      s.failed++;
      s.streak = 0;
    }
    final t = s.byTheme.putIfAbsent(p.theme.name, () => [0, 0]);
    if (success) t[0]++;
    t[1]++;
    if (daily) {
      final key = dateKey(now ?? DateTime.now());
      s.daily.putIfAbsent(key, () => success);
    }
    notifyListeners();
    await _save();
    return delta;
  }

  /// Ergebnis der Zeit-Challenge. true = neuer Rekord.
  Future<bool> recordRush(int score) async {
    _stats.rushRuns++;
    final record = score > _stats.rushBest;
    if (record) _stats.rushBest = score;
    notifyListeners();
    await _save();
    return record;
  }

  /// Rätsel aus eigenen Fehlern: Stellungen aus analysierten Partien gegen
  /// den Computer, in denen du einen Fehler oder Patzer gespielt hast.
  List<Puzzle> ownMistakes({int limit = 60}) {
    final out = <Puzzle>[];
    for (final record in AppData.instance.history) {
      if (record.settings.mode != GameMode.computer) continue;
      final GameAnalysis? a =
          AnalysisService.instance.analysisOfRecord(record);
      if (a == null) continue;
      for (final m in a.moves) {
        if (m.mover != record.settings.humanColor) continue;
        if (m.moveClass != MoveClass.mistake &&
            m.moveClass != MoveClass.miss &&
            m.moveClass != MoveClass.blunder) {
          continue;
        }
        final best = m.best;
        if (best == null) continue;
        final pos = a.game.positions[m.ply];
        out.add(Puzzle(
          id: 'own-${record.id}-${m.ply}',
          fen: pos.toFen(),
          last: m.ply > 0 ? a.game.moves[m.ply - 1].move.uci : null,
          moves: [best.uci],
          rating: m.moveClass == MoveClass.blunder ? 1000 : 1300,
          themes: const [PuzzleTheme.own],
          chess960: record.settings.chess960,
          playedInGame: m.playedSan,
        ));
        if (out.length >= limit) return out;
      }
    }
    return out;
  }

  /// Alles zurücksetzen (Einstellungen → Zurücksetzen).
  Future<void> reset() async {
    _stats = PuzzleStats();
    notifyListeners();
    await _store.remove(keyStats);
  }
}

/// Schwierigkeitsstufen des Tagesrätsels.
enum DailyTier {
  simple(700, 'Einfach: Matt in 1 und einfache Schläge', 'Simple: mate in 1 and easy captures'),
  combination(1100, 'Kombinationen über 2–3 Züge', 'Combinations over 2–3 moves'),
  deep(1450, 'Längere Varianten vorausrechnen', 'Calculating longer lines'),
  master(1750, 'Meisterklasse: Opfer und lange Mattführungen', 'Master class: sacrifices and long mating attacks');

  const DailyTier(this.goal, this._de, this._en);
  final int goal;
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}
