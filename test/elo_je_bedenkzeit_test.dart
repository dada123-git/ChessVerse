// Elo je Bedenkzeit: eigene Zahl für Blitz und Rapid, kein Startwert 1200,
// Bullet nur nach einer gespielten Bullet-Partie.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/banner/royal_banner.dart';
import 'package:chessverse/features/online/online_alerts.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_game_page.dart';
import 'package:chessverse/features/online/online_history.dart';
import 'package:chessverse/features/online/online_hub_page.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/online/online_social_page.dart';
import 'package:chessverse/features/profile/profile_page.dart';
import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/features/rating/rating_widgets.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

Future<OnlineGame> game(FakeOnlineApi a, FakeOnlineApi b, int minutes, {bool aWins = true}) async {
  final g = await a.createGame(color: 'white', initialMs: minutes * 60000);
  await b.joinGame(g.id);
  await a.playMove(g.id, 'e2e4', 1);
  await b.playMove(g.id, 'e7e5', 2);
  return (aWins ? b : a).resign(g.id);
}

Future<(FakeOnlineApi, FakeOnlineApi)> players() async {
  final server = FakeOnlineServer();
  final me = FakeOnlineApi(server, name: 'Anna');
  OnlineService.instance = OnlineService(() => me);
  await OnlineService.instance.connect();
  final ben = FakeOnlineApi(server, name: 'Ben');
  await ben.signIn();
  return (me, ben);
}

Future<void> show(WidgetTester t, Widget page, {double height = 2600}) async {
  t.view.physicalSize = Size(390, height);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: page));
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 5));
}

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    OnlineService.instance = OnlineService();
    OnlineAlerts.autoRefresh = false;
    OnlineAlerts.instance = OnlineAlerts();
  });

  testWidgets('Kacheln: kein Bullet, kein Startwert 1200 ohne Partie', (tester) async {
    final book = AppData.instance.ratings;
    book.setOnline(RatingCategory.blitz, rating: 780, rd: 200, games: 4);
    await show(tester, Scaffold(body: RatingTiles(book: book)));
    expect(find.text('Bullet'), findsNothing);
    expect(find.text('780'), findsOneWidget);
    expect(find.text('1200'), findsNothing);
    expect(find.text('Noch keine Wertung'), findsOneWidget); // Rapid

    // Nach einer Bullet-Partie (Arena) erscheint Bullet.
    book.setOnline(RatingCategory.bullet, rating: 1100, rd: 300, games: 1);
    await show(tester, Scaffold(body: RatingTiles(key: UniqueKey(), book: book)));
    expect(find.text('Bullet'), findsOneWidget);
    expect(find.text('1100'), findsOneWidget);
  });

  testWidgets('Profil und Banner nennen die Bedenkzeit', (tester) async {
    final d = AppData.instance;
    expect(BannerInfo.fromData(d).eloLabel, 'Noch keine Online-Elo');
    d.ratings.setOnline(RatingCategory.blitz, rating: 780, rd: 200, games: 4);
    expect(BannerInfo.fromData(d).eloLabel, 'Blitz-Elo 780');
    expect(BannerInfo.fromData(d).rank, isNull);
    await show(tester, const ProfilePage(), height: 5000);
    expect(find.text('Blitz-Elo 780 · vorläufig'), findsOneWidget);
    expect(find.text('Bullet'), findsNothing);
    expect(find.text('1200'), findsNothing);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('Online-Bereich und Spielerprofil: Blitz und Rapid getrennt', (tester) async {
    final (me, ben) = await players();
    await game(me, ben, 5, aWins: false);
    await game(me, ben, 10);
    await syncOnlineRatings();
    final mine = {for (final r in await me.playerRatings(me.userId!)) r.category: r.rating.round()};
    expect(mine[RatingCategory.blitz], lessThan(1200));
    expect(mine[RatingCategory.rapid], greaterThan(1200));

    await show(tester, const OnlineHubPage());
    expect(find.textContaining(RegExp('online-wertung', caseSensitive: false)), findsNothing);
    expect(find.textContaining(RegExp(r'^blitz-elo$', caseSensitive: false)), findsOneWidget);
    expect(find.textContaining(RegExp(r'^rapid-elo$', caseSensitive: false)), findsOneWidget);
    expect(find.text('${mine[RatingCategory.blitz]}'), findsOneWidget);
    expect(find.text('${mine[RatingCategory.rapid]}'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final p = (await me.profilesByIds([ben.userId!])).single;
    await show(tester, OnlinePlayerPage(player: p));
    expect(find.textContaining(RegExp(r'Blitz 1\d+ · Rapid 1\d+ · 2 Partien')), findsOneWidget);
    await close(tester);
  });

  testWidgets('In der Partie steht nur die Wertung dieser Bedenkzeit', (tester) async {
    final (me, ben) = await players();
    await game(me, ben, 5);
    final g = await me.createGame(color: 'white', initialMs: 600000);
    await show(tester, OnlineGamePage(initial: await ben.joinGame(g.id)), height: 844);
    // Blitz ist gespielt, Rapid noch nicht: beide stehen ohne Rapid-Wertung da.
    expect(find.text('Noch keine Wertung'), findsNWidgets(2));

    await me.playMove(g.id, 'e2e4', 1);
    await ben.playMove(g.id, 'e7e5', 2);
    await ben.resign(g.id);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      find.descendant(
        of: find.byKey(const Key('online_result')),
        matching: find.textContaining(RegExp(r'^Rapid-Elo 13\d\d \(\+1\d\d\)$')),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
