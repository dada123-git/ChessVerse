/// Datenmodell für die späteren Online-Funktionen (noch NICHT aktiv).
///
/// Diese Klassen beschreiben, was später auf einem Server (Plan: Supabase,
/// siehe docs/online-plan.md) gespeichert wird. Heute gibt es keine
/// Verbindung, kein Konto und keine Zugangsdaten im Code.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../storage/key_value_store.dart';

/// Öffentliches Spielerprofil (später Tabelle `profiles`).
class OnlinePlayer {
  const OnlinePlayer({
    required this.id,
    required this.name,
    required this.rating,
    this.country = '',
    this.clanTag,
  });
  final String id;
  final String name;
  final int rating;
  final String country;
  final String? clanTag;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'rating': rating,
    'country': country,
    'clan_tag': clanTag,
  };
  static OnlinePlayer fromJson(Map<String, Object?> j) => OnlinePlayer(
    id: j['id'] as String,
    name: j['name'] as String,
    rating: (j['rating'] as num).toInt(),
    country: j['country'] as String? ?? '',
    clanTag: j['clan_tag'] as String?,
  );
}

enum ClanRole {
  leader('Leitung', 'Leader'),
  officer('Stellvertretung', 'Officer'),
  member('Mitglied', 'Member');

  const ClanRole(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

/// Clan bzw. Verein (später Tabellen `clans` und `clan_members`).
class Clan {
  const Clan({
    required this.id,
    required this.name,
    required this.tag,
    this.motto = '',
    this.colorValue = 0xFFD4B477,
    this.open = true,
    this.members = const [],
  });
  final String id;
  final String name;

  /// Kürzel, 2–5 Zeichen, z. B. „ROCH“.
  final String tag;
  final String motto;
  final int colorValue;

  /// Jeder darf beitreten (sonst auf Anfrage).
  final bool open;
  final List<ClanMember> members;

  static String? validate(String name, String tag) {
    if (name.trim().length < 3)
      return tx('Name: mindestens 3 Zeichen.', 'Name: at least 3 characters.');
    if (name.trim().length > 30)
      return tx('Name: höchstens 30 Zeichen.', 'Name: at most 30 characters.');
    if (!RegExp(r'^[A-Z0-9]{2,5}$').hasMatch(tag)) {
      return tx(
        'Kürzel: 2–5 Großbuchstaben oder Ziffern.',
        'Tag: 2–5 capital letters or digits.',
      );
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'tag': tag,
    'motto': motto,
    'color': colorValue,
    'open': open,
    'members': [for (final m in members) m.toJson()],
  };
  static Clan fromJson(Map<String, Object?> j) => Clan(
    id: j['id'] as String,
    name: j['name'] as String,
    tag: j['tag'] as String,
    motto: j['motto'] as String? ?? '',
    colorValue: (j['color'] as num?)?.toInt() ?? 0xFFD4B477,
    open: j['open'] as bool? ?? true,
    members: [
      for (final m in j['members'] as List? ?? const [])
        ClanMember.fromJson((m as Map).cast<String, Object?>()),
    ],
  );
}

class ClanMember {
  const ClanMember(this.playerId, this.role);
  final String playerId;
  final ClanRole role;
  Map<String, Object?> toJson() => {'player': playerId, 'role': role.name};
  static ClanMember fromJson(Map<String, Object?> j) => ClanMember(
    j['player'] as String,
    ClanRole.values.firstWhere(
      (r) => r.name == j['role'],
      orElse: () => ClanRole.member,
    ),
  );
}

enum FriendStatus { pending, accepted, blocked }

/// Freundschaft (später Tabelle `friendships`).
class Friendship {
  const Friendship(this.playerId, this.status);
  final String playerId;
  final FriendStatus status;
}

/// Chatnachricht (später Tabelle `messages`, nur unter Freunden/im Clan,
/// mit Melden-Funktion und Wortfilter).
class ChatMessage {
  const ChatMessage({
    required this.from,
    required this.text,
    required this.sent,
    this.clanId,
  });
  final String from;
  final String text;
  final DateTime sent;
  final String? clanId;

  static const maxLength = 300;
}

/// Spätere Server-Schnittstelle. Heute gibt es nur [OfflineBackend].
abstract class OnlineBackend {
  bool get available;
  Future<List<OnlinePlayer>> globalRanking({int limit = 100});
  Future<List<Clan>> searchClans(String query);
  Future<void> createClan(Clan clan);
  Future<List<OnlinePlayer>> friends();
  Future<void> sendMessage(ChatMessage message);
}

/// Platzhalter: keine Verbindung. Jede Schreib-Aktion meldet „bald online“.
class OfflineBackend implements OnlineBackend {
  const OfflineBackend();

  @override
  bool get available => false;

  @override
  Future<List<OnlinePlayer>> globalRanking({int limit = 100}) async => const [];

  @override
  Future<List<Clan>> searchClans(String query) async => const [];

  @override
  Future<void> createClan(Clan clan) => throw const OnlineUnavailable();

  @override
  Future<List<OnlinePlayer>> friends() async => const [];

  @override
  Future<void> sendMessage(ChatMessage message) =>
      throw const OnlineUnavailable();
}

class OnlineUnavailable implements Exception {
  const OnlineUnavailable();
  @override
  String toString() =>
      tx('Online-Funktionen kommen bald.', 'Online features are coming soon.');
}

/// Clan-Entwurf, nur auf dem Gerät gespeichert. Wird später beim ersten
/// Anmelden hochgeladen. Speicher: `chessverse.online.v1`.
class ClanDraftService extends ChangeNotifier {
  ClanDraftService(this._store);

  static ClanDraftService instance = ClanDraftService(MemoryStore());
  static const keyOnline = 'chessverse.online.v1';

  final KeyValueStore _store;
  Clan? draft;

  Future<void> load() async {
    try {
      final raw = await _store.read(keyOnline);
      if (raw != null) {
        final j = (jsonDecode(raw) as Map).cast<String, Object?>();
        final d = j['clanDraft'];
        draft = d == null
            ? null
            : Clan.fromJson((d as Map).cast<String, Object?>());
      }
    } catch (e) {
      debugPrint('Online-Entwurf nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<String?> saveDraft({
    required String name,
    required String tag,
    String motto = '',
    int colorValue = 0xFFD4B477,
    bool open = true,
  }) async {
    final t = tag.trim().toUpperCase();
    final error = Clan.validate(name, t);
    if (error != null) return error;
    draft = Clan(
      id: 'draft',
      name: name.trim(),
      tag: t,
      motto: motto.trim(),
      colorValue: colorValue,
      open: open,
      members: const [ClanMember('me', ClanRole.leader)],
    );
    notifyListeners();
    await _store.write(keyOnline, jsonEncode({'clanDraft': draft!.toJson()}));
    return null;
  }

  Future<void> deleteDraft() async {
    draft = null;
    notifyListeners();
    await _store.remove(keyOnline);
  }
}
