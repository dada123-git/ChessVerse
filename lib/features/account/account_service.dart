/// Konto: Startbildschirm (Anmelden oder Gast) und Spielstand in der Cloud.
///
/// - Der Spielstand im Konto hat dasselbe Format wie die Datensicherung
///   (alle Bereiche aus [kBackupKeys], nie die Anmeldung selbst).
/// - Mit Konto wird automatisch gespeichert: alle 2 Minuten, wenn sich etwas
///   geändert hat, und wenn die App in den Hintergrund geht.
/// - Nach dem Anmelden auf einem Gerät wird erst entschieden, welcher
///   Spielstand gilt (Konto oder Gerät). Bis dahin wird NICHTS hochgeladen,
///   damit kein Spielstand aus Versehen überschrieben wird.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/app_info.dart';
import '../academy/academy_service.dart';
import '../online/online_api.dart';
import '../online/online_service.dart';
import '../puzzles/puzzle_service.dart';
import '../storage/app_data.dart';
import '../storage/backup.dart';
import '../storage/key_value_store.dart';
import 'page_reload_stub.dart' if (dart.library.js_interop) 'page_reload_web.dart' as reload;

class AccountService extends ChangeNotifier {
  AccountService(this._store, {OnlineService? online, bool Function()? reloadApp})
      : _onlineOverride = online,
        _reloadApp = reloadApp ?? reload.reloadPage;

  static AccountService instance = AccountService(MemoryStore());

  static const keyAccount = 'chessverse.account.v1';

  final KeyValueStore _store;
  final OnlineService? _onlineOverride;
  final bool Function() _reloadApp;

  OnlineService get online => _onlineOverride ?? OnlineService.instance;

  bool _welcomeDone = false;

  /// Konto-ID, für die der Spielstand auf diesem Gerät gilt (nach der Wahl).
  String? _syncUser;
  String? _lastHash;

  /// Server-Zeit des Konto-Spielstands, den dieses Gerät zuletzt gespeichert
  /// oder geladen hat. Ist der im Konto neuer, war ein anderes Gerät dran.
  DateTime? _cloudStamp;
  DateTime? lastSaved;
  bool saving = false;

  /// Konto-Spielstand übernommen, aber die App muss selbst neu gestartet
  /// werden (nur außerhalb des Browsers).
  bool restartNeeded = false;
  String? saveError;
  Timer? _timer;

  /// Startbildschirm schon erledigt (angemeldet oder „Als Gast spielen“).
  bool get welcomeDone => _welcomeDone;

  /// Zugangsdaten aus dem „Passwort vergessen“-Link, solange kein neues
  /// Passwort gesetzt ist (nur im Arbeitsspeicher).
  String? passwordLink;

  /// Der Link aus der Mail ist abgelaufen oder wurde schon benutzt.
  bool passwordLinkExpired = false;

  /// StartGate zeigt die Seite „Neues Passwort“.
  bool get resettingPassword => passwordLink != null || passwordLinkExpired;

  /// App wurde über einen Link aus einer Mail geöffnet ([link] = Teil hinter dem #).
  void openMailLink(String? link) {
    if (link == null || link.isEmpty) return;
    final Map<String, String> q;
    try {
      q = Uri.splitQueryString(link);
    } catch (e) {
      debugPrint('Mail-Link unlesbar: $e');
      return;
    }
    if (q.containsKey('error') || q.containsKey('error_code')) {
      passwordLinkExpired = true;
    } else if (q['type'] == 'recovery' && (q['access_token'] ?? '').isNotEmpty) {
      passwordLink = link;
      passwordLinkExpired = false;
    }
    notifyListeners();
  }

  /// „Neues Passwort“ ist fertig oder abgebrochen.
  void closePasswordReset() {
    passwordLink = null;
    passwordLinkExpired = false;
    notifyListeners();
  }

  void expirePasswordLink() {
    passwordLink = null;
    passwordLinkExpired = true;
    notifyListeners();
  }

  /// Mit Konto angemeldet, aber noch nicht entschieden, welcher Spielstand gilt.
  bool get needsChoice => online.hasAccount && _syncUser != online.api.userId;

  /// Automatisches Speichern ist aktiv.
  bool get syncing => online.hasAccount && !needsChoice;

  Future<void> load() async {
    try {
      final raw = await _store.read(keyAccount);
      if (raw != null) {
        final j = (jsonDecode(raw) as Map).cast<String, Object?>();
        _welcomeDone = j['welcomeDone'] == true;
        _syncUser = j['syncUser'] as String?;
        _lastHash = j['lastHash'] as String?;
        lastSaved = DateTime.tryParse(j['lastSaved'] as String? ?? '');
        _cloudStamp = DateTime.tryParse(j['cloudStamp'] as String? ?? '');
      }
    } catch (e) {
      debugPrint('Konto-Daten unlesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() => _store.write(
        keyAccount,
        jsonEncode({
          'welcomeDone': _welcomeDone,
          'syncUser': ?_syncUser,
          'lastHash': ?_lastHash,
          'lastSaved': ?lastSaved?.toIso8601String(),
          'cloudStamp': ?_cloudStamp?.toIso8601String(),
        }),
      );

  /// Startbildschirm abschließen (Gast oder nach Anmeldung).
  Future<void> finishWelcome() async {
    _welcomeDone = true;
    await _save();
    notifyListeners();
  }

  /// Automatisches Speichern starten (mehrfacher Aufruf ist harmlos).
  void startAutoSave({Duration every = const Duration(minutes: 2)}) {
    _timer ??= Timer.periodic(every, (_) => _autoSave());
  }

  void stopAutoSave() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _autoSave() async {
    // App ohne Internet gestartet: Verbindung nachholen, sonst bliebe das
    // Speichern im Konto bis zum nächsten Start aus.
    if (_syncUser != null && online.configured && !online.ready) {
      await online.connect();
    }
    await saveNow(onlyIfChanged: true);
  }

  /// Hat ein anderes Gerät inzwischen einen neueren Spielstand gespeichert?
  Future<bool> _cloudIsNewer() async {
    final t = await online.api.cloudSaveTime();
    if (t == null) return false;
    final stamp = _cloudStamp;
    if (stamp != null) return t.difference(stamp).inSeconds > 0;
    // Daten aus älteren Versionen ohne Server-Zeit: grob vergleichen.
    final last = lastSaved;
    return last == null || t.difference(last) > const Duration(minutes: 1);
  }

  /// Beim Start, sobald die Verbindung steht: Hat ein anderes Gerät weiter-
  /// gespielt und dieses hier nichts Neues, wird dessen Spielstand geladen.
  Future<void> checkCloudOnStart() async {
    if (!syncing || saving) return;
    try {
      if (!await _cloudIsNewer()) return;
      if (await _hash() == _lastHash) {
        final cloud = await fetchCloud();
        if (cloud != null && !await useCloud(cloud)) restartNeeded = true;
      } else {
        await _askAgain();
      }
    } catch (e) {
      debugPrint('Konto-Spielstand nicht geprüft: $e');
    }
  }

  /// Beide Seiten haben Neues: der Nutzer entscheidet (CloudChoicePage).
  Future<void> _askAgain() async {
    _syncUser = null;
    await _save();
    notifyListeners();
  }

  /// Spielstand vom Gerät als Text (wie Datensicherung).
  Future<String> _export() => exportBackup(_store, appVersion: AppInfo.version);

  /// Prüfsumme nur über die Daten (ohne Zeitstempel).
  Future<String> _hash() async {
    final fixed = await exportBackup(_store, appVersion: '', now: DateTime.utc(2000));
    return '${fixed.length}:${fixed.hashCode}';
  }

  /// Spielstand jetzt ins Konto speichern. Liefert true bei Erfolg.
  /// Ist der Spielstand im Konto neuer (anderes Gerät), wird nichts
  /// überschrieben, sondern gefragt; [force] = Nutzer hat schon entschieden.
  Future<bool> saveNow({bool onlyIfChanged = false, bool force = false}) async {
    if (!syncing || saving) return false;
    try {
      final hash = await _hash();
      if (onlyIfChanged && hash == _lastHash) return true;
      saving = true;
      saveError = null;
      notifyListeners();
      if (!force && await _cloudIsNewer()) {
        await _askAgain();
        return false;
      }
      await online.api.storeCloudSave(await _export(), appVersion: AppInfo.version);
      _lastHash = hash;
      lastSaved = DateTime.now();
      _cloudStamp = null;
      try {
        _cloudStamp = await online.api.cloudSaveTime();
      } catch (_) {}
      await _save();
      return true;
    } catch (e) {
      saveError = e.toString();
      debugPrint('Spielstand nicht gespeichert: $e');
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  /// Hat dieses Gerät einen eigenen Spielstand (Partie, Rätsel oder Lektion)?
  bool get deviceHasProgress =>
      AppData.instance.history.isNotEmpty ||
      PuzzleService.instance.stats.days.isNotEmpty ||
      AcademyService.instance.lessonDates.isNotEmpty;

  /// Spielstand im Konto (null = keiner).
  Future<CloudSave?> fetchCloud() => online.api.loadCloudSave();

  /// Nach dem Anmelden: Spielstand des Geräts gilt und wird ins Konto gespeichert.
  Future<void> keepDevice() async {
    _syncUser = online.api.userId;
    _lastHash = null;
    await _save();
    notifyListeners();
    await saveNow(force: true);
  }

  /// Nach dem Anmelden: Spielstand aus dem Konto übernehmen. Danach lädt die
  /// App neu (im Browser automatisch). Liefert false, wenn man die App selbst
  /// neu starten muss.
  Future<bool> useCloud(CloudSave save) async {
    await importBackup(_store, save.data);
    _syncUser = online.api.userId;
    _lastHash = await _hash();
    lastSaved = save.updatedAt;
    _cloudStamp = save.updatedAt;
    _welcomeDone = true;
    await _save();
    notifyListeners();
    return _reloadApp();
  }

  /// Direkt nach Anmeldung oder Registrierung: entscheidet selbst, wenn es
  /// eindeutig ist. Liefert den Konto-Spielstand, wenn der Nutzer wählen muss.
  Future<CloudSave?> afterSignIn({required bool newAccount}) async {
    if (newAccount) {
      await keepDevice();
      return null;
    }
    final cloud = await fetchCloud();
    if (cloud == null) {
      await keepDevice();
      return null;
    }
    if (!deviceHasProgress) {
      if (!await useCloud(cloud)) restartNeeded = true;
      return null;
    }
    return cloud;
  }

  /// Abmelden: vorher noch speichern. Lokale Daten bleiben auf dem Gerät.
  Future<void> logout() async {
    if (syncing) await saveNow(onlyIfChanged: true);
    await online.logout();
    _syncUser = null;
    _lastHash = null;
    lastSaved = null;
    _cloudStamp = null;
    _welcomeDone = false;
    await _save();
    notifyListeners();
  }
}
