import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/engine/engine_runner.dart';
import 'package:chessverse/features/online/bot_brain.dart';
import 'package:chessverse/features/online/online_alerts.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_game_page.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    OnlineService.instance = OnlineService();
    OnlineAlerts.autoRefresh = false;
    OnlineAlerts.instance = OnlineAlerts();
    EngineRunner.forceInProcess = true;
  });

  group('BotBrain: Bedenkzeit wie ein Mensch', () {
    final start = ChessPosition.initial();

    test('Eröffnung schnell, aber nicht sofort', () {
      final b = BotBrain(const BotInfo(botId: 'b', rating: 1200), random: Random(1));
      for (var i = 0; i < 50; i++) {
        final ms = b.thinkTimeMs(position: start, ply: i % 8, clockMs: 300000, incrementMs: 3000);
        expect(ms, inInclusiveRange(250, 6000));
      }
    });

    test('Mittelspiel streut, nie mehr als ein Viertel der Uhr', () {
      final b = BotBrain(const BotInfo(botId: 'b', rating: 1500), random: Random(2));
      final times = [
        for (var i = 0; i < 200; i++)
          b.thinkTimeMs(position: start, ply: 30, clockMs: 180000, incrementMs: 2000),
      ];
      expect(times.every((t) => t <= 45000 && t >= 250), isTrue);
      // Nicht immer gleich lang (wie ein Mensch).
      expect(times.toSet().length, greaterThan(100));
      expect(times.reduce(max), greaterThan(times.reduce(min) * 4));
    });

    test('Zeitnot: zieht schnell', () {
      final b = BotBrain(const BotInfo(botId: 'b', rating: 1500), random: Random(3));
      for (var i = 0; i < 50; i++) {
        expect(b.thinkTimeMs(position: start, ply: 60, clockMs: 5000, incrementMs: 0),
            lessThanOrEqualTo(1250));
      }
    });

    test('Engine rechnet nie länger als die Bedenkzeit; starke Bots patzen selten', () {
      final strong = BotBrain(const BotInfo(botId: 'b', rating: 1950));
      final lvl = strong.levelFor(ply: 30, thinkMs: 2000, clockMs: 100000);
      expect(lvl.timeMs, lessThanOrEqualTo(1600));
      expect(lvl.randomMoveChance, inInclusiveRange(0.01, 0.05));
      final weak = BotBrain(const BotInfo(botId: 'b', rating: 600));
      expect(weak.levelFor(ply: 30, thinkMs: 2000, clockMs: 100000).randomMoveChance,
          greaterThan(0.1));
      // Zeitnot erhöht die Fehlerquote.
      expect(strong.levelFor(ply: 30, thinkMs: 500, clockMs: 8000).randomMoveChance,
          greaterThan(lvl.randomMoveChance));
    });
  });

  group('BotBrain: Eröffnung, Aufgeben, Remis', () {
    test('Lieblingseröffnung wird gespielt, solange die Partie passt', () {
      final b = BotBrain(const BotInfo(botId: 'b', rating: 1400, opening: 'italian'), random: Random(5));
      final hits = [for (var i = 0; i < 20; i++) b.bookMove(const [])];
      expect(hits.where((m) => m == 'e2e4').length, greaterThan(14));
      expect(b.bookMove(const ['d2d4']), isNull);
      final none = BotBrain(const BotInfo(botId: 'b', rating: 1400));
      expect(none.bookMove(const []), isNull);
    });

    test('Gibt bei klar verlorener Stellung irgendwann auf, nicht bei Ausgleich', () {
      final b = BotBrain(const BotInfo(botId: 'b', rating: 1500), random: Random(7));
      expect([for (var i = 0; i < 20; i++) b.shouldResign(0, ply: 40)].any((x) => x), isFalse);
      expect([for (var i = 0; i < 20; i++) b.shouldResign(-1200, ply: 40)].any((x) => x), isTrue);
    });

    test('Remis: früh nein, schlechter stehend meist ja', () {
      final b = BotBrain(const BotInfo(botId: 'b', rating: 1500), random: Random(9));
      expect([for (var i = 0; i < 20; i++) b.acceptDraw(0, ply: 10)].any((x) => x), isFalse);
      expect([for (var i = 0; i < 20; i++) b.acceptDraw(-400, ply: 20)].where((x) => x).length,
          greaterThan(12));
    });
  });

  group('Server-Regeln (Fake wie 023)', () {
    test('Kein Mensch: nach der Wartezeit springt ein Bot mit ähnlicher Elo ein', () async {
      final server = FakeOnlineServer();
      var now = DateTime(2026, 12, 23, 10);
      server.now = () => now;
      server.addBot('schnellerFuchs', rating: 1900);
      final near = server.addBot('lena_2009', rating: 1180);
      final me = FakeOnlineApi(server, name: 'Anna');
      await me.signIn();
      final g = await me.quickMatch(initialMs: 180000, incrementMs: 2000);
      expect((await me.botFill(g.id)).status, OnlineGameStatus.waiting);
      now = now.add(const Duration(seconds: 9));
      final f = await me.botFill(g.id);
      expect(f.status, OnlineGameStatus.active);
      expect(f.opponentOf(me.userId!), near);
      final info = await me.botInfo(g.id);
      expect(info?.botId, near);
      expect(info?.rating, 1180);
    });

    test('Bot-Züge, Zeit läuft nicht ab wenn App zu, Aufgeben ändert Elo', () async {
      final server = FakeOnlineServer();
      var now = DateTime(2026, 12, 23, 10);
      server.now = () => now;
      final bot = server.addBot('Ralf_cr', rating: 1200);
      final me = FakeOnlineApi(server, name: 'Anna');
      await me.signIn();
      final g = await me.createGame(color: 'black', initialMs: 180000);
      now = now.add(const Duration(seconds: 10));
      await me.botFill(g.id);
      expect(server.games[g.id]!.whiteId, bot);
      await expectLater(me.playMove(g.id, 'e2e4', 1), throwsA(isA<OnlineException>()));
      await me.botMove(g.id, 'e2e4', 1, thinkMs: 1500);
      await me.playMove(g.id, 'e7e5', 2);
      await me.botMove(g.id, 'g1f3', 3, thinkMs: 1500);
      await me.playMove(g.id, 'b8c6', 4);
      // App eine Stunde zu: Bot verliert NICHT auf Zeit.
      now = now.add(const Duration(hours: 1));
      expect((await me.claimTimeout(g.id)).status, OnlineGameStatus.active);
      final after = await me.botMove(g.id, 'f1c4', 5, thinkMs: 3000);
      expect(after.whiteMs, 180000 - 3000);
      // Remis-Angebot ablehnen, dann aufgeben.
      await me.offerDraw(g.id);
      expect((await me.botAnswerDraw(g.id, accept: false)).drawOffer, isNull);
      final end = await me.botResign(g.id);
      expect(end.result, '0-1');
      expect(end.reason, 'resign');
      expect(end.ratingChangeFor(me.userId!), greaterThan(0));
    });

    test('Meine Zeit um: der Bot gewinnt', () async {
      final server = FakeOnlineServer();
      var now = DateTime(2026, 12, 23, 10);
      server.now = () => now;
      server.addBot('Paula11', rating: 1200);
      final me = FakeOnlineApi(server, name: 'Anna');
      await me.signIn();
      final g = await me.createGame(color: 'white', initialMs: 60000);
      now = now.add(const Duration(seconds: 10));
      await me.botFill(g.id);
      await me.playMove(g.id, 'e2e4', 1);
      await me.botMove(g.id, 'e7e5', 2, thinkMs: 800);
      now = now.add(const Duration(minutes: 2));
      final r = await me.botClaimTimeout(g.id);
      expect(r.result, '0-1');
      expect(r.reason, 'timeout');
    });

    test('Schalter aus: kein Bot; nur Besitzer darf schalten', () async {
      final server = FakeOnlineServer();
      var now = DateTime(2026, 12, 23, 10);
      server.now = () => now;
      server.addBot('Thijs44');
      final me = FakeOnlineApi(server, name: 'Anna');
      await me.signIn();
      await expectLater(me.botSettings(), throwsA(isA<OnlineException>()));
      server.profiles[me.userId!] = OnlineProfile(id: me.userId!, name: 'David Owner', rating: 1200, isAdmin: true);
      await me.setBotSettings(enabled: false, waitSeconds: 5, rated: true);
      expect((await me.botSettings()).enabled, isFalse);
      final g = await me.quickMatch(initialMs: 300000, incrementMs: 3000);
      now = now.add(const Duration(minutes: 1));
      expect((await me.botFill(g.id)).status, OnlineGameStatus.waiting);
      await me.setBotSettings(enabled: true, waitSeconds: 5, rated: true);
      expect((await me.botFill(g.id)).status, OnlineGameStatus.active);
    });

    test('Revanche-Einladung an einen Bot wird angenommen', () async {
      final server = FakeOnlineServer();
      final bot = server.addBot('itzLukas');
      final me = FakeOnlineApi(server, name: 'Anna');
      await me.signIn();
      final g = await me.createGame(color: 'white', initialMs: 300000, invitedId: bot);
      expect((await me.botFill(g.id)).status, OnlineGameStatus.active);
    });

    test('Gegen Menschen gibt es keine Bot-Infos', () async {
      final server = FakeOnlineServer();
      final a = FakeOnlineApi(server, name: 'Anna');
      final b = FakeOnlineApi(server, name: 'Ben');
      await a.signIn();
      await b.signIn();
      final g = await a.createGame(color: 'white', initialMs: 300000);
      await b.joinGame(g.id);
      expect(await a.botInfo(g.id), isNull);
      await expectLater(a.botMove(g.id, 'e7e5', 2, thinkMs: 500), throwsA(isA<OnlineException>()));
    });
  });

  testWidgets('Partie gegen Bot: Bot zieht von selbst nach einer Bedenkzeit', (tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    final bot = server.addBot('frecherRabe', rating: 900);
    final me = FakeOnlineApi(server, name: 'Anna');
    OnlineService.instance = OnlineService(() => me);
    await OnlineService.instance.connect();
    final g = await me.createGame(color: 'black', initialMs: 300000);
    server.now = () => DateTime.now().add(const Duration(seconds: 10));
    await me.botFill(g.id);
    expect(server.games[g.id]!.whiteId, bot);

    await tester.pumpWidget(ChessVerseApp(
        home: OnlineGamePage(initial: server.games[g.id]!, pollInterval: const Duration(milliseconds: 300))));
    for (var i = 0; i < 60 && server.games[g.id]!.moves.isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(server.games[g.id]!.moves.length, 1);
    expect(server.games[g.id]!.status, OnlineGameStatus.active);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
