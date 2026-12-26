import 'package:flutter_test/flutter_test.dart';
import 'package:gotrue/gotrue.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/account/account_pages.dart';
import 'package:chessverse/features/account/account_service.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/coach/coach_service.dart';
import 'package:chessverse/features/flashcards/flashcards.dart';
import 'package:chessverse/features/online/online_alerts.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_game_page.dart';
import 'package:chessverse/features/online/online_hub_page.dart';
import 'package:chessverse/features/online/online_models.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/online/supabase_api.dart';
import 'package:chessverse/features/puzzles/puzzle_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/shop/shop_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';

/// Tests zu den Fehlern aus der großen Fehlersuche (Beta 1.3.1).

Future<void> _game(String id) => AppData.instance.recordFinished(
      id: id,
      settings: const GameSettings(mode: GameMode.computer, computerLevel: 3),
      startFen: ChessPosition.initialFen,
      moves: const ['e2e4', 'e7e5'],
      pgn: '',
      result: '1-0',
      reason: 'checkmate',
      startedAt: DateTime(2026, 12, 20),
    );

class _Device {
  _Device(this.store, this.online, this.account, this.data);
  final MemoryStore store;
  final OnlineService online;
  final AccountService account;
  final AppData data;

  void use() {
    AppData.instance = data;
    OnlineService.instance = online;
    AccountService.instance = account;
  }
}

/// Konto-Spielstand nicht erreichbar.
class _NoCloudApi extends FakeOnlineApi {
  _NoCloudApi(super.server);
  @override
  Future<CloudSave?> loadCloudSave() async =>
      throw const OnlineException('Keine Verbindung zum Server');
}

void main() {
  var reloads = 0;

  setUp(() {
    reloads = 0;
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    ShopService.instance = ShopService(MemoryStore());
    PuzzleService.instance = PuzzleService(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    ClanDraftService.instance = ClanDraftService(MemoryStore());
    OnlineService.instance = OnlineService();
    OnlineAlerts.autoRefresh = false;
    OnlineAlerts.instance = OnlineAlerts();
  });

  Future<_Device> device(FakeOnlineServer server) async {
    final store = MemoryStore();
    final data = AppData(store);
    await data.load();
    AppData.instance = data;
    final online = OnlineService(() => FakeOnlineApi(server));
    OnlineService.instance = online;
    final account = AccountService(store, online: online, reloadApp: () {
      reloads++;
      return true;
    });
    AccountService.instance = account;
    await account.load();
    return _Device(store, online, account, data);
  }

  group('Ein Konto auf zwei Geräten', () {
    late FakeOnlineServer server;
    late _Device a, b;
    late String id;
    var time = DateTime(2026, 12, 24, 12);

    setUp(() async {
      time = DateTime(2026, 12, 24, 12);
      server = FakeOnlineServer()..now = () => time;
      a = await device(server);
      await a.online.register(email: 'anna@test.de', password: 'geheim123', username: 'Anna');
      await _game('erste');
      await a.account.afterSignIn(newAccount: true);
      id = a.online.api.userId!;
      time = time.add(const Duration(minutes: 5));
      b = await device(server);
      await b.online.login(email: 'anna@test.de', password: 'geheim123');
      await b.account.afterSignIn(newAccount: false);
      await b.data.load();
      expect(b.data.history.single.id, 'erste');
      time = time.add(const Duration(minutes: 5));
      b.use();
      await _game('auf-b');
      expect(await b.account.saveNow(onlyIfChanged: true), isTrue);
      expect(server.saves[id]!.data, contains('auf-b'));
      time = time.add(const Duration(minutes: 5));
      a.use();
      reloads = 0;
    });

    test('neuerer Spielstand wird nicht überschrieben, sondern nachgefragt', () async {
      await _game('auf-a');
      expect(await a.account.saveNow(onlyIfChanged: true), isFalse);
      expect(server.saves[id]!.data, contains('auf-b'));
      expect(a.account.needsChoice, isTrue);
      await a.account.keepDevice();
      expect(server.saves[id]!.data, contains('auf-a'));
      expect(a.account.needsChoice, isFalse);
      // Danach speichert das Gerät ganz normal weiter.
      time = time.add(const Duration(minutes: 5));
      await _game('auf-a2');
      expect(await a.account.saveNow(onlyIfChanged: true), isTrue);
    });

    test('ohne eigene Änderung lädt der Start den neueren Spielstand', () async {
      await a.account.checkCloudOnStart();
      expect(reloads, 1);
      await a.data.load();
      expect(a.data.history.map((g) => g.id), contains('auf-b'));
      await a.account.checkCloudOnStart();
      expect(reloads, 1, reason: 'nicht noch einmal laden');
    });

    test('mit eigener Änderung fragt der Start nach', () async {
      await _game('auf-a');
      await a.account.checkCloudOnStart();
      expect(reloads, 0);
      expect(a.account.needsChoice, isTrue);
      expect(a.data.history.map((g) => g.id), contains('auf-a'));
    });
  });

  testWidgets('Konto-Spielstand nicht erreichbar: kein „Gerät behalten“', (t) async {
    final server = FakeOnlineServer();
    OnlineService.instance = OnlineService(() => _NoCloudApi(server));
    AccountService.instance = AccountService(MemoryStore());
    await OnlineService.instance.register(
        email: 'anna@test.de', password: 'geheim123', username: 'Anna');
    await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const CloudChoicePage()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('choice_retry')), findsOneWidget);
    expect(find.byKey(const Key('choice_device')), findsNothing);
    await t.tap(find.byKey(const Key('choice_retry')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  test('Anmeldung wird nur bei echter Ablehnung verworfen', () {
    expect(SupabaseOnlineApi.sessionIsDead(AuthRetryableFetchException()), isFalse);
    expect(SupabaseOnlineApi.sessionIsDead(Exception('Failed to fetch')), isFalse);
    expect(SupabaseOnlineApi.sessionIsDead(const AuthException('x', statusCode: '503')), isFalse);
    expect(SupabaseOnlineApi.sessionIsDead(const AuthException('x', statusCode: '429')), isFalse);
    expect(SupabaseOnlineApi.sessionIsDead(
        AuthUnknownException(message: 'x', originalError: 'html')), isFalse);
    expect(SupabaseOnlineApi.sessionIsDead(
        const AuthApiException('x', statusCode: '400', code: 'refresh_token_not_found')), isTrue);
    expect(SupabaseOnlineApi.sessionIsDead(const FormatException('kaputt')), isTrue);
  });

  test('Trainingsbericht zählt eine neu beendete Partie nur einmal', () async {
    final c = CoachService(MemoryStore());
    await c.recordReport({'a': 40});
    await c.recordReport({'a': 80}, replaceLast: true);
    expect(c.reports.length, 1);
    expect(c.avgAccuracy(), 80);
  });

  test('Ohne Internet: verständlicher Text ohne Server-Adresse', () {
    final e = SupabaseOnlineApi.authError(AuthRetryableFetchException(
        message: 'ClientException: Failed to fetch, uri=https://x.supabase.co/auth/v1/signup'));
    expect(e.toString(), contains('Bist du mit dem Internet verbunden?'));
    expect(e.toString(), isNot(contains('supabase')));
  });

  group('Partie am Brett', () {
    Future<void> move(WidgetTester t, String from, String to) async {
      await t.tap(find.byKey(Key('square_$from')));
      await t.pump();
      await t.tap(find.byKey(Key('square_$to')));
      await t.pump(const Duration(milliseconds: 400));
    }

    for (final key in ['undo_button', 'new_game_button']) {
      testWidgets('$key in der Pause nach Matt: kein altes Ergebnis', (t) async {
        GamePage.endPauseMs = 3500;
        addTearDown(() => GamePage.endPauseMs = null);
        await t.binding.setSurfaceSize(const Size(800, 1100));
        addTearDown(() => t.binding.setSurfaceSize(null));
        await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const GamePage()));
        await t.pumpAndSettle();
        for (final (a, b) in [('f2', 'f3'), ('e7', 'e5'), ('g2', 'g4'), ('d8', 'h4')]) {
          await move(t, a, b);
        }
        expect(find.byKey(const Key('end_pause_banner')), findsOneWidget);
        if (key == 'new_game_button') {
          await t.tap(find.byKey(const Key('more_button')));
          await t.pump();
          await t.pump(const Duration(milliseconds: 500));
        }
        await t.ensureVisible(find.byKey(Key(key)));
        await t.tap(find.byKey(Key(key)));
        await t.pump(const Duration(seconds: 4));
        await t.pumpAndSettle();
        expect(find.byKey(const Key('game_result_text')), findsNothing);
        expect(find.byKey(const Key('end_pause_banner')), findsNothing);
      });
    }
  });

  test('Zurückgenommene und neu beendete Partie wird neu analysiert', () async {
    final s = AnalysisService(MemoryStore(), autoAnalyze: true);
    AnalysisService.instance = s;
    Future<GameRecord> finish(List<String> moves) => AppData.instance.recordFinished(
          id: 'gleich',
          settings: const GameSettings(mode: GameMode.computer, computerLevel: 1),
          startFen: ChessPosition.initialFen,
          moves: moves,
          pgn: '',
          result: '0-1',
          reason: 'checkmate',
          startedAt: DateTime(2026, 12, 20),
        );
    Future<void> done(GameRecord r) async {
      for (var i = 0; i < 400 && s.analysisOfRecord(r) == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    }

    final first = await finish(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
    s.onGameFinished(first);
    await done(first);
    expect(s.analysisOfRecord(first), isNotNull);
    final second = await finish(['f2f3', 'e7e5', 'a2a3', 'a7a6', 'g2g4', 'd8h4']);
    s.onGameFinished(second);
    await done(second);
    expect(s.analysisOfRecord(second), isNotNull);
  });

  test('Zeitumstellung: Serie und Karteikarten zählen Kalendertage', () async {
    // Läuft in jeder Zeitzone; in Berlin hat der 25.10.2026 25 Stunden
    // und der 29.3.2026 nur 23.
    for (final (y, m, d) in [(2026, 10, 27), (2026, 3, 31)]) {
      final s = PuzzleService(MemoryStore());
      for (var i = 0; i < 5; i++) {
        s.stats.daily[PuzzleService.dateKey(DateTime(y, m, d - i))] = true;
      }
      expect(s.dailyStreak(DateTime(y, m, d, 0, 30)), 5);
    }
    final f = FlashcardService(MemoryStore());
    final now = DateTime(2026, 10, 24, 20);
    await f.record('x', correct: true, now: now);
    final st = await f.record('x', correct: true, now: now);
    expect(st.due.hour, 0);
    expect(FlashcardService.nextText(st, now), contains('3'));
  });

  group('Online', () {
    late FakeOnlineServer server;
    late FakeOnlineApi me, ben;

    Future<void> start(WidgetTester t) async {
      t.view.physicalSize = const Size(800, 1600);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      server = FakeOnlineServer();
      me = FakeOnlineApi(server, name: 'Anna');
      OnlineService.instance = OnlineService(() => me);
      await OnlineService.instance.connect();
      ben = FakeOnlineApi(server, name: 'Ben');
      await ben.signIn();
    }

    Future<void> pumps(WidgetTester t, [int n = 8]) async {
      for (var i = 0; i < n; i++) {
        await t.pump(const Duration(milliseconds: 150));
      }
    }

    Future<void> close(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    }

    testWidgets('Online-Seite öffnet ohne Fehler, während andere schon zuhören', (t) async {
      await start(t);
      OnlineService.instance = OnlineService(() => me);
      await t.pumpWidget(MaterialApp(
        home: ListenableBuilder(
          listenable: OnlineService.instance,
          builder: (_, _) => const OnlineHubPage(),
        ),
      ));
      await pumps(t);
      expect(t.takeException(), isNull);
      expect(OnlineService.instance.ready, isTrue);
      expect(find.textContaining('Du spielst als Gast'), findsOneWidget);
      await close(t);
    });

    testWidgets('Andere Partie angenommen: eigene Herausforderung wird zurückgezogen', (t) async {
      await start(t);
      final theirs = await ben.createGame(color: 'white', initialMs: 300000, incrementMs: 0);
      await t.pumpWidget(const ChessVerseApp(
          home: OnlineLobbyPage(pollInterval: Duration(milliseconds: 200))));
      await pumps(t, 2);
      await t.tap(find.byKey(const Key('lobby_create')));
      await pumps(t, 2);
      expect(find.byKey(const Key('lobby_waiting')), findsOneWidget);
      final join = find.byKey(Key('lobby_join_${theirs.id}'));
      await t.ensureVisible(join);
      await t.tap(join);
      await t.tap(join); // Doppeltipp
      await pumps(t);
      expect(find.byType(OnlineGamePage), findsOneWidget);
      expect(server.games.values.where((g) => g.status == OnlineGameStatus.waiting), isEmpty);
      await close(t);
    });

    testWidgets('Wieder geöffnete Partie: Uhr zählt die Zeit seit dem letzten Zug', (t) async {
      await start(t);
      var g = await me.createGame(color: 'white', initialMs: 300000, incrementMs: 0);
      await ben.joinGame(g.id);
      server.now = () => DateTime.now().subtract(const Duration(minutes: 2));
      await me.playMove(g.id, 'e2e4', 1);
      await ben.playMove(g.id, 'e7e5', 2);
      server.now = DateTime.now;
      g = await me.game(g.id);
      await t.pumpWidget(ChessVerseApp(home: OnlineGamePage(initial: g)));
      await pumps(t, 2);
      final clock = t.widget<Text>(find.descendant(
          of: find.byKey(const Key('online_clock_white')), matching: find.byType(Text)));
      expect(clock.data, anyOf('3:00', '2:59', '2:58'));
      await close(t);
    });

    testWidgets('Fünffache Stellungswiederholung beendet die Partie', (t) async {
      await start(t);
      final g = await me.createGame(color: 'white', initialMs: 300000, incrementMs: 0);
      await ben.joinGame(g.id);
      // Nach 1. Sc3 und vier Runden steht dieselbe Stellung zum fünften Mal
      // da; der letzte Zug (Sf3-g1) kommt von mir.
      final moves = ['b1c3', for (var i = 0; i < 4; i++) ...['g8f6', 'g1f3', 'f6g8', 'f3g1']];
      for (var i = 0; i < moves.length - 1; i++) {
        await (i.isEven ? me : ben).playMove(g.id, moves[i], i + 1);
      }
      final cur = await me.game(g.id);
      await t.pumpWidget(ChessVerseApp(home: OnlineGamePage(initial: cur)));
      await pumps(t, 2);
      t.widget<ChessBoard>(find.byKey(const Key('online_board'))).onSquareTap(parseSquare('f3'));
      await t.pump();
      t.widget<ChessBoard>(find.byKey(const Key('online_board'))).onSquareTap(parseSquare('g1'));
      await pumps(t);
      final end = await me.game(g.id);
      expect(end.status, OnlineGameStatus.finished);
      expect(end.reason, 'repetition');
      await pumps(t, 20);
      await close(t);
    });
  });
}
