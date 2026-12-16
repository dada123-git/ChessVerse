/// Dauerhafte Zähler über alle Partien (bleiben, auch wenn der
/// Partieverlauf nach 500 Partien alte Einträge löscht).
///
/// Entscheidungen (0.64):
/// - Gültig ist eine Partie mit mindestens einem Zug je Seite.
/// - „Partien“ und „Siege“ zählen Computer- und Online-Partien.
///   Partien zu zweit am Gerät zählen getrennt ([localGames]).
/// - Spielzeit und Tages-Serie zählen alle gültigen Partien, auch zu zweit.
///   Zeit im Menü zählt nicht, nur aktive Zeit am Brett (ohne Pause).
/// - Jede Partie zählt nur einmal (Partie-ID).
library;

import 'models.dart';

class LifetimeStats {
  LifetimeStats({
    this.games = 0,
    this.wins = 0,
    this.localGames = 0,
    this.playMs = 0,
    Set<int>? days,
    this.onlineWinStreak = 0,
    this.bestOnlineWinStreak = 0,
    List<String>? counted,
  }) : days = days ?? <int>{},
       _counted = counted ?? <String>[];

  /// So viele Partie-IDs werden zum Schutz vor Doppelzählung gemerkt.
  static const maxIds = 3000;

  int games;
  int wins;
  int localGames;
  int playMs;

  /// Tage (JJJJMMTT, Ortszeit) mit mindestens einer gültigen Partie.
  final Set<int> days;

  /// Gewertete Online-Siege in Folge (aktuell und bester Wert).
  int onlineWinStreak;
  int bestOnlineWinStreak;

  final List<String> _counted;
  late final Set<String> _countedSet = _counted.toSet();

  bool isCounted(String id) => _countedSet.contains(id);

  static int dayKey(DateTime t) {
    final l = t.toLocal();
    return l.year * 10000 + l.month * 100 + l.day;
  }

  static DateTime _fromKey(int k) => DateTime(k ~/ 10000, k ~/ 100 % 100, k % 100);

  /// Partie zählen. Liefert false, wenn sie ungültig ist oder schon zählte.
  bool add(GameRecord r) {
    if (!r.isValid || isCounted(r.id)) return false;
    _counted.add(r.id);
    _countedSet.add(r.id);
    if (_counted.length > maxIds) {
      _countedSet.remove(_counted.removeAt(0));
    }
    playMs += r.playTimeMs;
    days.add(dayKey(r.endedAt));
    if (r.mode == GameMode.local) {
      localGames++;
      return true;
    }
    games++;
    if (r.isWin) wins++;
    if (r.mode == GameMode.online && r.settings.rated) {
      if (r.isWin) {
        onlineWinStreak++;
        if (onlineWinStreak > bestOnlineWinStreak) {
          bestOnlineWinStreak = onlineWinStreak;
        }
      } else {
        onlineWinStreak = 0;
      }
    }
    return true;
  }

  /// Tage in Folge bis heute (oder bis gestern, wenn heute noch keine
  /// Partie war).
  int currentStreak([DateTime? now]) {
    var d = DateTime.now();
    if (now != null) d = now;
    var day = DateTime(d.year, d.month, d.day);
    if (!days.contains(dayKey(day))) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var n = 0;
    while (days.contains(dayKey(day))) {
      n++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return n;
  }

  /// Längste Serie aufeinanderfolgender Tage überhaupt.
  int get bestStreak {
    if (days.isEmpty) return 0;
    final sorted = days.toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      final prev = _fromKey(sorted[i - 1]);
      final next = DateTime(prev.year, prev.month, prev.day + 1);
      if (dayKey(next) == sorted[i]) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  Duration get playTime => Duration(milliseconds: playMs);

  Map<String, Object?> toJson() => {
    'v': 1,
    'games': games,
    'wins': wins,
    'local': localGames,
    'playMs': playMs,
    'days': days.toList()..sort(),
    'ows': onlineWinStreak,
    'bows': bestOnlineWinStreak,
    'ids': _counted,
  };

  factory LifetimeStats.fromJson(Map<String, Object?> j) => LifetimeStats(
    games: j['games'] as int? ?? 0,
    wins: j['wins'] as int? ?? 0,
    localGames: j['local'] as int? ?? 0,
    playMs: j['playMs'] as int? ?? 0,
    days: {for (final d in j['days'] as List? ?? const []) d as int},
    onlineWinStreak: j['ows'] as int? ?? 0,
    bestOnlineWinStreak: j['bows'] as int? ?? 0,
    counted: [for (final i in j['ids'] as List? ?? const []) i as String],
  );

  /// Aus dem Partieverlauf aufbauen (älteste zuerst), beim ersten Start.
  factory LifetimeStats.fromHistory(List<GameRecord> newestFirst) {
    final s = LifetimeStats();
    for (final r in newestFirst.reversed) {
      s.add(r);
    }
    return s;
  }
}
