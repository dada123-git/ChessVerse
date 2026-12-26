/// Echte Verbindung zum Supabase-Server.
///
/// Adresse und öffentlicher Schlüssel kommen NICHT aus dem Code, sondern beim
/// Start aus `online.json` (siehe README: `--dart-define-from-file`).
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase/supabase.dart';

import '../storage/key_value_store.dart';
import 'bot_brain.dart';
import 'online_api.dart';

/// Server-Adresse aus `online.json` (leer = Online aus).
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

/// Öffentlicher Schlüssel (sb_publishable_…) aus `online.json`.
const supabaseKey = String.fromEnvironment('SUPABASE_KEY');

bool get onlineConfigured => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;

class SupabaseOnlineApi implements OnlineApi {
  SupabaseOnlineApi(String url, String key, this._store)
    : _url = url,
      _key = key,
      _client = SupabaseClient(
        url,
        key,
        // Kein PKCE: Das bräuchte einen eigenen Speicher für den Prüfcode,
        // sonst stürzt „E-Mail setzen“ ab (Null check …). Und mit „implicit“
        // klappt der Passwort-Link auch in einem anderen Browser als dem, in
        // dem er angefordert wurde (z. B. aus der Mail-App am Handy).
        authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
      ),
      _fixedUser = null;

  /// Nur für Tests ohne Anmelde-Server: fester Zugangs-Token.
  @visibleForTesting
  SupabaseOnlineApi.withToken(
    String url,
    String key,
    String token,
    String userId,
  ) : _url = url,
      _key = key,
      _client = SupabaseClient(url, key, accessToken: () async => token),
      _store = MemoryStore(),
      _fixedUser = userId;

  static const keySession = 'chessverse.online.session.v1';

  final String _url;
  final String _key;
  final SupabaseClient _client;
  final KeyValueStore _store;
  final String? _fixedUser;
  StreamSubscription<AuthState>? _authSub;

  @override
  String? get userId => _fixedUser ?? _client.auth.currentUser?.id;

  String get _uid =>
      userId ?? (throw const OnlineException('Nicht angemeldet'));

  /// Fehler des Servers in verständlichen Text übersetzen.
  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on PostgrestException catch (e) {
      final m = e.message;
      if (e.code == '42501' || m.contains('row-level security')) {
        throw const OnlineException(
          'Nicht erlaubt (nur unter Freunden bzw. im eigenen Clan).',
        );
      }
      if (e.code == '23505') {
        throw const OnlineException(
          'Gibt es schon (Name oder Kürzel vergeben).',
        );
      }
      if (m.contains('JWT') || e.code == 'PGRST301') {
        throw const OnlineException(
          'Anmeldung abgelaufen. Bitte Seite neu laden.',
        );
      }
      throw OnlineException(m);
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('anonymous')) {
        throw const OnlineException(
          'Gast-Anmeldung ist in Supabase ausgeschaltet (Authentication → Sign In / Providers).',
        );
      }
      throw authError(e);
    } on OnlineException {
      rethrow;
    } catch (e) {
      debugPrint('Server nicht erreichbar: $e');
      throw _offline;
    }
  }

  /// Jede neue Anmeldung (auch erneuerte Tokens) auf dem Gerät merken.
  void _listenAuth() {
    _authSub ??= _client.auth.onAuthStateChange.listen((s) {
      final session = s.session;
      if (session != null) {
        _store.write(keySession, jsonEncode(session.toJson()));
      } else if (s.event == AuthChangeEvent.signedOut) {
        _store.remove(keySession);
      }
    });
  }

  @override
  Future<String> signIn() => _guard(() async {
    if (_fixedUser != null) return _fixedUser;
    _listenAuth();
    if (_client.auth.currentUser != null) return _client.auth.currentUser!.id;
    final saved = await _store.read(keySession);
    if (saved != null) {
      try {
        final r = await _client.auth.recoverSession(saved);
        if (r.user != null) return r.user!.id;
      } catch (e) {
        // Nur wegwerfen, wenn der Server die Anmeldung wirklich ablehnt oder
        // sie unlesbar ist. Ohne Internet NICHT: sonst wäre das Gast-Konto
        // (Wertung, Freunde) weg bzw. man ungefragt abgemeldet.
        if (!sessionIsDead(e)) {
          throw _offline;
        }
        debugPrint('Gespeicherte Anmeldung ungültig: $e');
        await _store.remove(keySession);
      }
    }
    final r = await _client.auth.signInAnonymously();
    return r.user?.id ??
        (throw const OnlineException('Anmeldung fehlgeschlagen'));
  });

  static const _offline =
      OnlineException('Keine Verbindung zum Server. Bist du mit dem Internet verbunden?');

  /// Gespeicherte Anmeldung endgültig ungültig (nicht nur kein Netz)?
  static bool sessionIsDead(Object e) {
    if (e is AuthRetryableFetchException) return false;
    // Unlesbare Antwort, z. B. die Anmelde-Seite eines Hotel-WLANs.
    if (e is AuthUnknownException) return false;
    if (e is FormatException || e is TypeError) return true;
    if (e is! AuthException) return false;
    final status = int.tryParse(e.statusCode ?? '');
    // 429 = zu viele Anfragen, 5xx = Störung am Server: später nochmal.
    return status == null || (status >= 400 && status < 500 && status != 429 && status != 408);
  }

  /// Anmelde-Fehler von Supabase in verständlichen Text übersetzen.
  static OnlineException authError(AuthException e) {
    if (e is AuthRetryableFetchException || e is AuthUnknownException) return _offline;
    final code = e.code ?? '';
    final m = e.message.toLowerCase();
    if (code == 'email_exists' || code == 'user_already_exists' || m.contains('already been registered')) {
      return const OnlineException('Diese E-Mail hat schon ein Konto. Bitte anmelden.');
    }
    if (code == 'invalid_credentials' || m.contains('invalid login credentials')) {
      return const OnlineException('E-Mail oder Passwort falsch.');
    }
    if (code == 'email_not_confirmed') {
      return const OnlineException('Bitte zuerst den Link in der Bestätigungs-Mail anklicken.');
    }
    if (code == 'weak_password' || m.contains('password should')) {
      return const OnlineException('Passwort zu schwach: mindestens 8 Zeichen.');
    }
    if (code == 'email_address_invalid' || m.contains('invalid format')) {
      return const OnlineException('Bitte eine gültige E-Mail-Adresse eingeben');
    }
    if (code == 'same_password') {
      return const OnlineException('Das ist schon dein Passwort. Du kannst dich damit anmelden.');
    }
    if (code == 'email_address_not_authorized' || m.contains('not authorized')) {
      return const OnlineException('An diese Adresse können wir gerade keine Mail schicken. Bitte melde dich bei uns.');
    }
    if (code == 'over_email_send_rate_limit' || code == 'over_request_rate_limit' || m.contains('rate limit')) {
      return const OnlineException('Zu viele Versuche. Bitte in ein paar Minuten nochmal.');
    }
    if (code == 'signup_disabled' || code == 'email_provider_disabled') {
      return const OnlineException('Anmelden mit E-Mail ist in Supabase ausgeschaltet.');
    }
    if (m.contains('anonymous')) {
      return const OnlineException(
        'Gast-Anmeldung ist in Supabase ausgeschaltet (Authentication → Sign In / Providers).',
      );
    }
    return OnlineException('Anmeldung: ${e.message}');
  }

  @override
  bool get isGuest => _fixedUser == null && (_client.auth.currentUser?.isAnonymous ?? true);

  @override
  String? get email => _client.auth.currentUser?.email;

  @override
  Future<bool> usernameAvailable(String name) => _guard(() async {
    final r = await _client.rpc('username_available', params: {'p_name': name.trim()});
    return r == true;
  });

  @override
  Future<void> upgradeGuest({required String email, required String password}) => _guard(() async {
    final problem = credentialsProblem(email, password);
    if (problem != null) throw OnlineException(problem);
    final user = _client.auth.currentUser;
    if (user == null) throw const OnlineException('Nicht angemeldet');
    if (!user.isAnonymous) throw const OnlineException('Du hast schon ein Konto.');
    try {
      final r = await _client.auth.updateUser(UserAttributes(email: email.trim()));
      if (r.user?.isAnonymous ?? true) {
        // „Confirm email“ ist in Supabase an: erst nach dem Klick auf den Link
        // in der Mail ist das Konto fertig.
        throw const OnlineException(
          'Wir haben dir eine Bestätigungs-Mail geschickt. Bitte den Link darin '
          'anklicken und danach hier nochmal „Konto erstellen“ tippen.',
        );
      }
      await _client.auth.updateUser(UserAttributes(password: password));
      await _client.auth.refreshSession();
    } on AuthException catch (e) {
      throw authError(e);
    }
  });

  @override
  Future<String> signInWithEmail({required String email, required String password}) => _guard(() async {
    _listenAuth();
    try {
      final r = await _client.auth.signInWithPassword(email: email.trim(), password: password);
      return r.user?.id ?? (throw const OnlineException('Anmeldung fehlgeschlagen'));
    } on AuthException catch (e) {
      throw authError(e);
    }
  });

  @override
  Future<void> sendPasswordReset(String email, {String? returnTo}) => _guard(() async {
    if (!looksLikeEmail(email.trim())) {
      throw const OnlineException('Bitte eine gültige E-Mail-Adresse eingeben');
    }
    try {
      await _client.auth.resetPasswordForEmail(email.trim(), redirectTo: returnTo);
    } on AuthException catch (e) {
      throw authError(e);
    }
  });

  @override
  Future<String> setPasswordFromLink(String link, String password) => _guard(() async {
    // Eigene, kurzlebige Verbindung: Geht etwas schief, bleibt die Anmeldung
    // auf diesem Gerät (Gast oder Konto) unverändert.
    final once = SupabaseClient(
      _url,
      _key,
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit, autoRefreshToken: false),
    );
    try {
      final Session session;
      try {
        session = (await once.auth.getSessionFromUrl(Uri.parse('https://link.invalid/#$link'))).session;
      } on AuthRetryableFetchException {
        throw const OnlineException('Keine Verbindung zum Server');
      } on AuthException catch (e) {
        debugPrint('Passwort-Link ungültig: $e');
        throw const LinkExpiredException();
      }
      try {
        await once.auth.updateUser(UserAttributes(password: password));
      } on AuthException catch (e) {
        throw authError(e);
      }
      return session.user.email ?? (throw const LinkExpiredException());
    } finally {
      await once.dispose();
    }
  });

  @override
  Future<void> signOut() => _guard(() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      debugPrint('Abmelden am Server fehlgeschlagen: $e');
    }
    await _store.remove(keySession);
  });

  @override
  Future<void> setAccount({required String username, String? skill}) => _guard(() async {
    final problem = usernameProblem(username);
    if (problem != null) throw OnlineException(problem);
    if (skill != null && !kSkills.contains(skill)) throw const OnlineException('Unbekannte Spielstärke');
    try {
      await _client.from('profiles').update({
        'username': username.trim(),
        'skill': ?skill,
      }).eq('id', _uid);
    } on PostgrestException catch (e) {
      if (e.code == '23505') throw const OnlineException('Dieser Login-Name ist schon vergeben.');
      rethrow;
    }
  });

  @override
  Future<CloudSave?> loadCloudSave() => _guard(() async {
    final r = await _client.from('cloud_saves').select().eq('user_id', _uid).maybeSingle();
    if (r == null) return null;
    return CloudSave(
      data: r['data'] as String,
      appVersion: r['app_version'] as String? ?? '',
      updatedAt: DateTime.tryParse(r['updated_at'] as String? ?? '')?.toLocal(),
    );
  });

  @override
  Future<DateTime?> cloudSaveTime() => _guard(() async {
    final r = await _client.from('cloud_saves').select('updated_at').eq('user_id', _uid).maybeSingle();
    return r == null ? null : DateTime.tryParse(r['updated_at'] as String? ?? '')?.toLocal();
  });

  @override
  Future<void> storeCloudSave(String data, {required String appVersion}) => _guard(() async {
    await _client.from('cloud_saves').upsert(
      {'user_id': _uid, 'data': data, 'app_version': appVersion},
      onConflict: 'user_id',
    );
  });

  @override
  Future<Set<String>> myEntitlements() => _guard(() async {
    final rows = await _client.rpc('my_entitlements');
    return {for (final r in rows as List) (r as Map)['product_id'] as String};
  });

  @override
  Future<String> grantPremium(String name, {int months = 0}) => _guard(() async {
    try {
      final r = await _client.rpc('admin_grant_premium', params: {'p_name': name.trim(), 'p_months': months});
      return r as String;
    } on PostgrestException catch (e) {
      if (e.code == '42501') throw const OnlineException('Nur der Besitzer darf Premium verschenken.');
      throw OnlineException(e.message);
    }
  });

  Map<String, dynamic> _map(Object? o) => (o as Map).cast<String, dynamic>();

  @override
  Future<OnlineProfile> myProfile() => _guard(
    () async => OnlineProfile.fromJson(
      await _client.from('profiles').select().eq('id', _uid).single(),
    ),
  );

  @override
  Future<void> updateName(String name) => _guard(() async {
    await _client.from('profiles').update({'name': name.trim()}).eq('id', _uid);
  });

  @override
  Future<void> updateProfile({
    String? name,
    String? country,
    int? avatarColor,
    String? avatar,
    String? bio,
    String? favoriteOpening,
  }) => _guard(() async {
    checkProfileUpdate(
        name: name, country: country, avatarColor: avatarColor, avatar: avatar,
        bio: bio, favoriteOpening: favoriteOpening);
    final values = <String, Object?>{
      'name': ?name?.trim(),
      if (country != null) 'country': country.isEmpty ? null : country,
      'avatar_color': ?avatarColor,
      'avatar': ?avatar,
      'bio': ?bio?.trim(),
      'favorite_opening': ?favoriteOpening,
    };
    if (values.isEmpty) return;
    await _client.from('profiles').update(values).eq('id', _uid);
  });

  @override
  Future<OnlineProfile?> findByFriendCode(String code) => _guard(() async {
    final r = await _client
        .from('profiles')
        .select()
        .eq('friend_code', code.trim().toUpperCase())
        .maybeSingle();
    return r == null ? null : OnlineProfile.fromJson(r);
  });

  @override
  Future<List<OnlineProfile>> profilesByIds(Iterable<String> ids) =>
      _guard(() async {
        final list = ids.toSet().toList();
        if (list.isEmpty) return const <OnlineProfile>[];
        return [
          for (final r
              in await _client.from('profiles').select().inFilter('id', list))
            OnlineProfile.fromJson(r),
        ];
      });

  @override
  Future<List<FriendEntry>> friends() => _guard(() async {
    final rows = await _client
        .from('friendships')
        .select()
        .or('requester.eq.$_uid,addressee.eq.$_uid');
    final others = [
      for (final r in rows)
        r['requester'] == _uid
            ? r['addressee'] as String
            : r['requester'] as String,
    ];
    final profiles = {for (final p in await profilesByIds(others)) p.id: p};
    return [
      for (final r in rows)
        if (profiles[r['requester'] == _uid
                ? r['addressee']
                : r['requester']] !=
            null)
          FriendEntry(
            id: r['id'] as String,
            other:
                profiles[r['requester'] == _uid
                    ? r['addressee']
                    : r['requester']]!,
            accepted: r['status'] == 'accepted',
            incoming: r['addressee'] == _uid,
          ),
    ];
  });

  @override
  Future<void> sendFriendRequest(String otherId) => _guard(() async {
    if (otherId == _uid) throw const OnlineException('Das bist du selbst');
    await _client.from('friendships').insert({
      'requester': _uid,
      'addressee': otherId,
    });
  });

  @override
  Future<void> acceptFriend(String friendshipId) => _guard(() async {
    await _client
        .from('friendships')
        .update({'status': 'accepted'})
        .eq('id', friendshipId);
  });

  @override
  Future<void> removeFriend(String friendshipId) => _guard(() async {
    await _client.from('friendships').delete().eq('id', friendshipId);
  });

  @override
  Future<List<OnlineClan>> clans({String query = ''}) => _guard(() async {
    var q = _client.from('clans').select('*, clan_members(count)');
    final s = query.trim().replaceAll(RegExp(r'[,()%*]'), '');
    if (s.isNotEmpty) q = q.or('name.ilike.*$s*,tag.ilike.*$s*');
    return [
      for (final r in await q.order('created_at', ascending: false).limit(50))
        OnlineClan.fromJson(r),
    ];
  });

  @override
  Future<OnlineClan?> myClan() => _guard(() async {
    final r = await _client
        .from('clan_members')
        .select('clan_id')
        .eq('player_id', _uid)
        .maybeSingle();
    if (r == null) return null;
    final c = await _client
        .from('clans')
        .select('*, clan_members(count)')
        .eq('id', r['clan_id'] as String)
        .maybeSingle();
    return c == null ? null : OnlineClan.fromJson(c);
  });

  @override
  Future<List<ClanMemberEntry>> clanMembers(String clanId) => _guard(() async {
    final rows = await _client
        .from('clan_members')
        .select()
        .eq('clan_id', clanId);
    final profiles = {
      for (final p in await profilesByIds([
        for (final r in rows) r['player_id'] as String,
      ]))
        p.id: p,
    };
    return [
      for (final r in rows)
        if (profiles[r['player_id']] != null)
          ClanMemberEntry(profiles[r['player_id']]!, r['role'] as String),
    ]..sort((a, b) => b.player.rating.compareTo(a.player.rating));
  });

  @override
  Future<OnlineClan> createClan({
    required String name,
    required String tag,
    String motto = '',
    int? color,
    bool open = true,
  }) => _guard(() async {
    final r = await _client.rpc(
      'create_clan',
      params: {
        'p_name': name,
        'p_tag': tag,
        'p_motto': motto,
        // Ohne Alpha-Anteil, damit es in eine Datenbank-Zahl (integer) passt.
        'p_color': color == null ? null : color & 0xFFFFFF,
        'p_open': open,
      },
    );
    return OnlineClan.fromJson({
      ..._map(r),
      'clan_members': [
        {'count': 1},
      ],
    });
  });

  @override
  Future<void> joinClan(String clanId) => _guard(
    () async => await _client.rpc('join_clan', params: {'p_clan': clanId}),
  );

  /// Rückmeldung der Tester (SQL 022). Mit Anmeldung, damit der Absender
  /// bekannt ist; Gäste ohne Verbindung nutzen [sendFeedbackAnonymous].
  Future<void> sendFeedback(Map<String, dynamic> params) =>
      _guard(() async => await _client.rpc('send_feedback', params: params));

  /// Rückmeldung ohne Anmeldung (nur mit dem öffentlichen Schlüssel).
  static Future<void> sendFeedbackAnonymous(Map<String, dynamic> params) async {
    final client = SupabaseClient(supabaseUrl, supabaseKey);
    try {
      await client.rpc('send_feedback', params: params);
    } on PostgrestException catch (e) {
      throw OnlineException(e.message);
    } finally {
      await client.dispose();
    }
  }

  @override
  Future<void> deleteAccount() => _guard(() async {
    await _client.rpc('delete_my_account');
    try {
      await _client.auth.signOut();
    } catch (_) {
      // Konto ist schon weg, lokale Abmeldung reicht.
    }
    await _store.remove(keySession);
  });

  @override
  Future<void> leaveClan() => _guard(() async {
    await _client.rpc('leave_clan');
  });

  @override
  Future<void> setClanRole(String playerId, String role) => _guard(() async {
    await _client.rpc('set_clan_role', params: {'p_player': playerId, 'p_role': role});
  });

  @override
  Future<void> kickClanMember(String playerId) => _guard(() async {
    await _client.rpc('kick_clan_member', params: {'p_player': playerId});
  });

  @override
  Future<void> transferClan(String playerId) => _guard(() async {
    await _client.rpc('transfer_clan', params: {'p_player': playerId});
  });

  @override
  Future<OnlineClan> updateClan({required String motto, int? color, required bool open}) =>
      _guard(() async {
        final r = await _client.rpc(
          'update_clan',
          params: {
            'p_motto': motto,
            // Ohne Alpha-Anteil, damit es in eine Datenbank-Zahl (integer) passt.
            'p_color': color == null ? null : color & 0xFFFFFF,
            'p_open': open,
          },
        );
        final c = OnlineClan.fromJson(_map(r));
        return (await myClan()) ?? c;
      });

  @override
  Future<OnlineGame> createGame({
    required String color,
    required int initialMs,
    int incrementMs = 0,
    String? invitedId,
  }) => _guard(
    () async => OnlineGame.fromJson(
      _map(
        await _client.rpc(
          'create_game',
          params: {
            'p_color': color,
            'p_initial_ms': initialMs,
            'p_increment_ms': incrementMs,
            'p_invited': invitedId,
          },
        ),
      ),
    ),
  );

  @override
  Future<List<OnlineGame>> openGames() => _guard(
    () async => [
      for (final r
          in await _client
              .from('games')
              .select()
              .eq('status', 'waiting')
              .neq('created_by', _uid)
              .or('invited_id.is.null,invited_id.eq.$_uid')
              .order('created_at', ascending: false)
              .limit(30))
        OnlineGame.fromJson(r),
    ],
  );

  @override
  Future<List<OnlineGame>> myGames() => _guard(
    () async => [
      for (final r
          in await _client
              .from('games')
              .select()
              .or(
                'and(status.eq.waiting,created_by.eq.$_uid),'
                'and(status.eq.active,or(white_id.eq.$_uid,black_id.eq.$_uid))',
              )
              .order('created_at', ascending: false)
              .limit(30))
        OnlineGame.fromJson(r),
    ],
  );

  @override
  Future<OnlineGame> game(String id) => _guard(
    () async => OnlineGame.fromJson(
      await _client.from('games').select().eq('id', id).single(),
    ),
  );

  @override
  Future<OnlineGame> joinGame(String id) => _guard(
    () async => OnlineGame.fromJson(
      _map(await _client.rpc('join_game', params: {'p_game': id})),
    ),
  );

  @override
  Future<OnlineGame> playMove(
    String id,
    String uci,
    int ply, {
    String? endResult,
    String? endReason,
  }) => _guard(
    () async => OnlineGame.fromJson(
      _map(
        await _client.rpc(
          'play_move',
          params: {
            'p_game': id,
            'p_uci': uci,
            'p_ply': ply,
            'p_end_result': endResult,
            'p_end_reason': endReason,
          },
        ),
      ),
    ),
  );

  @override
  Future<OnlineGame> resign(String id) => _guard(
    () async => OnlineGame.fromJson(
      _map(await _client.rpc('resign_game', params: {'p_game': id})),
    ),
  );

  @override
  Future<List<OnlineGame>> friendGames() => _guard(
    () async => [
      for (final r
          in await _client
              .from('games')
              .select()
              .eq('status', 'active')
              .neq('white_id', _uid)
              .neq('black_id', _uid)
              .order('last_move_at', ascending: false)
              .limit(30))
        OnlineGame.fromJson(r),
    ],
  );

  @override
  Future<List<SpeedRating>> playerRatings(String playerId) => _guard(
    () async => [
      for (final r
          in await _client
              .from('player_ratings')
              .select()
              .eq('player_id', playerId))
        SpeedRating.fromJson(r),
    ],
  );

  @override
  Future<List<SpeedRating>> playerRatingsOf(Iterable<String> playerIds) => _guard(
    () async => [
      for (final r
          in await _client
              .from('player_ratings')
              .select()
              .inFilter('player_id', playerIds.toList()))
        SpeedRating.fromJson(r),
    ],
  );

  @override
  Future<List<OnlineGame>> playerGames(String playerId, {int limit = 20}) =>
      _guard(
        () async => [
          for (final r
              in await _client
                  .from('games')
                  .select()
                  .eq('status', 'finished')
                  .or('white_id.eq.$playerId,black_id.eq.$playerId')
                  .order('ended_at', ascending: false)
                  .limit(limit))
            OnlineGame.fromJson(r),
        ],
      );

  @override
  Future<List<OnlineArena>> arenas() => _guard(
    () async => [
      for (final r
          in await _client
              .from('arenas')
              .select('*, arena_players(count)')
              .gt(
                'ends_at',
                DateTime.now()
                    .toUtc()
                    .subtract(const Duration(hours: 2))
                    .toIso8601String(),
              )
              .order('starts_at', ascending: true))
        OnlineArena.fromJson(r),
    ],
  );

  @override
  Future<OnlineArena> createArena({
    required String name,
    required int initialMs,
    int incrementMs = 0,
    required int minutes,
    int startInMinutes = 2,
  }) => _guard(
    () async => OnlineArena.fromJson(
      _map(
        await _client.rpc(
          'create_arena',
          params: {
            'p_name': name,
            'p_initial_ms': initialMs,
            'p_increment_ms': incrementMs,
            'p_minutes': minutes,
            'p_start_in_minutes': startInMinutes,
          },
        ),
      ),
    ),
  );

  @override
  Future<void> joinArena(String arenaId) =>
      _guard(() => _client.rpc('join_arena', params: {'p_arena': arenaId}));

  @override
  Future<void> leaveArena(String arenaId) =>
      _guard(() => _client.rpc('leave_arena', params: {'p_arena': arenaId}));

  @override
  Future<List<ArenaStanding>> arenaStandings(String arenaId) => _guard(
    () async => [
      for (final r
          in await _client
              .from('arena_players')
              .select('*, profiles(*)')
              .eq('arena_id', arenaId)
              .order('score', ascending: false)
              .order('wins', ascending: false))
        ArenaStanding(
          player: OnlineProfile.fromJson(_map(r['profiles'])),
          score: (r['score'] as num).toInt(),
          games: (r['games'] as num).toInt(),
          wins: (r['wins'] as num).toInt(),
          streak: (r['streak'] as num).toInt(),
          searching: r['searching_since'] != null,
          clanId: r['clan_id'] as String?,
        ),
    ],
  );

  @override
  Future<OnlineGame?> arenaPair(String arenaId) => _guard(() async {
    final r = await _client.rpc('arena_pair', params: {'p_arena': arenaId});
    if (r is! Map || r['id'] == null) return null;
    return OnlineGame.fromJson(_map(r));
  });

  @override
  Future<GameEmote> sendEmote(String gameId, int code) => _guard(
    () async => GameEmote.fromJson(
      _map(await _client.rpc('send_game_emote', params: {'p_game': gameId, 'p_code': code})),
    ),
  );

  @override
  Future<List<GameEmote>> gameEmotes(String gameId, {int afterId = 0}) => _guard(
    () async => [
      for (final r
          in await _client
              .from('game_emotes')
              .select()
              .eq('game_id', gameId)
              .gt('id', afterId)
              .order('id', ascending: true)
              .limit(50))
        GameEmote.fromJson(r),
    ],
  );

  @override
  Future<void> submitPuzzleScore({
    required int rating,
    required int bestRating,
    required int solved,
    required int rushBest,
  }) => _guard(() async {
    await _client.rpc('submit_puzzle_score', params: {
      'p_rating': rating,
      'p_best': bestRating,
      'p_solved': solved,
      'p_rush': rushBest,
    });
  });

  @override
  Future<List<LeaderEntry>> leaderboard(
    LeaderBoard board, {
    LeaderScope scope = LeaderScope.world,
    int top = 50,
  }) => _guard(() async {
    final rows = await _client.rpc('leaderboard', params: {
      'p_board': board.sql,
      'p_scope': scope.name,
      'p_top': top,
    });
    return [for (final r in rows as List) LeaderEntry.fromJson(_map(r))];
  });

  @override
  Future<List<ClanRankEntry>> clanLeaderboard({int top = 50}) => _guard(() async {
    final rows = await _client.rpc('clan_leaderboard', params: {'p_top': top});
    return [for (final r in rows as List) ClanRankEntry.fromJson(_map(r))];
  });

  // ---------------------------------------------- Turnier unter Freunden (015)

  @override
  Future<OnlineTournament> createTournament({
    required String name,
    required int initialMs,
    int incrementMs = 0,
    int maxPlayers = 8,
  }) => _guard(() async => OnlineTournament.fromJson(
    (await _client.rpc('create_tournament', params: {
      'p_name': name,
      'p_initial_ms': initialMs,
      'p_increment_ms': incrementMs,
      'p_max': maxPlayers,
    })) as Map<String, dynamic>,
  ));

  @override
  Future<void> joinTournament(String id) =>
      _guard(() async => _client.rpc('join_tournament', params: {'p_t': id}));

  @override
  Future<void> leaveTournament(String id) =>
      _guard(() async => _client.rpc('leave_tournament', params: {'p_t': id}));

  @override
  Future<void> cancelTournament(String id) =>
      _guard(() async => _client.rpc('cancel_tournament', params: {'p_t': id}));

  @override
  Future<void> startTournament(String id) =>
      _guard(() async => _client.rpc('start_tournament', params: {'p_t': id}));

  @override
  Future<List<OnlineTournament>> friendTournaments() => _guard(() async => [
    for (final r in (await _client.rpc('friend_tournaments') as List).cast<Map<String, dynamic>>())
      OnlineTournament.fromJson(r),
  ]);

  @override
  Future<OnlineTournament?> tournament(String id) => _guard(() async {
    final r = await _client.from('tournaments').select().eq('id', id).maybeSingle();
    return r == null ? null : OnlineTournament.fromJson(r);
  });

  @override
  Future<List<TournamentStanding>> tournamentStandings(String id) => _guard(() async {
    final rows = await _client
        .from('tournament_players')
        .select('*, profiles(*)')
        .eq('tournament_id', id)
        .order('score', ascending: false)
        .order('wins', ascending: false)
        .order('joined_at', ascending: true);
    return [
      for (final r in rows)
        TournamentStanding(
          player: OnlineProfile.fromJson(r['profiles'] as Map<String, dynamic>),
          score: (r['score'] as num).toInt(),
          games: (r['games'] as num).toInt(),
          wins: (r['wins'] as num).toInt(),
          joinedAt: DateTime.tryParse(r['joined_at'] as String? ?? ''),
        ),
    ];
  });

  @override
  Future<List<TournamentPairing>> tournamentPairings(String id) => _guard(() async => [
    for (final r in await _client
        .from('tournament_pairings')
        .select()
        .eq('tournament_id', id)
        .order('round', ascending: true))
      TournamentPairing.fromJson(r),
  ]);

  @override
  Future<OnlineGame> tournamentPlay(String pairingId) => _guard(() async => OnlineGame.fromJson(
    (await _client.rpc('tournament_play', params: {'p_pairing': pairingId})) as Map<String, dynamic>,
  ));

  @override
  Future<void> tournamentForfeit(String pairingId, {String? winnerId}) => _guard(() async =>
      _client.rpc('tournament_forfeit', params: {'p_pairing': pairingId, 'p_winner': winnerId}));

  @override
  Future<OnlineArena> createClanDuel({
    required String otherClanId,
    required int initialMs,
    int incrementMs = 0,
    required int minutes,
  }) => _guard(
    () async => OnlineArena.fromJson(
      _map(
        await _client.rpc(
          'create_clan_duel',
          params: {
            'p_other': otherClanId,
            'p_initial_ms': initialMs,
            'p_increment_ms': incrementMs,
            'p_minutes': minutes,
          },
        ),
      ),
    ),
  );

  @override
  Future<OnlineArena> answerClanDuel(String arenaId, {required bool accept}) => _guard(
    () async => OnlineArena.fromJson(
      _map(
        await _client.rpc(
          'answer_clan_duel',
          params: {'p_arena': arenaId, 'p_accept': accept},
        ),
      ),
    ),
  );

  @override
  Future<List<OnlineArena>> clanDuels(String clanId) => _guard(
    () async => [
      for (final r
          in await _client
              .from('arenas')
              .select('*, arena_players(count)')
              .or('clan_a.eq.$clanId,clan_b.eq.$clanId')
              .gt(
                'ends_at',
                DateTime.now().toUtc().subtract(const Duration(days: 7)).toIso8601String(),
              )
              .order('created_at', ascending: false)
              .limit(30))
        OnlineArena.fromJson(r),
    ],
  );

  @override
  Future<OnlineGame> offerDraw(String id) => _guard(
    () async => OnlineGame.fromJson(
      _map(await _client.rpc('offer_draw', params: {'p_game': id})),
    ),
  );

  @override
  Future<OnlineGame> answerDraw(String id, {required bool accept}) => _guard(
    () async => OnlineGame.fromJson(
      _map(
        await _client.rpc(
          'answer_draw',
          params: {'p_game': id, 'p_accept': accept},
        ),
      ),
    ),
  );

  // ---------------------------------------------- Bots (023)

  @override
  Future<OnlineGame> botFill(String gameId) => _guard(
    () async => OnlineGame.fromJson(
      _map(await _client.rpc('bot_fill', params: {'p_game': gameId})),
    ),
  );

  @override
  Future<BotInfo?> botInfo(String gameId) => _guard(() async {
    final r = await _client.rpc('bot_info', params: {'p_game': gameId});
    final rows = r is List ? r : const [];
    if (rows.isEmpty) return null;
    return BotInfo.fromJson(_map(rows.first));
  });

  @override
  Future<OnlineGame> botMove(
    String gameId,
    String uci,
    int ply, {
    required int thinkMs,
    String? endResult,
    String? endReason,
  }) => _guard(
    () async => OnlineGame.fromJson(
      _map(
        await _client.rpc(
          'bot_move',
          params: {
            'p_game': gameId,
            'p_uci': uci,
            'p_ply': ply,
            'p_think_ms': thinkMs,
            'p_end_result': endResult,
            'p_end_reason': endReason,
          },
        ),
      ),
    ),
  );

  @override
  Future<OnlineGame> botResign(String gameId) => _guard(
    () async => OnlineGame.fromJson(
      _map(await _client.rpc('bot_resign', params: {'p_game': gameId})),
    ),
  );

  @override
  Future<OnlineGame> botAnswerDraw(String gameId, {required bool accept}) => _guard(
    () async => OnlineGame.fromJson(
      _map(
        await _client.rpc(
          'bot_answer_draw',
          params: {'p_game': gameId, 'p_accept': accept},
        ),
      ),
    ),
  );

  @override
  Future<void> botEmote(String gameId, int code) => _guard(
    () async => await _client.rpc('bot_emote', params: {'p_game': gameId, 'p_code': code}),
  );

  @override
  Future<OnlineGame> botClaimTimeout(String gameId) => _guard(
    () async => OnlineGame.fromJson(
      _map(await _client.rpc('bot_claim_timeout', params: {'p_game': gameId})),
    ),
  );

  @override
  Future<BotSettings> botSettings() => _guard(() async {
    final r = await _client.rpc('admin_bot_settings');
    final rows = r is List ? r : [r];
    if (rows.isEmpty || rows.first == null) return const BotSettings();
    return BotSettings.fromJson(_map(rows.first));
  });

  @override
  Future<void> setBotSettings({
    required bool enabled,
    required int waitSeconds,
    required bool rated,
  }) => _guard(
    () async => await _client.rpc(
      'admin_set_bot_settings',
      params: {'p_enabled': enabled, 'p_wait': waitSeconds, 'p_rated': rated},
    ),
  );

  @override
  Future<bool> rankingBots() =>
      _guard(() async => await _client.rpc('admin_ranking_bots') == true);

  @override
  Future<void> setRankingBots(bool show) =>
      _guard(() => _client.rpc('admin_set_ranking_bots', params: {'p_show': show}));

  @override
  Future<List<FeedbackItem>> feedbackList() => _guard(() async {
    final rows = await _client.rpc('admin_feedback_list') as List;
    return [for (final r in rows) FeedbackItem.fromJson(_map(r))];
  });

  @override
  Future<int> openFeedback() =>
      _guard(() async => (await _client.rpc('admin_feedback_open') as num).toInt());

  @override
  Future<void> setFeedbackDone(int id, bool done) =>
      _guard(() => _client.rpc('admin_feedback_done', params: {'p_id': id, 'p_done': done}));

  @override
  Future<void> deleteFeedback(int id) =>
      _guard(() => _client.rpc('admin_feedback_delete', params: {'p_id': id}));

  @override
  Future<OnlineGame> claimTimeout(String id) => _guard(
    () async => OnlineGame.fromJson(
      _map(await _client.rpc('claim_timeout', params: {'p_game': id})),
    ),
  );

  @override
  Future<void> cancelGame(String id) => _guard(
    () async => await _client.rpc('cancel_game', params: {'p_game': id}),
  );

  @override
  Stream<OnlineGame> watchGame(String id) {
    late final RealtimeChannel channel;
    final controller = StreamController<OnlineGame>(
      onCancel: () => _client.removeChannel(channel),
    );
    channel = _client
        .channel('game-$id')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'games',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: id,
          ),
          callback: (payload) {
            try {
              controller.add(OnlineGame.fromJson(payload.newRecord));
            } catch (e) {
              debugPrint('Echtzeit-Daten unlesbar: $e');
            }
          },
        )
        .subscribe();
    return controller.stream;
  }

  @override
  Future<OnlineGame> quickMatch({
    required int initialMs,
    int incrementMs = 0,
  }) => _guard(
    () async => OnlineGame.fromJson(
      _map(
        await _client.rpc(
          'quick_match',
          params: {'p_initial_ms': initialMs, 'p_increment_ms': incrementMs},
        ),
      ),
    ),
  );

  @override
  Future<List<OnlineMessage>> friendMessages(
    String friendId, {
    int limit = 100,
  }) => _guard(() async {
    final rows = await _client
        .from('messages')
        .select()
        .or(
          'and(from_id.eq.$_uid,to_id.eq.$friendId),and(from_id.eq.$friendId,to_id.eq.$_uid)',
        )
        .order('sent_at', ascending: false)
        .limit(limit);
    return [for (final r in rows.reversed) OnlineMessage.fromJson(r)];
  });

  @override
  Future<List<OnlineMessage>> clanMessages(String clanId, {int limit = 100}) =>
      _guard(() async {
        final rows = await _client
            .from('messages')
            .select()
            .eq('clan_id', clanId)
            .order('sent_at', ascending: false)
            .limit(limit);
        return [for (final r in rows.reversed) OnlineMessage.fromJson(r)];
      });

  @override
  Future<OnlineMessage> sendMessage({
    String? toId,
    String? clanId,
    required String text,
  }) => _guard(() async {
    final t = text.trim();
    if (t.isEmpty || t.length > OnlineMessage.maxLength) {
      throw const OnlineException('Nachricht: 1–300 Zeichen');
    }
    final r = await _client
        .from('messages')
        .insert({'from_id': _uid, 'to_id': toId, 'clan_id': clanId, 'text': t})
        .select()
        .single();
    return OnlineMessage.fromJson(r);
  });

  @override
  Future<void> reportMessage(String messageId) => _guard(
    () async =>
        await _client.rpc('report_message', params: {'p_message': messageId}),
  );

  @override
  Stream<OnlineMessage> watchMessages() {
    late final RealtimeChannel channel;
    final controller = StreamController<OnlineMessage>(
      onCancel: () => _client.removeChannel(channel),
    );
    channel = _client
        .channel('messages-${DateTime.now().microsecondsSinceEpoch}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            try {
              controller.add(OnlineMessage.fromJson(payload.newRecord));
            } catch (e) {
              debugPrint('Nachricht unlesbar: $e');
            }
          },
        )
        .subscribe();
    return controller.stream;
  }

  @override
  Future<void> dispose() async {
    await _authSub?.cancel();
    await _client.dispose();
  }
}
