import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/features/academy/academy_model.dart';
import 'package:chessverse/features/academy/academy_service.dart';
import 'package:chessverse/features/academy/lesson_page.dart';
import 'package:chessverse/features/academy/placement.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/online/chat_page.dart';
import 'package:chessverse/features/online/online_alerts.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_game_page.dart';
import 'package:chessverse/features/online/online_hub_page.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/puzzles/puzzle.dart';
import 'package:chessverse/features/settings/app_settings.dart';
import 'package:chessverse/features/settings/settings_page.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

Future<(FakeOnlineApi, FakeOnlineApi)> friends(FakeOnlineServer server) async {
  final me = FakeOnlineApi(server, name: 'Anna');
  OnlineService.instance = OnlineService(() => me);
  await OnlineService.instance.connect();
  final ben = FakeOnlineApi(server, name: 'Ben');
  await ben.signIn();
  await me.sendFriendRequest(ben.userId!);
  await ben.acceptFriend((await ben.friends()).single.id);
  return (me, ben);
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 5));
}

void phone(WidgetTester t) {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AcademyService.instance = AcademyService(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    OnlineService.instance = OnlineService();
    OnlineAlerts.autoRefresh = false;
    OnlineAlerts.instance = OnlineAlerts();
  });

  testWidgets('Einstufung: Brett dreht sich während einer Aufgabe nie', (tester) async {
    phone(tester);
    final puzzles = [
      for (final j in jsonDecode(File('assets/puzzles/puzzles.json').readAsStringSync()) as List)
        Puzzle.fromJson((j as Map).cast<String, Object?>())
    ];
    final tasks = [
      for (final s in placementSteps(puzzles))
        if (s.step case final TaskStep t when t.moves.length > 1) t
    ];
    // Beide Seiten müssen vorkommen, sonst prüft der Test nichts.
    final sides = {for (final t in tasks) ChessPosition.fromFen(t.fen).sideToMove};
    expect(sides, hasLength(2));
    var moves = 0;
    for (final t in tasks) {
      final black = ChessPosition.fromFen(t.fen).sideToMove == PieceColor.black;
      await tester.pumpWidget(ChessVerseApp(
        key: UniqueKey(),
        home: LessonPage(
          title: 'Einstufungstest',
          steps: [t],
          mode: StepMode.placement,
          replyDelay: const Duration(milliseconds: 200),
        ),
      ));
      await tester.pump();
      ChessBoard board() => tester.widget(find.byKey(const Key('lesson_board')));
      expect(board().flipped, black);
      final run = TaskRun(t);
      while (!run.done) {
        final m = run.expected!;
        board().onDrop(m.from, m.to);
        run.tryMove(m);
        moves++;
        await tester.pump(const Duration(milliseconds: 50));
        expect(board().flipped, black, reason: 'nach dem eigenen Zug');
        await tester.pump(const Duration(milliseconds: 400));
        if (!run.done) run.playReply();
        expect(board().flipped, black, reason: 'nach dem Gegenzug');
      }
    }
    expect(moves, greaterThan(5));
    await close(tester);
  });

  testWidgets('Freund mit 24 Stunden pro Zug herausfordern', (tester) async {
    phone(tester);
    final server = FakeOnlineServer();
    final (me, ben) = await friends(server);
    await tester.pumpWidget(const ChessVerseApp(home: FriendsPage()));
    await settle(tester);
    final challenge = find.byKey(Key('friend_challenge_${ben.userId}'));
    await tester.ensureVisible(challenge);
    await tester.tap(challenge);
    await tester.pumpAndSettle();
    expect(find.text('Ben herausfordern'), findsOneWidget);
    await tester.tap(find.byKey(const Key('challenge_daily_0')));
    await tester.tap(find.byKey(const Key('color_black')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('challenge_send')));
    await settle(tester);
    final g = (await ben.openGames()).single;
    expect(g.daysPerMove, 1);
    expect(g.blackId, me.userId);
    expect(g.invitedId, ben.userId);
    // Fernschach blockiert die Lobby nicht.
    expect(find.byKey(const Key('lobby_waiting')), findsOneWidget);
    expect(find.text('Warte auf Ben …'), findsOneWidget);
    expect(find.byKey(const Key('lobby_quick'), skipOffstage: false), findsOneWidget);
    expect((await ben.joinGame(g.id)).status, OnlineGameStatus.active);
    await close(tester);
  });

  test('Fernschach-Einladungen bleiben neben neuen Partien offen', () async {
    final server = FakeOnlineServer();
    final (me, ben) = await friends(server);
    final cem = FakeOnlineApi(server, name: 'Cem');
    await cem.signIn();
    const day = OnlineGame.dayMs;
    await me.createGame(color: 'random', initialMs: day, invitedId: ben.userId);
    await me.createGame(color: 'random', initialMs: 3 * day, invitedId: cem.userId);
    await me.createGame(color: 'random', initialMs: 300000, incrementMs: 3000);
    await me.createGame(color: 'random', initialMs: 600000);
    Future<List<OnlineGame>> waiting() async =>
        [for (final g in await me.myGames()) if (g.status == OnlineGameStatus.waiting) g];
    expect(await waiting(), hasLength(3), reason: 'zwei Fernpartien, eine schnelle');
    // Gleicher Empfänger: neue Einladung ersetzt die alte.
    await me.createGame(color: 'random', initialMs: 7 * day, invitedId: ben.userId);
    final toBen = [for (final g in await waiting()) if (g.invitedId == ben.userId) g];
    expect(toBen.single.daysPerMove, 7);
  });

  testWidgets('Lobby zeigt mehrere Einladungen und zieht einzeln zurück', (tester) async {
    phone(tester);
    final server = FakeOnlineServer();
    final (me, ben) = await friends(server);
    final day = await me.createGame(
        color: 'random', initialMs: OnlineGame.dayMs, invitedId: ben.userId);
    final fast = await me.createGame(color: 'random', initialMs: 300000, incrementMs: 3000);
    await tester.pumpWidget(const ChessVerseApp(home: OnlineLobbyPage()));
    await settle(tester);
    expect(find.byKey(const Key('lobby_waiting')), findsOneWidget);
    expect(find.byKey(Key('lobby_sent_${day.id}')), findsOneWidget);
    expect(find.byKey(const Key('lobby_quick'), skipOffstage: false), findsNothing);
    await tester.tap(find.byKey(Key('lobby_cancel_${day.id}')));
    await settle(tester);
    expect((await me.game(day.id)).status, OnlineGameStatus.aborted);
    expect((await me.game(fast.id)).status, OnlineGameStatus.waiting);
    await close(tester);
  });

  testWidgets('Chat erst nach Altersfrage und Regeln', (tester) async {
    phone(tester);
    final (_, ben) = await friends(FakeOnlineServer());
    final p = await ben.myProfile();
    await tester.pumpWidget(ChessVerseApp(home: ChatPage(friend: p)));
    await settle(tester);
    expect(find.byKey(const Key('chat_input')), findsNothing);
    final unlock = find.byKey(const Key('chat_unlock'));
    await tester.ensureVisible(unlock);
    await tester.tap(unlock, warnIfMissed: false);
    await tester.pump();
    expect(SettingsService.instance.value.freeChat, isFalse);
    for (final k in ['chat_age', 'chat_accept']) {
      await tester.ensureVisible(find.byKey(Key(k)));
      await tester.tap(find.byKey(Key(k)));
      await tester.pump();
    }
    await tester.ensureVisible(unlock);
    await tester.tap(unlock);
    await settle(tester);
    expect(find.byKey(const Key('chat_input')), findsOneWidget);
    expect(AppSettings.fromJson(SettingsService.instance.value.toJson()).freeChat, isTrue);
    await close(tester);
  });

  testWidgets('Einstellungen: freien Chat wieder ausschalten', (tester) async {
    phone(tester);
    await SettingsService.instance.update((s) => s.copyWith(freeChat: true));
    await tester.pumpWidget(const ChessVerseApp(home: SettingsPage()));
    await settle(tester);
    final row = find.byKey(const Key('set_free_chat'));
    await tester.scrollUntilVisible(row, 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(row);
    await tester.pump();
    final sw = find.descendant(of: row, matching: find.byType(Switch));
    await tester.tap(sw);
    await settle(tester);
    expect(SettingsService.instance.value.freeChat, isFalse);
    await tester.tap(sw);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chat_rules')), findsOneWidget);
    expect(SettingsService.instance.value.freeChat, isFalse);
    await close(tester);
  });

  testWidgets('Partie gegen Freund: Chat mit Sprechblase und Filter', (tester) async {
    phone(tester);
    await SettingsService.instance
        .update((s) => s.copyWith(freeChat: true, gameShow: false));
    final (me, ben) = await friends(FakeOnlineServer());
    final g = await me.createGame(
        color: 'white', initialMs: 300000, incrementMs: 3000, invitedId: ben.userId);
    final active = await ben.joinGame(g.id);
    await tester.pumpWidget(ChessVerseApp(home: OnlineGamePage(initial: active)));
    await settle(tester);
    await ben.sendMessage(toId: me.userId, text: 'Na, du Arsch, was ist das denn für ein Zug, erklär mal bitte ganz genau');
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Na, du *****'), findsOneWidget);
    final chat = find.byKey(const Key('online_chat'));
    expect(tester.widget<Badge>(find.descendant(of: chat, matching: find.byType(Badge))).isLabelVisible, isTrue);
    await tester.ensureVisible(chat);
    await tester.tap(chat);
    await settle(tester);
    expect(find.byKey(const Key('game_chat_sheet')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('chat_input')), 'Abwarten!');
    await tester.tap(find.byKey(const Key('chat_send')));
    await settle(tester);
    expect((await ben.friendMessages(me.userId!)).last.text, 'Abwarten!');
    await tester.tap(find.byKey(const Key('game_chat_close')));
    await settle(tester);
    expect(tester.widget<Badge>(find.descendant(of: chat, matching: find.byType(Badge))).isLabelVisible, isFalse);
    await close(tester);
  });

  testWidgets('Partie gegen Fremde: kein freier Chat', (tester) async {
    phone(tester);
    final server = FakeOnlineServer();
    final (me, _) = await friends(server);
    final cem = FakeOnlineApi(server, name: 'Cem');
    await cem.signIn();
    final g = await me.createGame(color: 'white', initialMs: 300000);
    final active = await cem.joinGame(g.id);
    await tester.pumpWidget(ChessVerseApp(home: OnlineGamePage(initial: active)));
    await settle(tester);
    expect(find.byKey(const Key('online_chat'), skipOffstage: false), findsNothing);
    expect(find.byKey(const Key('online_emote'), skipOffstage: false), findsOneWidget);
    await close(tester);
  });
}
