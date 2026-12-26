import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/online/chat_filter.dart';
import 'package:chessverse/features/online/chat_page.dart';
import 'package:chessverse/features/online/arena_page.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_social_page.dart';
import 'package:chessverse/features/online/online_stats_page.dart';
import 'package:chessverse/features/online/friend_tournament_page.dart';
import 'package:chessverse/features/online/online_profile_widgets.dart';
import 'package:chessverse/features/online/leaderboard_page.dart';
import 'package:chessverse/features/online/puzzle_score_sync.dart';
import 'package:chessverse/features/puzzles/puzzle_service.dart';
import 'package:chessverse/features/online/clan_duel_page.dart';
import 'package:chessverse/features/online/clan_admin.dart';
import 'package:chessverse/features/online/online_history.dart';
import 'package:chessverse/features/achievements/achievements.dart';
import 'package:chessverse/features/online/online_alerts.dart';
import 'package:chessverse/core/navigation/main_shell.dart';
import 'package:chessverse/features/online/online_game_page.dart';
import 'package:chessverse/features/online/online_hub_page.dart';
import 'package:chessverse/features/online/online_models.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/play/game_setup_page.dart';
import 'package:chessverse/features/settings/app_settings.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

Future<(FakeOnlineApi, FakeOnlineApi)> twoPlayers(FakeOnlineServer s) async {
  final a = FakeOnlineApi(s, name: 'Anna');
  final b = FakeOnlineApi(s, name: 'Ben');
  await a.signIn();
  await b.signIn();
  return (a, b);
}

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    ClanDraftService.instance = ClanDraftService(MemoryStore());
    OnlineService.instance = OnlineService();
    OnlineAlerts.autoRefresh = false;
    OnlineAlerts.instance = OnlineAlerts();
    RankMemory.instance = RankMemory(MemoryStore());
  });

  test('Ohne online.json bleibt alles offline', () async {
    final s = OnlineService();
    expect(s.configured, isFalse);
    expect(s.state, OnlineState.notConfigured);
    await s.connect();
    expect(s.ready, isFalse);
  });

  test('Verbinden übernimmt den Namen aus dem App-Profil', () async {
    await AppData.instance.updateProfile(name: 'Marie');
    final server = FakeOnlineServer();
    final s = OnlineService(() => FakeOnlineApi(server));
    await s.connect();
    expect(s.ready, isTrue);
    expect(s.me!.name, 'Marie');
    expect(s.me!.rating, 1200);
    expect(s.me!.friendCode.length, 8);
  });

  test('Partie: annehmen, abwechselnd ziehen, aufgeben, Wertung', () async {
    final server = FakeOnlineServer();
    final (a, b) = await twoPlayers(server);
    final g = await a.createGame(color: 'white', initialMs: 180000, incrementMs: 2000);
    expect(g.status, OnlineGameStatus.waiting);
    expect(await a.openGames(), isEmpty, reason: 'eigene Herausforderung nicht in der Liste');
    final open = await b.openGames();
    expect(open.single.id, g.id);
    final joined = await b.joinGame(g.id);
    expect(joined.status, OnlineGameStatus.active);
    expect(joined.blackId, b.userId);

    await a.playMove(g.id, 'e2e4', 1);
    await expectLater(a.playMove(g.id, 'd2d4', 2), throwsA(isA<OnlineException>()));
    await expectLater(b.playMove(g.id, 'e7e5', 3), throwsA(isA<OnlineException>()));
    final after = await b.playMove(g.id, 'e7e5', 2);
    expect(after.moves, ['e2e4', 'e7e5']);
    expect(after.whiteMs, 182000, reason: 'erster Zug kostet keine Zeit, plus Zuschlag');

    final done = await b.resign(g.id);
    expect(done.result, '1-0');
    expect((await a.myProfile()).rating, 1362);
    expect((await b.myProfile()).rating, 1038);
    expect((await a.myProfile()).gamesPlayed, 1);
  });

  test('Zeit abgelaufen: der Gegner kann den Sieg beanspruchen', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    final g = await a.createGame(color: 'white', initialMs: 60000);
    await b.joinGame(g.id);
    await a.playMove(g.id, 'e2e4', 1);
    await b.playMove(g.id, 'e7e5', 2);
    now = now.add(const Duration(seconds: 30));
    expect((await b.claimTimeout(g.id)).status, OnlineGameStatus.active);
    now = now.add(const Duration(seconds: 31));
    final r = await b.claimTimeout(g.id);
    expect(r.result, '0-1');
    expect(r.reason, 'timeout');
  });

  test('Server prüft Züge: ungültig abgelehnt, Matt selbst erkannt', () async {
    final server = FakeOnlineServer();
    final (a, b) = await twoPlayers(server);
    final g = await a.createGame(color: 'white', initialMs: 60000);
    await b.joinGame(g.id);
    await expectLater(a.playMove(g.id, 'e2e5', 1), throwsA(isA<OnlineException>()));
    final fake = await a.playMove(g.id, 'f2f3', 1, endResult: '1-0', endReason: 'checkmate');
    expect(fake.status, OnlineGameStatus.active);
    await b.playMove(g.id, 'e7e5', 2);
    await a.playMove(g.id, 'g2g4', 3);
    final mate = await b.playMove(g.id, 'd8h4', 4);
    expect(mate.status, OnlineGameStatus.finished);
    expect(mate.result, '0-1');
    expect(mate.reason, 'checkmate');
  });

  test('Remis anbieten, ablehnen, nach Zug weg, annehmen', () async {
    final server = FakeOnlineServer();
    final (a, b) = await twoPlayers(server);
    final g = await a.createGame(color: 'white', initialMs: 60000);
    await b.joinGame(g.id);
    await a.playMove(g.id, 'e2e4', 1);
    await b.playMove(g.id, 'e7e5', 2);
    expect((await a.offerDraw(g.id)).drawOffer, a.userId);
    await expectLater(a.answerDraw(g.id, accept: true), throwsA(isA<OnlineException>()));
    expect((await b.answerDraw(g.id, accept: false)).drawOffer, isNull);
    await a.offerDraw(g.id);
    expect((await a.playMove(g.id, 'g1f3', 3)).drawOffer, isNull);
    await b.offerDraw(g.id);
    final r = await a.answerDraw(g.id, accept: true);
    expect(r.status, OnlineGameStatus.finished);
    expect(r.result, '1/2-1/2');
    expect(r.reason, 'agreement');
  });

  test('Ohne ersten Zug wird nach 60 s ohne Wertung abgebrochen', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    final g = await a.createGame(color: 'white', initialMs: 60000);
    await b.joinGame(g.id);
    now = now.add(const Duration(seconds: 61));
    final r = await b.claimTimeout(g.id);
    expect(r.status, OnlineGameStatus.aborted);
    expect((await a.myProfile()).rating, 1200);
  });

  test('Freunde per Code, annehmen, entfernen', () async {
    final server = FakeOnlineServer();
    final (a, b) = await twoPlayers(server);
    final code = (await b.myProfile()).friendCode;
    final found = await a.findByFriendCode(code.toLowerCase());
    expect(found!.name, 'Ben');
    await a.sendFriendRequest(found.id);
    await expectLater(a.sendFriendRequest(found.id), throwsA(isA<OnlineException>()));
    final req = (await b.friends()).single;
    expect(req.incoming, isTrue);
    expect(req.accepted, isFalse);
    await expectLater(a.acceptFriend(req.id), throwsA(isA<OnlineException>()));
    await b.acceptFriend(req.id);
    expect((await a.friends()).single.accepted, isTrue);
    await a.removeFriend(req.id);
    expect(await b.friends(), isEmpty);
  });

  test('Clans: gründen, suchen, beitreten, verlassen', () async {
    final server = FakeOnlineServer();
    final (a, b) = await twoPlayers(server);
    final c = await a.createClan(name: 'Die Läufer', tag: 'laeu', motto: 'Diagonal denken');
    expect(c.tag, 'LAEU');
    await expectLater(b.createClan(name: 'Andere', tag: 'LAEU'), throwsA(isA<OnlineException>()));
    expect((await b.clans(query: 'läuf')).single.memberCount, 1);
    await b.joinClan(c.id);
    expect((await a.clanMembers(c.id)).length, 2);
    expect((await b.myClan())!.memberCount, 2);
    await b.leaveClan();
    expect(await b.myClan(), isNull);
  });

  test('gameFromUci baut die Partie nach', () {
    final g = gameFromUci(['e2e4', 'e7e5', 'g1f3', 'xx']);
    expect(g.moves.length, 3);
    expect(g.position.pieceAt(parseSquare('f3'))?.type, PieceType.knight);
  });

  testWidgets('Ohne Server zeigt der Online-Bereich die Vorschau', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ChessVerseApp(home: OnlineHubPage()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open_clan_draft')), findsOneWidget);
  });

  testWidgets('Online-Bereich: verbunden, Kacheln sichtbar', (tester) async {
    final server = FakeOnlineServer();
    OnlineService.instance = OnlineService(() => FakeOnlineApi(server, name: 'Anna'));
    await tester.pumpWidget(const ChessVerseApp(home: OnlineHubPage()));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('online_hero')), findsOneWidget);
    expect(find.byKey(const Key('online_play')), findsOneWidget);
    expect(find.byKey(const Key('online_friends')), findsOneWidget);
    expect(find.byKey(const Key('online_clans')), findsOneWidget);
    expect(find.byKey(const Key('online_ranking')), findsOneWidget);
  });

  testWidgets('Neue Partie: Online-Karte öffnet die Lobby, wenn verbunden', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    OnlineService.instance = OnlineService(() => FakeOnlineApi(server, name: 'Anna'));
    await OnlineService.instance.connect();
    await tester.pumpWidget(const ChessVerseApp(home: GameSetupPage()));
    await tester.pump();
    expect(find.text('Offline'), findsNothing);
    await tester.tap(find.byKey(const Key('opp_online')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(OnlineLobbyPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Lobby: Herausforderung, Gegner nimmt an, Zug, Aufgabe', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();

    await tester.pumpWidget(const ChessVerseApp(
        home: OnlineLobbyPage(pollInterval: Duration(milliseconds: 200))));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('lobby_tc_0')));
    await tester.pump();
    await tester.tap(find.text('Weiß'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lobby_create')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('lobby_waiting')), findsOneWidget);

    // Ben nimmt an -> Partie öffnet sich von selbst.
    final open = await ben.openGames();
    expect(open.single.timeLabel, '3+2');
    await ben.joinGame(open.single.id);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('online_board')), findsOneWidget);
    expect(find.text('Du bist am Zug'), findsOneWidget);

    // e2-e4 per Tippen.
    final board = tester.widget<ChessBoard>(find.byKey(const Key('online_board')));
    board.onSquareTap(parseSquare('e2'));
    await tester.pump();
    tester
        .widget<ChessBoard>(find.byKey(const Key('online_board')))
        .onSquareTap(parseSquare('e4'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(server.games[open.single.id]!.moves, ['e2e4']);
    expect(find.text('Warte auf den ersten Zug des Gegners …'), findsOneWidget);

    // Ben antwortet (kommt per Echtzeit an).
    await ben.playMove(open.single.id, 'e7e5', 2);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Du bist am Zug'), findsOneWidget);

    // Ben bietet Remis an -> Hinweis, ablehnen.
    await ben.offerDraw(open.single.id);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('online_draw_offer')), findsOneWidget);
    expect(find.text('Ben bietet Remis an.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('online_draw_decline')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('online_draw_offer')), findsNothing);
    expect(server.games[open.single.id]!.drawOffer, isNull);

    // Ben gibt auf -> Ergebnis-Fenster mit Wertung.
    // Vorher kippt gut eine Sekunde lang der König auf dem Brett.
    await ben.resign(open.single.id);
    for (var i = 0; i < 16; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('online_result')), findsOneWidget);
    expect(find.textContaining('Gewonnen!'), findsWidgets);
    expect(find.textContaining('+16'), findsOneWidget);

    // Partie steht im eigenen Verlauf.
    final rec = AppData.instance.history.first;
    expect(rec.id, 'online-${open.single.id}');
    expect(rec.settings.mode, GameMode.online);
    expect(rec.settings.opponentName, 'Ben');
    expect(rec.playerScore, 1);
    expect(rec.pgn, contains('[Black "Ben"]'));

    // Revanche: neue Herausforderung an Ben mit getauschten Farben.
    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('online_rematch')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('lobby_waiting')), findsOneWidget);
    final re = (await ben.openGames()).single;
    expect(re.invitedId, ben.userId);
    expect(re.blackId, me.userId);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Freunde-Seite: Code eingeben schickt Anfrage', (tester) async {
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    final code = (await ben.myProfile()).friendCode;

    await tester.pumpWidget(const ChessVerseApp(home: FriendsPage()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(OnlineService.instance.me!.friendCode), findsOneWidget);
    await tester.enterText(find.byKey(const Key('friend_code_field')), code);
    await tester.tap(find.byKey(const Key('friend_add')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Ben'), findsOneWidget);
    expect((await ben.friends()).single.incoming, isTrue);
  });

  testWidgets('Freunde-Seite: Entfernen fragt erst nach', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    await me.sendFriendRequest(ben.userId!);
    await ben.acceptFriend((await ben.friends()).single.id);
    final fid = (await me.friends()).single.id;

    await tester.pumpWidget(const ChessVerseApp(home: FriendsPage()));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byKey(Key('friend_remove_$fid')));
    await tester.pumpAndSettle();
    expect(find.text('Freund entfernen?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('royal_confirm_no')));
    await tester.pumpAndSettle();
    expect((await me.friends()).length, 1);
    await tester.tap(find.byKey(Key('friend_remove_$fid')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('royal_confirm_yes')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(await me.friends(), isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Clan gründen über das Formular', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();

    await tester.pumpWidget(const ChessVerseApp(home: ClansPage()));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('clan_create')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('clan_name')), 'Die Türme');
    await tester.enterText(find.byKey(const Key('clan_tag')), 'turm');
    await tester.tap(find.byKey(const Key('clan_save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('my_clan')), findsOneWidget);
    expect(find.text('[TURM] Die Türme'), findsOneWidget);

    // Verlassen fragt erst nach; Abbrechen lässt alles, wie es ist.
    await tester.ensureVisible(find.byKey(const Key('clan_leave')));
    await tester.tap(find.byKey(const Key('clan_leave')));
    await tester.pumpAndSettle();
    expect(find.text('Clan verlassen?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('royal_confirm_no')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('my_clan')), findsOneWidget);
    await tester.tap(find.byKey(const Key('clan_leave')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('royal_confirm_yes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('my_clan')), findsNothing);
    expect(find.byKey(const Key('clan_create')), findsOneWidget);
  });

  test('Wortfilter ersetzt Schimpfwörter, lässt normale Wörter', () {
    expect(filterChat('Du Arschloch!'), 'Du *********!');
    expect(filterChat('Shit happens'), '**** happens');
    expect(filterChat('Darsch und Bitcoin'), 'Darsch und Bitcoin');
    expect(hasBadWord('gutes Spiel'), isFalse);
  });

  test('Chat nur unter Freunden, Clan-Chat nur für Mitglieder, Melden', () async {
    final server = FakeOnlineServer();
    final (a, b) = await twoPlayers(server);
    await expectLater(a.sendMessage(toId: b.userId, text: 'Hallo'), throwsA(isA<OnlineException>()));
    await a.sendFriendRequest(b.userId!);
    await b.acceptFriend((await b.friends()).single.id);
    final m = await a.sendMessage(toId: b.userId, text: '  Hallo Ben  ');
    expect(m.text, 'Hallo Ben');
    await b.sendMessage(toId: a.userId, text: 'Hi Anna');
    expect((await b.friendMessages(a.userId!)).map((m) => m.text), ['Hallo Ben', 'Hi Anna']);
    await expectLater(a.reportMessage(m.id), throwsA(isA<OnlineException>()));
    await b.reportMessage(m.id);
    expect((await a.friendMessages(b.userId!)).first.reported, isTrue);
    await expectLater(a.sendMessage(toId: b.userId, text: 'x' * 301), throwsA(isA<OnlineException>()));

    final c = await a.createClan(name: 'Die Türme', tag: 'TURM');
    await expectLater(b.sendMessage(clanId: c.id, text: 'Hi'), throwsA(isA<OnlineException>()));
    await b.joinClan(c.id);
    await b.sendMessage(clanId: c.id, text: 'Hallo Clan');
    expect((await a.clanMessages(c.id)).single.text, 'Hallo Clan');
  });

  test('Schnellsuche nimmt den Gegner mit der nächsten Wertung', () async {
    final server = FakeOnlineServer();
    final (a, b) = await twoPlayers(server);
    final c = FakeOnlineApi(server, name: 'Cem');
    await c.signIn();
    server.profiles[b.userId!] = server.profiles[b.userId!]!.copyWith(rating: 1600);
    server.profiles[c.userId!] = server.profiles[c.userId!]!.copyWith(rating: 1250);
    await b.createGame(color: 'random', initialMs: 300000, incrementMs: 3000);
    await c.createGame(color: 'random', initialMs: 300000, incrementMs: 3000);
    await c.createGame(color: 'random', initialMs: 180000, incrementMs: 2000);
    // c hat jetzt nur noch die 3+2-Herausforderung offen (alte wird abgebrochen).
    final g = await a.quickMatch(initialMs: 180000, incrementMs: 2000);
    expect(g.status, OnlineGameStatus.active);
    expect(g.isWhite(c.userId) != null, isTrue);
    // Keine passende Bedenkzeit -> selbst warten.
    final w = await a.quickMatch(initialMs: 600000);
    expect(w.status, OnlineGameStatus.waiting);
  });

  testWidgets('Chat-Seite: Nachricht senden und empfangen', (tester) async {
    await SettingsService.instance.update((s) => s.copyWith(freeChat: true));
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    await me.sendFriendRequest(ben.userId!);
    await ben.acceptFriend((await ben.friends()).single.id);
    final benProfile = await ben.myProfile();

    await tester.pumpWidget(ChessVerseApp(
        home: ChatPage(friend: benProfile, pollInterval: const Duration(milliseconds: 300))));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Noch keine Nachrichten'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('chat_input')), 'Gutes Spiel!');
    await tester.tap(find.byKey(const Key('chat_send')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Gutes Spiel!'), findsOneWidget);
    await ben.sendMessage(toId: me.userId, text: 'Danke, du Arsch');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Danke, du *****'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  test('Arena: Paarung, Punkte, Serie, Ende', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    final c = FakeOnlineApi(server, name: 'Cem');
    await c.signIn();
    final ar = await a.createArena(name: 'Mittagsarena', initialMs: 180000, minutes: 20);
    await b.joinArena(ar.id);
    await c.joinArena(ar.id);
    expect(await a.arenaPair(ar.id), isNull); // beginnt erst in 2 Minuten
    now = now.add(const Duration(minutes: 3));

    Future<OnlineGame> pair(FakeOnlineApi x, FakeOnlineApi y) async {
      expect(await x.arenaPair(ar.id), isNull);
      final g = (await y.arenaPair(ar.id))!;
      expect(g.arenaId, ar.id);
      return g;
    }

    Future<void> win(OnlineGame g, String winner) async {
      final w = server.profiles[g.whiteId]!.id == winner;
      final white = [a, b, c].firstWhere((p) => p.userId == g.whiteId);
      final black = [a, b, c].firstWhere((p) => p.userId == g.blackId);
      await white.playMove(g.id, 'e2e4', 1);
      await black.playMove(g.id, 'e7e5', 2);
      await (w ? black : white).resign(g.id);
    }

    // Anna gewinnt dreimal: 2 + 2 + 4 (Serie).
    await win(await pair(a, b), a.userId!);
    await win(await pair(a, c), a.userId!);
    expect(await b.arenaPair(ar.id), isNull);
    final g3 = (await a.arenaPair(ar.id))!;
    expect(g3.opponentOf(a.userId!), b.userId);
    await win(g3, a.userId!);
    final t = await b.arenaStandings(ar.id);
    expect(t.first.player.id, a.userId);
    expect(t.first.score, 8);
    expect(t.first.streak, 3);
    expect(t.first.onFire, isTrue);
    expect((await a.arenas()).single.players, 3);

    // Nach dem Ende gibt es keine Paarung mehr.
    now = now.add(const Duration(minutes: 30));
    expect(await a.arenaPair(ar.id), isNull);
    await expectLater(b.joinArena(ar.id), throwsA(isA<OnlineException>()));
  });

  testWidgets('Arena-Seite: erstellen, mitspielen, Partie öffnet sich', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();

    await tester.pumpWidget(const ChessVerseApp(home: ArenaListPage()));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('arena_create')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('arena_start_0'))); // sofort
    await tester.pump();
    await tester.tap(find.byKey(const Key('arena_save')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byKey(const Key('arena_phase')), findsOneWidget);
    expect(find.textContaining('Läuft noch'), findsOneWidget);
    final ar = server.arenas.values.single;
    // Ich bin als Ersteller schon dabei -> "Weiterspielen".
    await tester.tap(find.byKey(const Key('arena_play')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('arena_searching')), findsOneWidget);

    await ben.joinArena(ar.id);
    final g = (await ben.arenaPair(ar.id))!;
    expect(g.arenaId, ar.id);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 600));
    }
    expect(find.byKey(const Key('online_board')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Zuschauen: Freund sieht laufende Partie, kann nicht ziehen', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final (ben, cem) = await twoPlayers(server);
    final dora = FakeOnlineApi(server, name: 'Dora');
    await dora.signIn();
    await ben.sendFriendRequest(me.userId!);
    await me.acceptFriend((await me.friends()).single.id);
    final g = await ben.createGame(color: 'white', initialMs: 300000);
    await cem.joinGame(g.id);
    await ben.playMove(g.id, 'e2e4', 1);
    // Partie ohne Freund wird nicht angezeigt.
    final h = await dora.createGame(color: 'white', initialMs: 300000);
    await cem.joinGame(h.id);
    expect((await me.friendGames()).map((x) => x.id), [g.id]);

    await tester.pumpWidget(const ChessVerseApp(home: LiveGamesPage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(Key('live_${g.id}')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Schwarz ist am Zug'), findsOneWidget);
    expect(find.byKey(const Key('online_resign')), findsNothing);
    expect(find.byKey(const Key('online_draw')), findsNothing);
    final board = tester.widget<ChessBoard>(find.byKey(const Key('online_board')));
    expect(board.interactive, isFalse);
    await cem.playMove(g.id, 'e7e5', 2);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Weiß ist am Zug'), findsOneWidget);
    await ben.resign(g.id);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byKey(const Key('online_result')), findsNothing);
    expect(find.textContaining('Schwarz gewinnt'), findsOneWidget);
    expect(AppData.instance.history.where((r) => r.id.startsWith('online-')), isEmpty);

    // Spielerprofil zeigt die beendete Partie.
    expect((await me.playerGames(ben.userId!)).single.id, g.id);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ChessVerseApp(
        key: UniqueKey(),
        home: OnlinePlayerPage(player: server.profiles[ben.userId]!)));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byKey(Key('player_game_${g.id}')), findsOneWidget);
    expect(find.text('Niederlage'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Live-Liste: verlassene Partien werden ausgeblendet', () {
    final now = DateTime(2026, 12, 12, 12);
    OnlineGame g(Duration ago) => OnlineGame.fromJson({
      'id': 'x',
      'created_by': 'a',
      'status': 'active',
      'initial_ms': 180000,
      'increment_ms': 0,
      'white_ms': 180000,
      'black_ms': 60000,
      'moves': ['e2e4'],
      'last_move_at': now.subtract(ago).toIso8601String(),
    });
    expect(isAbandonedGame(g(const Duration(seconds: 30)), now), isFalse);
    expect(isAbandonedGame(g(const Duration(minutes: 2, seconds: 30)), now), isFalse);
    expect(isAbandonedGame(g(const Duration(minutes: 3, seconds: 30)), now), isTrue);
  });

  test('Fernschach: Uhr nach jedem Zug voll, Start-Frist = ganze Bedenkzeit', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    // Nur 1, 2, 3, 5, 7 Tage erlaubt.
    await expectLater(
      a.createGame(color: 'white', initialMs: 4 * OnlineGame.dayMs),
      throwsA(isA<OnlineException>()),
    );
    final g = await a.createGame(color: 'white', initialMs: 3 * OnlineGame.dayMs, incrementMs: 5000);
    expect(g.isDaily, isTrue);
    expect(g.daysPerMove, 3);
    expect(g.incrementMs, 0);
    expect(g.timeLabel, '3 Tage/Zug');
    await b.joinGame(g.id);
    // Nach 2 Tagen ohne ersten Zug: noch kein Abbruch.
    now = now.add(const Duration(days: 2));
    expect((await b.claimTimeout(g.id)).status, OnlineGameStatus.active);
    await a.playMove(g.id, 'e2e4', 1);
    now = now.add(const Duration(days: 1));
    await b.playMove(g.id, 'e7e5', 2);
    // Weiß lässt sich 2 Tage Zeit: Uhr danach wieder voll (3 Tage).
    now = now.add(const Duration(days: 2));
    final after = await a.playMove(g.id, 'g1f3', 3);
    expect(after.whiteMs, 3 * OnlineGame.dayMs);
    expect(after.blackMs, 3 * OnlineGame.dayMs);
    // Schwarz antwortet nicht: nach 3 Tagen gewinnt Weiß auf Zeit.
    now = now.add(const Duration(days: 2, hours: 23));
    expect((await a.claimTimeout(g.id)).status, OnlineGameStatus.active);
    now = now.add(const Duration(hours: 2));
    final end = await a.claimTimeout(g.id);
    expect(end.result, '1-0');
    expect(end.reason, 'timeout');
  });

  test('Fernschach ohne ersten Zug: Abbruch erst nach der ganzen Bedenkzeit', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    final g = await a.createGame(color: 'black', initialMs: OnlineGame.dayMs);
    await b.joinGame(g.id);
    now = now.add(const Duration(hours: 25));
    expect((await a.claimTimeout(g.id)).status, OnlineGameStatus.aborted);
  });

  testWidgets('Lobby: Fernschach-Herausforderung, Uhr in Tagen', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();

    await tester.pumpWidget(const ChessVerseApp(
        home: OnlineLobbyPage(pollInterval: Duration(milliseconds: 200))));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('lobby_daily_1')));
    await tester.pump();
    await tester.tap(find.text('Weiß'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lobby_create')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('lobby_waiting')), findsOneWidget);
    expect(find.textContaining('3 Tage offen'), findsOneWidget);

    final open = (await ben.openGames()).single;
    expect(open.timeLabel, '3 Tage/Zug');
    await ben.joinGame(open.id);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('Fernpartie · 3 Tage/Zug'), findsOneWidget);
    expect(find.byKey(const Key('online_daily_hint')), findsOneWidget);
    // Uhr zeigt Tage und Stunden.
    expect(find.textContaining(RegExp(r'^[23] T \d+ Std$')), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Clan-Duell: herausfordern, annehmen, nur Clan gegen Clan, Clan-Punkte', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (anna, ben) = await twoPlayers(server);
    final ari = FakeOnlineApi(server, name: 'Ari');
    final bob = FakeOnlineApi(server, name: 'Bob');
    final out = FakeOnlineApi(server, name: 'Olga');
    for (final p in [ari, bob, out]) {
      await p.signIn();
    }
    final ca = await anna.createClan(name: 'Die Läufer', tag: 'LAEU');
    final cb = await ben.createClan(name: 'Die Türme', tag: 'TURM');
    await ari.joinClan(ca.id);
    await bob.joinClan(cb.id);

    // Mitglieder dürfen nicht herausfordern, Anführer schon (nur einmal).
    await expectLater(
      ari.createClanDuel(otherClanId: cb.id, initialMs: 180000, minutes: 20),
      throwsA(isA<OnlineException>()),
    );
    final d = await anna.createClanDuel(otherClanId: cb.id, initialMs: 180000, minutes: 20);
    expect(d.isDuel, isTrue);
    expect(d.pending(now), isTrue);
    expect(d.name, 'Clan-Duell LAEU – TURM');
    await expectLater(
      anna.createClanDuel(otherClanId: cb.id, initialMs: 180000, minutes: 20),
      throwsA(isA<OnlineException>()),
    );
    // Vor dem Annehmen: nicht beitreten.
    await expectLater(anna.joinArena(d.id), throwsA(isA<OnlineException>()));
    // Nur Anführer des herausgeforderten Clans nimmt an.
    await expectLater(anna.answerClanDuel(d.id, accept: true), throwsA(isA<OnlineException>()));
    await expectLater(bob.answerClanDuel(d.id, accept: true), throwsA(isA<OnlineException>()));
    final acc = await ben.answerClanDuel(d.id, accept: true);
    expect(acc.accepted, isTrue);
    expect(acc.startsAt, now.add(const Duration(minutes: 2)));
    expect(acc.minutes, 20);
    expect((await anna.clanDuels(ca.id)).single.id, d.id);
    expect((await ben.clanDuels(cb.id)).single.id, d.id);

    // Wer in keinem der beiden Clans ist, darf nicht mitspielen.
    await expectLater(out.joinArena(d.id), throwsA(isA<OnlineException>()));
    for (final p in [anna, ari, ben, bob]) {
      await p.joinArena(d.id);
    }
    now = now.add(const Duration(minutes: 3));
    // Anna und Ari (gleicher Clan) werden nicht gepaart.
    expect(await anna.arenaPair(d.id), isNull);
    expect(await ari.arenaPair(d.id), isNull);
    final g = (await bob.arenaPair(d.id))!;
    expect({g.whiteId, g.blackId}.contains(bob.userId), isTrue);
    final opp = g.opponentOf(bob.userId!)!;
    expect([anna.userId, ari.userId], contains(opp));
    final players = [anna, ari, ben, bob];
    final white = players.firstWhere((p) => p.userId == g.whiteId);
    final black = players.firstWhere((p) => p.userId == g.blackId);
    await white.playMove(g.id, 'e2e4', 1);
    await black.playMove(g.id, 'e7e5', 2);
    await bob.resign(g.id);
    final table = await anna.arenaStandings(d.id);
    expect(duelScore(table, ca.id), 2);
    expect(duelScore(table, cb.id), 0);
  });

  test('Clan-Duell ablehnen', () async {
    final server = FakeOnlineServer();
    final (anna, ben) = await twoPlayers(server);
    final ca = await anna.createClan(name: 'Die Läufer', tag: 'LAEU');
    final cb = await ben.createClan(name: 'Die Türme', tag: 'TURM');
    final d = await anna.createClanDuel(otherClanId: cb.id, initialMs: 60000, minutes: 10);
    final r = await ben.answerClanDuel(d.id, accept: false);
    expect(r.duelStatus, 'declined');
    expect(r.over(server.now()), isTrue);
    // Danach ist eine neue Herausforderung möglich.
    await anna.createClanDuel(otherClanId: cb.id, initialMs: 60000, minutes: 10);
    expect((await anna.clanDuels(ca.id)).length, 2);
  });

  testWidgets('Clan-Duelle: Seite, Herausforderung senden, Annahme sichtbar', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    final ca = await me.createClan(name: 'Die Läufer', tag: 'LAEU');
    final cb = await ben.createClan(name: 'Die Türme', tag: 'TURM');

    await tester.pumpWidget(ChessVerseApp(home: ClanDuelsPage(clan: ca, canLead: true)));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('duel_empty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('duel_create')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byKey(const Key('duel_clan_TURM')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('duel_min_0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('duel_send')));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final d = (await ben.clanDuels(cb.id)).single;
    expect(d.minutes, 20);
    expect(find.byKey(Key('duel_pending_${d.id}')), findsOneWidget);
    expect(find.text('Wartet auf [TURM]'), findsOneWidget);

    await ben.answerClanDuel(d.id, accept: true);
    // Liste lädt alle 15 s neu.
    for (var i = 0; i < 17; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byKey(Key('duel_open_${d.id}')), findsOneWidget);
    expect(find.text('Gegen [TURM]'), findsOneWidget);

    // Duell öffnen: Clan-Punkte 0 : 0.
    await tester.tap(find.byKey(Key('duel_open_${d.id}')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('duel_score')), findsOneWidget);
    expect(find.byKey(const Key('arena_join')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Hinweise: am Zug, Einladung, Freundschaftsanfrage, Clan-Duell', () async {
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    final cem = FakeOnlineApi(server, name: 'Cem');
    await ben.signIn();
    await cem.signIn();
    final alerts = OnlineAlerts.instance;
    alerts.start();
    await alerts.refresh();
    expect(alerts.total, 0);

    // Partie, in der ich Weiß habe -> ich bin am Zug.
    final g = await me.createGame(color: 'white', initialMs: 300000);
    await ben.joinGame(g.id);
    // Einladung von Cem an mich.
    await cem.createGame(color: 'white', initialMs: 300000, invitedId: me.userId);
    // Freundschaftsanfrage von Ben.
    await ben.sendFriendRequest(me.userId!);
    // Clan-Duell an meinen Clan.
    final mine = await me.createClan(name: 'Die Läufer', tag: 'LAEU');
    await ben.createClan(name: 'Die Türme', tag: 'TURM');
    await ben.createClanDuel(otherClanId: mine.id, initialMs: 60000, minutes: 10);
    var notified = 0;
    alerts.addListener(() => notified++);
    await alerts.refresh();
    expect(alerts.myTurn, 1);
    expect(alerts.invites, 1);
    expect(alerts.friendRequests, 1);
    expect(alerts.duelRequests, 1);
    expect(alerts.total, 4);
    expect(notified, 1);
    // Nach meinem Zug: nicht mehr am Zug.
    await me.playMove(g.id, 'e2e4', 1);
    await alerts.refresh();
    expect(alerts.myTurn, 0);
    expect(alerts.total, 3);
  });

  testWidgets('Hinweise: roter Zähler auf Kacheln und in der Navigation', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    await ben.sendFriendRequest(me.userId!);
    final g = await ben.createGame(color: 'black', initialMs: 300000);
    await me.joinGame(g.id);

    await tester.pumpWidget(const ChessVerseApp(home: OnlineHubPage()));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('alert_games')), findsOneWidget);
    expect(find.byKey(const Key('alert_friends')), findsOneWidget);
    expect(find.byKey(const Key('alert_duels')), findsNothing);
    expect(
      find.descendant(of: find.byKey(const Key('alert_games')), matching: find.text('1')),
      findsOneWidget,
    );

    // Navigation „Spielen“ zeigt die Summe.
    await tester.pumpWidget(ChessVerseApp(key: UniqueKey(), home: const MainShell()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('alert_dot')), findsWidgets);
    expect(find.descendant(of: find.byKey(const Key('alert_dot')).first, matching: find.text('2')),
        findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Clan-Verwaltung: Offizier, entfernen, übergeben, bearbeiten, Nachfolge', () async {
    final server = FakeOnlineServer();
    final (anna, ben) = await twoPlayers(server);
    final cem = FakeOnlineApi(server, name: 'Cem');
    final dora = FakeOnlineApi(server, name: 'Dora');
    await cem.signIn();
    await dora.signIn();
    final c = await anna.createClan(name: 'Die Läufer', tag: 'LAEU');
    for (final p in [ben, cem, dora]) {
      await p.joinClan(c.id);
    }
    Future<String> role(FakeOnlineApi p) async =>
        (await anna.clanMembers(c.id)).firstWhere((m) => m.player.id == p.userId).role;

    // Nur der Anführer ernennt Offiziere.
    await expectLater(ben.setClanRole(cem.userId!, 'officer'), throwsA(isA<OnlineException>()));
    await anna.setClanRole(ben.userId!, 'officer');
    expect(await role(ben), 'officer');
    // Offizier darf Mitglieder entfernen, aber keine Offiziere/den Anführer.
    await expectLater(ben.kickClanMember(anna.userId!), throwsA(isA<OnlineException>()));
    await ben.kickClanMember(dora.userId!);
    expect((await anna.clanMembers(c.id)).length, 3);
    await anna.setClanRole(cem.userId!, 'officer');
    await expectLater(ben.kickClanMember(cem.userId!), throwsA(isA<OnlineException>()));
    await anna.setClanRole(cem.userId!, 'member');

    // Offiziere können jetzt Clan-Duelle starten.
    final other = FakeOnlineApi(server, name: 'Olga');
    await other.signIn();
    final t = await other.createClan(name: 'Die Türme', tag: 'TURM');
    await ben.createClanDuel(otherClanId: t.id, initialMs: 60000, minutes: 10);

    // Bearbeiten nur durch den Anführer.
    await expectLater(ben.updateClan(motto: 'x', open: true), throwsA(isA<OnlineException>()));
    final edited = await anna.updateClan(motto: '  Diagonal denken ', color: 0xFF2C5F8E, open: false);
    expect(edited.motto, 'Diagonal denken');
    expect(edited.open, isFalse);
    await expectLater(dora.joinClan(c.id), throwsA(isA<OnlineException>()));

    // Übergeben: Cem wird Anführer, Anna Offizier.
    await anna.transferClan(cem.userId!);
    expect(await role(cem), 'leader');
    expect(await role(anna), 'officer');
    expect((await cem.myClan())!.ownerId, cem.userId);

    // Anführer geht -> Offizier mit dem frühesten Beitritt übernimmt (Anna).
    await cem.leaveClan();
    expect((await anna.myClan())!.ownerId, anna.userId);
    expect(await role(anna), 'leader');
    // Letzte Mitglieder gehen -> Clan weg.
    await ben.leaveClan();
    await anna.leaveClan();
    expect(server.clans.containsKey(c.id), isFalse);
  });

  testWidgets('Clan-Seite: Anführer ernennt Offizier über das Menü', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    final c = await me.createClan(name: 'Die Läufer', tag: 'LAEU');
    await ben.joinClan(c.id);

    await tester.pumpWidget(const ChessVerseApp(home: ClansPage()));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('clan_edit')), findsOneWidget);
    expect(find.text('Anführer'), findsOneWidget);
    await tester.tap(find.byKey(const Key('member_menu_Ben')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member_officer')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(server.members[ben.userId]!.role, 'officer');
    expect(find.text('Offizier'), findsOneWidget);
    expect(clanRoleLabel('officer'), 'Offizier');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Verlauf: beendete Fernpartie wird nachgeholt (einmal)', () async {
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    final g = await me.createGame(color: 'white', initialMs: 3 * OnlineGame.dayMs);
    await ben.joinGame(g.id);
    await me.playMove(g.id, 'e2e4', 1);
    await ben.playMove(g.id, 'e7e5', 2);
    final alerts = OnlineAlerts.instance;
    await alerts.refresh(); // merkt sich die laufende Partie
    expect(AppData.instance.history, isEmpty);
    // Ben gibt auf, während meine Seite zu ist.
    await ben.resign(g.id);
    await alerts.refresh();
    final rec = AppData.instance.history.single;
    expect(rec.id, 'online-${g.id}');
    expect(rec.settings.mode, GameMode.online);
    expect(rec.settings.opponentName, 'Ben');
    expect(rec.playerScore, 1);
    expect(rec.settings.timeBase, 3 * 86400);
    // Kein zweites Mal.
    expect(await syncOnlineHistory(), 0);
    expect(AppData.instance.history.length, 1);
  });

  test('Wochen-Rangliste: Sieg 2, Remis 1, nur diese Woche', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 9, 12); // Mittwoch
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    Future<void> play(FakeOnlineApi w, FakeOnlineApi bl, String how) async {
      final g = await w.createGame(color: 'white', initialMs: 300000);
      await bl.joinGame(g.id);
      await w.playMove(g.id, 'e2e4', 1);
      await bl.playMove(g.id, 'e7e5', 2);
      if (how == 'draw') {
        await w.offerDraw(g.id);
        await bl.answerDraw(g.id, accept: true);
      } else {
        await (how == 'white' ? bl : w).resign(g.id);
      }
    }
    // Letzte Woche (Sonntag): zählt nicht.
    now = DateTime(2026, 12, 6, 12);
    await play(a, b, 'white');
    now = DateTime(2026, 12, 9, 12);
    await play(a, b, 'white');
    await play(b, a, 'draw');
    await play(b, a, 'white');
    final w = await a.leaderboard(LeaderBoard.week);
    // Gleich viele Punkte und Siege: Reihenfolge nach Wertung (Glicko).
    expect(w.map((e) => e.player.name).toSet(), {'Anna', 'Ben'});
    expect(w.first.value, 3); // Sieg 2 + Remis 1
    expect(w.first.games, 3);
    expect(w.last.value, 3);
    expect(w.first.wins, 1);
  });

  testWidgets('Rangliste: Umschalten auf diese Woche', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    final g = await me.createGame(color: 'white', initialMs: 300000);
    await ben.joinGame(g.id);
    await me.playMove(g.id, 'e2e4', 1);
    await ben.playMove(g.id, 'e7e5', 2);
    await ben.resign(g.id);

    await tester.pumpWidget(const ChessVerseApp(home: LeaderboardPage()));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.byKey(const Key('lb_tab_points')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('lb_value_Anna')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('lb_value_Anna'))).data, '2');
  });

  test('Online-Abzeichen aus dem Verlauf', () async {
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    Achievement badge(String id) => computeBadges().firstWhere((x) => x.id == id);
    expect(badge('online_first').earned, isFalse);
    final g = await me.createGame(color: 'white', initialMs: OnlineGame.dayMs);
    await ben.joinGame(g.id);
    await me.playMove(g.id, 'e2e4', 1);
    await ben.playMove(g.id, 'e7e5', 2);
    await ben.resign(g.id);
    await syncOnlineHistory();
    expect(badge('online_first').earned, isTrue);
    expect(badge('online_win').earned, isTrue);
    expect(badge('daily_game').earned, isTrue);
    expect(badge('online_wins_10').current, 1);
    expect(BadgeGroup.online.label, 'Online');
  });

  test('Kurznachrichten: nur Spieler, feste Sätze, Pause, bis 10 Min. nach Ende', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    final c = FakeOnlineApi(server, name: 'Cem');
    await c.signIn();
    final g = await a.createGame(color: 'white', initialMs: 300000);
    await expectLater(a.sendEmote(g.id, 0), throwsA(isA<OnlineException>()));
    await b.joinGame(g.id);
    final e = await a.sendEmote(g.id, 0);
    expect(e.text, 'Viel Glück!');
    await expectLater(a.sendEmote(g.id, 1), throwsA(isA<OnlineException>()));
    await expectLater(a.sendEmote(g.id, 9), throwsA(isA<OnlineException>()));
    await expectLater(c.sendEmote(g.id, 0), throwsA(isA<OnlineException>()));
    await b.sendEmote(g.id, 0);
    now = now.add(const Duration(seconds: 4));
    await a.sendEmote(g.id, 2);
    expect((await b.gameEmotes(g.id)).map((x) => x.code), [0, 0, 2]);
    expect((await b.gameEmotes(g.id, afterId: e.id)).length, 2);
    await a.playMove(g.id, 'e2e4', 1);
    await b.resign(g.id);
    now = now.add(const Duration(minutes: 1));
    expect((await b.sendEmote(g.id, 1)).code, 1);
    now = now.add(const Duration(minutes: 11));
    await expectLater(a.sendEmote(g.id, 1), throwsA(isA<OnlineException>()));
    expect(emoteText(5), 'Bis bald!');
  });

  testWidgets('Partie: Kurznachricht senden, Antwort als Sprechblase, stumm schalten', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    final g = await me.createGame(color: 'white', initialMs: 300000);
    await ben.joinGame(g.id);
    // Alte Nachricht vor dem Öffnen: soll nicht aufpoppen.
    await ben.sendEmote(g.id, 0);
    server.now = () => DateTime.now().add(const Duration(seconds: 10));

    await tester.pumpWidget(ChessVerseApp(
        home: OnlineGamePage(
            initial: server.games[g.id]!, pollInterval: const Duration(milliseconds: 200))));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('emote_bubble_opp')), findsNothing);

    await tester.tap(find.byKey(const Key('online_emote')));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const Key('emote_1')));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('emote_bubble_me')), findsOneWidget);
    expect(server.emotes.last.code, 1);
    expect(server.emotes.last.playerId, me.userId);

    server.now = () => DateTime.now().add(const Duration(seconds: 20));
    await ben.sendEmote(g.id, 2);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('emote_bubble_opp')), findsOneWidget);
    expect(find.text('Schöner Zug!'), findsOneWidget);

    // Nach 4 s verschwinden die Blasen.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4200)));
    await tester.pump(const Duration(milliseconds: 4200));
    expect(find.byKey(const Key('emote_bubble_opp')), findsNothing);

    // Stumm: neue Nachrichten des Gegners erscheinen nicht.
    await tester.tap(find.byKey(const Key('online_emote')));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const Key('emote_mute')));
    await tester.pump();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    server.now = () => DateTime.now().add(const Duration(seconds: 30));
    await ben.sendEmote(g.id, 3);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('emote_bubble_opp')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Online-Statistik: Wertung pro Partie, Bilanz, Serie, Bedenkzeit', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    final c = FakeOnlineApi(server, name: 'Cem');
    await c.signIn();
    Future<void> play(FakeOnlineApi w, FakeOnlineApi bl, String winner, {int ms = 180000}) async {
      final g = await w.createGame(color: 'white', initialMs: ms, incrementMs: ms >= OnlineGame.dayMs ? 0 : 2000);
      await bl.joinGame(g.id);
      await w.playMove(g.id, 'e2e4', 1);
      await bl.playMove(g.id, 'e7e5', 2);
      now = now.add(const Duration(minutes: 5));
      if (winner == 'draw') {
        await w.offerDraw(g.id);
        await bl.answerDraw(g.id, accept: true);
      } else if (winner == 'w') {
        await bl.resign(g.id);
      } else {
        await w.resign(g.id);
      }
    }

    await play(a, b, 'w'); // Anna gewinnt mit Weiß
    final first = server.games.values.single;
    expect(first.whiteRating, 1362);
    expect(first.whiteChange, 162);
    expect(first.blackRating, 1038);
    expect(first.ratingChangeFor(b.userId!), -162);
    expect(first.endedAt, isNotNull);
    await play(b, a, 'bl'); // Anna gewinnt mit Schwarz
    await play(a, c, 'draw');
    await play(c, a, 'w', ms: OnlineGame.dayMs); // Fernpartie verloren
    await play(a, b, 'w', ms: 60000); // Bullet gewonnen

    final st = OnlineStats.compute(await a.playerGames(a.userId!, limit: 200), a.userId!);
    expect(st.total.short, '3 S · 1 R · 1 N');
    expect(st.total.percent, 70);
    expect(st.asWhite.games, 3);
    expect(st.asBlack.wins, 1);
    expect(st.bySpeed[OnlineSpeed.blitz]!.games, 3);
    expect(st.bySpeed[OnlineSpeed.daily]!.losses, 1);
    expect(st.bySpeed[OnlineSpeed.bullet]!.wins, 1);
    expect(st.opponents.first, b.userId);
    expect(st.vs[b.userId]!.wins, 3);
    expect(st.vs[c.userId]!.short, '0 S · 1 R · 1 N');
    // Verlauf je Bedenkzeit getrennt, nichts wird vermischt.
    expect(st.ratings[RatingCategory.blitz], hasLength(3));
    expect(st.ratings[RatingCategory.blitz]!.first, 1362);
    expect(st.ratings[RatingCategory.rapid], hasLength(1));
    expect(st.ratings[RatingCategory.bullet]!.single, (await a.myProfile()).rating);
    expect(st.bestStreak, 2);
    expect(st.currentStreak, 1);
    expect(st.bestWinRating, 1200);
    // Ungewertete Partie: Ergebnis zählt, Wertung nicht.
    expect(OnlineSpeed.of(first), OnlineSpeed.blitz);
  });

  testWidgets('Online-Statistik-Seite und Bilanz im Spielerprofil', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();

    await tester.pumpWidget(const ChessVerseApp(home: OnlineStatsPage()));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('ostats_empty')), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      final g = await me.createGame(color: 'white', initialMs: 300000);
      await ben.joinGame(g.id);
      await me.playMove(g.id, 'e2e4', 1);
      await ben.playMove(g.id, 'e7e5', 2);
      await ben.resign(g.id);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ChessVerseApp(key: UniqueKey(), home: const OnlineStatsPage()));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('ostats_chart_blitz')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('ostats_total'))).data, '2 S · 0 R · 0 N');
    expect(find.byKey(const Key('ostats_speed_blitz')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('ostats_vs_Ben')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('ostats_vs_Ben')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('player_vs_me')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('player_vs_me')), matching: find.text('2 S · 0 R · 0 N')), findsOneWidget);
    expect(find.byKey(Key('player_change_${server.games.values.first.id}')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  Future<(FakeOnlineServer, FakeOnlineApi, FakeOnlineApi, OnlineGame)> startGame(
      WidgetTester tester, {int initialMs = 300000, Size size = const Size(400, 1400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    final g = await me.createGame(color: 'white', initialMs: initialMs);
    await ben.joinGame(g.id);
    await tester.pumpWidget(ChessVerseApp(
        home: OnlineGamePage(
            initial: server.games[g.id]!, pollInterval: const Duration(milliseconds: 200))));
    await tester.pump(const Duration(milliseconds: 200));
    return (server, me, ben, g);
  }

  Future<void> tapSq(WidgetTester tester, String sq) async {
    tester.widget<ChessBoard>(find.byKey(const Key('online_board'))).onSquareTap(parseSquare(sq));
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('Partie: Zugliste unter dem Brett, im Breitbild als Tabelle daneben', (tester) async {
    final (server, _, ben, g) = await startGame(tester);
    expect(find.byKey(const Key('online_moves')), findsOneWidget);
    expect(find.text('Noch keine Züge'), findsOneWidget);
    await tapSq(tester, 'e2');
    await tapSq(tester, 'e4');
    await ben.playMove(g.id, 'e7e5', 2);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(server.games[g.id]!.moves, ['e2e4', 'e7e5']);
    expect(
      find.descendant(of: find.byKey(const Key('online_moves')), matching: find.text('e5')),
      findsOneWidget,
    );

    // Breitbild: Tabelle rechts vom Brett.
    tester.view.physicalSize = const Size(1366, 900);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('online_moves')), findsNothing);
    expect(
      find.descendant(of: find.byKey(const Key('online_move_table')), matching: find.text('e4')),
      findsOneWidget,
    );
    expect(
      tester.getCenter(find.byKey(const Key('online_move_table'))).dx,
      greaterThan(tester.getCenter(find.byKey(const Key('online_board'))).dx),
    );
    await ben.resign(g.id);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Zug vormerken: wird gespielt, sobald man am Zug ist', (tester) async {
    final (server, _, ben, g) = await startGame(tester);
    await tapSq(tester, 'e2');
    await tapSq(tester, 'e4');
    expect(server.games[g.id]!.moves, ['e2e4']);
    // Ben denkt nach: Springer g1-f3 vormerken.
    await tapSq(tester, 'g1');
    await tapSq(tester, 'f3');
    expect(find.byKey(const Key('premove_g1')), findsOneWidget);
    expect(find.byKey(const Key('premove_f3')), findsOneWidget);
    expect(find.byKey(const Key('online_premove_hint')), findsOneWidget);
    expect(server.games[g.id]!.moves, ['e2e4']);
    await ben.playMove(g.id, 'e7e5', 2);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(server.games[g.id]!.moves, ['e2e4', 'e7e5', 'g1f3']);
    expect(find.byKey(const Key('premove_f3')), findsNothing);

    // Unmöglicher Vormerk-Zug (Turm a1-a3 durch den Bauern) wird verworfen.
    await tapSq(tester, 'a1');
    await tapSq(tester, 'a3');
    expect(find.byKey(const Key('premove_a3')), findsOneWidget);
    await ben.playMove(g.id, 'b8c6', 4);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(server.games[g.id]!.moves.length, 4);
    expect(find.text('Vorgemerkter Zug geht nicht mehr.'), findsOneWidget);
    expect(find.text('Du bist am Zug'), findsOneWidget);

    // Vormerken und durch Antippen wieder löschen.
    await tapSq(tester, 'f1');
    await tapSq(tester, 'c4');
    await ben.resign(g.id);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Vormerken löschen durch Antippen, Einstellung aus = kein Vormerken', (tester) async {
    final (server, _, ben, g) = await startGame(tester);
    await tapSq(tester, 'e2');
    await tapSq(tester, 'e4');
    await tapSq(tester, 'g1');
    await tapSq(tester, 'f3');
    expect(find.byKey(const Key('premove_f3')), findsOneWidget);
    await tapSq(tester, 'h5');
    expect(find.byKey(const Key('premove_f3')), findsNothing);
    await SettingsService.instance.update((s) => s.copyWith(premoves: false));
    await tester.pump();
    await tapSq(tester, 'g1');
    await tapSq(tester, 'f3');
    expect(find.byKey(const Key('premove_f3')), findsNothing);
    await ben.playMove(g.id, 'e7e5', 2);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(server.games[g.id]!.moves, ['e2e4', 'e7e5']);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Zug bestätigen: immer, zurücknehmen und senden', (tester) async {
    await SettingsService.instance.update((s) => s.copyWith(confirmMoves: ConfirmMoves.always));
    final (server, _, _, g) = await startGame(tester);
    await tapSq(tester, 'e2');
    await tapSq(tester, 'e4');
    expect(find.byKey(const Key('online_pending')), findsOneWidget);
    expect(find.text('Zug e4 senden?'), findsOneWidget);
    expect(server.games[g.id]!.moves, isEmpty);
    await tester.tap(find.byKey(const Key('online_cancel_move')));
    await tester.pump();
    expect(find.byKey(const Key('online_pending')), findsNothing);
    expect(tester.widget<ChessBoard>(find.byKey(const Key('online_board'))).position.pieceAt(parseSquare('e2')),
        isNotNull);
    await tapSq(tester, 'd2');
    await tapSq(tester, 'd4');
    // Während der Bestätigung keine weiteren Züge.
    await tapSq(tester, 'g1');
    await tapSq(tester, 'f3');
    await tester.tap(find.byKey(const Key('online_confirm_move')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(server.games[g.id]!.moves, ['d2d4']);
    expect(find.byKey(const Key('online_pending')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Zug bestätigen: Standard nur im Fernschach', (tester) async {
    final (server, _, _, g) = await startGame(tester, initialMs: OnlineGame.dayMs);
    expect(SettingsService.instance.value.confirmMoves, ConfirmMoves.daily);
    await tapSq(tester, 'e2');
    await tapSq(tester, 'e4');
    expect(find.byKey(const Key('online_pending')), findsOneWidget);
    await tester.tap(find.byKey(const Key('online_confirm_move')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(server.games[g.id]!.moves, ['e2e4']);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Einstellungen: Zug bestätigen und Vormerken werden gespeichert', () {
    const s = AppSettings(confirmMoves: ConfirmMoves.always, premoves: false);
    final back = AppSettings.fromJson(s.toJson());
    expect(back.confirmMoves, ConfirmMoves.always);
    expect(back.premoves, isFalse);
    expect(AppSettings.fromJson(const {}).confirmMoves, ConfirmMoves.daily);
    expect(AppSettings.fromJson(const {}).premoves, isTrue);
  });

  test('Rätsel-Rangliste: melden, Grenzen, nie sinkende Rekorde, Freunde', () async {
    final server = FakeOnlineServer();
    var now = DateTime(2026, 12, 12, 12);
    server.now = () => now;
    final (a, b) = await twoPlayers(server);
    final c = FakeOnlineApi(server, name: 'Cem');
    await c.signIn();
    await a.submitPuzzleScore(rating: 1250, bestRating: 1300, solved: 40, rushBest: 18);
    await b.submitPuzzleScore(rating: 1400, bestRating: 1400, solved: 10, rushBest: 9);
    await c.submitPuzzleScore(rating: 9999, bestRating: 100, solved: 5, rushBest: 999);
    expect(server.puzzleScores[c.userId]!.rating, 3500);
    expect(server.puzzleScores[c.userId]!.rushBest, 300);
    var r = await a.leaderboard(LeaderBoard.puzzle);
    expect(r.map((e) => e.player.name), ['Cem', 'Ben', 'Anna']);
    r = await a.leaderboard(LeaderBoard.rush);
    expect(r.map((e) => e.value), [300, 18, 9]);
    // Zu schnell: wird ignoriert. Später: Rekord und gelöst sinken nicht.
    await a.submitPuzzleScore(rating: 1100, bestRating: 1100, solved: 41, rushBest: 2);
    expect(server.puzzleScores[a.userId]!.solved, 40);
    now = now.add(const Duration(seconds: 6));
    await a.submitPuzzleScore(rating: 1100, bestRating: 1100, solved: 3, rushBest: 2);
    final mine = server.puzzleScores[a.userId]!;
    expect((mine.rating, mine.bestRating, mine.solved, mine.rushBest), (1100, 1300, 40, 18));
    // Nur Freunde (und man selbst).
    expect((await a.leaderboard(LeaderBoard.puzzle, scope: LeaderScope.friends)).map((e) => e.player.name), ['Anna']);
    await a.sendFriendRequest(b.userId!);
    await b.acceptFriend((await b.friends()).single.id);
    expect((await a.leaderboard(LeaderBoard.puzzle, scope: LeaderScope.friends)).map((e) => e.player.name), ['Ben', 'Anna']);
  });

  testWidgets('Rätsel-Rangliste: eigene Werte werden gemeldet, Umschalten', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    resetPuzzleScoreSync();
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    await ben.signIn();
    await ben.submitPuzzleScore(rating: 1500, bestRating: 1500, solved: 30, rushBest: 5);
    PuzzleService.instance = PuzzleService(MemoryStore(), puzzles: []);
    final st = PuzzleService.instance.stats;
    st.rating = 1320;
    st.bestRating = 1350;
    st.solved = 12;
    st.rushBest = 21;

    await tester.pumpWidget(const ChessVerseApp(home: LeaderboardPage(start: LeaderBoard.puzzle)));
    await tester.pump(const Duration(milliseconds: 200));
    expect(server.puzzleScores[me.userId]!.rating, 1320);
    expect(tester.widget<Text>(find.byKey(const Key('lb_value_Anna'))).data, '1320');
    expect(tester.widget<Text>(find.byKey(const Key('lb_me_place'))).data, '2.');
    await tester.tap(find.byKey(const Key('lb_board_rush')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.widget<Text>(find.byKey(const Key('lb_value_Anna'))).data, '21');
    expect(tester.widget<Text>(find.byKey(const Key('lb_me_place'))).data, '1.');
    await tester.tap(find.byKey(const Key('lb_scope_friends')));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('lb_row_Ben')), findsNothing);
    expect(find.byKey(const Key('lb_row_Anna')), findsOneWidget);
    // Gleiche Werte werden nicht erneut gemeldet.
    expect(await syncPuzzleScore(), isFalse);
    st.solved = 13;
    server.now = () => DateTime.now().add(const Duration(minutes: 1));
    expect(await syncPuzzleScore(), isTrue);
    expect(server.puzzleScores[me.userId]!.solved, 13);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Profil: Symbol, Text, Land, Farbe, Eröffnung, Grenzen', () async {
    final server = FakeOnlineServer();
    final (a, _) = await twoPlayers(server);
    await a.updateProfile(avatar: 'knight', bio: '  Spiele gern Blitz.  ', country: 'AT', avatarColor: 3,
        favoriteOpening: 'italian');
    var p = await a.myProfile();
    expect((p.avatar, p.bio, p.country, p.avatarColor, p.favoriteOpening, p.name),
        ('knight', 'Spiele gern Blitz.', 'AT', 3, 'italian', 'Anna'));
    await a.updateProfile(country: '');
    p = await a.myProfile();
    expect(p.country, isNull);
    expect(p.avatar, 'knight');
    for (final bad in <Future<void> Function()>[
      () => a.updateProfile(avatar: 'dragon'),
      () => a.updateProfile(bio: 'x' * 141),
      () => a.updateProfile(country: 'Deutschland'),
      () => a.updateProfile(avatarColor: 9),
      () => a.updateProfile(favoriteOpening: 'Böse Eröffnung'),
      () => a.updateProfile(name: '   '),
    ]) {
      await expectLater(bad(), throwsA(isA<OnlineException>()));
    }
    expect(countryFlag('DE'), '🇩🇪');
    expect(countryFlag(null), '');
    expect(openingById('italian')!.eco, 'C50');
  });

  testWidgets('Profil bearbeiten: Seite speichert, Spielerprofil zeigt Text und Eröffnung', (tester) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();

    await tester.pumpWidget(const ChessVerseApp(home: OnlineHubPage()));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('online_edit_profile')));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await tester.enterText(find.byKey(const Key('oprof_name')), 'Anna K.');
    await tester.enterText(find.byKey(const Key('oprof_bio')), 'Ich mag fuck Gabeln.');
    await tester.tap(find.byKey(const Key('oprof_avatar_queen')));
    await tester.tap(find.byKey(const Key('oprof_color_2')));
    await tester.tap(find.byKey(const Key('oprof_country_DE')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('oprof_opening')));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await tester.tap(find.text('Italienische Partie (C50)').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const Key('oprof_save')));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    final p = server.profiles[me.userId]!;
    expect((p.name, p.avatar, p.avatarColor, p.country, p.favoriteOpening),
        ('Anna K.', 'queen', 2, 'DE', 'italian'));
    expect(p.bio, 'Ich mag **** Gabeln.');
    expect(find.byKey(const Key('oprof_save')), findsNothing);
    expect(find.text('Anna K. 🇩🇪'), findsOneWidget);
    expect(find.textContaining('Ich mag **** Gabeln.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ChessVerseApp(key: UniqueKey(), home: OnlinePlayerPage(player: p)));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('player_bio')), findsOneWidget);
    expect(find.text('Lieblingseröffnung: Italienische Partie'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('Rundensystem: jeder genau einmal gegen jeden, Farben fast ausgeglichen', () {
    for (var n = 3; n <= 8; n++) {
      final ids = [for (var i = 0; i < n; i++) 'p$i'];
      final pairs = roundRobinPairings(ids);
      expect(pairs.length, n * (n - 1) ~/ 2, reason: 'n=$n');
      final seen = <String>{};
      for (final (_, w, b) in pairs) {
        expect(w, isNot(b));
        expect(seen.add(([w, b]..sort()).join()), isTrue, reason: 'doppelt n=$n');
      }
      for (final id in ids) {
        final whites = pairs.where((p) => p.$2 == id).length;
        final games = pairs.where((p) => p.$2 == id || p.$3 == id).length;
        expect(games, n - 1);
        expect((whites * 2 - games).abs(), lessThanOrEqualTo(2), reason: '$id n=$n');
      }
      // Pro Runde spielt niemand doppelt.
      final rounds = {for (final p in pairs) p.$1};
      for (final r in rounds) {
        final inRound = [for (final p in pairs) if (p.$1 == r) ...[p.$2, p.$3]];
        expect(inRound.toSet().length, inRound.length);
      }
    }
  });

  test('Turnier unter Freunden: Beitritt, Start, Partien, Abbruch, kampflos, Sieger', () async {
    final server = FakeOnlineServer();
    final (a, b) = await twoPlayers(server);
    final c = FakeOnlineApi(server, name: 'Cem');
    final d = FakeOnlineApi(server, name: 'Dora');
    await c.signIn();
    await d.signIn();
    for (final x in [b, c]) {
      await x.sendFriendRequest(a.userId!);
      await a.acceptFriend((await a.friends()).firstWhere((f) => !f.accepted).id);
    }
    await expectLater(a.createTournament(name: 'ab', initialMs: 300000), throwsA(isA<OnlineException>()));
    final t = await a.createTournament(name: 'Sonntagsturnier', initialMs: 300000, maxPlayers: 3);
    expect((await b.friendTournaments()).map((x) => x.id), [t.id]);
    expect(await d.friendTournaments(), isEmpty);
    await expectLater(d.joinTournament(t.id), throwsA(isA<OnlineException>()));
    await expectLater(a.startTournament(t.id), throwsA(isA<OnlineException>()));
    await b.joinTournament(t.id);
    await c.joinTournament(t.id);
    await c.leaveTournament(t.id);
    await c.joinTournament(t.id);
    await expectLater(b.startTournament(t.id), throwsA(isA<OnlineException>()));
    await a.startTournament(t.id);
    await expectLater(c.leaveTournament(t.id), throwsA(isA<OnlineException>()));
    final pairs = await a.tournamentPairings(t.id);
    expect(pairs.length, 3);

    String idOf(FakeOnlineApi x) => x.userId!;
    TournamentPairing pairOf(FakeOnlineApi x, FakeOnlineApi y) =>
        pairs.firstWhere((p) => p.involves(idOf(x)) && p.involves(idOf(y)));
    FakeOnlineApi api(String id) => [a, b, c].firstWhere((x) => x.userId == id);

    // Anna gegen Ben: Anna lädt ein, Ben nimmt an, Weiß gewinnt.
    final ab = pairOf(a, b);
    final g1 = await a.tournamentPlay(ab.id);
    expect(g1.status, OnlineGameStatus.waiting);
    expect(g1.tournamentId, t.id);
    await expectLater(c.tournamentPlay(ab.id), throwsA(isA<OnlineException>()));
    final g1b = await b.tournamentPlay(ab.id);
    expect(g1b.status, OnlineGameStatus.active);
    expect((g1b.whiteId, g1b.blackId), (ab.whiteId, ab.blackId));
    await api(ab.whiteId).playMove(g1.id, 'e2e4', 1);
    await api(ab.blackId).playMove(g1.id, 'e7e5', 2);
    await api(ab.blackId).resign(g1.id);
    var table = await a.tournamentStandings(t.id);
    expect(table.first.player.id, ab.whiteId);
    expect(table.first.score, 2);
    expect(server.pairings[ab.id]!.result, '1-0');

    // Anna gegen Cem: Partie ohne Zug abgebrochen -> Paarung wieder frei.
    final ac = pairOf(a, c);
    final g2 = await c.tournamentPlay(ac.id);
    await c.cancelGame(g2.id);
    expect(server.pairings[ac.id]!.gameId, isNull);
    // Gründer wertet kampflos Remis.
    await expectLater(b.tournamentForfeit(ac.id), throwsA(isA<OnlineException>()));
    await a.tournamentForfeit(ac.id);
    expect(server.pairings[ac.id]!.result, '1/2-1/2');
    expect(server.pairings[ac.id]!.forfeit, isTrue);
    expect(server.tournaments[t.id]!.status, TournamentStatus.running);

    // Ben gegen Cem: Remis per Angebot -> Turnier beendet.
    final bc = pairOf(b, c);
    final g3 = await b.tournamentPlay(bc.id);
    await c.tournamentPlay(bc.id);
    await api(bc.whiteId).playMove(g3.id, 'd2d4', 1);
    await api(bc.blackId).playMove(g3.id, 'd7d5', 2);
    await api(bc.whiteId).offerDraw(g3.id);
    await api(bc.blackId).answerDraw(g3.id, accept: true);
    expect(server.tournaments[t.id]!.status, TournamentStatus.finished);
    table = await a.tournamentStandings(t.id);
    expect([for (final s in table) s.games], [2, 2, 2]);
    expect(table.fold<int>(0, (x, s) => x + s.score), 6);
    await expectLater(a.tournamentPlay(ab.id), throwsA(isA<OnlineException>()));
  });

  testWidgets('Turnier-Seite: anlegen, Freunde treten bei, starten, Partie annehmen', (tester) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final ben = FakeOnlineApi(server, name: 'Ben');
    final cem = FakeOnlineApi(server, name: 'Cem');
    await ben.signIn();
    await cem.signIn();
    for (final x in [ben, cem]) {
      await x.sendFriendRequest(me.userId!);
      await me.acceptFriend((await me.friends()).firstWhere((f) => !f.accepted).id);
    }

    await tester.pumpWidget(const ChessVerseApp(
        home: FriendTournamentsPage()));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('ft_empty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('ft_create')));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const Key('ft_max_3')));
    await tester.tap(find.byKey(const Key('ft_tc_0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ft_save')));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final t = server.tournaments.values.single;
    expect(t.maxPlayers, 3);
    expect(t.initialMs, 180000);
    expect(find.byKey(const Key('ft_status')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const Key('ft_start'))).onPressed, isNull);

    await ben.joinTournament(t.id);
    await cem.joinTournament(t.id);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('ft_row_Cem')), findsOneWidget);
    await tester.tap(find.byKey(const Key('ft_start')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(server.tournaments[t.id]!.status, TournamentStatus.running);
    final mine = server.pairings.values.where((p) => p.involves(me.userId)).toList();
    expect(mine.length, 2);
    expect(find.byKey(Key('ft_my_${mine.first.id}')), findsOneWidget);

    // Ben lädt ein -> Anna nimmt auf der Seite an -> Partie öffnet sich.
    final withBen = mine.firstWhere((p) => p.involves(ben.userId));
    await ben.tournamentPlay(withBen.id);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Ben wartet auf dich'), findsOneWidget);
    await tester.tap(find.byKey(Key('ft_play_${withBen.id}')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('online_board')), findsOneWidget);
    expect(server.games[server.pairings[withBen.id]!.gameId]!.status, OnlineGameStatus.active);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
