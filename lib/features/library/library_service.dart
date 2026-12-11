import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../board/chess_position.dart';
import '../storage/key_value_store.dart';

/// Eine Zugfolge im eigenen Repertoire.
class RepertoireLine {
  const RepertoireLine({
    required this.id,
    required this.name,
    required this.color,
    required this.moves,
    required this.created,
  });

  final String id;
  final String name;

  /// Mit welcher Farbe du diese Eröffnung spielst.
  final PieceColor color;

  /// Züge als Text (PGN-Notation).
  final String moves;
  final DateTime created;

  String get favoriteId => 'line:$id';

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'color': color == PieceColor.white ? 'w' : 'b',
        'moves': moves,
        'created': created.toIso8601String(),
      };

  static RepertoireLine fromJson(Map<String, Object?> j) => RepertoireLine(
        id: j['id'] as String,
        name: j['name'] as String,
        color: j['color'] == 'b' ? PieceColor.black : PieceColor.white,
        moves: j['moves'] as String,
        created: DateTime.tryParse(j['created'] as String? ?? '') ?? DateTime(2026),
      );
}

/// Favoriten, Notizen und eigenes Repertoire. Alles nur auf dem Gerät.
///
/// IDs: `opening:<id>`, `classic:<id>`, `game:<Partie-ID>`, `line:<id>`.
class LibraryService extends ChangeNotifier {
  LibraryService(this._store);

  static LibraryService instance = LibraryService(MemoryStore());
  static const keyLibrary = 'chessverse.library.v1';

  final KeyValueStore _store;
  final Set<String> favorites = {};
  final Map<String, String> notes = {};
  final List<RepertoireLine> repertoire = [];

  Future<void> load() async {
    try {
      final raw = await _store.read(keyLibrary);
      if (raw != null) {
        final j = (jsonDecode(raw) as Map).cast<String, Object?>();
        favorites.addAll((j['favorites'] as List? ?? const []).cast<String>());
        notes.addAll((j['notes'] as Map? ?? const {})
            .map((k, v) => MapEntry(k as String, v as String)));
        for (final l in (j['repertoire'] as List? ?? const [])) {
          repertoire.add(RepertoireLine.fromJson((l as Map).cast<String, Object?>()));
        }
      }
    } catch (e) {
      debugPrint('Bibliothek-Daten nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      await _store.write(keyLibrary, jsonEncode({
        'favorites': favorites.toList(),
        'notes': notes,
        'repertoire': [for (final l in repertoire) l.toJson()],
      }));
    } catch (e) {
      debugPrint('Bibliothek-Daten nicht gespeichert: $e');
    }
  }

  bool isFavorite(String id) => favorites.contains(id);

  Future<void> toggleFavorite(String id) async {
    if (!favorites.remove(id)) favorites.add(id);
    notifyListeners();
    await _save();
  }

  String note(String id) => notes[id] ?? '';

  Future<void> setNote(String id, String text) async {
    final t = text.trim();
    if (t.isEmpty) {
      notes.remove(id);
    } else {
      notes[id] = t;
    }
    notifyListeners();
    await _save();
  }

  List<RepertoireLine> linesFor(PieceColor color) =>
      repertoire.where((l) => l.color == color).toList();

  Future<RepertoireLine> addLine(String name, PieceColor color, String moves,
      {DateTime? now}) async {
    final created = now ?? DateTime.now();
    var id = created.microsecondsSinceEpoch.toRadixString(36);
    while (repertoire.any((l) => l.id == id)) {
      id = '${id}x';
    }
    final line = RepertoireLine(
        id: id, name: name.trim(), color: color, moves: moves.trim(), created: created);
    repertoire.add(line);
    notifyListeners();
    await _save();
    return line;
  }

  Future<void> removeLine(String id) async {
    repertoire.removeWhere((l) => l.id == id);
    favorites.remove('line:$id');
    notes.remove('line:$id');
    notifyListeners();
    await _save();
  }
}
