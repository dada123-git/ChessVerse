import '../board/chess_position.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import '../storage/pgn.dart';
import 'online_api.dart';
import 'online_game_page.dart' show gameFromUci;
import 'online_service.dart';

/// Beendete Online-Partie in den eigenen Verlauf eintragen (ID „online-…“).
/// Gibt false zurück, wenn es nichts einzutragen gab.
Future<bool> saveOnlineGame(OnlineGame g, {required String myId, required String opponentName}) async {
  final white = g.isWhite(myId);
  if (white == null || g.status != OnlineGameStatus.finished || g.moves.isEmpty) return false;
  final result = g.result ?? '*';
  final me = AppData.instance.profile.name;
  final start = g.createdAt ?? DateTime.now();
  await AppData.instance.recordFinished(
    id: 'online-${g.id}',
    settings: GameSettings(
      mode: GameMode.online,
      humanColor: white ? PieceColor.white : PieceColor.black,
      timeBase: g.initialMs ~/ 1000,
      timeIncrement: g.incrementMs ~/ 1000,
      opponentName: opponentName,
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
      site: 'ChessVerse Online',
    ),
    result: result,
    reason: g.reason ?? '',
    startedAt: start,
    endedAt: g.lastMoveAt,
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
