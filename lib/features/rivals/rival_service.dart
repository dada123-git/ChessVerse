/// Rivalen & Revanche-Briefe (ab Alpha 0.87).
///
/// Hat ein Computergegner gewonnen, schickt er einen versiegelten
/// „Königsbrief“ und fordert Revanche. Gewinnt man danach gegen dieselbe
/// Stufe, gilt die Revanche als gelungen. Alles wird aus dem Partieverlauf
/// berechnet; gespeichert wird nur, welche Briefe geöffnet oder abgelegt
/// wurden.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../storage/key_value_store.dart';
import '../storage/models.dart';

/// Ein Brief eines Gegners, der die letzte Partie gewonnen hat.
class RivalLetter {
  const RivalLetter({required this.loss, required this.opened, required this.lossesInRow});

  /// Die verlorene Partie, auf die sich der Brief bezieht.
  final GameRecord loss;

  /// Schon geöffnet (Siegel gebrochen)?
  final bool opened;

  /// So oft in Folge gegen diese Stufe verloren (mindestens 1).
  final int lossesInRow;

  String get id => loss.id;
  int get level => loss.settings.computerLevel ?? 1;
}

/// Eine gelungene Revanche: Niederlage und der spätere Sieg.
class Revenge {
  const Revenge(this.loss, this.win);
  final GameRecord loss;
  final GameRecord win;
  int get level => win.settings.computerLevel ?? 1;
}

/// Zählt als Rivalen-Partie: gegen den Computer, kein Trainer, mindestens
/// ein Zug je Seite.
bool isRivalGame(GameRecord r) =>
    r.mode == GameMode.computer &&
    r.settings.coach == null &&
    r.settings.coachElo == null &&
    r.settings.computerLevel != null &&
    !r.settings.antichess &&
    r.isValid;

/// Ergebnis der Auswertung des Verlaufs.
class RivalState {
  const RivalState({required this.letters, required this.revenges});

  /// Offene Briefe, neueste zuerst.
  final List<RivalLetter> letters;

  /// Gelungene Revanchen, neueste zuerst.
  final List<Revenge> revenges;

  int get unread => letters.where((l) => !l.opened).length;
}

class RivalService extends ChangeNotifier {
  RivalService(this._store);

  static RivalService instance = RivalService(MemoryStore());

  static const keyRivals = 'chessverse.rivals.v1';

  /// Briefe zu älteren Niederlagen verfallen.
  static const letterDays = 21;

  /// Höchstens so viele offene Briefe gleichzeitig.
  static const maxLetters = 3;

  final KeyValueStore _store;
  final Set<String> _opened = {};
  final Set<String> _dismissed = {};

  Future<void> load() async {
    try {
      final raw = await _store.read(keyRivals);
      if (raw == null) return;
      final m = (jsonDecode(raw) as Map).cast<String, Object?>();
      _opened.addAll(((m['opened'] as List?) ?? const []).cast<String>());
      _dismissed.addAll(((m['dismissed'] as List?) ?? const []).cast<String>());
    } catch (e) {
      debugPrint('Rivalen nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      await _store.write(
        keyRivals,
        jsonEncode({'opened': _opened.toList(), 'dismissed': _dismissed.toList()}),
      );
    } catch (e) {
      debugPrint('Rivalen nicht gespeichert: $e');
    }
  }

  /// Siegel brechen (Brief gelesen).
  Future<void> open(String id) async {
    if (!_opened.add(id)) return;
    notifyListeners();
    await _save();
  }

  /// Brief ablegen („Später“ / ablehnen): erscheint nicht mehr.
  Future<void> dismiss(String id) async {
    if (!_dismissed.add(id)) return;
    _opened.add(id);
    notifyListeners();
    await _save();
  }

  /// Wertet den Verlauf aus ([history] wie in AppData: neueste zuerst).
  RivalState stateFor(List<GameRecord> history, {DateTime? now}) {
    final t = now ?? DateTime.now();
    final games = history.where(isRivalGame).toList().reversed; // älteste zuerst
    final lastLoss = <int, GameRecord>{};
    final streak = <int, int>{};
    final revenges = <Revenge>[];
    for (final g in games) {
      final lv = g.settings.computerLevel!;
      final s = g.playerScore;
      if (s == 0) {
        lastLoss[lv] = g;
        streak[lv] = (streak[lv] ?? 0) + 1;
      } else if (s == 1) {
        final l = lastLoss.remove(lv);
        if (l != null) revenges.add(Revenge(l, g));
        streak.remove(lv);
      }
      // Remis: Brief bleibt bestehen.
    }
    final letters = [
      for (final e in lastLoss.entries)
        if (!_dismissed.contains(e.value.id) &&
            t.difference(e.value.endedAt).inDays < letterDays)
          RivalLetter(
            loss: e.value,
            opened: _opened.contains(e.value.id),
            lossesInRow: streak[e.key] ?? 1,
          ),
    ]..sort((a, b) => b.loss.endedAt.compareTo(a.loss.endedAt));
    return RivalState(
      letters: letters.take(maxLetters).toList(),
      revenges: revenges.reversed.toList(),
    );
  }

  bool isOpened(String id) => _opened.contains(id);
}
