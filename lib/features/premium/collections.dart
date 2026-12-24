/// Partie-Sammlungen: Lieblingspartien, eigene Ordner und Notizen.
/// Die Daten gehören dem Spieler: Sie bleiben gespeichert, auch wenn
/// Premium endet.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../storage/key_value_store.dart';
import '../storage/models.dart';

class GameFolder {
  const GameFolder(this.id, this.name);
  final String id;
  final String name;
}

/// Was zu einer Partie gemerkt ist.
class GameMark {
  const GameMark({this.star = false, this.folders = const {}, this.note = ''});
  final bool star;
  final Set<String> folders;
  final String note;

  bool get isEmpty => !star && folders.isEmpty && note.isEmpty;
}

class CollectionService extends ChangeNotifier {
  CollectionService(this._store);

  static CollectionService instance = CollectionService(MemoryStore());
  static const keyCollections = 'chessverse.collections.v1';
  static const maxNote = 500;
  static const maxFolderName = 40;

  final KeyValueStore _store;
  List<GameFolder> _folders = [];
  final Map<String, GameMark> _marks = {};

  List<GameFolder> get folders => List.unmodifiable(_folders);
  GameMark markOf(String gameId) => _marks[gameId] ?? const GameMark();

  /// Gemerkte Partien werden nie automatisch aus dem Verlauf gelöscht.
  Set<String> get protectedIds => _marks.keys.toSet();

  int countIn(String folderId, Iterable<GameRecord> games) =>
      games.where((g) => markOf(g.id).folders.contains(folderId)).length;

  Future<void> load() async {
    try {
      final raw = await _store.read(keyCollections);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map;
      _folders = [
        for (final f in j['folders'] as List)
          if (f is Map && f['id'] is String && f['name'] is String)
            GameFolder(f['id'] as String, f['name'] as String),
      ];
      final ids = {for (final f in _folders) f.id};
      _marks.clear();
      for (final e in (j['games'] as Map).entries) {
        final m = e.value as Map;
        final mark = GameMark(
          star: m['s'] == true,
          folders: {for (final f in m['f'] as List? ?? const []) if (ids.contains(f)) f as String},
          note: m['n'] as String? ?? '',
        );
        if (!mark.isEmpty) _marks[e.key as String] = mark;
      }
    } catch (e) {
      debugPrint('Sammlungen nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      await _store.write(
        keyCollections,
        jsonEncode({
          'folders': [for (final f in _folders) {'id': f.id, 'name': f.name}],
          'games': {
            for (final e in _marks.entries)
              e.key: {
                if (e.value.star) 's': true,
                if (e.value.folders.isNotEmpty) 'f': e.value.folders.toList(),
                if (e.value.note.isNotEmpty) 'n': e.value.note,
              },
          },
        }),
      );
    } catch (e) {
      debugPrint('Sammlungen nicht gespeichert: $e');
    }
  }

  Future<void> _set(String gameId, GameMark m) {
    if (m.isEmpty) {
      _marks.remove(gameId);
    } else {
      _marks[gameId] = m;
    }
    return _save();
  }

  static String _cut(String s, int n) {
    final t = s.trim();
    return t.length <= n ? t : t.substring(0, n);
  }

  Future<GameFolder?> addFolder(String name) async {
    final n = _cut(name, maxFolderName);
    if (n.isEmpty) return null;
    final same = _folders.where((f) => f.name.toLowerCase() == n.toLowerCase()).firstOrNull;
    if (same != null) return same;
    final f = GameFolder(newId(), n);
    _folders = [..._folders, f];
    await _save();
    return f;
  }

  Future<void> renameFolder(String id, String name) async {
    final n = _cut(name, maxFolderName);
    if (n.isEmpty) return;
    _folders = [for (final f in _folders) f.id == id ? GameFolder(id, n) : f];
    await _save();
  }

  /// Löscht nur den Ordner, nie die Partien darin.
  Future<void> removeFolder(String id) async {
    _folders = [for (final f in _folders) if (f.id != id) f];
    for (final e in _marks.entries.toList()) {
      if (!e.value.folders.contains(id)) continue;
      final m = GameMark(star: e.value.star, folders: {...e.value.folders}..remove(id), note: e.value.note);
      m.isEmpty ? _marks.remove(e.key) : _marks[e.key] = m;
    }
    await _save();
  }

  Future<void> toggleStar(String gameId) {
    final m = markOf(gameId);
    return _set(gameId, GameMark(star: !m.star, folders: m.folders, note: m.note));
  }

  Future<void> toggleFolder(String gameId, String folderId) {
    final m = markOf(gameId);
    final f = {...m.folders};
    if (!f.remove(folderId)) f.add(folderId);
    return _set(gameId, GameMark(star: m.star, folders: f, note: m.note));
  }

  Future<void> setNote(String gameId, String note) {
    final m = markOf(gameId);
    return _set(gameId, GameMark(star: m.star, folders: m.folders, note: _cut(note, maxNote)));
  }
}
