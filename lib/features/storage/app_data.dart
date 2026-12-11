/// Alle gespeicherten Daten der App: Profil, Partieverlauf, laufende Partie.
///
/// Wird beim Start einmal geladen ([load]) und danach bei jeder Änderung
/// sofort gespeichert. Oberflächen hören mit `ListenableBuilder` zu.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'key_value_store.dart';
import 'models.dart';
import 'rating.dart';

class AppData extends ChangeNotifier {
  AppData(this._store);

  /// Die Daten der laufenden App. In Tests austauschbar.
  static AppData instance = AppData(MemoryStore());

  static const keyProfile = 'chessverse.profile.v1';
  static const keyHistory = 'chessverse.history.v1';
  static const keyCurrent = 'chessverse.current.v1';

  /// So viele beendete Partien werden höchstens aufbewahrt.
  static const maxHistory = 500;

  final KeyValueStore _store;

  PlayerProfile _profile = PlayerProfile.create();
  List<GameRecord> _history = []; // neueste zuerst
  SavedGame? _current;
  bool _loaded = false;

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
    } catch (e) {
      debugPrint('Partieverlauf nicht lesbar: $e');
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

  /// Aktuelle Spielstärke (Elo-ähnlich, gegen den Computer).
  int get rating =>
      _history.isEmpty ? kStartRating : _history.first.ratingAfter;

  int get xp => _history.isEmpty ? 0 : _history.first.xpAfter;
  int get level => levelForXp(xp);

  /// Tage in Folge mit mindestens einer beendeten Partie (bis heute oder
  /// gestern; wer heute noch nicht gespielt hat, verliert die Serie nicht).
  int streakDays({DateTime? now}) {
    if (_history.isEmpty) return 0;
    DateTime day(DateTime t) {
      final l = t.toLocal();
      return DateTime(l.year, l.month, l.day);
    }

    final days = {for (final r in _history) day(r.endedAt)};
    var d = day(now ?? DateTime.now());
    if (!days.contains(d)) d = DateTime(d.year, d.month, d.day - 1);
    var streak = 0;
    while (days.contains(d)) {
      streak++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return streak;
  }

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
    if (score != null && settings.computerLevel != null) {
      recordedBefore = ratingBefore;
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
    );
    _history = [record, ...old];
    if (_history.length > maxHistory) {
      _history = _history.sublist(0, maxHistory);
    }
    notifyListeners();
    await _write(keyHistory, [for (final r in _history) r.toJson()]);
    return record;
  }

  /// Statistik je Spielmodus.
  GameStats statsFor(GameMode mode) {
    final s = GameStats();
    for (final r in _history) {
      if (r.mode != mode) continue;
      s.games++;
      if (mode == GameMode.computer) {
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
