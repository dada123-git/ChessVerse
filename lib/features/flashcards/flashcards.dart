/// Eröffnungs-Karteikarten (ab Alpha 0.89).
///
/// Eröffnungen lernen wie Vokabeln: Jede Eröffnung aus dem Lexikon und jede
/// eigene Repertoire-Zugfolge ist eine Karte. Wer sie fehlerfrei spielt,
/// rückt ein Fach weiter und sieht sie seltener wieder. Ein Fehler schickt
/// die Karte zurück in Fach 1. Gespeichert wird nur der Lernstand.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';
import '../library/library_content.dart';
import '../library/library_service.dart';
import '../storage/key_value_store.dart';

/// Abstand bis zur nächsten Wiederholung je Fach (Index 0 = Fach 1), in Tagen.
const kBoxDays = [0, 1, 3, 7, 14];

/// Höchstes Fach. Ab Fach 3 gilt eine Karte als „sitzt“.
const kMaxBox = 5;

/// So viele neue Karten kommen pro Übung höchstens dazu.
const kNewPerSession = 3;

/// Eröffnungen aus dem Lexikon, die man mit Schwarz lernt (Verteidigungen).
const kBlackOpenings = {
  'two_knights', 'petrov', 'philidor', 'sicilian', 'najdorf', 'dragon',
  'french', 'french_advance', 'caro_kann', 'caro_advance', 'scandinavian',
  'pirc', 'alekhine', 'qgd', 'qga', 'slav', 'kings_indian', 'nimzo',
  'grunfeld', 'benko', 'dutch',
};

/// Eine Karteikarte: Zugfolge und die Seite, die man selbst spielt.
class Flashcard {
  const Flashcard({
    required this.id,
    required this.name,
    required this.moves,
    required this.side,
    this.idea = '',
    this.beginner = false,
    this.own = false,
  });

  /// `opening:<id>` oder `line:<id>` (wie in der Bibliothek).
  final String id;
  final String name;
  final String moves;
  final PieceColor side;
  final String idea;
  final bool beginner;

  /// Aus dem eigenen Repertoire.
  final bool own;
}

/// Lernstand einer Karte.
class CardState {
  const CardState({required this.box, required this.due, this.reps = 0, this.lapses = 0});

  /// Fach 1 … 5.
  final int box;

  /// Nächste Wiederholung (Datum ohne Uhrzeit).
  final DateTime due;
  final int reps;
  final int lapses;

  Map<String, Object?> toJson() => {
        'b': box,
        'd': due.toIso8601String().substring(0, 10),
        'r': reps,
        'l': lapses,
      };

  static CardState fromJson(Map<String, Object?> j) => CardState(
        box: ((j['b'] as num?) ?? 1).toInt().clamp(1, kMaxBox),
        due: DateTime.tryParse(j['d'] as String? ?? '') ?? DateTime(2000),
        reps: ((j['r'] as num?) ?? 0).toInt(),
        lapses: ((j['l'] as num?) ?? 0).toInt(),
      );
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// Alle Karten: eigenes Repertoire zuerst, dann das Lexikon (Anfänger zuerst).
List<Flashcard> allFlashcards({List<RepertoireLine>? repertoire}) {
  final own = repertoire ?? LibraryService.instance.repertoire;
  final lex = [...openings]..sort((a, b) => (b.beginner ? 1 : 0) - (a.beginner ? 1 : 0));
  return [
    for (final l in own)
      Flashcard(id: 'line:${l.id}', name: l.name, moves: l.moves, side: l.color, own: true),
    for (final o in lex)
      Flashcard(
        id: o.favoriteId,
        name: o.name,
        moves: o.moves,
        side: kBlackOpenings.contains(o.id) ? PieceColor.black : PieceColor.white,
        idea: o.idea,
        beginner: o.beginner,
      ),
  ];
}

class FlashcardService extends ChangeNotifier {
  FlashcardService(this._store);

  static FlashcardService instance = FlashcardService(MemoryStore());
  static const keyCards = 'chessverse.flashcards.v1';

  final KeyValueStore _store;
  final Map<String, CardState> states = {};

  Future<void> load() async {
    try {
      final raw = await _store.read(keyCards);
      if (raw != null) {
        final j = (jsonDecode(raw) as Map).cast<String, Object?>();
        for (final e in j.entries) {
          states[e.key] = CardState.fromJson((e.value as Map).cast<String, Object?>());
        }
      }
    } catch (e) {
      debugPrint('Karteikarten nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      await _store.write(keyCards, jsonEncode({for (final e in states.entries) e.key: e.value.toJson()}));
    } catch (e) {
      debugPrint('Karteikarten nicht gespeichert: $e');
    }
  }

  CardState? stateOf(String id) => states[id];

  bool isDue(String id, DateTime now) {
    final s = states[id];
    return s != null && !s.due.isAfter(_day(now));
  }

  /// Karten für eine Übung: fällige (unterstes Fach zuerst) und bis zu
  /// [kNewPerSession] neue.
  List<Flashcard> session(List<Flashcard> all, DateTime now) {
    final due = all.where((c) => isDue(c.id, now)).toList()
      ..sort((a, b) => states[a.id]!.box.compareTo(states[b.id]!.box));
    final fresh = all.where((c) => !states.containsKey(c.id)).take(kNewPerSession);
    return [...due, ...fresh];
  }

  int dueCount(List<Flashcard> all, DateTime now) => all.where((c) => isDue(c.id, now)).length;
  int newCount(List<Flashcard> all) => all.where((c) => !states.containsKey(c.id)).length;

  /// Karten, die sitzen (ab Fach 3).
  int knownCount(List<Flashcard> all) =>
      all.where((c) => (states[c.id]?.box ?? 0) >= 3).length;

  /// Anzahl Karten je Fach 1 … 5 (Index 0 = Fach 1).
  List<int> boxCounts(List<Flashcard> all) {
    final r = List.filled(kMaxBox, 0);
    for (final c in all) {
      final s = states[c.id];
      if (s != null) r[s.box - 1]++;
    }
    return r;
  }

  /// Ergebnis einer Karte speichern. Gibt den neuen Stand zurück.
  Future<CardState> record(String id, {required bool correct, DateTime? now}) async {
    final today = _day(now ?? DateTime.now());
    final old = states[id];
    // Neue Karte gewusst = Fach 2 (morgen), Fehler = Fach 1 (heute).
    final box = correct ? ((old?.box ?? 1) + 1).clamp(1, kMaxBox) : 1;
    final s = CardState(
      box: box,
      due: DateTime(today.year, today.month, today.day + kBoxDays[box - 1]),
      reps: (old?.reps ?? 0) + 1,
      lapses: (old?.lapses ?? 0) + (correct ? 0 : 1),
    );
    states[id] = s;
    notifyListeners();
    await _save();
    return s;
  }

  /// Wann kommt die Karte wieder? In Worten.
  static String nextText(CardState s, DateTime now) {
    // In UTC gerechnet: ein Tag mit Zeitumstellung hat nur 23 Stunden.
    final d = DateTime.utc(s.due.year, s.due.month, s.due.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
    if (d <= 0) return tx('heute noch einmal', 'again today');
    if (d == 1) return tx('morgen', 'tomorrow');
    return tx('in $d Tagen', 'in $d days');
  }
}
