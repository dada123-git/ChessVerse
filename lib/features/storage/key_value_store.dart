/// Einfacher Schlüssel-Wert-Speicher für Texte (JSON).
///
/// Die App speichert alles über diese kleine Schnittstelle. So lässt sich die
/// Technik dahinter später austauschen (z. B. SQLite oder Supabase-Sync),
/// ohne den Rest der App zu ändern.
library;

import 'package:shared_preferences/shared_preferences.dart';

abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// Speichert auf dem Gerät: im Browser im „localStorage“, auf Android in
/// den App-Einstellungen. Paket shared_preferences (flutter.dev, BSD-3).
class DeviceStore implements KeyValueStore {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  @override
  Future<String?> read(String key) => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Nur im Arbeitsspeicher (für Tests).
class MemoryStore implements KeyValueStore {
  MemoryStore([Map<String, String>? initial]) : data = {...?initial};

  final Map<String, String> data;

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}
