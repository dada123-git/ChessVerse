/// Alle Glicko-Wertungen des Spielers: Bullet, Blitz, Rapid und Computer.
///
/// - Jede Kategorie ist unabhängig und startet bei 1200 ± 350.
/// - Computer-Partien rechnet die App selbst (gegen die festen Werte der
///   Stufen, siehe [computerOpponent]).
/// - Bullet/Blitz/Rapid sind Online-Wertungen. Sie rechnet der Server
///   (supabase/016_glicko.sql); die App übernimmt nur dessen Werte.
/// - Jede Partie wird höchstens einmal gewertet (Partie-ID, [rate]).
library;

import 'dart:math';

import '../../core/l10n/strings.dart';
import '../storage/rating.dart';
import 'glicko.dart';

/// Wertungskategorie.
enum RatingCategory {
  bullet('Bullet', 'Bullet'),
  blitz('Blitz', 'Blitz'),
  rapid('Rapid', 'Rapid'),
  computer('Computer', 'Computer');

  const RatingCategory(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);

  bool get isOnline => this != computer;

  static const online = [bullet, blitz, rapid];

  /// Kategorie einer Online-Partie nach Bedenkzeit (wie Chess.com):
  /// geschätzte Dauer = Grundzeit + 40 × Inkrement. Unter 3 Minuten Bullet,
  /// unter 10 Minuten Blitz, sonst Rapid. Fernschach zählt als Rapid.
  static RatingCategory forTime(int baseSeconds, int incrementSeconds) {
    final est = baseSeconds + 40 * incrementSeconds;
    if (est < 180) return bullet;
    if (est < 600) return blitz;
    return rapid;
  }
}

/// Feste Wertung einer Computer-Stufe (kleine, feste Unsicherheit).
GlickoValue computerOpponent(int level) =>
    GlickoValue((kComputerRating[level] ?? 1200).toDouble(), 60);

/// Stand einer Kategorie.
class CategoryRating {
  CategoryRating({
    this.value = GlickoValue.start,
    this.games = 0,
    this.wins = 0,
    this.draws = 0,
    this.losses = 0,
    this.peak,
    this.last,
  });

  GlickoValue value;
  int games;
  int wins;
  int draws;
  int losses;

  /// Persönlicher Rekord (höchste bestätigte Wertung), null = noch keiner.
  int? peak;

  /// Zeitpunkt der letzten gewerteten Partie.
  DateTime? last;

  int get rating => value.rounded;

  /// Wertung mit der Unsicherheit von heute (Inaktivität eingerechnet).
  GlickoValue current([DateTime? now]) {
    final l = last;
    if (l == null) return value;
    final days = (now ?? DateTime.now()).difference(l).inMinutes / 1440.0;
    return value.afterInactivity(days);
  }

  /// Vorläufig: weniger als 10 Partien oder Unsicherheit über 150.
  bool provisional([DateTime? now]) =>
      games < kProvisionalGames || current(now).rd > kProvisionalRd;

  Map<String, Object?> toJson() => {
    'r': value.rating,
    'rd': value.rd,
    'g': games,
    'w': wins,
    'd': draws,
    'l': losses,
    if (peak != null) 'peak': peak,
    if (last != null) 'last': last!.toUtc().toIso8601String(),
  };

  factory CategoryRating.fromJson(Map<String, Object?> j) => CategoryRating(
    value: GlickoValue(
      (j['r'] as num?)?.toDouble() ?? kGlickoStart,
      (j['rd'] as num?)?.toDouble() ?? kGlickoStartRd,
    ),
    games: j['g'] as int? ?? 0,
    wins: j['w'] as int? ?? 0,
    draws: j['d'] as int? ?? 0,
    losses: j['l'] as int? ?? 0,
    peak: j['peak'] as int?,
    last: j['last'] is String ? DateTime.tryParse(j['last'] as String) : null,
  );
}

/// Eine gewertete Partie im Elo-Verlauf.
class RatingEntry {
  const RatingEntry({
    required this.gameId,
    required this.category,
    required this.date,
    required this.before,
    required this.after,
    required this.rd,
    required this.opponent,
    required this.score,
    this.opponentRating,
    this.provisional = false,
  });

  final String gameId;
  final RatingCategory category;
  final DateTime date;
  final int before;
  final int after;

  /// Unsicherheit nach der Partie.
  final double rd;
  final String opponent;
  final int? opponentRating;

  /// 1 Sieg, 0.5 Remis, 0 Niederlage.
  final double score;

  /// Nach dieser Partie noch vorläufig.
  final bool provisional;

  int get change => after - before;

  Map<String, Object?> toJson() => {
    'id': gameId,
    'c': category.name,
    'date': date.toUtc().toIso8601String(),
    'b': before,
    'a': after,
    'rd': (rd * 10).round() / 10,
    'o': opponent,
    if (opponentRating != null) 'or': opponentRating,
    's': score,
    if (provisional) 'p': true,
  };

  static RatingEntry? tryJson(Object? o) {
    try {
      final j = (o as Map).cast<String, Object?>();
      return RatingEntry(
        gameId: j['id'] as String,
        category: RatingCategory.values.byName(j['c'] as String),
        date: DateTime.parse(j['date'] as String),
        before: j['b'] as int,
        after: j['a'] as int,
        rd: (j['rd'] as num).toDouble(),
        opponent: j['o'] as String? ?? '',
        opponentRating: j['or'] as int?,
        score: (j['s'] as num).toDouble(),
        provisional: j['p'] == true,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Sammlung aller Wertungen und des Verlaufs.
class RatingBook {
  RatingBook({Map<RatingCategory, CategoryRating>? states, List<RatingEntry>? entries})
    : _states = {
        for (final c in RatingCategory.values) c: states?[c] ?? CategoryRating(),
      },
      _entries = entries ?? [];

  /// So viele Verlaufseinträge werden höchstens aufbewahrt (alle Kategorien).
  static const maxEntries = 3000;

  final Map<RatingCategory, CategoryRating> _states;
  final List<RatingEntry> _entries; // älteste zuerst

  CategoryRating operator [](RatingCategory c) => _states[c]!;
  List<RatingEntry> get entries => List.unmodifiable(_entries);

  List<RatingEntry> entriesFor(RatingCategory c) =>
      [for (final e in _entries) if (e.category == c) e];

  RatingEntry? entryFor(String gameId) {
    for (final e in _entries.reversed) {
      if (e.gameId == gameId) return e;
    }
    return null;
  }

  bool isRated(String gameId) => entryFor(gameId) != null;

  /// Wertet eine Partie (nur Computer; online rechnet der Server).
  /// Wurde [gameId] schon gewertet, bleibt alles, wie es ist, und der
  /// bestehende Eintrag kommt zurück (Schutz vor doppelter Wertung).
  RatingEntry rate({
    required String gameId,
    required RatingCategory category,
    required DateTime date,
    required GlickoValue opponent,
    required String opponentName,
    required double score,
  }) {
    final existing = entryFor(gameId);
    if (existing != null) return existing;
    final s = _states[category]!;
    final before = s.current(date);
    final after = glickoUpdate(before, opponent, score);
    s.value = after;
    s.games++;
    if (score == 1) {
      s.wins++;
    } else if (score == 0.5) {
      s.draws++;
    } else {
      s.losses++;
    }
    s.last = date;
    final provisional = s.provisional(date);
    if (!provisional && (s.peak == null || after.rounded > s.peak!)) {
      s.peak = after.rounded;
    }
    final entry = RatingEntry(
      gameId: gameId,
      category: category,
      date: date,
      before: before.rounded,
      after: after.rounded,
      rd: after.rd,
      opponent: opponentName,
      opponentRating: opponent.rounded,
      score: score,
      provisional: provisional,
    );
    _add(entry);
    return entry;
  }

  /// Online-Wertung vom Server übernehmen.
  void setOnline(
    RatingCategory category, {
    required double rating,
    required double rd,
    required int games,
    int? peak,
    DateTime? last,
  }) {
    final s = _states[category]!;
    s.value = GlickoValue(rating, rd);
    s.games = games;
    s.last = last;
    if (peak != null) s.peak = max(peak, s.peak ?? 0);
  }

  /// Online-Partie in den Verlauf übernehmen (Werte vom Server).
  /// Liefert false, wenn sie schon drin war.
  bool addOnlineEntry(RatingEntry e) {
    if (isRated(e.gameId)) return false;
    final s = _states[e.category]!;
    if (e.score == 1) {
      s.wins++;
    } else if (e.score == 0.5) {
      s.draws++;
    } else {
      s.losses++;
    }
    if (!e.provisional && (s.peak == null || e.after > s.peak!)) {
      s.peak = e.after;
    }
    _add(e);
    return true;
  }

  void _add(RatingEntry e) {
    // Nach Datum einsortieren (Online-Partien kommen evtl. später an).
    var i = _entries.length;
    while (i > 0 && _entries[i - 1].date.isAfter(e.date)) {
      i--;
    }
    _entries.insert(i, e);
    if (_entries.length > maxEntries) _entries.removeAt(0);
  }

  /// Höchste bestätigte aktuelle Online-Wertung (für Rang und Profil).
  (RatingCategory, int)? bestConfirmedOnline([DateTime? now]) {
    (RatingCategory, int)? best;
    for (final c in RatingCategory.online) {
      final s = _states[c]!;
      if (s.provisional(now)) continue;
      if (best == null || s.rating > best.$2) best = (c, s.rating);
    }
    return best;
  }

  /// Eine Zahl für Startseite und Banner: die höchste bestätigte
  /// Online-Wertung, sonst die der meistgespielten Bedenkzeit.
  /// null = noch keine gewertete Online-Partie.
  RatingCategory? headlineOnline([DateTime? now]) {
    final best = bestConfirmedOnline(now);
    if (best != null) return best.$1;
    RatingCategory? most;
    for (final c in RatingCategory.online) {
      final n = _states[c]!.games;
      if (n > 0 && (most == null || n > _states[most]!.games)) most = c;
    }
    return most;
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'states': {for (final e in _states.entries) e.key.name: e.value.toJson()},
    'entries': [for (final e in _entries) e.toJson()],
  };

  factory RatingBook.fromJson(Map<String, Object?> j) {
    final states = <RatingCategory, CategoryRating>{};
    final raw = j['states'];
    if (raw is Map) {
      for (final c in RatingCategory.values) {
        final v = raw[c.name];
        if (v is Map) states[c] = CategoryRating.fromJson(v.cast());
      }
    }
    return RatingBook(
      states: states,
      entries: [
        if (j['entries'] case final List list)
          for (final e in list)
            if (RatingEntry.tryJson(e) case final r?) r,
      ],
    );
  }
}
