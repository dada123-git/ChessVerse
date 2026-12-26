import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/features/account/account_card.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/online/leaderboard_page.dart';
import 'package:chessverse/features/online/online_alerts.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Server mit [n] Spielern: „S1“ hat die beste Blitz-Elo, „Ich“ ist [me].
Future<(FakeOnlineServer, FakeOnlineApi)> world(int n, {int me = 0}) async {
  final server = FakeOnlineServer();
  late FakeOnlineApi mine;
  for (var i = 1; i <= n; i++) {
    final api = FakeOnlineApi(server, name: i == me ? 'Ich' : 'S$i');
    final id = await api.signIn();
    if (i == me) mine = api;
    server.ratings['$id|blitz'] = SpeedRating(
        playerId: id, category: RatingCategory.blitz, rating: 2000.0 - i * 5, rd: 60, games: 20);
  }
  return (server, mine);
}

Future<void> show(WidgetTester tester, FakeOnlineApi me, {Size size = const Size(360, 1600)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  OnlineService.instance = OnlineService(() => me);
  await OnlineService.instance.connect();
  await tester.pumpWidget(const ChessVerseApp(home: LeaderboardPage()));
  await settle(tester);
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

class _Broken extends FakeOnlineApi {
  _Broken(super.server);
  bool broken = true;

  @override
  Future<List<LeaderEntry>> leaderboard(LeaderBoard board,
          {LeaderScope scope = LeaderScope.world, int top = 50}) =>
      broken
          ? Future.error(const OnlineException('kaputt'))
          : super.leaderboard(board, scope: scope, top: top);
}

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    OnlineAlerts.autoRefresh = false;
    OnlineAlerts.instance = OnlineAlerts();
    RankMemory.instance = RankMemory(MemoryStore());
  });
  tearDown(() => AppStrings.current = const StringsDe());

  test('Eigener Platz mit Nachbarn ist immer dabei', () async {
    final (_, me) = await world(80, me: 70);
    final r = await me.leaderboard(LeaderBoard.blitz);
    expect(r.length, 55);
    expect(r.map((e) => e.place).skip(50), [68, 69, 70, 71, 72]);
    expect(r.first.total, 80);
    expect(await me.leaderboard(LeaderBoard.rapid), isEmpty);
  });

  test('Filter: Land, Freunde, Clan', () async {
    final (server, me) = await world(6, me: 4);
    List<String> names(List<LeaderEntry> l) => [for (final e in l) e.player.name];
    final ids = {for (final p in server.profiles.values) p.name: p.id};
    expect(await me.leaderboard(LeaderBoard.blitz, scope: LeaderScope.country), isEmpty);
    for (final n in ['S1', 'Ich']) {
      server.profiles[ids[n]!] = server.profiles[ids[n]!]!.copyWith(country: 'DE');
    }
    expect(names(await me.leaderboard(LeaderBoard.blitz, scope: LeaderScope.country)), ['S1', 'Ich']);
    server.friendships['f1'] = (a: ids['Ich']!, b: ids['S6']!, accepted: true);
    server.friendships['f2'] = (a: ids['S2']!, b: ids['Ich']!, accepted: false);
    expect(names(await me.leaderboard(LeaderBoard.blitz, scope: LeaderScope.friends)), ['Ich', 'S6']);
    expect(await me.leaderboard(LeaderBoard.blitz, scope: LeaderScope.clan), isEmpty);
    await me.createClan(name: 'Turmclan', tag: 'TRM');
    server.members[ids['S3']!] = (clan: server.clans.keys.single, role: 'member');
    expect(names(await me.leaderboard(LeaderBoard.blitz, scope: LeaderScope.clan)), ['S3', 'Ich']);
    final clans = await me.clanLeaderboard();
    expect((clans.single.members, clans.single.mine, clans.single.points), (2, true, 0));
  });

  test('Bots stehen nur mit Schalter in den Ranglisten', () async {
    final (server, me) = await world(2, me: 1);
    final bot = server.addBot('Bot');
    server.ratings['$bot|blitz'] = SpeedRating(
        playerId: bot, category: RatingCategory.blitz, rating: 2100, rd: 60, games: 20);
    expect((await me.leaderboard(LeaderBoard.blitz)).first.player.name, 'Ich');
    server.rankingBots = true;
    expect((await me.leaderboard(LeaderBoard.blitz)).first.player.name, 'Bot');
    await expectLater(me.setRankingBots(false), throwsA(isA<OnlineException>()));
  });

  test('Woche beginnt montags (UTC), Restzeit', () {
    expect(weekStart(DateTime.utc(2026, 12, 24, 20)), DateTime.utc(2026, 12, 21));
    expect(weekStart(DateTime.utc(2027, 1, 1)), DateTime.utc(2026, 12, 28));
    expect(weekStart(DateTime.utc(2026, 12, 21)), DateTime.utc(2026, 12, 21));
    expect(leaderTimeLeft(LeaderBoard.week, DateTime.utc(2026, 12, 24, 20)), 'noch 3 Tage 4 Std.');
    expect(leaderTimeLeft(LeaderBoard.month, DateTime.utc(2026, 12, 31, 23, 15)), 'noch 45 Min.');
  });

  test('Server-Zeilen lesen', () {
    final e = LeaderEntry.fromJson({
      'place': 3, 'total': 9, 'player_id': 'x', 'name': 'Anna', 'country': 'DE', 'avatar': 'king',
      'avatar_color': 2, 'rating': 1300, 'games_played': 12, 'value': 1310, 'games': 12,
      'wins': 7, 'draws': 2, 'provisional': true,
    });
    expect((e.place, e.player.id, e.player.avatar, e.losses, e.provisional), (3, 'x', 'king', 3, true));
    final c = ClanRankEntry.fromJson({
      'place': 1, 'clan_id': 'c', 'name': 'Turm', 'tag': 'TRM', 'motto': '', 'color': null, 'open': true,
      'owner_id': 'x', 'members': 4, 'avg_rating': 1250, 'points': 11, 'mine': true,
    });
    expect((c.clan.id, c.clan.tag, c.points, c.mine), ('c', 'TRM', 11, true));
  });

  test('Platz-Veränderung zählt gegen den letzten anderen Tag', () async {
    final m = RankMemory(MemoryStore());
    expect(await m.visit('a', 10, now: DateTime(2026, 12, 1)), isNull);
    expect(await m.visit('a', 7, now: DateTime(2026, 12, 2)), 3);
    expect(await m.visit('a', 12, now: DateTime(2026, 12, 2)), -2);
    expect(await m.visit('a', 12, now: DateTime(2026, 12, 3)), 0);
    expect(await m.visit('b', 1, now: DateTime(2026, 12, 3)), isNull);
  });

  testWidgets('Seite: Treppchen, eigener Platz, Lücke', (tester) async {
    final (_, me) = await world(80, me: 70);
    await show(tester, me, size: const Size(360, 6000));
    expect(find.byKey(const Key('lb_podium')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('lb_me_place'))).data, '70.');
    expect(find.text('von 80 · besser als 12 %'), findsOneWidget);
    expect(find.byKey(const Key('lb_gap')), findsOneWidget);
    expect(find.byKey(const Key('lb_row_Ich')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Alle Reiter und Filter auf kleinem Handy, auch englisch', (tester) async {
    for (final s in const [StringsDe(), StringsEn()]) {
      final (_, me) = await world(5, me: 3);
      AppStrings.current = s;
      await show(tester, me, size: const Size(320, 1500));
      for (final tab in ['points', 'puzzles', 'elo', 'clans']) {
        await tester.tap(find.byKey(Key('lb_tab_$tab')));
        await settle(tester);
        if (tab == 'clans') {
          expect(find.byKey(const Key('lb_no_clans')), findsOneWidget);
          continue;
        }
        for (final scope in ['country', 'friends', 'clan', 'world']) {
          await tester.tap(find.byKey(Key('lb_scope_$scope')));
          await settle(tester);
          expect(tester.takeException(), isNull, reason: '$tab $scope');
        }
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Fehler: Hinweis und nochmal versuchen', (tester) async {
    final api = _Broken(FakeOnlineServer());
    await show(tester, api);
    expect(find.byKey(const Key('lb_error')), findsOneWidget);
    api.broken = false;
    await tester.tap(find.byKey(const Key('lb_retry')));
    await settle(tester);
    expect(find.byKey(const Key('lb_error')), findsNothing);
    expect(find.byKey(const Key('lb_unranked')), findsOneWidget);
  });

  testWidgets('Besitzer: Schalter für Bots in den Ranglisten', (tester) async {
    final server = FakeOnlineServer();
    final me = FakeOnlineApi(server, name: 'Chef');
    final id = await me.signIn();
    server.profiles[id] = OnlineProfile(id: id, name: 'Chef', rating: 1200, isAdmin: true);
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    await tester.pumpWidget(const ChessVerseApp(home: Scaffold(body: BotSettingsDialog())));
    await settle(tester);
    await tester.tap(find.byKey(const Key('bots_ranking')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('bots_save')));
    await settle(tester);
    expect(server.rankingBots, isTrue);
  });
}
