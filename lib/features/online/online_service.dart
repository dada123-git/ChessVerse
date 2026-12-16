import 'package:flutter/foundation.dart';

import '../storage/app_data.dart';
import 'online_api.dart';

enum OnlineState { notConfigured, idle, connecting, ready, error }

/// Verbindung zum Online-Server, angemeldeter Spieler und sein Profil.
class OnlineService extends ChangeNotifier {
  OnlineService([this._factory]);

  /// Ohne Server-Daten (online.json) bleibt alles offline.
  static OnlineService instance = OnlineService();

  final OnlineApi Function()? _factory;
  OnlineApi? _api;
  OnlineProfile? me;
  String? error;
  OnlineState _state = OnlineState.idle;
  Future<void>? _connecting;

  bool get configured => _factory != null;
  OnlineState get state => configured ? _state : OnlineState.notConfigured;
  bool get ready => state == OnlineState.ready;

  OnlineApi get api => _api ?? (throw const OnlineException('Nicht verbunden'));

  /// Verbinden und anmelden (mehrfacher Aufruf ist harmlos).
  Future<void> connect() {
    if (!configured || ready) return Future.value();
    return _connecting ??= _connect().whenComplete(() => _connecting = null);
  }

  Future<void> _connect() async {
    _state = OnlineState.connecting;
    error = null;
    notifyListeners();
    try {
      _api ??= _factory!();
      await _api!.signIn();
      var p = await _api!.myProfile();
      // Beim ersten Mal den Namen aus dem Profil der App übernehmen.
      final local = AppData.instance.profile.name.trim();
      if (p.name == 'Spieler' && local.isNotEmpty && local != 'Spieler') {
        // Online noch Standardname: eigenen Namen hochladen.
        await _api!.updateName(
          local.length > 24 ? local.substring(0, 24) : local,
        );
        p = await _api!.myProfile();
      } else if (local == 'Spieler' && p.name != 'Spieler' && p.name.trim().isNotEmpty) {
        // Lokal nur der Standardname (z. B. Browser-Speicher geleert):
        // den gespeicherten Online-Namen zurückholen statt zu überschreiben.
        await AppData.instance.updateProfile(name: p.name);
      }
      me = p;
      _state = OnlineState.ready;
    } catch (e) {
      error = e.toString();
      _state = OnlineState.error;
    }
    notifyListeners();
  }

  Future<void> refreshMe() async {
    if (!ready) return;
    try {
      me = await api.myProfile();
      notifyListeners();
    } catch (e) {
      debugPrint('Profil nicht aktualisiert: $e');
    }
  }

  Future<void> rename(String name) async {
    await api.updateName(name);
    await refreshMe();
  }

  Future<void> updateProfile({
    String? name,
    String? country,
    int? avatarColor,
    String? avatar,
    String? bio,
    String? favoriteOpening,
  }) async {
    await api.updateProfile(
        name: name, country: country, avatarColor: avatarColor, avatar: avatar,
        bio: bio, favoriteOpening: favoriteOpening);
    await refreshMe();
  }

  /// Online-Konto löschen. Lokale Daten (Partien, Fortschritt) bleiben.
  /// Danach ist die App offline, bis man sich neu verbindet.
  Future<void> deleteAccount() async {
    await api.deleteAccount();
    _api = null;
    me = null;
    _state = OnlineState.idle;
    notifyListeners();
  }
}
