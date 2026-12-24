/// Alle gespeicherten Daten der App: Profil, Partieverlauf, laufende Partie.
///
/// Wird beim Start einmal geladen ([load]) und danach bei jeder Änderung
/// sofort gespeichert. Oberflächen hören mit `ListenableBuilder` zu.
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../achievements/royal_achievements.dart';
import '../banner/banner_model.dart';
import '../rating/rating_book.dart';
import '../rating/royal_rank.dart';
import 'key_value_store.dart';
import 'lifetime_stats.dart';
import 'models.dart';
import 'rating.dart';

class AppData extends ChangeNotifier {
  AppData(this._store);

  /// Die Daten der laufenden App. In Tests austauschbar.
  static AppData instance = AppData(MemoryStore());

  static const keyProfile = 'chessverse.profile.v1';
  static const keyHistory = 'chessverse.history.v1';
  static const keyCurrent = 'chessverse.current.v1';
  static const keyRatings = 'chessverse.ratings.v1';
  static const keyLifetime = 'chessverse.lifetime.v1';
  static const keyAchievements = 'chessverse.achievements.v1';
  static const keyBanner = 'chessverse.banner.v1';

  /// So viele beendete Partien werden höchstens aufbewahrt.
  static const maxHistory = 500;

  /// Partien, die beim Aufräumen nie gelöscht werden (gemerkte Partien).
  static Set<String> Function() protectedGames = () => const {};

  final KeyValueStore _store;

  PlayerProfile _profile = PlayerProfile.create();
  List<GameRecord> _history = []; // neueste zuerst
  SavedGame? _current;
  RatingBook _ratings = RatingBook();
  LifetimeStats _lifetime = LifetimeStats();

  /// Dauerhafte Zähler (Partien, Siege, Spielzeit, Tage).
  LifetimeStats get lifetime => _lifetime;

  BannerConfig _banner = const BannerConfig();

  /// Gespeicherte Banner-Auswahl (roh, kann Gesperrtes enthalten).
  BannerConfig get banner => _banner;

  bool _owner = false;

  /// Besitzer-Konto: alle Erfolge, Kollektionen, Rahmen, Motive, Wappen und
  /// Editionen frei (vom Server bestätigt, siehe SQL 021).
  bool get owner => _owner;

  /// Besitzer an/aus. Beim Einschalten werden alle Royal Achievements
  /// dauerhaft freigeschaltet.
  Future<void> setOwner(bool value, {DateTime? now}) async {
    if (value == _owner) return;
    _owner = value;
    if (value) {
      final t = now ?? DateTime.now();
      final missing = [for (final a in kRoyalAchievements) if (!_unlocked.containsKey(a.id)) a];
      if (missing.isNotEmpty) {
        _unlocked = {..._unlocked, for (final a in missing) a.id: t};
        await _write(keyAchievements, {
          for (final e in _unlocked.entries) e.key: e.value.toUtc().toIso8601String(),
        });
      }
    }
    notifyListeners();
  }

  /// Stand für Banner-Freischaltungen.
  BannerProgress get bannerProgress => _owner
      ? BannerProgress(
          achievements: kRoyalAchievements.length,
          games: 1 << 20,
          wins: 1 << 20,
          bestStreak: 1 << 20,
          reachedRank: RoyalRank.values.last,
        )
      : BannerProgress.from(
    unlocked: _unlocked,
    lifetime: _lifetime,
    ratings: _ratings,
  );

  /// Banner, wie er gezeigt wird (nur Freigeschaltetes).
  ResolvedBanner get resolvedBanner =>
      _banner.resolve(bannerProgress, _unlocked.keys.toSet());

  Future<void> saveBanner(BannerConfig c) async {
    _banner = c;
    notifyListeners();
    await _write(keyBanner, c.toJson());
  }

  Map<String, DateTime> _unlocked = {};
  List<RoyalAchievement> _recent = const [];

  /// Freigeschaltete Royal Achievements (ID -> Zeitpunkt). Bleiben für immer.
  Map<String, DateTime> get unlocked => Map.unmodifiable(_unlocked);

  /// Bei der letzten Partie bzw. Aktualisierung neu freigeschaltet.
  List<RoyalAchievement> get recentlyUnlocked => _recent;

  /// Prüft alle Erfolge und speichert neue. Liefert die neuen.
  Future<List<RoyalAchievement>> checkAchievements({DateTime? now}) async {
    final fresh = newlyReached(_unlocked, _lifetime, _ratings);
    _recent = fresh;
    if (fresh.isEmpty) return fresh;
    final t = now ?? DateTime.now();
    _unlocked = {..._unlocked, for (final a in fresh) a.id: t};
    notifyListeners();
    await _write(keyAchievements, {
      for (final e in _unlocked.entries) e.key: e.value.toUtc().toIso8601String(),
    });
    return fresh;
  }
  bool _loaded = false;

  /// Glicko-Wertungen (Bullet, Blitz, Rapid, Computer) und Elo-Verlauf.
  RatingBook get ratings => _ratings;

  PlayerProfile get profile => _profile;
  List<GameRecord> get history => List.unmodifiable(_history);
  SavedGame? get currentGame => _current;
  bool get isLoaded => _loaded;

  /// Lädt alles. Beschädigte Einträge werden übersprungen statt abzustürzen.
  Future<void> load() async {
    try {
      final p = await _store.read(keyProfile);
      if (p != null) {
        _profile = PlayerProfile.fromJson(_map(jsonDecode(p)));
      } else {
        await _write(keyProfile, _profile.toJson());
      }
    } catch (e) {
      debugPrint('Profil nicht lesbar: $e');
    }
    try {
      final h = await _store.read(keyHistory);
      if (h != null) {
        _history = [
          for (final e in jsonDecode(h) as List)
            if (_tryRecord(e) case final r?) r,
        ];
      }
      if (_migratePoints()) {
        await _write(keyHistory, [for (final r in _history) r.toJson()]);
      }
    } catch (e) {
      debugPrint('Partieverlauf nicht lesbar: $e');
    }
    try {
      final r = await _store.read(keyRatings);
      if (r != null) {
        _ratings = RatingBook.fromJson(_map(jsonDecode(r)));
      } else {
        // Erster Start mit Glicko: alte Computer-Partien nachrechnen.
        _ratings = ratingsFromHistory(_history);
        await _write(keyRatings, _ratings.toJson());
      }
    } catch (e) {
      debugPrint('Wertungen nicht lesbar: $e');
    }
    try {
      final l = await _store.read(keyLifetime);
      if (l != null) {
        _lifetime = LifetimeStats.fromJson(_map(jsonDecode(l)));
      } else {
        _lifetime = LifetimeStats.fromHistory(_history);
        await _write(keyLifetime, _lifetime.toJson());
      }
    } catch (e) {
      debugPrint('Zähler nicht lesbar: $e');
    }
    try {
      final b = await _store.read(keyBanner);
      if (b != null) _banner = BannerConfig.fromJson(_map(jsonDecode(b)));
    } catch (e) {
      debugPrint('Banner nicht lesbar: $e');
    }
    try {
      final a = await _store.read(keyAchievements);
      if (a != null) {
        _unlocked = {
          for (final e in _map(jsonDecode(a)).entries)
            if (DateTime.tryParse('${e.value}') case final t?) e.key: t,
        };
      }
      // Erreichtes aus älteren Versionen gleich freischalten (ohne Hinweis).
      await checkAchievements();
      _recent = const [];
    } catch (e) {
      debugPrint('Erfolge nicht lesbar: $e');
    }
    try {
      final c = await _store.read(keyCurrent);
      if (c != null) _current = SavedGame.fromJson(_map(jsonDecode(c)));
    } catch (e) {
      debugPrint('Laufende Partie nicht lesbar: $e');
    }
    _loaded = true;
    notifyListeners();
  }

  static Map<String, Object?> _map(Object? o) =>
      (o as Map).cast<String, Object?>();

  static GameRecord? _tryRecord(Object? e) {
    try {
      return GameRecord.fromJson(_map(e));
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String key, Object json) async {
    try {
      await _store.write(key, jsonEncode(json));
    } catch (e) {
      debugPrint('Speichern fehlgeschlagen ($key): $e');
    }
  }

  // ── Profil ────────────────────────────────────────────────────────────

  Future<void> updateProfile({String? name, int? avatarColor}) async {
    final cleaned = name?.trim();
    _profile = _profile.copyWith(
      name: cleaned == null || cleaned.isEmpty ? null : cleaned,
      avatarColor: avatarColor,
    );
    notifyListeners();
    await _write(keyProfile, _profile.toJson());
  }

  /// ChessRegent-Wertung (startet bei 0, siehe rating.dart).
  int get points => _pointsAfter(null);

  /// Wertung nach der Partie [id] (oder insgesamt bei null).
  int pointsAfter(String id) => _pointsAfter(id);

  int _pointsAfter(String? id) {
    var p = kStartPoints;
    for (final r in _history.reversed) {
      final c = r.pointsChange;
      if (c != null) p = max(0, p + c);
      if (r.id == id) break;
    }
    return p;
  }

  /// Verlauf der Wertung (älteste zuerst), nur Partien gegen den Computer.
  List<int> pointsTimeline() {
    final out = <int>[];
    var p = kStartPoints;
    for (final r in _history.reversed) {
      final c = r.pointsChange;
      if (c == null) continue;
      p = max(0, p + c);
      out.add(p);
    }
    return out;
  }

  /// Bonus für starke Züge nachtragen (nach der Analyse).
  Future<void> setBonus(String id, int bonus) async {
    final i = _history.indexWhere((r) => r.id == id);
    if (i < 0 || _history[i].pointsDelta == null) return;
    if (_history[i].bonus == bonus) return;
    _history = [..._history]..[i] = _history[i].withPoints(bonus: bonus);
    notifyListeners();
    await _write(keyHistory, [for (final r in _history) r.toJson()]);
  }

  /// Ältere Partien (vor Version 0.13.0) haben noch keine ChessRegent-
  /// Wertung: nachrechnen, von der ältesten zur neuesten.
  bool _migratePoints() {
    var changed = false;
    var p = kStartPoints;
    final list = [..._history];
    for (var i = list.length - 1; i >= 0; i--) {
      var r = list[i];
      final score = r.playerScore;
      if (r.pointsDelta == null &&
          score != null &&
          r.settings.computerLevel != null) {
        r = r.withPoints(
          pointsDelta: pointsFor(
            points: p,
            elo: r.ratingBefore ?? kStartRating,
            level: r.settings.computerLevel!,
            score: score,
          ),
        );
        list[i] = r;
        changed = true;
      }
      final c = r.pointsChange;
      if (c != null) p = max(0, p + c);
    }
    if (changed) _history = list;
    return changed;
  }

  /// Geschätzte Spielstärke (Elo-ähnlich, gegen den Computer). Intern.
  /// Computer-Elo (Glicko). Ersetzt seit 0.63 die alte Schätzung.
  int get rating => _ratings[RatingCategory.computer].rating;

  /// Hauptwertung fürs Profil: höchste bestätigte Online-Wertung, sonst
  /// die Computer-Wertung.
  (RatingCategory, CategoryRating) get mainRating {
    final best = _ratings.bestConfirmedOnline();
    final c = best?.$1 ?? RatingCategory.computer;
    return (c, _ratings[c]);
  }

  int get xp => _history.isEmpty ? 0 : _history.first.xpAfter;
  int get level => levelForXp(xp);

  /// Tage in Folge mit mindestens einer beendeten Partie (bis heute oder
  /// gestern; wer heute noch nicht gespielt hat, verliert die Serie nicht).
  int streakDays({DateTime? now}) => _lifetime.currentStreak(now);

  /// Längste Serie (Tage in Folge mit mindestens einer gültigen Partie).
  int get bestStreakDays => _lifetime.bestStreak;

  // ── Laufende Partie ───────────────────────────────────────────────────

  Future<void> saveCurrent(SavedGame game) async {
    _current = game;
    notifyListeners();
    await _write(keyCurrent, game.toJson());
  }

  Future<void> clearCurrent({String? id}) async {
    if (_current == null) return;
    if (id != null && _current!.id != id) return;
    _current = null;
    notifyListeners();
    try {
      await _store.remove(keyCurrent);
    } catch (e) {
      debugPrint('Löschen fehlgeschlagen: $e');
    }
  }

  // ── Partieverlauf ─────────────────────────────────────────────────────

  /// Glicko-Wertungen aus dem Partieverlauf neu aufbauen (älteste zuerst).
  /// Nur Computer-Partien; Online-Werte kommen vom Server.
  static RatingBook ratingsFromHistory(List<GameRecord> history) {
    final book = RatingBook();
    for (final r in history.reversed) {
      _rateComputer(book, r);
    }
    return book;
  }

  static RatingEntry? _rateComputer(RatingBook book, GameRecord r) {
    final level = r.settings.computerLevel;
    final score = r.playerScore;
    if (level == null || score == null || !r.settings.rated) return null;
    if (r.mode != GameMode.computer) return null;
    return book.rate(
      gameId: r.id,
      category: RatingCategory.computer,
      date: r.endedAt,
      opponent: computerOpponent(level),
      opponentName: tx('Computer Stufe $level', 'Computer level $level'),
      score: score,
    );
  }

  /// Online-Wertungen vom Server übernehmen und speichern.
  Future<void> saveRatings() async {
    notifyListeners();
    await _write(keyRatings, _ratings.toJson());
    await checkAchievements();
  }

  /// Trägt eine beendete Partie ein und berechnet Spielstärke und XP.
  /// Gibt es schon einen Eintrag mit derselben [id] (Partie nach
  /// „Zurück“ neu beendet), wird er ersetzt statt doppelt gezählt.
  Future<GameRecord> recordFinished({
    required String id,
    required GameSettings settings,
    required String startFen,
    required List<String> moves,
    required String pgn,
    required String result,
    required String reason,
    required DateTime startedAt,
    DateTime? endedAt,
    int? playMs,
  }) async {
    final old = _history.where((r) => r.id != id).toList();
    final previous = old.isEmpty ? null : old.first;
    final ratingBefore = previous?.ratingAfter ?? kStartRating;
    final xpBefore = previous?.xpAfter ?? 0;

    final draft = GameRecord(
      id: id,
      settings: settings,
      startFen: startFen,
      moves: moves,
      pgn: pgn,
      result: result,
      reason: reason,
      startedAt: startedAt,
      endedAt: endedAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      ratingAfter: ratingBefore,
      xpAfter: xpBefore,
    );
    final score = draft.playerScore;
    var ratingAfter = ratingBefore;
    int? recordedBefore;
    int? pointsDelta;
    if (score != null && settings.computerLevel != null) {
      recordedBefore = ratingBefore;
      final pointsBefore = old.isEmpty ? kStartPoints : _pointsAfter(previous!.id);
      pointsDelta = pointsFor(
        points: pointsBefore,
        elo: ratingBefore,
        level: settings.computerLevel!,
        score: score,
      );
      ratingAfter = nextRating(
        ratingBefore,
        kComputerRating[settings.computerLevel!] ?? kStartRating,
        score,
      );
    }
    final record = GameRecord(
      id: id,
      settings: settings,
      startFen: startFen,
      moves: moves,
      pgn: pgn,
      result: result,
      reason: reason,
      startedAt: startedAt,
      endedAt: draft.endedAt,
      updatedAt: draft.updatedAt,
      ratingBefore: recordedBefore,
      ratingAfter: ratingAfter,
      xpAfter: xpBefore + xpFor(score ?? 0.5),
      pointsDelta: pointsDelta,
      playMs: playMs,
    );
    _history = [record, ...old];
    if (_history.length > maxHistory) {
      final keep = protectedGames();
      _history = [
        for (final (i, r) in _history.indexed)
          if (i < maxHistory || keep.contains(r.id)) r,
      ];
    }
    final rated = _rateComputer(_ratings, record) != null;
    final counted = _lifetime.add(record);
    notifyListeners();
    await _write(keyHistory, [for (final r in _history) r.toJson()]);
    if (rated) await _write(keyRatings, _ratings.toJson());
    if (counted) await _write(keyLifetime, _lifetime.toJson());
    await checkAchievements();
    return record;
  }

  /// Statistik je Spielmodus.
  GameStats statsFor(GameMode mode) {
    final s = GameStats();
    for (final r in _history) {
      if (r.mode != mode) continue;
      s.games++;
      if (mode != GameMode.local) {
        switch (r.playerScore) {
          case 1:
            s.wins++;
          case 0.5:
            s.draws++;
          default:
            s.losses++;
        }
      } else {
        switch (r.result) {
          case '1-0':
            s.wins++; // Weiß gewinnt
          case '0-1':
            s.losses++; // Schwarz gewinnt
          default:
            s.draws++;
        }
      }
    }
    return s;
  }

  /// Alles löschen (Profil bleibt, Name bleibt). Für „Statistik zurücksetzen“.
  Future<void> clearHistory() async {
    _history = [];
    notifyListeners();
    try {
      await _store.remove(keyHistory);
    } catch (e) {
      debugPrint('Löschen fehlgeschlagen: $e');
    }
  }
}

/// Zähler für Siege/Remis/Niederlagen. Bei lokalen Partien bedeuten
/// wins = Weiß gewinnt, losses = Schwarz gewinnt.
class GameStats {
  int games = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;

  /// Punkte-Quote in Prozent (Sieg 1, Remis ½).
  int get scorePercent =>
      games == 0 ? 0 : ((wins + draws / 2) * 100 / games).round();
}
