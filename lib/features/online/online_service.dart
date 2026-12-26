import 'package:flutter/foundation.dart';

import '../shop/shop_service.dart';
import '../storage/app_data.dart';
import 'online_alerts.dart';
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
      await _loadMe();
      _state = OnlineState.ready;
    } catch (e) {
      error = e.toString();
      _state = OnlineState.error;
    }
    notifyListeners();
  }

  /// Eigenes Profil laden und den Namen mit dem App-Profil abgleichen.
  Future<void> _loadMe() async {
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
      await _applyPerks();
  }

  /// Besitzer-Konto und geschenktes Premium in der App freischalten.
  Future<void> _applyPerks() async {
    final p = me;
    final grants = <String>{};
    if (p != null && p.isAdmin && !api.isGuest) grants.addAll({...kPremiumGrants, 'owner'});
    try {
      for (final id in await api.myEntitlements()) {
        grants.addAll(productById(id)?.grants ?? const {});
      }
    } catch (e) {
      debugPrint('Freischaltungen nicht geladen: $e');
    }
    ShopService.instance.setServerGrants(grants);
    await AppData.instance.setOwner(grants.contains('owner'));
  }

  /// Nur Besitzer: Premium verschenken.
  Future<String> grantPremium(String name, {int months = 0}) => api.grantPremium(name, months: months);

  // ---------------------------------------------------------------- Konto

  /// Angemeldet mit E-Mail (nicht nur als Gast).
  bool get hasAccount => ready && !api.isGuest;

  /// Mit dem Besitzer-Konto angemeldet.
  bool get isOwner => hasAccount && (me?.isAdmin ?? false);

  /// E-Mail des Kontos (null bei Gästen oder offline).
  String? get email => ready ? api.email : null;

  /// Neues Konto: macht aus dem Gast-Konto auf diesem Gerät ein echtes Konto
  /// (Online-Wertung, Freunde usw. bleiben) und setzt Login-Name und Profil.
  Future<void> register({
    required String email,
    required String password,
    required String username,
    String? country,
    int? avatarColor,
    String? skill,
  }) async {
    final problem = usernameProblem(username) ?? credentialsProblem(email, password);
    if (problem != null) throw OnlineException(problem);
    await connect();
    if (!ready) throw OnlineException(error ?? 'Keine Verbindung zum Server');
    // Schon Konto (z. B. zweiter Versuch, Name war vergeben): nur Profil.
    if (api.isGuest) {
      if (!await api.usernameAvailable(username)) {
        throw const OnlineException('Dieser Login-Name ist schon vergeben.');
      }
      await api.upgradeGuest(email: email, password: password);
    }
    await api.setAccount(username: username, skill: skill);
    await api.updateProfile(name: username.trim(), country: country, avatarColor: avatarColor);
    await AppData.instance.updateProfile(name: username.trim());
    await refreshMe();
  }

  /// Mit E-Mail und Passwort anmelden.
  Future<void> login({required String email, required String password}) async {
    if (!configured) throw const OnlineException('Online ist nicht eingerichtet.');
    await _connecting;
    _api ??= _factory!();
    _state = OnlineState.connecting;
    error = null;
    notifyListeners();
    try {
      await _api!.signInWithEmail(email: email, password: password);
      await _loadMe();
      _state = OnlineState.ready;
      notifyListeners();
    } catch (e) {
      // Fehlversuch: vorige Anmeldung (Gast) bleibt gültig.
      _state = _api!.userId != null ? OnlineState.ready : OnlineState.idle;
      notifyListeners();
      rethrow;
    }
  }

  /// „Passwort vergessen“: Mail mit Link anfordern.
  Future<void> sendPasswordReset(String email, {String? returnTo}) {
    if (!configured) throw const OnlineException('Online ist nicht eingerichtet.');
    return (_api ??= _factory!()).sendPasswordReset(email, returnTo: returnTo);
  }

  /// Neues Passwort setzen (Link aus der Mail) und gleich damit anmelden.
  Future<void> resetPassword({required String link, required String password}) async {
    if (!configured) throw const OnlineException('Online ist nicht eingerichtet.');
    final email = await (_api ??= _factory!()).setPasswordFromLink(link, password);
    await login(email: email, password: password);
  }

  /// Abmelden. Lokale Daten bleiben auf dem Gerät.
  Future<void> logout() async {
    if (_api != null) await _api!.signOut();
    _api = null;
    me = null;
    _state = OnlineState.idle;
    ShopService.instance.setServerGrants(const {});
    await AppData.instance.setOwner(false);
    notifyListeners();
    await OnlineAlerts.instance.refresh();
  }

  Future<void> refreshMe() async {
    if (!ready) return;
    try {
      me = await api.myProfile();
      await _applyPerks();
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
    ShopService.instance.setServerGrants(const {});
    await AppData.instance.setOwner(false);
    _state = OnlineState.idle;
    notifyListeners();
  }
}
