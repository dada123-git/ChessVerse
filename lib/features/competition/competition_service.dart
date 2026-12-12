import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../career/career_content.dart';
import '../storage/app_data.dart';
import '../storage/key_value_store.dart';
import '../tournament/tournament_core.dart';

/// Stärke des Teilnehmerfelds relativ zu deiner Spielstärke.
enum FieldStrength {
  easier('Leichter', 'Easier', -250),
  equal('Gleich stark', 'Equal', 0),
  harder('Stärker', 'Stronger', 250);

  const FieldStrength(this._de, this._en, this.offset);
  final String _de;
  final String _en;
  final int offset;
  String get label => tx(_de, _en);
}

class CompetitionResult {
  const CompetitionResult(this.name, this.format, this.place, this.field, this.points, this.date,
      {this.bestStreak = 0});
  final String name;
  final TournamentFormat format;
  final int place;
  final int field;
  final double points;
  final DateTime date;
  final int bestStreak;

  Map<String, Object?> toJson() => {
        'n': name,
        'f': format.name,
        'p': place,
        'fs': field,
        'pt': points,
        'd': date.toIso8601String(),
        'bs': bestStreak,
      };

  static CompetitionResult fromJson(Map<String, Object?> j) => CompetitionResult(
        j['n'] as String,
        TournamentFormat.values.firstWhere((f) => f.name == j['f'], orElse: () => TournamentFormat.swiss),
        (j['p'] as num).toInt(),
        (j['fs'] as num).toInt(),
        (j['pt'] as num).toDouble(),
        DateTime.tryParse(j['d'] as String? ?? '') ?? DateTime(2026),
        bestStreak: (j['bs'] as num?)?.toInt() ?? 0,
      );
}

/// Wettkampfzentrum (offline): freie Turniere gegen Computerspieler.
/// Speicher: `chessverse.competition.v1`.
class CompetitionService extends ChangeNotifier {
  CompetitionService(this._store, {Random? random}) : _random = random ?? Random();

  static CompetitionService instance = CompetitionService(MemoryStore());
  static const keyCompetition = 'chessverse.competition.v1';

  final KeyValueStore _store;
  final Random _random;
  Tournament? active;
  final List<CompetitionResult> results = [];

  Future<void> load() async {
    try {
      final raw = await _store.read(keyCompetition);
      if (raw != null) {
        final j = (jsonDecode(raw) as Map).cast<String, Object?>();
        final a = j['active'];
        active = a == null ? null : Tournament.fromJson((a as Map).cast<String, Object?>());
        results.addAll([
          for (final r in j['results'] as List? ?? const [])
            CompetitionResult.fromJson((r as Map).cast<String, Object?>())
        ]);
      }
    } catch (e) {
      debugPrint('Wettkampf-Daten nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      await _store.write(keyCompetition, jsonEncode({
        'active': active?.toJson(),
        'results': [for (final r in results) r.toJson()],
      }));
    } catch (e) {
      debugPrint('Wettkampf-Daten nicht gespeichert: $e');
    }
  }

  static String defaultName(TournamentFormat f) => switch (f) {
        TournamentFormat.swiss => tx('Schweizer Open', 'Swiss Open'),
        TournamentFormat.roundRobin => tx('Rundenturnier', 'Round Robin'),
        TournamentFormat.arena => tx('Blitz-Arena', 'Blitz Arena'),
      };

  /// Neues Turnier. [players] inklusive dir, [rounds] (Rundenturnier: automatisch).
  Future<Tournament> start({
    required TournamentFormat format,
    required int players,
    required int rounds,
    required FieldStrength strength,
    int? myRating,
  }) async {
    final me = myRating ?? AppData.instance.rating;
    final center = me + strength.offset;
    final pool = [...npcPlayers]
      ..sort((a, b) => (a.rating - center).abs().compareTo((b.rating - center).abs()));
    final chosen = pool.take(players - 1 + 3).toList()..shuffle(_random);
    final t = Tournament.create(
      id: 'c${DateTime.now().microsecondsSinceEpoch}',
      name: defaultName(format),
      format: format,
      entrants: [
        Entrant(Entrant.meId, AppData.instance.profile.displayName, me),
        for (final n in chosen.take(players - 1)) Entrant(n.id, n.name, n.rating, country: n.country),
      ],
      rounds: rounds,
      seed: _random.nextInt(1 << 30),
    );
    active = t;
    await _save();
    return t;
  }

  Future<void> recordGame(double score) async {
    final t = active;
    if (t == null) return;
    t.recordMyResult(score);
    if (t.isFinished) _finish();
    await _save();
  }

  Future<void> withdraw() async {
    final t = active;
    if (t == null) return;
    t.forfeitRest();
    _finish();
    await _save();
  }

  void _finish() {
    final t = active!;
    var streak = 0, best = 0;
    for (final r in t.rounds) {
      for (final p in r) {
        final s = p.scoreOf(Entrant.meId);
        if (s == null) continue;
        streak = s == 1 ? streak + 1 : 0;
        best = max(best, streak);
      }
    }
    results.insert(
        0,
        CompetitionResult(t.name, t.format, t.myPlace, t.entrants.length, t.pointsOf(Entrant.meId),
            DateTime.now(),
            bestStreak: t.format == TournamentFormat.arena ? best : 0));
    if (results.length > 100) results.removeLast();
    active = null;
  }

  /// Beste Siegesserie in einer Arena.
  int get bestArenaStreak => results.fold(0, (a, r) => max(a, r.bestStreak));

  /// Lokale Bestenliste: beste Platzierungen zuerst.
  List<CompetitionResult> leaderboard() => [...results]..sort((a, b) {
        final c = a.place.compareTo(b.place);
        if (c != 0) return c;
        final f = b.field.compareTo(a.field);
        return f != 0 ? f : b.points.compareTo(a.points);
      });
}
