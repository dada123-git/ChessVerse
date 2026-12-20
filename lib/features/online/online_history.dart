import '../board/chess_position.dart';
import '../rating/glicko.dart';
import '../rating/rating_book.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import '../storage/pgn.dart';
import 'online_api.dart';
import 'online_game_page.dart' show gameFromUci;
import 'online_service.dart';

/// Beendete Online-Partie in den eigenen Verlauf eintragen (ID „online-…“).
/// Gibt false zurück, wenn es nichts einzutragen gab.
Future<bool> saveOnlineGame(OnlineGame g, {required String myId, required String opponentName, int? playMs}) async {
  final white = g.isWhite(myId);
  if (white == null || g.status != OnlineGameStatus.finished || g.moves.isEmpty) return false;
  final result = g.result ?? '*';
  final me = AppData.instance.profile.displayName;
  final start = g.createdAt ?? DateTime.now();
  await AppData.instance.recordFinished(
    id: 'online-${g.id}',
    settings: GameSettings(
      mode: GameMode.online,
      humanColor: white ? PieceColor.white : PieceColor.black,
      timeBase: g.initialMs ~/ 1000,
      timeIncrement: g.incrementMs ~/ 1000,
      opponentName: opponentName,
      rated: g.rated,
    ),
    startFen: ChessPosition.initialFen,
    moves: g.moves,
    pgn: buildPgn(
      game: gameFromUci(g.moves),
      white: white ? me : opponentName,
      black: white ? opponentName : me,
      date: start,
      timeBase: g.initialMs ~/ 1000,
      timeIncrement: g.incrementMs ~/ 1000,
      result: result,
      site: 'ChessRegent Online',
    ),
    result: result,
    reason: g.reason ?? '',
    startedAt: start,
    endedAt: g.lastMoveAt,
    // Fernpartie: Schätzung 20 s pro Zug statt Start bis Ende (Tage).
    playMs: playMs ??
        (g.isDaily ? (g.moves.length * 20000).clamp(0, 45 * 60000) : null),
  );
  return true;
}

/// Holt beendete Online-Partien nach, die noch nicht im Verlauf stehen
/// (z. B. Fernpartien, die endeten, während die Seite zu war).
/// Gibt die Zahl der neu eingetragenen Partien zurück.
Future<int> syncOnlineHistory() async {
  final s = OnlineService.instance;
  if (!s.ready) return 0;
  final api = s.api;
  final me = api.userId;
  if (me == null) return 0;
  final known = {for (final r in AppData.instance.history) r.id};
  final missing = [
    for (final g in await api.playerGames(me, limit: 20))
      if (g.moves.isNotEmpty && !known.contains('online-${g.id}')) g,
  ];
  if (missing.isEmpty) return 0;
  final names = {
    for (final p in await api.profilesByIds({for (final g in missing) ?g.opponentOf(me)})) p.id: p.name,
  };
  // Älteste zuerst, damit die neueste oben im Verlauf steht.
  missing.sort((a, b) => (a.lastMoveAt ?? a.createdAt ?? DateTime(0))
      .compareTo(b.lastMoveAt ?? b.createdAt ?? DateTime(0)));
  var added = 0;
  for (final g in missing) {
    if (await saveOnlineGame(g, myId: me, opponentName: names[g.opponentOf(me)] ?? '?')) added++;
  }
  return added;
}

/// Online-Wertungen (Bullet/Blitz/Rapid) vom Server holen und mit den
/// gewerteten Partien in den Elo-Verlauf übernehmen. Die Rechnung macht
/// der Server (016_glicko.sql); hier wird nichts selbst gewertet.
Future<void> syncOnlineRatings() async {
  final s = OnlineService.instance;
  if (!s.ready) return;
  final api = s.api;
  final me = api.userId;
  if (me == null) return;
  final book = AppData.instance.ratings;
  final List<SpeedRating> mine;
  try {
    mine = await api.playerRatings(me);
  } catch (_) {
    return; // Server noch ohne 016_glicko.sql: nichts übernehmen.
  }
  for (final r in mine) {
    book.setOnline(
      r.category,
      rating: r.rating,
      rd: r.rd,
      games: r.games,
      peak: r.peak,
      last: r.lastPlayed,
    );
  }
  final games = await api.playerGames(me, limit: 50);
  final ids = {for (final g in games) ?g.opponentOf(me)};
  final names = ids.isEmpty
      ? const <String, String>{}
      : {for (final p in await api.profilesByIds(ids)) p.id: p.name};
  for (final g in games) {
    final after = g.ratingAfterFor(me);
    final change = g.ratingChangeFor(me);
    final rd = g.rdFor(me);
    final score = g.scoreFor(me);
    // Nur Glicko-Partien (ab 016 mit Unsicherheit), ältere Elo-Werte nicht.
    if (after == null || change == null || rd == null || score == null) continue;
    final opp = g.opponentOf(me);
    book.addOnlineEntry(RatingEntry(
      gameId: 'online-${g.id}',
      category: g.category,
      date: g.endedAt ?? g.lastMoveAt ?? DateTime.now(),
      before: after - change,
      after: after,
      rd: rd,
      opponent: names[opp] ?? '?',
      opponentRating: opp == null ? null : g.ratingAfterFor(opp),
      score: score,
      provisional: rd > kProvisionalRd,
    ));
  }
  await AppData.instance.saveRatings();
}
