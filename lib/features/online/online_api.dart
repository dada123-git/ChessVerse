/// Schnittstelle zum Online-Server (Supabase) und Daten der Online-Welt.
///
/// [OnlineApi] beschreibt alles, was die App online kann. Es gibt zwei
/// Umsetzungen: [SupabaseOnlineApi] (echter Server, supabase_api.dart) und
/// [FakeOnlineApi] (im Speicher, für Tests). Die Regeln (Wertung, wer am Zug
/// ist, Uhr) prüft der Server in supabase/001_online.sql.
library;

import 'dart:async';
import 'dart:math';

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';
import '../rating/glicko.dart';
import '../rating/rating_book.dart';
import 'bot_brain.dart';
import '../../core/errors/error_texts.dart';

/// Öffentliches Online-Profil (Tabelle `profiles`).
/// Bedenkzeit als Text: „3+2“ oder bei Fernschach „3 Tage/Zug“.
String onlineTimeLabel(int initialMs, int incrementMs) {
  if (initialMs >= OnlineGame.dayMs) {
    final d = initialMs ~/ OnlineGame.dayMs;
    return tx(d == 1 ? '1 Tag/Zug' : '$d Tage/Zug', d == 1 ? '1 day/move' : '$d days/move');
  }
  return '${initialMs ~/ 60000}+${incrementMs ~/ 1000}';
}

class OnlineProfile {
  const OnlineProfile({
    required this.id,
    required this.name,
    required this.rating,
    this.gamesPlayed = 0,
    this.friendCode = '',
    this.country,
    this.avatarColor,
    this.avatar = '',
    this.bio = '',
    this.favoriteOpening = '',
    this.username,
    this.skill,
    this.isAdmin = false,
  });

  final String id;
  final String name;
  final int rating;
  final int gamesPlayed;
  final String friendCode;

  /// Ländercode (z. B. DE), null = keine Angabe.
  final String? country;

  /// Farbe als Index in kAvatarColors (0–5), null = Gold.
  final int? avatarColor;

  /// Symbol: '' (Anfangsbuchstabe) oder eine Figur (king, queen, rook, bishop, knight, pawn).
  final String avatar;

  /// Kurzer Text über sich (bis 140 Zeichen).
  final String bio;

  /// Lieblingseröffnung (ID aus library_content), '' = keine.
  final String favoriteOpening;

  /// Eindeutiger Login-Name (null = Gast ohne Konto).
  final String? username;

  /// Spielstärke laut Anmeldung: beginner, improver, advanced (null = keine).
  final String? skill;

  /// Besitzer-Konto (nur per SQL setzbar, siehe 021).
  final bool isAdmin;

  static const avatars = ['', 'king', 'queen', 'rook', 'bishop', 'knight', 'pawn'];
  static const bioMax = 140;

  static OnlineProfile fromJson(Map<String, dynamic> j) => OnlineProfile(
    id: j['id'] as String,
    name: j['name'] as String? ?? 'Spieler',
    rating: (j['rating'] as num?)?.toInt() ?? 1200,
    gamesPlayed: (j['games_played'] as num?)?.toInt() ?? 0,
    friendCode: j['friend_code'] as String? ?? '',
    country: j['country'] as String?,
    avatarColor: (j['avatar_color'] as num?)?.toInt(),
    avatar: j['avatar'] as String? ?? '',
    bio: j['bio'] as String? ?? '',
    favoriteOpening: j['favorite_opening'] as String? ?? '',
    username: j['username'] as String?,
    skill: j['skill'] as String?,
    isAdmin: j['is_admin'] == true,
  );

  static const _keep = Object();

  OnlineProfile copyWith({
    String? name,
    int? rating,
    int? gamesPlayed,
    Object? country = _keep,
    Object? avatarColor = _keep,
    String? avatar,
    String? bio,
    String? favoriteOpening,
    Object? username = _keep,
    Object? skill = _keep,
  }) =>
      OnlineProfile(
        id: id,
        name: name ?? this.name,
        rating: rating ?? this.rating,
        gamesPlayed: gamesPlayed ?? this.gamesPlayed,
        friendCode: friendCode,
        country: identical(country, _keep) ? this.country : country as String?,
        avatarColor: identical(avatarColor, _keep) ? this.avatarColor : avatarColor as int?,
        avatar: avatar ?? this.avatar,
        bio: bio ?? this.bio,
        favoriteOpening: favoriteOpening ?? this.favoriteOpening,
        username: identical(username, _keep) ? this.username : username as String?,
        skill: identical(skill, _keep) ? this.skill : skill as String?,
        isAdmin: isAdmin,
      );
}

/// Login-Name: 3–20 Zeichen. Erlaubt: Buchstaben (auch Umlaute und ß),
/// Ziffern, Leerzeichen, _ . und -. Kein Leerzeichen am Anfang/Ende und
/// keine zwei Leerzeichen hintereinander (wie SQL 020).
final kUsernamePattern = RegExp(r'^[A-Za-z0-9À-ÖØ-öø-ÿ_ .\-]{3,20}$');

/// Spielstärken zur Auswahl bei der Anmeldung.
const kSkills = ['beginner', 'improver', 'advanced'];

/// Prüft einen Login-Namen. Liefert einen Fehlertext oder null.
String? usernameProblem(String name) {
  final n = name.trim();
  if (n.length < 3) return 'Mindestens 3 Zeichen';
  if (n.length > 20) return 'Höchstens 20 Zeichen';
  if (n.contains('  ')) return 'Keine zwei Leerzeichen hintereinander';
  if (!kUsernamePattern.hasMatch(n)) {
    return 'Erlaubt sind Buchstaben, Ziffern, Leerzeichen und _ . -';
  }
  return null;
}

bool looksLikeEmail(String s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);

/// Prüft E-Mail und Passwort vor dem Senden. Liefert einen Fehlertext oder null.
String? credentialsProblem(String email, String password) {
  if (!looksLikeEmail(email.trim())) {
    return 'Bitte eine gültige E-Mail-Adresse eingeben';
  }
  if (password.length < 8) return 'Passwort: mindestens 8 Zeichen';
  return null;
}

/// Gespeicherter Spielstand im Konto.
class CloudSave {
  const CloudSave({required this.data, required this.appVersion, this.updatedAt});

  /// Gleiches Format wie die Datensicherung (exportBackup).
  final String data;
  final String appVersion;
  final DateTime? updatedAt;
}

/// Neue Profilwerte prüfen (wie der Server, 001/014). Wirft [OnlineException].
void checkProfileUpdate({
  String? name,
  String? country,
  int? avatarColor,
  String? avatar,
  String? bio,
  String? favoriteOpening,
}) {
  if (name != null && (name.trim().isEmpty || name.trim().length > 24)) {
    throw const OnlineException('Name: 1–24 Zeichen');
  }
  if (country != null && country.isNotEmpty && !RegExp(r'^[A-Z]{2}$').hasMatch(country)) {
    throw const OnlineException('Unbekanntes Land');
  }
  if (avatarColor != null && (avatarColor < 0 || avatarColor > 5)) {
    throw const OnlineException('Unbekannte Farbe');
  }
  if (avatar != null && !OnlineProfile.avatars.contains(avatar)) {
    throw const OnlineException('Unbekanntes Symbol');
  }
  if (bio != null && bio.length > OnlineProfile.bioMax) {
    throw const OnlineException('Text: höchstens 140 Zeichen');
  }
  if (favoriteOpening != null && !RegExp(r'^[a-z0-9_]{0,32}$').hasMatch(favoriteOpening)) {
    throw const OnlineException('Unbekannte Eröffnung');
  }
}

/// Eine Freundschaft oder Anfrage aus Sicht des angemeldeten Spielers.
class FriendEntry {
  const FriendEntry({
    required this.id,
    required this.other,
    required this.accepted,
    required this.incoming,
  });

  /// ID der Zeile in `friendships`.
  final String id;
  final OnlineProfile other;
  final bool accepted;

  /// true = der andere hat die Anfrage geschickt.
  final bool incoming;
}

/// Clan (Tabelle `clans`).
class OnlineClan {
  const OnlineClan({
    required this.id,
    required this.name,
    required this.tag,
    this.motto = '',
    this.color,
    this.open = true,
    required this.ownerId,
    this.memberCount = 0,
  });

  final String id;
  final String name;
  final String tag;
  final String motto;
  final int? color;
  final bool open;
  final String ownerId;
  final int memberCount;

  OnlineClan copyWith({String? motto, int? color, bool? open, String? ownerId}) => OnlineClan(
    id: id,
    name: name,
    tag: tag,
    motto: motto ?? this.motto,
    color: color ?? this.color,
    open: open ?? this.open,
    ownerId: ownerId ?? this.ownerId,
    memberCount: memberCount,
  );

  static OnlineClan fromJson(Map<String, dynamic> j) {
    var count = 0;
    final members = j['clan_members'];
    if (members is List && members.isNotEmpty && members.first is Map) {
      count =
          ((members.first as Map)['count'] as num?)?.toInt() ?? members.length;
    }
    return OnlineClan(
      id: j['id'] as String,
      name: j['name'] as String,
      tag: j['tag'] as String,
      motto: j['motto'] as String? ?? '',
      // Gespeichert ohne Alpha-Anteil (0xRRGGBB).
      color: j['color'] == null
          ? null
          : (j['color'] as num).toInt() | 0xFF000000,
      open: j['open'] as bool? ?? true,
      ownerId: j['owner_id'] as String,
      memberCount: count,
    );
  }
}

class ClanMemberEntry {
  const ClanMemberEntry(this.player, this.role);
  final OnlineProfile player;

  /// leader, officer oder member
  final String role;
}

/// Arena-Turnier (Tabelle `arenas`).
class OnlineArena {
  const OnlineArena({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.initialMs,
    required this.incrementMs,
    required this.startsAt,
    required this.endsAt,
    this.players = 0,
    this.clanA,
    this.clanB,
    this.duelStatus,
    this.createdAt,
  });

  final String id;
  final String name;
  final String createdBy;
  final int initialMs;
  final int incrementMs;
  final DateTime startsAt;
  final DateTime endsAt;
  final int players;

  /// Clan-Duell (008): herausfordernder Clan, herausgeforderter Clan,
  /// Status pending/accepted/declined. Bei normalen Arenen null.
  final String? clanA;
  final String? clanB;
  final String? duelStatus;
  final DateTime? createdAt;

  bool get isDuel => clanA != null;
  bool get accepted => duelStatus == 'accepted';

  /// Offene Herausforderung (noch nicht angenommen, jünger als 24 Stunden).
  bool pending(DateTime now) =>
      duelStatus == 'pending' &&
      (createdAt == null || now.difference(createdAt!) < const Duration(hours: 24));

  OnlineArena copyWith({DateTime? startsAt, DateTime? endsAt, String? duelStatus}) => OnlineArena(
    id: id,
    name: name,
    createdBy: createdBy,
    initialMs: initialMs,
    incrementMs: incrementMs,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    players: players,
    clanA: clanA,
    clanB: clanB,
    duelStatus: duelStatus ?? this.duelStatus,
    createdAt: createdAt,
  );

  String get timeLabel => '${initialMs ~/ 60000}+${incrementMs ~/ 1000}';
  int get minutes => endsAt.difference(startsAt).inMinutes;
  bool upcoming(DateTime now) => now.isBefore(startsAt);
  bool running(DateTime now) => !now.isBefore(startsAt) && now.isBefore(endsAt);
  bool over(DateTime now) => !now.isBefore(endsAt);

  static OnlineArena fromJson(Map<String, dynamic> j) {
    final count = j['arena_players'];
    return OnlineArena(
      id: j['id'] as String,
      name: j['name'] as String,
      createdBy: j['created_by'] as String,
      initialMs: (j['initial_ms'] as num).toInt(),
      incrementMs: (j['increment_ms'] as num?)?.toInt() ?? 0,
      startsAt: DateTime.parse(j['starts_at'] as String).toLocal(),
      endsAt: DateTime.parse(j['ends_at'] as String).toLocal(),
      players: count is List && count.isNotEmpty
          ? ((count.first as Map)['count'] as num).toInt()
          : 0,
      clanA: j['clan_a'] as String?,
      clanB: j['clan_b'] as String?,
      duelStatus: j['duel_status'] as String?,
      createdAt: j['created_at'] == null ? null : DateTime.parse(j['created_at'] as String).toLocal(),
    );
  }
}

/// Kurznachricht in einer Partie (011): nur feste Sätze.
class GameEmote {
  const GameEmote({
    required this.id,
    required this.gameId,
    required this.playerId,
    required this.code,
    this.sentAt,
  });
  final int id;
  final String gameId;
  final String playerId;
  final int code;
  final DateTime? sentAt;

  String get text => emoteText(code);

  static GameEmote fromJson(Map<String, dynamic> j) => GameEmote(
    id: (j['id'] as num).toInt(),
    gameId: j['game_id'] as String,
    playerId: j['player_id'] as String,
    code: (j['code'] as num).toInt(),
    sentAt: j['sent_at'] == null ? null : DateTime.tryParse(j['sent_at'] as String),
  );
}

/// Die festen Sätze (Nummer 0–5).
const emoteCount = 6;
String emoteText(int code) => switch (code) {
  0 => tx('Viel Glück!', 'Good luck!'),
  1 => tx('Gut gespielt!', 'Well played!'),
  2 => tx('Schöner Zug!', 'Nice move!'),
  3 => tx('Ups!', 'Oops!'),
  4 => tx('Danke!', 'Thanks!'),
  _ => tx('Bis bald!', 'See you!'),
};

/// Rätsel-Bestwerte eines Spielers (Tabelle `puzzle_scores`, 013).
class PuzzleScore {
  const PuzzleScore({
    required this.player,
    required this.rating,
    required this.bestRating,
    required this.solved,
    required this.rushBest,
    this.updatedAt,
  });
  final OnlineProfile player;
  final int rating;
  final int bestRating;
  final int solved;
  final int rushBest;
  final DateTime? updatedAt;
}

enum TournamentStatus { open, running, finished, cancelled }

/// Turnier unter Freunden (Tabelle `tournaments`, 015): jeder gegen jeden.
class OnlineTournament {
  const OnlineTournament({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.initialMs,
    required this.incrementMs,
    required this.maxPlayers,
    required this.status,
    this.createdAt,
    this.startedAt,
    this.endedAt,
  });
  final String id;
  final String name;
  final String createdBy;
  final int initialMs;
  final int incrementMs;
  final int maxPlayers;
  final TournamentStatus status;
  final DateTime? createdAt;
  final DateTime? startedAt;
  final DateTime? endedAt;

  String get timeLabel => onlineTimeLabel(initialMs, incrementMs);
  static const minPlayers = 3;
  static const maxPlayersLimit = 8;

  static OnlineTournament fromJson(Map<String, dynamic> j) {
    DateTime? date(Object? v) => v == null ? null : DateTime.tryParse(v as String);
    return OnlineTournament(
      id: j['id'] as String,
      name: j['name'] as String,
      createdBy: j['created_by'] as String,
      initialMs: (j['initial_ms'] as num).toInt(),
      incrementMs: (j['increment_ms'] as num?)?.toInt() ?? 0,
      maxPlayers: (j['max_players'] as num?)?.toInt() ?? 8,
      status: TournamentStatus.values.firstWhere((s) => s.name == j['status'],
          orElse: () => TournamentStatus.cancelled),
      createdAt: date(j['created_at']),
      startedAt: date(j['started_at']),
      endedAt: date(j['ended_at']),
    );
  }

  OnlineTournament copyWith({TournamentStatus? status, DateTime? startedAt, DateTime? endedAt}) =>
      OnlineTournament(
        id: id,
        name: name,
        createdBy: createdBy,
        initialMs: initialMs,
        incrementMs: incrementMs,
        maxPlayers: maxPlayers,
        status: status ?? this.status,
        createdAt: createdAt,
        startedAt: startedAt ?? this.startedAt,
        endedAt: endedAt ?? this.endedAt,
      );
}

/// Platz in einem Turnier unter Freunden.
class TournamentStanding {
  const TournamentStanding({
    required this.player,
    required this.score,
    required this.games,
    required this.wins,
    this.joinedAt,
  });
  final OnlineProfile player;
  final int score;
  final int games;
  final int wins;
  final DateTime? joinedAt;
}

/// Paarung im Turnier unter Freunden.
class TournamentPairing {
  const TournamentPairing({
    required this.id,
    required this.tournamentId,
    required this.round,
    required this.whiteId,
    required this.blackId,
    this.gameId,
    this.result,
    this.forfeit = false,
  });
  final String id;
  final String tournamentId;
  final int round;
  final String whiteId;
  final String blackId;
  final String? gameId;
  final String? result;
  final bool forfeit;

  bool involves(String? id) => id == whiteId || id == blackId;
  bool get done => result != null;

  static TournamentPairing fromJson(Map<String, dynamic> j) => TournamentPairing(
    id: j['id'] as String,
    tournamentId: j['tournament_id'] as String,
    round: (j['round'] as num).toInt(),
    whiteId: j['white_id'] as String,
    blackId: j['black_id'] as String,
    gameId: j['game_id'] as String?,
    result: j['result'] as String?,
    forfeit: j['forfeit'] as bool? ?? false,
  );

  static const _keep = Object();
  TournamentPairing copyWith({Object? gameId = _keep, String? result, bool? forfeit}) => TournamentPairing(
    id: id,
    tournamentId: tournamentId,
    round: round,
    whiteId: whiteId,
    blackId: blackId,
    gameId: identical(gameId, _keep) ? this.gameId : gameId as String?,
    result: result ?? this.result,
    forfeit: forfeit ?? this.forfeit,
  );
}

/// Jeder gegen jeden (Rundensystem, wie start_tournament in 015).
/// Gibt (Runde, Weiß, Schwarz) zurück.
List<(int, String, String)> roundRobinPairings(List<String> players) {
  var ids = <String?>[...players];
  if (ids.length.isOdd) ids.add(null);
  final n = ids.length;
  final out = <(int, String, String)>[];
  final whites = <String, int>{};
  for (var r = 0; r < n - 1; r++) {
    for (var i = 1; i <= n ~/ 2; i++) {
      final a = ids[i - 1];
      final b = ids[n - i];
      if (a != null && b != null) {
        // Weiß bekommt, wer bisher seltener Weiß hatte (bei Gleichstand abwechselnd).
        final wa = whites[a] ?? 0, wb = whites[b] ?? 0;
        final aWhite = wa != wb ? wa < wb : (r + i).isEven;
        final w = aWhite ? a : b;
        whites[w] = (whites[w] ?? 0) + 1;
        out.add((r + 1, w, aWhite ? b : a));
      }
    }
    // Kreis drehen: erster bleibt, letzter rückt an Platz 2.
    final rest = ids.sublist(1);
    ids = [ids.first, rest.last, ...rest.sublist(0, n - 2)];
  }
  return out;
}

/// Ranglisten (024). Der Name ist zugleich `p_board` auf dem Server.
enum LeaderBoard {
  bullet, blitz, rapid, week, lastWeek, month, puzzle, rush;

  String get sql => this == lastWeek ? 'last_week' : name;

  /// Elo einer Bedenkzeit.
  bool get isElo => this == bullet || this == blitz || this == rapid;

  /// Punkte aus einem Zeitraum (Sieg 2, Remis 1).
  bool get isPoints => this == week || this == lastWeek || this == month;
  bool get isPuzzle => this == puzzle || this == rush;
}

/// Mit wem man sich vergleicht.
enum LeaderScope { world, country, friends, clan }

/// Platz in einer Rangliste.
class LeaderEntry {
  const LeaderEntry({
    required this.place,
    required this.total,
    required this.player,
    required this.value,
    this.games = 0,
    this.wins = 0,
    this.draws = 0,
    this.provisional = false,
  });

  final int place;

  /// Wie viele Spieler insgesamt in dieser Rangliste stehen.
  final int total;
  final OnlineProfile player;

  /// Elo, Punkte, Rätsel-Wertung oder Rekord – je nach Rangliste.
  final int value;

  /// Partien (bei Rätseln: gelöste Rätsel).
  final int games;
  final int wins;
  final int draws;

  /// Elo noch unsicher (unter 10 Partien oder lange nicht gespielt).
  final bool provisional;

  int get losses => games - wins - draws;

  static LeaderEntry fromJson(Map<String, dynamic> j) => LeaderEntry(
    place: (j['place'] as num).toInt(),
    total: (j['total'] as num).toInt(),
    player: OnlineProfile.fromJson({...j, 'id': j['player_id']}),
    value: (j['value'] as num).toInt(),
    games: (j['games'] as num).toInt(),
    wins: (j['wins'] as num).toInt(),
    draws: (j['draws'] as num).toInt(),
    provisional: j['provisional'] == true,
  );
}

/// Platz eines Clans: Punkte aller Mitglieder in dieser Woche.
class ClanRankEntry {
  const ClanRankEntry({
    required this.place,
    required this.clan,
    required this.members,
    required this.avgRating,
    required this.points,
    this.mine = false,
  });

  final int place;
  final OnlineClan clan;
  final int members;
  final int avgRating;
  final int points;
  final bool mine;

  static ClanRankEntry fromJson(Map<String, dynamic> j) => ClanRankEntry(
    place: (j['place'] as num).toInt(),
    clan: OnlineClan.fromJson({...j, 'id': j['clan_id']}),
    members: (j['members'] as num).toInt(),
    avgRating: (j['avg_rating'] as num).toInt(),
    points: (j['points'] as num).toInt(),
    mine: j['mine'] == true,
  );
}

/// Beginn der laufenden Woche: Montag 00:00 UTC (wie auf dem Server).
DateTime weekStart(DateTime now) {
  final n = now.toUtc();
  return DateTime.utc(n.year, n.month, n.day - (n.weekday - 1));
}

/// Platz in einer Arena (Tabelle `arena_players`).
class ArenaStanding {
  const ArenaStanding({
    required this.player,
    required this.score,
    required this.games,
    required this.wins,
    required this.streak,
    this.searching = false,
    this.clanId,
  });

  /// Clan, für den der Spieler im Clan-Duell spielt.
  final String? clanId;
  final OnlineProfile player;
  final int score;
  final int games;
  final int wins;

  /// Siege in Folge (ab 2 zählen Punkte doppelt).
  final int streak;
  final bool searching;
  bool get onFire => streak >= 2;
}

enum OnlineGameStatus { waiting, active, finished, aborted }

/// Online-Partie (Tabelle `games`).
class OnlineGame {
  const OnlineGame({
    required this.id,
    required this.createdBy,
    required this.initialMs,
    required this.incrementMs,
    required this.moves,
    required this.whiteMs,
    required this.blackMs,
    required this.status,
    this.whiteId,
    this.blackId,
    this.invitedId,
    this.result,
    this.reason,
    this.rated = true,
    this.lastMoveAt,
    this.createdAt,
    this.drawOffer,
    this.arenaId,
    this.tournamentId,
    this.endedAt,
    this.whiteRating,
    this.blackRating,
    this.whiteChange,
    this.blackChange,
    this.whiteRd,
    this.blackRd,
  });

  final String id;
  final String? whiteId;
  final String? blackId;
  final String? invitedId;
  final String createdBy;
  final int initialMs;
  final int incrementMs;

  /// Züge in UCI-Schreibweise (z. B. e2e4, e7e8q).
  final List<String> moves;
  final int whiteMs;
  final int blackMs;
  final OnlineGameStatus status;

  /// 1-0, 0-1 oder 1/2-1/2
  final String? result;

  /// checkmate, resign, timeout, stalemate, repetition …
  final String? reason;
  final bool rated;
  final DateTime? lastMoveAt;
  final DateTime? createdAt;

  /// Wer gerade Remis angeboten hat (Spieler-ID), sonst null.
  final String? drawOffer;

  /// Arena, zu der die Partie gehört (sonst null).
  final String? arenaId;

  /// Turnier unter Freunden (015), sonst null.
  final String? tournamentId;

  /// Ende der Partie (Server-Zeit).
  final DateTime? endedAt;

  /// Wertung nach der Partie und Änderung (ab 012, sonst null).
  final int? whiteRating;
  final int? blackRating;
  final int? whiteChange;
  final int? blackChange;

  /// Glicko-Unsicherheit nach der Partie (ab 016, sonst null).
  final double? whiteRd;
  final double? blackRd;

  /// Wertungskategorie nach Bedenkzeit (Bullet, Blitz, Rapid).
  RatingCategory get category =>
      RatingCategory.forTime(initialMs ~/ 1000, incrementMs ~/ 1000);

  /// Unsicherheit des Spielers nach der Partie.
  double? rdFor(String playerId) =>
      playerId == whiteId ? whiteRd : (playerId == blackId ? blackRd : null);

  /// Wertung des Spielers nach der Partie (null = unbekannt/ungewertet).
  int? ratingAfterFor(String playerId) =>
      playerId == whiteId ? whiteRating : (playerId == blackId ? blackRating : null);

  /// Wertungsänderung des Spielers (null = unbekannt/ungewertet).
  int? ratingChangeFor(String playerId) =>
      playerId == whiteId ? whiteChange : (playerId == blackId ? blackChange : null);

  /// Ergebnis aus Sicht des Spielers: 1, 0.5, 0 (null = nicht dabei/kein Ergebnis).
  double? scoreFor(String playerId) {
    final w = isWhite(playerId);
    if (w == null || result == null) return null;
    if (result == '1/2-1/2') return 0.5;
    return (result == '1-0') == w ? 1 : 0;
  }

  bool get whiteToMove => moves.length.isEven;

  /// Farbe des Spielers: true = Weiß, false = Schwarz, null = nicht dabei.
  bool? isWhite(String? playerId) {
    if (playerId == null) return null;
    if (playerId == whiteId) return true;
    if (playerId == blackId) return false;
    return null;
  }

  String? opponentOf(String playerId) {
    if (playerId == whiteId) return blackId;
    if (playerId == blackId) return whiteId;
    return null;
  }

  /// Ein Tag in Millisekunden. Ab dieser Bedenkzeit ist es eine Fernpartie.
  static const dayMs = 86400000;

  /// Fernschach: jeder Zug hat die volle Bedenkzeit (1–7 Tage).
  bool get isDaily => initialMs >= dayMs;
  int get daysPerMove => initialMs ~/ dayMs;

  /// Bedenkzeit als Text, z. B. „3+2“ oder „3 Tage/Zug“.
  String get timeLabel => onlineTimeLabel(initialMs, incrementMs);

  static OnlineGame fromJson(Map<String, dynamic> j) {
    DateTime? date(Object? v) =>
        v == null ? null : DateTime.tryParse(v as String);
    return OnlineGame(
      id: j['id'] as String,
      whiteId: j['white_id'] as String?,
      blackId: j['black_id'] as String?,
      invitedId: j['invited_id'] as String?,
      createdBy: j['created_by'] as String,
      initialMs: (j['initial_ms'] as num).toInt(),
      incrementMs: (j['increment_ms'] as num?)?.toInt() ?? 0,
      moves: [for (final m in j['moves'] as List? ?? const []) m as String],
      whiteMs: (j['white_ms'] as num).toInt(),
      blackMs: (j['black_ms'] as num).toInt(),
      status: OnlineGameStatus.values.firstWhere(
        (s) => s.name == j['status'],
        orElse: () => OnlineGameStatus.aborted,
      ),
      result: j['result'] as String?,
      reason: j['reason'] as String?,
      rated: j['rated'] as bool? ?? true,
      lastMoveAt: date(j['last_move_at']),
      createdAt: date(j['created_at']),
      drawOffer: j['draw_offer'] as String?,
      arenaId: j['arena_id'] as String?,
      tournamentId: j['tournament_id'] as String?,
      endedAt: date(j['ended_at']),
      whiteRating: (j['white_rating'] as num?)?.toInt(),
      blackRating: (j['black_rating'] as num?)?.toInt(),
      whiteChange: (j['white_change'] as num?)?.toInt(),
      blackChange: (j['black_change'] as num?)?.toInt(),
      whiteRd: (j['white_rd'] as num?)?.toDouble(),
      blackRd: (j['black_rd'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'white_id': whiteId,
    'black_id': blackId,
    'invited_id': invitedId,
    'created_by': createdBy,
    'initial_ms': initialMs,
    'increment_ms': incrementMs,
    'moves': moves,
    'white_ms': whiteMs,
    'black_ms': blackMs,
    'status': status.name,
    'result': result,
    'reason': reason,
    'rated': rated,
    'last_move_at': lastMoveAt?.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
    'draw_offer': drawOffer,
    'arena_id': arenaId,
    'tournament_id': tournamentId,
    'ended_at': endedAt?.toIso8601String(),
    'white_rating': whiteRating,
    'black_rating': blackRating,
    'white_change': whiteChange,
    'black_change': blackChange,
    'white_rd': whiteRd,
    'black_rd': blackRd,
  };
}

/// Online-Wertung einer Kategorie (Tabelle `player_ratings`, 016).
class SpeedRating {
  const SpeedRating({
    required this.playerId,
    required this.category,
    required this.rating,
    required this.rd,
    required this.games,
    this.peak,
    this.lastPlayed,
  });

  final String playerId;
  final RatingCategory category;
  final double rating;
  final double rd;
  final int games;
  final int? peak;
  final DateTime? lastPlayed;

  static SpeedRating fromJson(Map<String, dynamic> j) => SpeedRating(
    playerId: j['player_id'] as String,
    category: RatingCategory.values.byName(j['speed'] as String),
    rating: (j['rating'] as num).toDouble(),
    rd: (j['rd'] as num).toDouble(),
    games: (j['games'] as num).toInt(),
    peak: (j['peak'] as num?)?.toInt(),
    lastPlayed: j['last_played'] == null
        ? null
        : DateTime.tryParse(j['last_played'] as String),
  );
}

/// Chat-Nachricht (Tabelle `messages`): an einen Freund ODER in den Clan.
class OnlineMessage {
  const OnlineMessage({
    required this.id,
    required this.fromId,
    required this.text,
    required this.sentAt,
    this.toId,
    this.clanId,
    this.reported = false,
  });

  final String id;
  final String fromId;
  final String? toId;
  final String? clanId;
  final String text;
  final DateTime sentAt;
  final bool reported;

  static const maxLength = 300;

  static OnlineMessage fromJson(Map<String, dynamic> j) => OnlineMessage(
    id: j['id'] as String,
    fromId: j['from_id'] as String,
    toId: j['to_id'] as String?,
    clanId: j['clan_id'] as String?,
    text: j['text'] as String? ?? '',
    sentAt: DateTime.tryParse(j['sent_at'] as String? ?? '') ?? DateTime.now(),
    reported: j['reported'] as bool? ?? false,
  );

  /// Gehört die Nachricht zum Gespräch mit [friendId] (aus Sicht von [me])?
  bool isWithFriend(String me, String friendId) =>
      clanId == null &&
      ((fromId == me && toId == friendId) ||
          (fromId == friendId && toId == me));
}

/// Fehler vom Server, verständlich formuliert.
class OnlineException implements Exception {
  const OnlineException(this._german);
  final String _german;

  /// Meldung in der gewählten Sprache.
  String get message => errorText(_german);
  @override
  String toString() => message;
}

/// Der Link aus der „Passwort vergessen“-Mail ist abgelaufen oder benutzt.
class LinkExpiredException extends OnlineException {
  const LinkExpiredException() : super('Dieser Link gilt nicht mehr. Bitte einen neuen anfordern.');
}

/// Alles, was die App online kann.
abstract class OnlineApi {
  /// Angemeldeter Spieler (null = noch nicht angemeldet).
  String? get userId;

  /// Anmelden (gespeichertes Konto weiterverwenden oder Gast-Konto anlegen).
  Future<String> signIn();

  /// true = angemeldet, aber nur als Gast (ohne E-Mail).
  bool get isGuest;

  /// E-Mail des Kontos (null bei Gästen).
  String? get email;

  /// Ist der Login-Name noch frei? (der eigene zählt als frei)
  Future<bool> usernameAvailable(String name);

  /// Aus dem aktuellen Gast-Konto ein echtes Konto machen (gleiche ID,
  /// alle Online-Daten bleiben). Wirft [OnlineException], z. B. wenn die
  /// E-Mail schon ein Konto hat.
  Future<void> upgradeGuest({required String email, required String password});

  /// Mit E-Mail und Passwort anmelden (ersetzt ein Gast-Konto auf diesem Gerät).
  Future<String> signInWithEmail({required String email, required String password});

  /// Mail mit einem Link zum Setzen eines neuen Passworts verschicken.
  /// Der Server verrät nicht, ob es zu der Adresse ein Konto gibt.
  Future<void> sendPasswordReset(String email, {String? returnTo});

  /// Neues Passwort setzen. [link] ist der Teil hinter dem # aus dem Link in
  /// der Mail. Liefert die E-Mail des Kontos; die Anmeldung auf diesem Gerät
  /// ändert sich dabei nicht. Bei abgelaufenem Link: [LinkExpiredException].
  Future<String> setPasswordFromLink(String link, String password);

  /// Abmelden (Anmeldung auf diesem Gerät vergessen).
  Future<void> signOut();

  /// Login-Name und Spielstärke setzen.
  Future<void> setAccount({required String username, String? skill});

  /// Spielstand aus dem Konto (null = noch keiner gespeichert).
  Future<CloudSave?> loadCloudSave();

  /// Wann der Spielstand im Konto zuletzt gespeichert wurde (null = keiner).
  Future<DateTime?> cloudSaveTime();

  /// Spielstand ins Konto schreiben (ersetzt den alten).
  Future<void> storeCloudSave(String data, {required String appVersion});

  /// Aktive Käufe/Geschenke vom Server (Produkt-IDs, z. B. premium_year).
  Future<Set<String>> myEntitlements();

  /// Nur Besitzer: Premium an einen Spieler (Login-Name oder Freundescode)
  /// verschenken. months: 1, 12 oder 0 (für immer). Liefert den Namen.
  Future<String> grantPremium(String name, {int months = 0});

  Future<OnlineProfile> myProfile();
  Future<void> updateName(String name);

  /// Profil ändern (nur angegebene Felder). country '' = keine Angabe.
  Future<void> updateProfile({
    String? name,
    String? country,
    int? avatarColor,
    String? avatar,
    String? bio,
    String? favoriteOpening,
  });
  /// Eigene Rätsel-Werte melden (höchstens alle 5 s; gelöst/Rekord sinken nie).
  Future<void> submitPuzzleScore({
    required int rating,
    required int bestRating,
    required int solved,
    required int rushBest,
  });

  /// Rangliste: die besten [top] Plätze und immer auch der eigene Platz mit
  /// zwei Nachbarn davor und dahinter.
  Future<List<LeaderEntry>> leaderboard(
    LeaderBoard board, {
    LeaderScope scope = LeaderScope.world,
    int top = 50,
  });

  /// Clans nach Punkten der Woche (der eigene ist immer dabei).
  Future<List<ClanRankEntry>> clanLeaderboard({int top = 50});

  /// Kurznachricht senden (höchstens alle 3 Sekunden).
  Future<GameEmote> sendEmote(String gameId, int code);

  /// Kurznachrichten einer Partie mit ID größer als [afterId].
  Future<List<GameEmote>> gameEmotes(String gameId, {int afterId = 0});
  Future<OnlineProfile?> findByFriendCode(String code);
  Future<List<OnlineProfile>> profilesByIds(Iterable<String> ids);

  Future<List<FriendEntry>> friends();
  Future<void> sendFriendRequest(String otherId);
  Future<void> acceptFriend(String friendshipId);
  Future<void> removeFriend(String friendshipId);

  Future<List<OnlineClan>> clans({String query = ''});
  Future<OnlineClan?> myClan();
  Future<List<ClanMemberEntry>> clanMembers(String clanId);
  Future<OnlineClan> createClan({
    required String name,
    required String tag,
    String motto = '',
    int? color,
    bool open = true,
  });
  Future<void> joinClan(String clanId);
  Future<void> leaveClan();

  /// Clan-Verwaltung (009). Rolle 'officer' oder 'member' (nur Anführer).
  Future<void> setClanRole(String playerId, String role);

  /// Mitglied entfernen (Anführer; Offiziere nur einfache Mitglieder).
  Future<void> kickClanMember(String playerId);

  /// Anführer übergeben; der bisherige Anführer wird Offizier.
  Future<void> transferClan(String playerId);

  /// Motto, Farbe, offen/geschlossen ändern (nur Anführer).
  Future<OnlineClan> updateClan({required String motto, int? color, required bool open});

  /// [color]: white, black oder random.
  Future<OnlineGame> createGame({
    required String color,
    required int initialMs,
    int incrementMs = 0,
    String? invitedId,
  });

  /// Offene Herausforderungen anderer (an alle oder an mich).
  Future<List<OnlineGame>> openGames();

  /// Meine wartenden und laufenden Partien.
  Future<List<OnlineGame>> myGames();
  Future<OnlineGame> game(String id);
  Future<OnlineGame> joinGame(String id);
  Future<OnlineGame> playMove(
    String id,
    String uci,
    int ply, {
    String? endResult,
    String? endReason,
  });
  Future<OnlineGame> resign(String id);

  /// Arenen, die noch laufen oder bald beginnen (und kürzlich beendete).
  Future<List<OnlineArena>> arenas();
  Future<OnlineArena> createArena({
    required String name,
    required int initialMs,
    int incrementMs = 0,
    required int minutes,
    int startInMinutes = 2,
  });
  Future<void> joinArena(String arenaId);
  Future<void> leaveArena(String arenaId);
  Future<List<ArenaStanding>> arenaStandings(String arenaId);

  /// Nächster Gegner in der Arena; null = noch keiner da (später erneut fragen).
  Future<OnlineGame?> arenaPair(String arenaId);

  // ---------------------------------------------- Turnier unter Freunden (015)

  /// Turnier anlegen (3–8 Plätze); der Gründer ist sofort dabei.
  Future<OnlineTournament> createTournament({
    required String name,
    required int initialMs,
    int incrementMs = 0,
    int maxPlayers = 8,
  });
  Future<void> joinTournament(String id);
  Future<void> leaveTournament(String id);
  Future<void> cancelTournament(String id);

  /// Start (nur Gründer, ab 3 Spielern): legt alle Paarungen an.
  Future<void> startTournament(String id);

  /// Eigene, mitgespielte und offene/laufende Turniere von Freunden.
  Future<List<OnlineTournament>> friendTournaments();
  Future<OnlineTournament?> tournament(String id);
  Future<List<TournamentStanding>> tournamentStandings(String id);
  Future<List<TournamentPairing>> tournamentPairings(String id);

  /// „Spielen“: Partie der Paarung anlegen (Einladung) oder annehmen.
  Future<OnlineGame> tournamentPlay(String pairingId);

  /// Gründer wertet kampflos (winnerId null = Remis).
  Future<void> tournamentForfeit(String pairingId, {String? winnerId});

  /// Clan-Duell (008): anderen Clan herausfordern (nur Anführer/Offiziere).
  Future<OnlineArena> createClanDuel({
    required String otherClanId,
    required int initialMs,
    int incrementMs = 0,
    required int minutes,
  });

  /// Herausforderung annehmen (Start in 2 Minuten) oder ablehnen.
  Future<OnlineArena> answerClanDuel(String arenaId, {required bool accept});

  /// Duelle des eigenen Clans (offen, laufend, beendet der letzten 7 Tage).
  Future<List<OnlineArena>> clanDuels(String clanId);

  /// Laufende Partien meiner Freunde (zum Zuschauen).
  Future<List<OnlineGame>> friendGames();

  /// Beendete Partien eines Spielers, neueste zuerst.
  Future<List<OnlineGame>> playerGames(String playerId, {int limit = 20});

  /// Glicko-Wertungen (Bullet/Blitz/Rapid) eines Spielers (016).
  /// Leer, solange er noch keine gewertete Partie hatte.
  Future<List<SpeedRating>> playerRatings(String playerId);

  /// Dasselbe für mehrere Spieler mit einer Abfrage.
  Future<List<SpeedRating>> playerRatingsOf(Iterable<String> playerIds);

  /// Eigenes Online-Konto endgültig löschen (018) und abmelden.
  Future<void> deleteAccount();

  /// Remis anbieten (gilt bis zum nächsten Zug).
  Future<OnlineGame> offerDraw(String id);

  /// Auf ein Remis-Angebot des Gegners antworten.
  Future<OnlineGame> answerDraw(String id, {required bool accept});
  Future<OnlineGame> claimTimeout(String id);
  Future<void> cancelGame(String id);

  /// Änderungen an einer Partie in Echtzeit.
  Stream<OnlineGame> watchGame(String id);

  /// Schnellsuche: passenden Gegner finden oder selbst warten.
  Future<OnlineGame> quickMatch({required int initialMs, int incrementMs = 0});

  /// Gespräch mit einem Freund (älteste zuerst).
  Future<List<OnlineMessage>> friendMessages(
    String friendId, {
    int limit = 100,
  });

  /// Clan-Chat (älteste zuerst).
  Future<List<OnlineMessage>> clanMessages(String clanId, {int limit = 100});
  Future<OnlineMessage> sendMessage({
    String? toId,
    String? clanId,
    required String text,
  });
  Future<void> reportMessage(String messageId);

  /// Neue Nachrichten in Echtzeit (alle, die ich lesen darf).
  Stream<OnlineMessage> watchMessages();

  // ---------------------------------------------- Online-Gegner wie Menschen (023)

  /// Meine wartende Herausforderung: Findet sich kein Mensch, nimmt nach der
  /// Wartezeit ein Bot an (sonst kommt die Partie unverändert zurück).
  Future<OnlineGame> botFill(String gameId);

  /// Ist mein Gegner in dieser Partie ein Bot? null = Mensch.
  Future<BotInfo?> botInfo(String gameId);

  /// Zug des Bots senden (von meiner App berechnet).
  Future<OnlineGame> botMove(
    String gameId,
    String uci,
    int ply, {
    required int thinkMs,
    String? endResult,
    String? endReason,
  });
  Future<OnlineGame> botResign(String gameId);
  Future<OnlineGame> botAnswerDraw(String gameId, {required bool accept});
  Future<void> botEmote(String gameId, int code);

  /// Meine Zeit ist um (oder ich fange nicht an): Bot gewinnt bzw. Abbruch.
  Future<OnlineGame> botClaimTimeout(String gameId);

  /// Nur Besitzer: Bot-Schalter lesen und ändern.
  Future<BotSettings> botSettings();
  Future<void> setBotSettings({
    required bool enabled,
    required int waitSeconds,
    required bool rated,
  });

  /// Nur Besitzer: Stehen Bots in den Ranglisten?
  Future<bool> rankingBots();
  Future<void> setRankingBots(bool show);

  /// Nur Besitzer: Rückmeldungen der Spieler (SQL 025), offene zuerst.
  Future<List<FeedbackItem>> feedbackList();
  Future<int> openFeedback();
  Future<void> setFeedbackDone(int id, bool done);
  Future<void> deleteFeedback(int id);

  Future<void> dispose();
}

/// Eine Rückmeldung aus „Rückmeldung geben“ (Tabelle feedback).
class FeedbackItem {
  const FeedbackItem({
    required this.id,
    required this.createdAt,
    required this.kind,
    required this.message,
    this.username,
    this.name,
    this.stars,
    this.appVersion,
    this.device,
    this.done = false,
  });

  final int id;
  final DateTime createdAt;
  final String kind;
  final String message;

  /// Login-Name des Kontos. null = Gast, dann ist [name] frei gewählt.
  final String? username;
  final String? name;
  final int? stars;
  final String? appVersion;
  final String? device;
  final bool done;

  factory FeedbackItem.fromJson(Map<String, dynamic> j) => FeedbackItem(
    id: (j['id'] as num).toInt(),
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
    kind: j['kind'] as String,
    message: j['message'] as String,
    username: j['username'] as String?,
    name: j['name'] as String?,
    stars: (j['stars'] as num?)?.toInt(),
    appVersion: j['app_version'] as String?,
    device: j['device'] as String?,
    done: j['done'] == true,
  );

  FeedbackItem withDone(bool v) => FeedbackItem(
    id: id, createdAt: createdAt, kind: kind, message: message, username: username,
    name: name, stars: stars, appVersion: appVersion, device: device, done: v,
  );
}

// ---------------------------------------------------------------- Test-Server

/// Gemeinsame Daten mehrerer [FakeOnlineApi] (wie ein echter Server).
/// Teilnehmer-Zeile einer Arena im Test-Server.
class FakeArenaPlayer {
  FakeArenaPlayer(this.arena, this.player);
  final String arena;
  final String player;
  String? clanId;
  int score = 0, games = 0, wins = 0, streak = 0;
  DateTime? searchingSince;
}

class FakeOnlineServer {
  final profiles = <String, OnlineProfile>{};

  /// Konten mit E-Mail (Schlüssel: E-Mail klein geschrieben).
  final accounts = <String, ({String id, String password})>{};

  /// Verschickte Passwort-Links (Link -> E-Mail), jeder gilt einmal.
  final passwordLinks = <String, String>{};

  /// Gespeicherte Spielstände je Spieler.
  final saves = <String, CloudSave>{};

  /// Geschenktes Premium (wie Tabelle purchases).
  final gifts = <({String user, String product, DateTime? expires})>[];
  final friendships = <String, ({String a, String b, bool accepted})>{};
  final clans = <String, OnlineClan>{};
  final members = <String, ({String clan, String role})>{};
  final games = <String, OnlineGame>{};
  final arenas = <String, OnlineArena>{};

  /// Arena-Teilnehmer: Schlüssel 'arena|spieler'.
  final arenaPlayers = <String, FakeArenaPlayer>{};
  final messages = <OnlineMessage>[];
  final emotes = <GameEmote>[];
  final puzzleScores = <String, PuzzleScore>{};

  /// Glicko-Wertungen je Spieler und Kategorie, Schlüssel „id|speed“.
  final ratings = <String, SpeedRating>{};
  final tournaments = <String, OnlineTournament>{};

  /// Bots (wie Tabelle bot_players) und ihre Schalter (bot_settings).
  final bots = <String, BotInfo>{};
  BotSettings botSettings = const BotSettings();
  bool rankingBots = false;

  /// Rückmeldungen (wie Tabelle feedback).
  final feedback = <FeedbackItem>[];

  /// Bot anlegen (für Tests): Profil + Eintrag in [bots].
  String addBot(String name, {int rating = 1200, double tempo = 1, String opening = ''}) {
    final id = newId();
    profiles[id] = OnlineProfile(id: id, name: name, rating: rating, username: name,
        friendCode: id.toUpperCase().padRight(8, 'X').substring(0, 8));
    bots[id] = BotInfo(botId: id, rating: rating, tempo: tempo, opening: opening);
    return id;
  }

  /// Turnier-Teilnehmer: Schlüssel 'turnier|spieler' -> Beitrittszeit.
  final tournamentPlayers = <String, DateTime>{};
  final pairings = <String, TournamentPairing>{};
  final _messageStream = StreamController<OnlineMessage>.broadcast();
  final _controllers = <String, StreamController<OnlineGame>>{};
  var _n = 0;
  DateTime Function() now = DateTime.now;

  String newId() => 'id${++_n}';

  void _emit(OnlineGame g) {
    final old = games[g.id];
    games[g.id] = g;
    if (g.tournamentId != null && old != null && old.status != g.status) _tournamentGameChanged(g);
    _controllers[g.id]?.add(g);
  }

  // Wie der Trigger games_tournament (015).
  void _tournamentGameChanged(OnlineGame g) {
    for (final p in pairings.values.toList()) {
      if (p.gameId != g.id || p.result != null) continue;
      if (g.status == OnlineGameStatus.finished) {
        pairings[p.id] = p.copyWith(result: g.result);
        tournamentRecount(p.tournamentId);
      } else if (g.status == OnlineGameStatus.aborted) {
        pairings[p.id] = p.copyWith(gameId: null);
      }
    }
  }

  /// Punkte zählen (Sieg 2, Remis 1) und Turnier beenden, wenn alles gespielt ist.
  List<TournamentStanding> tournamentTable(String t) {
    final rows = <TournamentStanding>[];
    for (final MapEntry(:key, value: joined) in tournamentPlayers.entries) {
      final [tid, pid] = key.split('|');
      if (tid != t) continue;
      var score = 0, n = 0, wins = 0;
      for (final p in pairings.values) {
        if (p.tournamentId != t || p.result == null || !p.involves(pid)) continue;
        n++;
        if (p.result == '1/2-1/2') {
          score += 1;
        } else if ((p.result == '1-0') == (p.whiteId == pid)) {
          score += 2;
          wins++;
        }
      }
      rows.add(TournamentStanding(player: profiles[pid]!, score: score, games: n, wins: wins, joinedAt: joined));
    }
    rows.sort((a, b) => b.score != a.score
        ? b.score.compareTo(a.score)
        : (b.wins != a.wins ? b.wins.compareTo(a.wins) : a.joinedAt!.compareTo(b.joinedAt!)));
    return rows;
  }

  void tournamentRecount(String t) {
    final tour = tournaments[t];
    if (tour == null || tour.status != TournamentStatus.running) return;
    if (pairings.values.any((p) => p.tournamentId == t && p.result == null)) return;
    tournaments[t] = tour.copyWith(status: TournamentStatus.finished, endedAt: now());
  }

  Stream<OnlineGame> watch(String id) =>
      (_controllers[id] ??= StreamController<OnlineGame>.broadcast()).stream;
}

/// Online-Schnittstelle ohne Netz: alle Regeln wie in der SQL-Datei.
class FakeOnlineApi implements OnlineApi {
  FakeOnlineApi(this.server, {this.name = 'Spieler'});

  final FakeOnlineServer server;
  final String name;
  String? _me;

  @override
  String? get userId => _me;

  String get _uid => _me ?? (throw const OnlineException('Nicht angemeldet'));

  @override
  Future<String> signIn() async {
    if (_me != null) return _me!;
    final id = server.newId();
    final code = (Random(id.hashCode).nextInt(0xFFFFFFF) + 0x10000000)
        .toRadixString(16)
        .toUpperCase()
        .substring(0, 8);
    server.profiles[id] = OnlineProfile(
      id: id,
      name: name,
      rating: 1200,
      friendCode: code,
    );
    return _me = id;
  }

  @override
  bool get isGuest => _me != null && !server.accounts.values.any((a) => a.id == _me);

  @override
  String? get email {
    for (final MapEntry(:key, :value) in server.accounts.entries) {
      if (value.id == _me) return key;
    }
    return null;
  }

  @override
  Future<bool> usernameAvailable(String name) async => !server.profiles.values.any(
      (p) => p.id != _me && p.username?.toLowerCase() == name.trim().toLowerCase());

  @override
  Future<void> upgradeGuest({required String email, required String password}) async {
    final problem = credentialsProblem(email, password);
    if (problem != null) throw OnlineException(problem);
    final e = email.trim().toLowerCase();
    if (!isGuest) throw const OnlineException('Du hast schon ein Konto.');
    if (server.accounts.containsKey(e)) {
      throw const OnlineException('Diese E-Mail hat schon ein Konto. Bitte anmelden.');
    }
    server.accounts[e] = (id: _uid, password: password);
  }

  @override
  Future<String> signInWithEmail({required String email, required String password}) async {
    final a = server.accounts[email.trim().toLowerCase()];
    if (a == null || a.password != password) {
      throw const OnlineException('E-Mail oder Passwort falsch.');
    }
    return _me = a.id;
  }

  @override
  Future<void> sendPasswordReset(String email, {String? returnTo}) async {
    final e = email.trim().toLowerCase();
    if (!looksLikeEmail(e)) throw const OnlineException('Bitte eine gültige E-Mail-Adresse eingeben');
    if (server.accounts.containsKey(e)) {
      server.passwordLinks['access_token=${server.newId()}&type=recovery'] = e;
    }
  }

  @override
  Future<String> setPasswordFromLink(String link, String password) async {
    final e = server.passwordLinks[link];
    if (e == null) throw const LinkExpiredException();
    if (password.length < 8) throw const OnlineException('Passwort zu schwach: mindestens 8 Zeichen.');
    server.passwordLinks.remove(link);
    server.accounts[e] = (id: server.accounts[e]!.id, password: password);
    return e;
  }

  @override
  Future<void> signOut() async => _me = null;

  @override
  Future<void> setAccount({required String username, String? skill}) async {
    final problem = usernameProblem(username);
    if (problem != null) throw OnlineException(problem);
    if (skill != null && !kSkills.contains(skill)) throw const OnlineException('Unbekannte Spielstärke');
    if (!await usernameAvailable(username)) {
      throw const OnlineException('Dieser Login-Name ist schon vergeben.');
    }
    server.profiles[_uid] = server.profiles[_uid]!.copyWith(username: username.trim(), skill: skill);
  }

  @override
  Future<CloudSave?> loadCloudSave() async => server.saves[_uid];

  @override
  Future<DateTime?> cloudSaveTime() async => server.saves[_uid]?.updatedAt;

  @override
  Future<void> storeCloudSave(String data, {required String appVersion}) async {
    if (isGuest) throw const OnlineException('Nur mit Konto möglich.');
    server.saves[_uid] = CloudSave(data: data, appVersion: appVersion, updatedAt: server.now());
  }

  @override
  Future<Set<String>> myEntitlements() async => {
        for (final g in server.gifts)
          if (g.user == _uid && (g.expires == null || g.expires!.isAfter(server.now()))) g.product,
      };

  @override
  Future<String> grantPremium(String name, {int months = 0}) async {
    if (!(server.profiles[_uid]?.isAdmin ?? false)) {
      throw const OnlineException('Nur der Besitzer darf Premium verschenken.');
    }
    if (![0, 1, 12].contains(months)) throw const OnlineException('Dauer: 1, 12 oder 0 (für immer)');
    final n = name.trim().toLowerCase();
    final target = server.profiles.values
        .where((p) => p.username?.toLowerCase() == n || p.friendCode == name.trim().toUpperCase())
        .firstOrNull;
    if (target == null) throw OnlineException('Spieler nicht gefunden: $name');
    final now = server.now();
    server.gifts.add((
      user: target.id,
      product: months == 1 ? 'premium_month' : 'premium_year',
      expires: months == 0 ? null : DateTime(now.year, now.month + months, now.day),
    ));
    return target.username ?? target.name;
  }

  @override
  Future<OnlineProfile> myProfile() async => server.profiles[_uid]!;

  @override
  Future<void> updateName(String name) async {
    final n = name.trim();
    if (n.isEmpty || n.length > 24)
      throw const OnlineException('Name: 1–24 Zeichen');
    server.profiles[_uid] = server.profiles[_uid]!.copyWith(name: n);
  }

  @override
  Future<void> updateProfile({
    String? name,
    String? country,
    int? avatarColor,
    String? avatar,
    String? bio,
    String? favoriteOpening,
  }) async {
    checkProfileUpdate(
        name: name, country: country, avatarColor: avatarColor, avatar: avatar,
        bio: bio, favoriteOpening: favoriteOpening);
    final p = server.profiles[_uid]!;
    server.profiles[_uid] = p.copyWith(
      name: name?.trim(),
      country: country == null ? p.country : (country.isEmpty ? null : country),
      avatarColor: avatarColor ?? p.avatarColor,
      avatar: avatar,
      bio: bio?.trim(),
      favoriteOpening: favoriteOpening,
    );
  }

  @override
  Future<GameEmote> sendEmote(String gameId, int code) async {
    if (code < 0 || code >= emoteCount) throw const OnlineException('Unbekannte Nachricht');
    final g = server.games[gameId];
    if (g == null || g.isWhite(_uid) == null) throw const OnlineException('Nicht deine Partie');
    if (g.status != OnlineGameStatus.active && g.status != OnlineGameStatus.finished) {
      throw const OnlineException('Partie läuft nicht');
    }
    final now = server.now();
    final end = g.endedAt ?? g.lastMoveAt ?? g.createdAt;
    if (g.status == OnlineGameStatus.finished &&
        end != null &&
        now.difference(end) > const Duration(minutes: 10)) {
      throw const OnlineException('Partie ist schon länger vorbei');
    }
    if (server.emotes.any((e) =>
        e.gameId == gameId &&
        e.playerId == _uid &&
        now.difference(e.sentAt!) < const Duration(seconds: 3))) {
      throw const OnlineException('Bitte kurz warten');
    }
    final e = GameEmote(id: server.emotes.length + 1, gameId: gameId, playerId: _uid, code: code, sentAt: now);
    server.emotes.add(e);
    return e;
  }

  @override
  Future<List<GameEmote>> gameEmotes(String gameId, {int afterId = 0}) async => [
    for (final e in server.emotes)
      if (e.gameId == gameId && e.id > afterId) e,
  ];

  @override
  Future<void> submitPuzzleScore({
    required int rating,
    required int bestRating,
    required int solved,
    required int rushBest,
  }) async {
    final now = server.now();
    final old = server.puzzleScores[_uid];
    if (old != null && now.difference(old.updatedAt!) < const Duration(seconds: 5)) return;
    int clamp(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);
    final r = clamp(rating, 400, 3500);
    server.puzzleScores[_uid] = PuzzleScore(
      player: server.profiles[_uid]!,
      rating: r,
      bestRating: max(old?.bestRating ?? 0, clamp(max(bestRating, r), 400, 3500)),
      solved: max(old?.solved ?? 0, clamp(solved, 0, 1000000)),
      rushBest: max(old?.rushBest ?? 0, clamp(rushBest, 0, 300)),
      updatedAt: now,
    );
  }

  /// Punkte (Partien, Siege, Remis, Punkte) je Spieler in einem Zeitraum.
  Map<String, List<int>> _points(DateTime from, [DateTime? to]) {
    final rows = <String, List<int>>{};
    for (final g in server.games.values) {
      if (g.status != OnlineGameStatus.finished || !g.rated || g.moves.length < 2) continue;
      final end = (g.endedAt ?? g.lastMoveAt ?? g.createdAt ?? server.now()).toUtc();
      if (end.isBefore(from) || (to != null && !end.isBefore(to))) continue;
      for (final (id, white) in [(g.whiteId, true), (g.blackId, false)]) {
        if (id == null) continue;
        final pts = g.result == '1/2-1/2' ? 1 : ((g.result == '1-0') == white ? 2 : 0);
        final r = rows.putIfAbsent(id, () => [0, 0, 0, 0]);
        r[0]++;
        if (pts == 2) r[1]++;
        if (pts == 1) r[2]++;
        r[3] += pts;
      }
    }
    return rows;
  }

  @override
  Future<List<LeaderEntry>> leaderboard(
    LeaderBoard board, {
    LeaderScope scope = LeaderScope.world,
    int top = 50,
  }) async {
    final monday = weekStart(server.now());
    final now = server.now().toUtc();
    // Spieler -> Wert, Partien, Siege, Remis, vorläufig.
    final rows = <String, (int, int, int, int, bool)>{};
    if (board.isElo) {
      for (final r in server.ratings.values) {
        if (r.category.name != board.name || r.games == 0) continue;
        rows[r.playerId] = (r.rating.round(), r.games, 0, 0, r.games < 10 || r.rd > 150);
      }
    } else if (board.isPuzzle) {
      for (final e in server.puzzleScores.values) {
        final v = board == LeaderBoard.rush ? e.rushBest : e.rating;
        if (board == LeaderBoard.rush ? v == 0 : e.solved == 0) continue;
        rows[e.player.id] = (v, e.solved, 0, 0, false);
      }
    } else {
      final pts = switch (board) {
        LeaderBoard.week => _points(monday),
        LeaderBoard.lastWeek => _points(monday.subtract(const Duration(days: 7)), monday),
        _ => _points(DateTime.utc(now.year, now.month)),
      };
      pts.forEach((id, r) => rows[id] = (r[3], r[0], r[1], r[2], false));
    }
    final me = server.profiles[_uid]!;
    final clan = server.members[_uid]?.clan;
    bool inScope(String id) => switch (scope) {
      LeaderScope.world => true,
      LeaderScope.country => me.country != null && server.profiles[id]!.country == me.country,
      LeaderScope.friends => id == _uid || _isFriend(id),
      LeaderScope.clan => clan != null && server.members[id]?.clan == clan,
    };
    final list = [
      for (final e in rows.entries)
        if (server.profiles[e.key] != null &&
            (server.rankingBots || !server.bots.containsKey(e.key)) &&
            inScope(e.key))
          e,
    ]..sort((a, b) {
        for (final d in [b.value.$1 - a.value.$1, b.value.$3 - a.value.$3, b.value.$2 - a.value.$2]) {
          if (d != 0) return d;
        }
        return a.key.compareTo(b.key);
      });
    final mine = list.indexWhere((e) => e.key == _uid);
    return [
      for (final (i, e) in list.indexed)
        if (i < top.clamp(1, 100) || (mine >= 0 && (i - mine).abs() <= 2))
          LeaderEntry(
            place: i + 1,
            total: list.length,
            player: server.profiles[e.key]!,
            value: e.value.$1,
            games: e.value.$2,
            wins: e.value.$3,
            draws: e.value.$4,
            provisional: e.value.$5,
          ),
    ];
  }

  @override
  Future<List<ClanRankEntry>> clanLeaderboard({int top = 50}) async {
    final pts = _points(weekStart(server.now()));
    final myClan = server.members[_uid]?.clan;
    final rows = [
      for (final c in server.clans.values)
        if ([
          for (final m in server.members.entries)
            if (m.value.clan == c.id) m.key,
        ] case final ids when ids.isNotEmpty)
          (
            clan: c,
            n: ids.length,
            avg: (ids.fold(0, (s, id) => s + server.profiles[id]!.rating) / ids.length).round(),
            points: ids.fold(0, (s, id) => s + (pts[id]?[3] ?? 0)),
          ),
    ]..sort((a, b) => a.points != b.points ? b.points - a.points : b.avg - a.avg);
    return [
      for (final (i, r) in rows.indexed)
        if (i < top.clamp(1, 100) || r.clan.id == myClan)
          ClanRankEntry(
            place: i + 1,
            clan: r.clan,
            members: r.n,
            avgRating: r.avg,
            points: r.points,
            mine: r.clan.id == myClan,
          ),
    ];
  }

  @override
  Future<OnlineProfile?> findByFriendCode(String code) async {
    final c = code.trim().toUpperCase();
    for (final p in server.profiles.values) {
      if (p.friendCode == c) return p;
    }
    return null;
  }

  @override
  Future<List<OnlineProfile>> profilesByIds(Iterable<String> ids) async => [
    for (final id in ids.toSet())
      if (server.profiles[id] != null) server.profiles[id]!,
  ];

  @override
  Future<List<FriendEntry>> friends() async => [
    for (final MapEntry(key: id, value: f) in server.friendships.entries)
      if (f.a == _uid || f.b == _uid)
        FriendEntry(
          id: id,
          other: server.profiles[f.a == _uid ? f.b : f.a]!,
          accepted: f.accepted,
          incoming: f.b == _uid,
        ),
  ];

  @override
  Future<void> sendFriendRequest(String otherId) async {
    if (otherId == _uid) throw const OnlineException('Das bist du selbst');
    final exists = server.friendships.values.any(
      (f) => (f.a == _uid && f.b == otherId) || (f.b == _uid && f.a == otherId),
    );
    if (exists) throw const OnlineException('Anfrage gibt es schon');
    server.friendships[server.newId()] = (a: _uid, b: otherId, accepted: false);
  }

  @override
  Future<void> acceptFriend(String friendshipId) async {
    final f = server.friendships[friendshipId];
    if (f == null || f.b != _uid) throw const OnlineException('Nicht erlaubt');
    server.friendships[friendshipId] = (a: f.a, b: f.b, accepted: true);
  }

  @override
  Future<void> removeFriend(String friendshipId) async {
    final f = server.friendships[friendshipId];
    if (f != null && (f.a == _uid || f.b == _uid))
      server.friendships.remove(friendshipId);
  }

  int _count(String clanId) =>
      server.members.values.where((m) => m.clan == clanId).length;

  OnlineClan _withCount(OnlineClan c) => OnlineClan(
    id: c.id,
    name: c.name,
    tag: c.tag,
    motto: c.motto,
    color: c.color,
    open: c.open,
    ownerId: c.ownerId,
    memberCount: _count(c.id),
  );

  @override
  Future<List<OnlineClan>> clans({String query = ''}) async {
    final q = query.trim().toLowerCase();
    return [
      for (final c in server.clans.values)
        if (q.isEmpty ||
            c.name.toLowerCase().contains(q) ||
            c.tag.toLowerCase().contains(q))
          _withCount(c),
    ];
  }

  @override
  Future<OnlineClan?> myClan() async {
    final m = server.members[_uid];
    return m == null ? null : _withCount(server.clans[m.clan]!);
  }

  @override
  Future<List<ClanMemberEntry>> clanMembers(String clanId) async => [
    for (final MapEntry(key: id, value: m) in server.members.entries)
      if (m.clan == clanId) ClanMemberEntry(server.profiles[id]!, m.role),
  ];

  @override
  Future<OnlineClan> createClan({
    required String name,
    required String tag,
    String motto = '',
    int? color,
    bool open = true,
  }) async {
    if (server.members.containsKey(_uid)) {
      throw const OnlineException('Du bist schon in einem Clan');
    }
    final t = tag.trim().toUpperCase();
    if (server.clans.values.any((c) => c.tag == t || c.name == name.trim())) {
      throw const OnlineException('Name oder Kürzel ist schon vergeben');
    }
    final c = OnlineClan(
      id: server.newId(),
      name: name.trim(),
      tag: t,
      motto: motto,
      color: color,
      open: open,
      ownerId: _uid,
    );
    server.clans[c.id] = c;
    server.members[_uid] = (clan: c.id, role: 'leader');
    return _withCount(c);
  }

  @override
  Future<void> joinClan(String clanId) async {
    final c = server.clans[clanId];
    if (c == null || !c.open)
      throw const OnlineException('Clan nicht gefunden oder geschlossen');
    if (server.members.containsKey(_uid)) {
      throw const OnlineException('Du bist schon in einem Clan');
    }
    server.members[_uid] = (clan: clanId, role: 'member');
  }

  @override
  Future<void> leaveClan() async {
    final m = server.members.remove(_uid);
    if (m == null || m.role != 'leader') return;
    // Nachfolge wie im Server (009): dienstältester Offizier, sonst Mitglied.
    final rest = [
      for (final e in server.members.entries)
        if (e.value.clan == m.clan) e,
    ];
    if (rest.isEmpty) {
      server.clans.remove(m.clan);
      return;
    }
    final heir = rest.firstWhere((e) => e.value.role == 'officer', orElse: () => rest.first).key;
    server.members[heir] = (clan: m.clan, role: 'leader');
    server.clans[m.clan] = server.clans[m.clan]!.copyWith(ownerId: heir);
  }

  ({String clan, String role}) _myClanRole() =>
      server.members[_uid] ?? (throw const OnlineException('Du bist in keinem Clan'));

  @override
  Future<void> setClanRole(String playerId, String role) async {
    final me = _myClanRole();
    if (me.role != 'leader') throw const OnlineException('Nur der Anführer kann Rollen vergeben');
    if (role != 'officer' && role != 'member') throw const OnlineException('Ungültige Rolle');
    if (playerId == _uid) throw const OnlineException('Nicht die eigene Rolle');
    final t = server.members[playerId];
    if (t == null || t.clan != me.clan) throw const OnlineException('Nicht in deinem Clan');
    server.members[playerId] = (clan: me.clan, role: role);
  }

  @override
  Future<void> kickClanMember(String playerId) async {
    final me = _myClanRole();
    if (me.role != 'leader' && me.role != 'officer') throw const OnlineException('Keine Berechtigung');
    if (playerId == _uid) throw const OnlineException('Zum Austreten „Clan verlassen“ nutzen');
    final t = server.members[playerId];
    if (t == null || t.clan != me.clan) throw const OnlineException('Nicht in deinem Clan');
    if (t.role == 'leader' || (me.role == 'officer' && t.role == 'officer')) {
      throw const OnlineException('Keine Berechtigung');
    }
    server.members.remove(playerId);
  }

  @override
  Future<void> transferClan(String playerId) async {
    final me = _myClanRole();
    if (me.role != 'leader') throw const OnlineException('Nur der Anführer');
    if (playerId == _uid) throw const OnlineException('Du bist schon Anführer');
    final t = server.members[playerId];
    if (t == null || t.clan != me.clan) throw const OnlineException('Nicht in deinem Clan');
    server.members[playerId] = (clan: me.clan, role: 'leader');
    server.members[_uid] = (clan: me.clan, role: 'officer');
    server.clans[me.clan] = server.clans[me.clan]!.copyWith(ownerId: playerId);
  }

  @override
  Future<OnlineClan> updateClan({required String motto, int? color, required bool open}) async {
    final me = _myClanRole();
    if (me.role != 'leader') throw const OnlineException('Nur der Anführer');
    if (motto.trim().length > 80) throw const OnlineException('Motto höchstens 80 Zeichen');
    final c = server.clans[me.clan]!.copyWith(motto: motto.trim(), color: color, open: open);
    server.clans[me.clan] = c;
    return _withCount(c);
  }

  /// Wie der Server (026): Eigene offene Herausforderungen aufräumen.
  /// Fernschach bleibt stehen, außer [replaces] (gleicher Empfänger).
  void _dropWaiting({bool Function(OnlineGame g)? replaces}) {
    for (final g in server.games.values.toList()) {
      if (g.createdBy == _uid &&
          g.status == OnlineGameStatus.waiting &&
          (!g.isDaily || (replaces?.call(g) ?? false))) {
        server._emit(_copy(g, status: OnlineGameStatus.aborted));
      }
    }
  }

  @override
  Future<OnlineGame> createGame({
    required String color,
    required int initialMs,
    int incrementMs = 0,
    String? invitedId,
  }) async {
    // Wie der Server (007): 1–60 Minuten oder 1, 2, 3, 5, 7 Tage.
    if (initialMs >= OnlineGame.dayMs) {
      if (!const {1, 2, 3, 5, 7}.contains(initialMs ~/ OnlineGame.dayMs) ||
          initialMs % OnlineGame.dayMs != 0) {
        throw const OnlineException('Ungültige Bedenkzeit');
      }
      incrementMs = 0;
    } else if (initialMs < 60000 || initialMs > 3600000) {
      throw const OnlineException('Ungültige Bedenkzeit');
    }
    _dropWaiting(replaces: (g) =>
        initialMs >= OnlineGame.dayMs && g.invitedId == invitedId);
    final white =
        color == 'white' || (color == 'random' && Random().nextBool());
    final g = OnlineGame(
      id: server.newId(),
      whiteId: white ? _uid : null,
      blackId: white ? null : _uid,
      invitedId: invitedId,
      createdBy: _uid,
      initialMs: initialMs,
      incrementMs: incrementMs,
      moves: const [],
      whiteMs: initialMs,
      blackMs: initialMs,
      status: OnlineGameStatus.waiting,
      createdAt: server.now(),
    );
    server._emit(g);
    return g;
  }

  @override
  Future<List<OnlineGame>> openGames() async => [
    for (final g in server.games.values)
      if (g.status == OnlineGameStatus.waiting &&
          g.createdBy != _uid &&
          (g.invitedId == null || g.invitedId == _uid))
        g,
  ];

  @override
  Future<List<OnlineGame>> myGames() async => [
    for (final g in server.games.values)
      if ((g.status == OnlineGameStatus.waiting && g.createdBy == _uid) ||
          (g.status == OnlineGameStatus.active && g.isWhite(_uid) != null))
        g,
  ];

  @override
  Future<OnlineGame> game(String id) async =>
      server.games[id] ??
      (throw const OnlineException('Partie nicht gefunden'));

  @override
  Future<OnlineGame> joinGame(String id) async {
    final g = await game(id);
    if (g.status != OnlineGameStatus.waiting) {
      throw const OnlineException('Partie nicht mehr offen');
    }
    if (g.createdBy == _uid)
      throw const OnlineException('Eigene Herausforderung');
    if (g.invitedId != null && g.invitedId != _uid)
      throw const OnlineException('Nicht eingeladen');
    final n = _copy(
      g,
      whiteId: g.whiteId ?? _uid,
      blackId: g.blackId ?? _uid,
      status: OnlineGameStatus.active,
      lastMoveAt: server.now(),
    );
    server._emit(n);
    return n;
  }

  OnlineGame _copy(
    OnlineGame g, {
    String? whiteId,
    String? blackId,
    List<String>? moves,
    int? whiteMs,
    int? blackMs,
    OnlineGameStatus? status,
    String? result,
    String? reason,
    DateTime? lastMoveAt,
    Object? drawOffer = _keep,
    DateTime? endedAt,
    int? whiteRating,
    int? blackRating,
    int? whiteChange,
    int? blackChange,
    double? whiteRd,
    double? blackRd,
  }) => OnlineGame(
    id: g.id,
    whiteId: whiteId ?? g.whiteId,
    blackId: blackId ?? g.blackId,
    invitedId: g.invitedId,
    createdBy: g.createdBy,
    initialMs: g.initialMs,
    incrementMs: g.incrementMs,
    moves: moves ?? g.moves,
    whiteMs: whiteMs ?? g.whiteMs,
    blackMs: blackMs ?? g.blackMs,
    status: status ?? g.status,
    result: result ?? g.result,
    reason: reason ?? g.reason,
    rated: g.rated,
    lastMoveAt: lastMoveAt ?? g.lastMoveAt,
    createdAt: g.createdAt,
    drawOffer: identical(drawOffer, _keep) ? g.drawOffer : drawOffer as String?,
    arenaId: g.arenaId,
    tournamentId: g.tournamentId,
    endedAt: endedAt ?? g.endedAt,
    whiteRating: whiteRating ?? g.whiteRating,
    blackRating: blackRating ?? g.blackRating,
    whiteChange: whiteChange ?? g.whiteChange,
    blackChange: blackChange ?? g.blackChange,
    whiteRd: whiteRd ?? g.whiteRd,
    blackRd: blackRd ?? g.blackRd,
  );

  static const _keep = Object();

  OnlineGame _finish(OnlineGame g, String result, String reason) {
    var f = _copy(
      g,
      status: OnlineGameStatus.finished,
      result: result,
      reason: reason,
      endedAt: server.now(),
    );
    if (g.rated &&
        g.whiteId != null &&
        g.blackId != null &&
        g.moves.length >= 2) {
      // Glicko je Kategorie wie im Server (016).
      final w = server.profiles[g.whiteId]!;
      final b = server.profiles[g.blackId]!;
      final cat = g.category;
      final now = server.now();
      SpeedRating row(String id) =>
          server.ratings['$id|${cat.name}'] ??
          SpeedRating(playerId: id, category: cat, rating: 1200, rd: 350, games: 0);
      final pw = row(w.id);
      final pb = row(b.id);
      GlickoValue cur(SpeedRating r) {
        final v = GlickoValue(r.rating, r.rd);
        final last = r.lastPlayed;
        return last == null
            ? v
            : v.afterInactivity(now.difference(last).inMinutes / 1440.0);
      }
      final vw = cur(pw);
      final vb = cur(pb);
      final sw = result == '1-0' ? 1.0 : (result == '0-1' ? 0.0 : 0.5);
      final nw = glickoUpdate(vw, vb, sw);
      final nb = glickoUpdate(vb, vw, 1 - sw);
      SpeedRating next(SpeedRating old, GlickoValue n) {
        final games = old.games + 1;
        final peak = games >= 10 && n.rd <= 150
            ? max(old.peak ?? 0, n.rounded)
            : old.peak;
        return SpeedRating(playerId: old.playerId, category: cat, rating: n.rating,
            rd: n.rd, games: games, peak: peak, lastPlayed: now);
      }
      server.ratings['${w.id}|${cat.name}'] = next(pw, nw);
      server.ratings['${b.id}|${cat.name}'] = next(pb, nb);
      server.profiles[w.id] = w.copyWith(rating: nw.rounded, gamesPlayed: w.gamesPlayed + 1);
      server.profiles[b.id] = b.copyWith(rating: nb.rounded, gamesPlayed: b.gamesPlayed + 1);
      // Wertung nach der Partie merken (wie 012/016).
      f = _copy(f,
          whiteRating: nw.rounded, blackRating: nb.rounded,
          whiteChange: nw.rounded - pw.rating.round(),
          blackChange: nb.rounded - pb.rating.round(),
          whiteRd: nw.rd, blackRd: nb.rd);
    }
    // Arena-Punkte wie im Server (005).
    final arena = g.arenaId == null ? null : server.arenas[g.arenaId];
    if (arena != null &&
        g.moves.length >= 2 &&
        (g.createdAt ?? server.now()).isBefore(arena.endsAt)) {
      for (final p in [g.whiteId, g.blackId]) {
        final row = server.arenaPlayers['${arena.id}|$p'];
        if (row == null) continue;
        final sc = result == '1/2-1/2'
            ? 0.5
            : ((result == '1-0') == (p == g.whiteId) ? 1.0 : 0.0);
        row.games++;
        if (sc == 1) row.wins++;
        row.score += (sc == 1 ? 2 : (sc == 0.5 ? 1 : 0)) * (row.streak >= 2 ? 2 : 1);
        row.streak = sc == 1 ? row.streak + 1 : 0;
      }
    }
    server._emit(f);
    return f;
  }

  bool _isFriend(String? x) =>
      x != null &&
      server.friendships.values.any(
        (f) => f.accepted && ((f.a == _uid && f.b == x) || (f.b == _uid && f.a == x)),
      );

  @override
  Future<List<OnlineGame>> friendGames() async => [
    for (final g in server.games.values)
      if (g.status == OnlineGameStatus.active &&
          g.isWhite(_uid) == null &&
          (_isFriend(g.whiteId) || _isFriend(g.blackId)))
        g,
  ];

  @override
  Future<void> deleteAccount() async {
    final me = _uid;
    await leaveClan();
    server.friendships.removeWhere((_, f) => f.a == me || f.b == me);
    server.ratings.removeWhere((k, _) => k.startsWith('$me|'));
    server.puzzleScores.remove(me);
    server.profiles.remove(me);
    _me = null;
  }

  @override
  Future<List<SpeedRating>> playerRatings(String playerId) async => [
    for (final r in server.ratings.values)
      if (r.playerId == playerId) r,
  ];

  @override
  Future<List<SpeedRating>> playerRatingsOf(Iterable<String> playerIds) async => [
    for (final r in server.ratings.values)
      if (playerIds.contains(r.playerId)) r,
  ];

  @override
  Future<List<OnlineGame>> playerGames(String playerId, {int limit = 20}) async {
    final list = [
      for (final g in server.games.values)
        if (g.status == OnlineGameStatus.finished && g.isWhite(playerId) != null) g,
    ]..sort((a, b) => (b.endedAt ?? b.createdAt ?? DateTime(0))
        .compareTo(a.endedAt ?? a.createdAt ?? DateTime(0)));
    return list.take(limit).toList();
  }

  @override
  Future<List<OnlineArena>> arenas() async {
    final now = server.now();
    final list = [
      for (final a in server.arenas.values)
        if (a.endsAt.isAfter(now.subtract(const Duration(hours: 2))))
          OnlineArena(
            id: a.id,
            name: a.name,
            createdBy: a.createdBy,
            initialMs: a.initialMs,
            incrementMs: a.incrementMs,
            startsAt: a.startsAt,
            endsAt: a.endsAt,
            players: server.arenaPlayers.values.where((r) => r.arena == a.id).length,
            clanA: a.clanA,
            clanB: a.clanB,
            duelStatus: a.duelStatus,
            createdAt: a.createdAt,
          ),
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return list;
  }

  @override
  Future<OnlineArena> createArena({
    required String name,
    required int initialMs,
    int incrementMs = 0,
    required int minutes,
    int startInMinutes = 2,
  }) async {
    final n = name.trim();
    if (n.length < 3 || n.length > 40) throw const OnlineException('Name 3 bis 40 Zeichen');
    if (minutes < 10 || minutes > 60) throw const OnlineException('Dauer 10 bis 60 Minuten');
    final now = server.now();
    final open = server.arenas.values.where((a) => a.createdBy == _uid && !a.isDuel && a.endsAt.isAfter(now));
    if (open.length >= 2) throw const OnlineException('Du hast schon zwei offene Arenen');
    final start = now.add(Duration(minutes: startInMinutes));
    final a = OnlineArena(
      id: server.newId(),
      name: n,
      createdBy: _uid,
      initialMs: initialMs,
      incrementMs: incrementMs,
      startsAt: start,
      endsAt: start.add(Duration(minutes: minutes)),
      players: 1,
    );
    server.arenas[a.id] = a;
    server.arenaPlayers['${a.id}|$_uid'] = FakeArenaPlayer(a.id, _uid);
    return a;
  }

  @override
  Future<void> joinArena(String arenaId) async {
    final a = server.arenas[arenaId];
    if (a == null || !a.endsAt.isAfter(server.now())) {
      throw const OnlineException('Arena ist vorbei');
    }
    if (a.isDuel) {
      if (!a.accepted) throw const OnlineException('Das Clan-Duell wurde noch nicht angenommen');
      final clan = server.members[_uid]?.clan;
      if (clan == null || (clan != a.clanA && clan != a.clanB)) {
        throw const OnlineException('Nur für Mitglieder der beiden Clans');
      }
      server.arenaPlayers.putIfAbsent('$arenaId|$_uid', () => FakeArenaPlayer(arenaId, _uid)..clanId = clan);
      return;
    }
    server.arenaPlayers.putIfAbsent('$arenaId|$_uid', () => FakeArenaPlayer(arenaId, _uid));
  }

  @override
  Future<void> leaveArena(String arenaId) async {
    server.arenaPlayers['$arenaId|$_uid']?.searchingSince = null;
  }

  @override
  Future<List<ArenaStanding>> arenaStandings(String arenaId) async {
    final rows = server.arenaPlayers.values.where((r) => r.arena == arenaId).toList()
      ..sort((a, b) => b.score != a.score ? b.score.compareTo(a.score) : b.wins.compareTo(a.wins));
    return [
      for (final r in rows)
        ArenaStanding(
          player: server.profiles[r.player]!,
          score: r.score,
          games: r.games,
          wins: r.wins,
          streak: r.streak,
          searching: r.searchingSince != null,
          clanId: r.clanId,
        ),
    ];
  }

  @override
  Future<OnlineGame?> arenaPair(String arenaId) async {
    final a = server.arenas[arenaId];
    if (a == null) throw const OnlineException('Arena nicht gefunden');
    final mine = server.arenaPlayers['$arenaId|$_uid'];
    if (mine == null) throw const OnlineException('Du spielst in dieser Arena nicht mit');
    if (a.isDuel && !a.accepted) {
      throw const OnlineException('Das Clan-Duell wurde noch nicht angenommen');
    }
    final running = server.games.values.where((g) =>
        g.arenaId == arenaId &&
        g.status == OnlineGameStatus.active &&
        (g.whiteId == _uid || g.blackId == _uid));
    if (running.isNotEmpty) return running.first;
    final now = server.now();
    if (now.isBefore(a.startsAt) || !now.isBefore(a.endsAt)) {
      mine.searchingSince = null;
      return null;
    }
    final mineGames = server.games.values
        .where((g) => g.arenaId == arenaId && (g.whiteId == _uid || g.blackId == _uid))
        .toList()
      ..sort((x, y) => (y.createdAt ?? now).compareTo(x.createdAt ?? now));
    final lastOpp = mineGames.isEmpty ? null : mineGames.first.opponentOf(_uid);
    final waiting = server.arenaPlayers.values
        .where((r) =>
            r.arena == arenaId &&
            r.player != _uid &&
            (!a.isDuel || r.clanId != mine.clanId) &&
            r.searchingSince != null &&
            now.difference(r.searchingSince!) < const Duration(seconds: 30))
        .toList()
      ..sort((x, y) {
        final px = x.player == lastOpp ? 1 : 0, py = y.player == lastOpp ? 1 : 0;
        return px != py ? px - py : x.searchingSince!.compareTo(y.searchingSince!);
      });
    if (waiting.isEmpty) {
      mine.searchingSince = now;
      return null;
    }
    final other = waiting.first;
    final white = Random().nextBool();
    final g = OnlineGame(
      id: server.newId(),
      whiteId: white ? _uid : other.player,
      blackId: white ? other.player : _uid,
      createdBy: _uid,
      initialMs: a.initialMs,
      incrementMs: a.incrementMs,
      moves: const [],
      whiteMs: a.initialMs,
      blackMs: a.initialMs,
      status: OnlineGameStatus.active,
      lastMoveAt: now,
      createdAt: now,
      arenaId: arenaId,
    );
    mine.searchingSince = null;
    other.searchingSince = null;
    server._emit(g);
    return g;
  }

  // ---------------------------------------------- Turnier unter Freunden (015)

  @override
  Future<OnlineTournament> createTournament({
    required String name,
    required int initialMs,
    int incrementMs = 0,
    int maxPlayers = 8,
  }) async {
    final n = name.trim();
    if (n.length < 3 || n.length > 40) throw const OnlineException('Name: 3–40 Zeichen');
    if (initialMs < 60000 || initialMs > 3600000 || incrementMs < 0 || incrementMs > 60000) {
      throw const OnlineException('Ungültige Bedenkzeit');
    }
    if (maxPlayers < OnlineTournament.minPlayers || maxPlayers > OnlineTournament.maxPlayersLimit) {
      throw const OnlineException('3 bis 8 Plätze');
    }
    final mine = server.tournaments.values.where((t) =>
        t.createdBy == _uid &&
        (t.status == TournamentStatus.open || t.status == TournamentStatus.running));
    if (mine.length >= 3) throw const OnlineException('Höchstens 3 laufende Turniere');
    final t = OnlineTournament(
      id: server.newId(),
      name: n,
      createdBy: _uid,
      initialMs: initialMs,
      incrementMs: incrementMs,
      maxPlayers: maxPlayers,
      status: TournamentStatus.open,
      createdAt: server.now(),
    );
    server.tournaments[t.id] = t;
    server.tournamentPlayers['${t.id}|$_uid'] = server.now();
    return t;
  }

  int _tCount(String t) => server.tournamentPlayers.keys.where((k) => k.startsWith('$t|')).length;

  @override
  Future<void> joinTournament(String id) async {
    final t = server.tournaments[id];
    if (t == null || t.status != TournamentStatus.open) {
      throw const OnlineException('Turnier ist nicht mehr offen');
    }
    if (!_isFriend(t.createdBy)) throw const OnlineException('Nur für Freunde des Gründers');
    if (server.tournamentPlayers.containsKey('$id|$_uid')) return;
    if (_tCount(id) >= t.maxPlayers) throw const OnlineException('Turnier ist voll');
    server.tournamentPlayers['$id|$_uid'] = server.now();
  }

  @override
  Future<void> leaveTournament(String id) async {
    final t = server.tournaments[id];
    if (t == null || t.status != TournamentStatus.open) {
      throw const OnlineException('Nur vor dem Start möglich');
    }
    if (t.createdBy == _uid) throw const OnlineException('Der Gründer kann das Turnier nur absagen');
    server.tournamentPlayers.remove('$id|$_uid');
  }

  @override
  Future<void> cancelTournament(String id) async {
    final t = server.tournaments[id];
    if (t == null || t.createdBy != _uid) throw const OnlineException('Nur der Gründer');
    if (t.status != TournamentStatus.open && t.status != TournamentStatus.running) {
      throw const OnlineException('Turnier ist schon vorbei');
    }
    server.tournaments[id] = t.copyWith(status: TournamentStatus.cancelled, endedAt: server.now());
    for (final g in server.games.values.toList()) {
      if (g.tournamentId == id && g.status == OnlineGameStatus.waiting) {
        server._emit(_copy(g, status: OnlineGameStatus.aborted));
      }
    }
  }

  @override
  Future<void> startTournament(String id) async {
    final t = server.tournaments[id];
    if (t == null || t.createdBy != _uid) throw const OnlineException('Nur der Gründer');
    if (t.status != TournamentStatus.open) throw const OnlineException('Turnier läuft schon');
    final players = [
      for (final e in server.tournamentPlayers.entries)
        if (e.key.startsWith('$id|')) (e.key.split('|')[1], e.value),
    ]..sort((a, b) => a.$2 != b.$2 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1));
    if (players.length < OnlineTournament.minPlayers) throw const OnlineException('Mindestens 3 Spieler');
    for (final (round, w, b) in roundRobinPairings([for (final p in players) p.$1])) {
      final p = TournamentPairing(id: server.newId(), tournamentId: id, round: round, whiteId: w, blackId: b);
      server.pairings[p.id] = p;
    }
    server.tournaments[id] = t.copyWith(status: TournamentStatus.running, startedAt: server.now());
  }

  @override
  Future<List<OnlineTournament>> friendTournaments() async {
    final now = server.now();
    final list = [
      for (final t in server.tournaments.values)
        if ((t.createdBy == _uid ||
                server.tournamentPlayers.containsKey('${t.id}|$_uid') ||
                ((t.status == TournamentStatus.open || t.status == TournamentStatus.running) &&
                    _isFriend(t.createdBy))) &&
            (t.status == TournamentStatus.open ||
                t.status == TournamentStatus.running ||
                (t.endedAt != null && now.difference(t.endedAt!) < const Duration(days: 14))))
          t,
    ];
    int rank(OnlineTournament t) => switch (t.status) {
      TournamentStatus.running => 0,
      TournamentStatus.open => 1,
      _ => 2,
    };
    list.sort((a, b) => rank(a) != rank(b)
        ? rank(a).compareTo(rank(b))
        : (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    return list;
  }

  @override
  Future<OnlineTournament?> tournament(String id) async => server.tournaments[id];

  @override
  Future<List<TournamentStanding>> tournamentStandings(String id) async => server.tournamentTable(id);

  @override
  Future<List<TournamentPairing>> tournamentPairings(String id) async => [
    for (final p in server.pairings.values)
      if (p.tournamentId == id) p,
  ]..sort((a, b) => a.round.compareTo(b.round));

  @override
  Future<OnlineGame> tournamentPlay(String pairingId) async {
    final p = server.pairings[pairingId];
    if (p == null || !p.involves(_uid)) throw const OnlineException('Nicht deine Paarung');
    if (p.result != null) throw const OnlineException('Schon gespielt');
    final t = server.tournaments[p.tournamentId]!;
    if (t.status != TournamentStatus.running) throw const OnlineException('Turnier läuft nicht');
    final opp = p.whiteId == _uid ? p.blackId : p.whiteId;
    if (p.gameId != null) {
      final g = server.games[p.gameId]!;
      if (g.status == OnlineGameStatus.waiting && g.createdBy != _uid) {
        final n = _copy(g,
            whiteId: p.whiteId, blackId: p.blackId, status: OnlineGameStatus.active, lastMoveAt: server.now());
        server._emit(n);
        return n;
      }
      return g;
    }
    final g = OnlineGame(
      id: server.newId(),
      whiteId: p.whiteId == _uid ? _uid : null,
      blackId: p.blackId == _uid ? _uid : null,
      invitedId: opp,
      createdBy: _uid,
      initialMs: t.initialMs,
      incrementMs: t.incrementMs,
      moves: const [],
      whiteMs: t.initialMs,
      blackMs: t.initialMs,
      status: OnlineGameStatus.waiting,
      createdAt: server.now(),
      tournamentId: t.id,
    );
    server._emit(g);
    server.pairings[p.id] = p.copyWith(gameId: g.id);
    return g;
  }

  @override
  Future<void> tournamentForfeit(String pairingId, {String? winnerId}) async {
    final p = server.pairings[pairingId];
    if (p == null) throw const OnlineException('Paarung fehlt');
    final t = server.tournaments[p.tournamentId]!;
    if (t.createdBy != _uid) throw const OnlineException('Nur der Gründer');
    if (t.status != TournamentStatus.running || p.result != null) {
      throw const OnlineException('Schon entschieden');
    }
    if (winnerId != null && !p.involves(winnerId)) throw const OnlineException('Falscher Spieler');
    if (p.gameId != null) {
      final g = server.games[p.gameId]!;
      if (g.status == OnlineGameStatus.active) throw const OnlineException('Partie läuft gerade');
      if (g.status == OnlineGameStatus.waiting) server._emit(_copy(g, status: OnlineGameStatus.aborted));
    }
    server.pairings[p.id] = server.pairings[p.id]!.copyWith(
      gameId: null,
      forfeit: true,
      result: winnerId == null ? '1/2-1/2' : (winnerId == p.whiteId ? '1-0' : '0-1'),
    );
    server.tournamentRecount(p.tournamentId);
  }

  @override
  Future<OnlineArena> createClanDuel({
    required String otherClanId,
    required int initialMs,
    int incrementMs = 0,
    required int minutes,
  }) async {
    final m = server.members[_uid];
    if (m == null) throw const OnlineException('Du bist in keinem Clan');
    if (m.role != 'leader' && m.role != 'officer') {
      throw const OnlineException('Nur Anführer und Offiziere können Duelle starten');
    }
    if (otherClanId == m.clan) throw const OnlineException('Nicht gegen den eigenen Clan');
    final other = server.clans[otherClanId];
    if (other == null) throw const OnlineException('Clan nicht gefunden');
    if (minutes < 10 || minutes > 60) throw const OnlineException('Dauer 10 bis 60 Minuten');
    final now = server.now();
    final between = server.arenas.values.where((a) =>
        a.isDuel &&
        ({a.clanA, a.clanB}.containsAll([m.clan, otherClanId])) &&
        (a.pending(now) || (a.accepted && a.endsAt.isAfter(now))));
    if (between.isNotEmpty) throw const OnlineException('Zwischen euren Clans läuft schon ein Duell');
    final mineOpen = server.arenas.values.where((a) => a.clanA == m.clan && a.pending(now));
    if (mineOpen.length >= 3) throw const OnlineException('Höchstens drei offene Herausforderungen');
    final start = now.add(const Duration(days: 1));
    final a = OnlineArena(
      id: server.newId(),
      name: 'Clan-Duell ${server.clans[m.clan]!.tag} – ${other.tag}',
      createdBy: _uid,
      initialMs: initialMs,
      incrementMs: incrementMs,
      startsAt: start,
      endsAt: start.add(Duration(minutes: minutes)),
      clanA: m.clan,
      clanB: otherClanId,
      duelStatus: 'pending',
      createdAt: now,
    );
    server.arenas[a.id] = a;
    return a;
  }

  @override
  Future<OnlineArena> answerClanDuel(String arenaId, {required bool accept}) async {
    final a = server.arenas[arenaId];
    if (a == null || !a.isDuel) throw const OnlineException('Duell nicht gefunden');
    final m = server.members[_uid];
    if (m == null || m.clan != a.clanB || (m.role != 'leader' && m.role != 'officer')) {
      throw const OnlineException('Nur Anführer und Offiziere des herausgeforderten Clans');
    }
    final now = server.now();
    if (!a.pending(now)) throw const OnlineException('Herausforderung nicht mehr offen');
    final len = a.endsAt.difference(a.startsAt);
    final start = now.add(const Duration(minutes: 2));
    final n = accept
        ? a.copyWith(duelStatus: 'accepted', startsAt: start, endsAt: start.add(len))
        : a.copyWith(
            duelStatus: 'declined',
            startsAt: now.subtract(const Duration(seconds: 1)),
            endsAt: now,
          );
    server.arenas[a.id] = n;
    return n;
  }

  @override
  Future<List<OnlineArena>> clanDuels(String clanId) async {
    final now = server.now();
    return [
      for (final a in server.arenas.values)
        if (a.isDuel &&
            (a.clanA == clanId || a.clanB == clanId) &&
            a.endsAt.isAfter(now.subtract(const Duration(days: 7))))
          a,
    ]..sort((x, y) => (y.createdAt ?? now).compareTo(x.createdAt ?? now));
  }

  @override
  Future<OnlineGame> playMove(
    String id,
    String uci,
    int ply, {
    String? endResult,
    String? endReason,
  }) async {
    if (!RegExp(r'^[a-h][1-8][a-h][1-8][qrbn]?$').hasMatch(uci)) {
      throw const OnlineException('Ungültiger Zug');
    }
    final g = await game(id);
    if (g.status != OnlineGameStatus.active)
      throw const OnlineException('Partie läuft nicht');
    final n = g.moves.length;
    if (ply != n + 1) throw const OnlineException('Falsche Zugnummer');
    final white = n.isEven;
    if ((white ? g.whiteId : g.blackId) != _uid)
      throw const OnlineException('Nicht am Zug');
    final spent = n < 2
        ? 0
        : server.now().difference(g.lastMoveAt!).inMilliseconds;
    final left = (white ? g.whiteMs : g.blackMs) - spent;
    if (left <= 0) {
      return _finish(
        _copy(g, whiteMs: white ? 0 : null, blackMs: white ? null : 0),
        white ? '0-1' : '1-0',
        'timeout',
      );
    }
    // Wie der echte Server (003): Zug prüfen, Matt/Patt selbst erkennen.
    var pos = ChessPosition.fromFen(ChessPosition.initialFen);
    for (final m in g.moves) {
      pos = pos.after(pos.legalMoves.firstWhere((x) => x.uci == m));
    }
    final move = pos.legalMoves.where((x) => x.uci == uci).firstOrNull;
    if (move == null) throw const OnlineException('Ungültiger Zug');
    pos = pos.after(move);
    var next = _copy(
      g,
      moves: [...g.moves, uci],
      // Fernschach (007): nach jedem Zug beide Uhren wieder voll.
      whiteMs: g.isDaily ? g.initialMs : (white ? left + g.incrementMs : null),
      blackMs: g.isDaily ? g.initialMs : (white ? null : left + g.incrementMs),
      lastMoveAt: server.now(),
      drawOffer: null,
    );
    if (pos.legalMoves.isEmpty) {
      return pos.isCheckmate
          ? _finish(next, white ? '1-0' : '0-1', 'checkmate')
          : _finish(next, '1/2-1/2', 'stalemate');
    }
    const draws = {'repetition', 'fiftyMoves', 'insufficientMaterial'};
    if (endResult == '1/2-1/2' && draws.contains(endReason)) {
      return _finish(next, endResult!, endReason!);
    }
    server._emit(next);
    return next;
  }

  @override
  Future<OnlineGame> offerDraw(String id) async {
    final g = await game(id);
    if (g.isWhite(_uid) == null) throw const OnlineException('Nicht deine Partie');
    if (g.status != OnlineGameStatus.active)
      throw const OnlineException('Partie läuft nicht');
    if (g.drawOffer != null) return g;
    final next = _copy(g, drawOffer: _uid);
    server._emit(next);
    return next;
  }

  @override
  Future<OnlineGame> answerDraw(String id, {required bool accept}) async {
    final g = await game(id);
    if (g.isWhite(_uid) == null) throw const OnlineException('Nicht deine Partie');
    if (g.status != OnlineGameStatus.active)
      throw const OnlineException('Partie läuft nicht');
    if (g.drawOffer == null || g.drawOffer == _uid)
      throw const OnlineException('Kein Remis-Angebot');
    if (accept) return _finish(_copy(g, drawOffer: null), '1/2-1/2', 'agreement');
    final next = _copy(g, drawOffer: null);
    server._emit(next);
    return next;
  }

  @override
  Future<OnlineGame> resign(String id) async {
    final g = await game(id);
    final white = g.isWhite(_uid);
    if (white == null) throw const OnlineException('Nicht deine Partie');
    if (g.status != OnlineGameStatus.active)
      throw const OnlineException('Partie läuft nicht');
    return _finish(g, white ? '0-1' : '1-0', 'resign');
  }

  // ---------------------------------------------- Bots (wie 023)

  /// Als Bot handeln (für die Bot-Funktionen unten).
  Future<T> _asBot<T>(String bot, Future<T> Function() f) async {
    final me = _me;
    _me = bot;
    try {
      return await f();
    } finally {
      _me = me;
    }
  }

  String? _botOpponent(OnlineGame g) {
    final opp = g.opponentOf(_uid);
    return opp != null && server.bots.containsKey(opp) && g.isWhite(_uid) != null ? opp : null;
  }

  @override
  Future<OnlineGame> botFill(String gameId) async {
    final g = await game(gameId);
    final s = server.botSettings;
    if (g.status != OnlineGameStatus.waiting || g.createdBy != _uid || !s.enabled ||
        g.isDaily || g.arenaId != null) {
      return g;
    }
    String? bot;
    if (g.invitedId != null) {
      if (!server.bots.containsKey(g.invitedId)) return g;
      bot = g.invitedId;
    } else {
      final age = server.now().difference(g.createdAt ?? server.now());
      if (age < Duration(seconds: s.waitSeconds)) return g;
      final my = server.profiles[_uid]!.rating;
      final busy = {
        for (final x in server.games.values)
          if (x.status == OnlineGameStatus.active) ...[?x.whiteId, ?x.blackId],
      };
      final free = [
        for (final b in server.bots.keys)
          if (!busy.contains(b)) b,
      ]..sort((a, b) => (server.profiles[a]!.rating - my).abs()
          .compareTo((server.profiles[b]!.rating - my).abs()));
      if (free.isEmpty) return g;
      bot = free.first;
    }
    return _asBot(bot!, () => joinGame(gameId));
  }

  @override
  Future<BotInfo?> botInfo(String gameId) async {
    final g = await game(gameId);
    final b = _botOpponent(g);
    if (b == null) return null;
    final info = server.bots[b]!;
    return BotInfo(
      botId: b,
      rating: server.profiles[b]!.rating,
      tempo: info.tempo,
      opening: info.opening,
    );
  }

  @override
  Future<OnlineGame> botMove(
    String gameId,
    String uci,
    int ply, {
    required int thinkMs,
    String? endResult,
    String? endReason,
  }) async {
    final g = await game(gameId);
    final b = _botOpponent(g);
    if (b == null) throw const OnlineException('Nicht am Zug');
    // Verbrauchte Zeit höchstens die geplante Bedenkzeit (wie der Server).
    final last = g.lastMoveAt;
    if (last != null &&
        server.now().difference(last).inMilliseconds > thinkMs) {
      server.games[g.id] = _copy(
        g,
        lastMoveAt: server.now().subtract(Duration(milliseconds: thinkMs)),
      );
    }
    return _asBot(b, () => playMove(gameId, uci, ply,
        endResult: endResult, endReason: endReason));
  }

  @override
  Future<OnlineGame> botResign(String gameId) async {
    final g = await game(gameId);
    final b = _botOpponent(g);
    if (b == null) throw const OnlineException('Nicht deine Partie');
    if (g.status != OnlineGameStatus.active) return g;
    return _asBot(b, () => resign(gameId));
  }

  @override
  Future<OnlineGame> botAnswerDraw(String gameId, {required bool accept}) async {
    final g = await game(gameId);
    final b = _botOpponent(g);
    if (b == null) throw const OnlineException('Nicht deine Partie');
    if (g.status != OnlineGameStatus.active || g.drawOffer != _uid) return g;
    return _asBot(b, () => answerDraw(gameId, accept: accept));
  }

  @override
  Future<void> botEmote(String gameId, int code) async {
    final g = await game(gameId);
    final b = _botOpponent(g);
    if (b == null) throw const OnlineException('Nicht deine Partie');
    await _asBot(b, () => sendEmote(gameId, code));
  }

  @override
  Future<OnlineGame> botClaimTimeout(String gameId) async {
    final g = await game(gameId);
    final b = _botOpponent(g);
    if (b == null) throw const OnlineException('Nicht deine Partie');
    if (g.status != OnlineGameStatus.active) return g;
    if (g.isWhite(_uid) != g.whiteToMove) return g; // Bot ist am Zug
    return _asBot(b, () => claimTimeout(gameId));
  }

  @override
  Future<BotSettings> botSettings() async {
    if (server.profiles[_uid]?.isAdmin != true) {
      throw const OnlineException('Nur der Besitzer.');
    }
    final s = server.botSettings;
    return BotSettings(
      enabled: s.enabled,
      waitSeconds: s.waitSeconds,
      rated: s.rated,
      bots: server.bots.length,
    );
  }

  @override
  Future<void> setBotSettings({
    required bool enabled,
    required int waitSeconds,
    required bool rated,
  }) async {
    if (server.profiles[_uid]?.isAdmin != true) {
      throw const OnlineException('Nur der Besitzer.');
    }
    server.botSettings = BotSettings(
      enabled: enabled,
      waitSeconds: waitSeconds.clamp(3, 120),
      rated: rated,
    );
  }

  @override
  Future<bool> rankingBots() async {
    if (server.profiles[_uid]?.isAdmin != true) throw const OnlineException('Nur der Besitzer.');
    return server.rankingBots;
  }

  @override
  Future<void> setRankingBots(bool show) async {
    if (server.profiles[_uid]?.isAdmin != true) throw const OnlineException('Nur der Besitzer.');
    server.rankingBots = show;
  }

  void _ownerOnly() {
    if (server.profiles[_uid]?.isAdmin != true) throw const OnlineException('Nur der Besitzer.');
  }

  @override
  Future<List<FeedbackItem>> feedbackList() async {
    _ownerOnly();
    return [...server.feedback]..sort((a, b) =>
        a.done != b.done ? (a.done ? 1 : -1) : b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<int> openFeedback() async {
    _ownerOnly();
    return server.feedback.where((f) => !f.done).length;
  }

  @override
  Future<void> setFeedbackDone(int id, bool done) async {
    _ownerOnly();
    final i = server.feedback.indexWhere((f) => f.id == id);
    if (i >= 0) server.feedback[i] = server.feedback[i].withDone(done);
  }

  @override
  Future<void> deleteFeedback(int id) async {
    _ownerOnly();
    server.feedback.removeWhere((f) => f.id == id);
  }

  @override
  Future<OnlineGame> claimTimeout(String id) async {
    final g = await game(id);
    if (g.status != OnlineGameStatus.active) return g;
    final mine = g.isWhite(_uid);
    if (mine == null) throw const OnlineException('Nicht deine Partie');
    if (mine == g.whiteToMove)
      throw const OnlineException('Du bist selbst am Zug');
    // Bot am Zug „denkt noch“ (023): kein Zeitverlust, wenn die App zu war.
    if (server.bots.containsKey(g.whiteToMove ? g.whiteId : g.blackId) &&
        !server.bots.containsKey(_uid)) {
      return g;
    }
    final elapsed = server.now().difference(g.lastMoveAt!).inMilliseconds;
    if (g.moves.length < 2) {
      if (elapsed > (g.isDaily ? g.initialMs : 60000)) {
        final a = _copy(
          g,
          status: OnlineGameStatus.aborted,
          reason: 'no_start',
        );
        server._emit(a);
        return a;
      }
      return g;
    }
    final left = (g.whiteToMove ? g.whiteMs : g.blackMs) - elapsed;
    if (left > 0) return g;
    return _finish(g, g.whiteToMove ? '0-1' : '1-0', 'timeout');
  }

  @override
  Future<void> cancelGame(String id) async {
    final g = server.games[id];
    if (g != null &&
        g.status == OnlineGameStatus.waiting &&
        g.createdBy == _uid) {
      server._emit(_copy(g, status: OnlineGameStatus.aborted));
    }
  }

  @override
  Stream<OnlineGame> watchGame(String id) => server.watch(id);

  @override
  Future<OnlineGame> quickMatch({
    required int initialMs,
    int incrementMs = 0,
  }) async {
    final myRating = server.profiles[_uid]!.rating;
    final candidates =
        [
          for (final g in server.games.values)
            if (g.status == OnlineGameStatus.waiting &&
                g.invitedId == null &&
                g.createdBy != _uid &&
                g.initialMs == initialMs &&
                g.incrementMs == incrementMs)
              g,
        ]..sort(
          (a, b) =>
              (server.profiles[a.createdBy]!.rating - myRating).abs().compareTo(
                (server.profiles[b.createdBy]!.rating - myRating).abs(),
              ),
        );
    if (candidates.isNotEmpty) {
      _dropWaiting();
      return joinGame(candidates.first.id);
    }
    return createGame(
      color: 'random',
      initialMs: initialMs,
      incrementMs: incrementMs,
    );
  }

  bool _friends(String a, String b) => server.friendships.values.any(
    (f) => f.accepted && ((f.a == a && f.b == b) || (f.a == b && f.b == a)),
  );

  bool _member(String p, String clan) => server.members[p]?.clan == clan;

  @override
  Future<List<OnlineMessage>> friendMessages(
    String friendId, {
    int limit = 100,
  }) async {
    final list = [
      for (final m in server.messages)
        if (m.isWithFriend(_uid, friendId)) m,
    ];
    return list.length > limit ? list.sublist(list.length - limit) : list;
  }

  @override
  Future<List<OnlineMessage>> clanMessages(
    String clanId, {
    int limit = 100,
  }) async {
    if (!_member(_uid, clanId)) return const [];
    final list = [
      for (final m in server.messages)
        if (m.clanId == clanId) m,
    ];
    return list.length > limit ? list.sublist(list.length - limit) : list;
  }

  @override
  Future<OnlineMessage> sendMessage({
    String? toId,
    String? clanId,
    required String text,
  }) async {
    final t = text.trim();
    if (t.isEmpty || t.length > OnlineMessage.maxLength) {
      throw const OnlineException('Nachricht: 1–300 Zeichen');
    }
    if ((toId == null) == (clanId == null))
      throw const OnlineException('Empfänger fehlt');
    if (toId != null && !_friends(_uid, toId))
      throw const OnlineException('Nur an Freunde');
    if (clanId != null && !_member(_uid, clanId))
      throw const OnlineException('Nicht im Clan');
    final m = OnlineMessage(
      id: server.newId(),
      fromId: _uid,
      toId: toId,
      clanId: clanId,
      text: t,
      sentAt: server.now(),
    );
    server.messages.add(m);
    server._messageStream.add(m);
    return m;
  }

  @override
  Future<void> reportMessage(String messageId) async {
    final i = server.messages.indexWhere((m) => m.id == messageId);
    if (i < 0 || server.messages[i].fromId == _uid)
      throw const OnlineException('Nicht erlaubt');
    final m = server.messages[i];
    server.messages[i] = OnlineMessage(
      id: m.id,
      fromId: m.fromId,
      toId: m.toId,
      clanId: m.clanId,
      text: m.text,
      sentAt: m.sentAt,
      reported: true,
    );
  }

  @override
  Stream<OnlineMessage> watchMessages() => server._messageStream.stream.where(
    (m) =>
        m.fromId == _uid ||
        m.toId == _uid ||
        (m.clanId != null && _member(_uid, m.clanId!)),
  );

  @override
  Future<void> dispose() async {}
}
