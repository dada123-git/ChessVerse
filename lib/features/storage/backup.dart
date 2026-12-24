/// Datensicherung: alle Spielstände als eine JSON-Datei (Text).
///
/// - Enthält jeden gespeicherten Bereich (Profil, Partien, Elo, Erfolge,
///   Banner, Rätsel, Akademie, Karriere, Einstellungen …) als Rohtext.
/// - NIE enthalten: die Online-Anmeldung (Token). Die bleibt auf dem Gerät.
/// - Gleiches Format kann später 1:1 in die Cloud.
library;

import 'dart:convert';

import 'key_value_store.dart';

/// Alle Schlüssel, die gesichert werden (ohne Online-Anmeldung).
const List<String> kBackupKeys = [
  'chessverse.settings.v1',
  'chessverse.profile.v1',
  'chessverse.history.v1',
  'chessverse.current.v1',
  'chessverse.ratings.v1',
  'chessverse.lifetime.v1',
  'chessverse.achievements.v1',
  'chessverse.banner.v1',
  'chessverse.analysis.v1',
  'chessverse.puzzles.v1',
  'chessverse.academy.v1',
  'chessverse.coach.v1',
  'chessverse.library.v1',
  'chessverse.flashcards.v1',
  'chessverse.rivals.v1',
  'chessverse.collections.v1',
  'chessverse.career.v1',
  'chessverse.competition.v1',
  'chessverse.online.v1',
];

const int kBackupFormat = 1;

/// Sicherung als JSON-Text.
Future<String> exportBackup(KeyValueStore store, {required String appVersion, DateTime? now}) async {
  final data = <String, String>{};
  for (final k in kBackupKeys) {
    final v = await store.read(k);
    if (v != null) data[k] = v;
  }
  return const JsonEncoder.withIndent(' ').convert({
    'app': 'ChessRegent',
    'format': kBackupFormat,
    'version': appVersion,
    'created': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'data': data,
  });
}

/// Prüft eine Sicherung, ohne etwas zu schreiben. Liefert die Einträge.
/// Wirft [FormatException], wenn der Text keine ChessRegent-Sicherung ist.
Map<String, String> parseBackup(String text) {
  final Object? j;
  try {
    j = jsonDecode(text.trim());
  } catch (_) {
    throw const FormatException('Kein gültiger Text (JSON).');
  }
  if (j is! Map || !const {'ChessRegent', 'ChessVerse'}.contains(j['app']) || j['data'] is! Map) {
    throw const FormatException('Das ist keine ChessRegent-Sicherung.');
  }
  final f = j['format'];
  if (f is! int || f > kBackupFormat) {
    throw const FormatException('Sicherung aus einer neueren App-Version.');
  }
  final out = <String, String>{};
  for (final e in (j['data'] as Map).entries) {
    final k = e.key;
    final v = e.value;
    if (k is! String || v is! String || !kBackupKeys.contains(k)) continue;
    // Jeder Eintrag muss selbst gültiges JSON sein.
    try {
      jsonDecode(v);
    } catch (_) {
      throw FormatException('Eintrag $k ist beschädigt.');
    }
    out[k] = v;
  }
  if (out.isEmpty) throw const FormatException('Die Sicherung ist leer.');
  return out;
}

/// Spielt eine Sicherung ein. Bereiche, die in der Sicherung fehlen,
/// bleiben unverändert. Liefert die Zahl der übernommenen Bereiche.
Future<int> importBackup(KeyValueStore store, String text) async {
  final entries = parseBackup(text);
  for (final e in entries.entries) {
    await store.write(e.key, e.value);
  }
  return entries.length;
}

/// Speicher für die Sicherung (in der App: DeviceStore, in Tests: MemoryStore).
KeyValueStore? backupStore;
