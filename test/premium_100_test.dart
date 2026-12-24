import 'dart:convert';
import 'dart:io';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/analysis/game_analysis.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/coach/coach_elo.dart';
import 'package:chessverse/features/premium/board_workshop_page.dart';
import 'package:chessverse/features/premium/chronicle.dart';
import 'package:chessverse/features/premium/chronicle_page.dart';
import 'package:chessverse/features/premium/collections.dart';
import 'package:chessverse/features/premium/collections_page.dart';
import 'package:chessverse/features/premium/insights.dart';
import 'package:chessverse/features/premium/mirror.dart';
import 'package:chessverse/features/premium/mirror_page.dart';
import 'package:chessverse/features/premium/premium_features.dart';
import 'package:chessverse/features/premium/premium_page.dart';
import 'package:chessverse/features/premium/sound_packs_page.dart';
import 'package:chessverse/features/premium/stats_plus_page.dart';
import 'package:chessverse/features/settings/board_themes.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/shop/shop_service.dart';
import 'package:chessverse/features/sound/sound_packs.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/backup.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _italian = ['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'f8c5'];
const _foolsMate = ['f2f3', 'e7e5', 'g2g4', 'd8h4'];

GameRecord _rec(String id, List<String> moves,
        {String result = '1-0',
        PieceColor me = PieceColor.white,
        DateTime? at,
        String reason = 'resignation',
        int level = 3,
        GameMode mode = GameMode.computer,
        String? variant}) =>
    GameRecord(
      id: id,
      settings: GameSettings(mode: mode, computerLevel: level, humanColor: me, variant: variant),
      startFen: ChessPosition.initialFen,
      moves: moves,
      pgn: '[Event "$id"]\n\n1. e4 $result',
      result: result,
      reason: reason,
      startedAt: at ?? DateTime(2026, 12, 20, 19),
      endedAt: at ?? DateTime(2026, 12, 20, 19, 10),
      updatedAt: DateTime(2026, 12, 20),
      ratingAfter: 1200,
      xpAfter: 10,
      playMs: 600000,
    );

final _level = coachEngineLevel(800);
String _json(Object? o) => jsonEncode(o);

Future<void> _fill(int n) async {
  for (var i = 0; i < n; i++) {
    await AppData.instance.recordFinished(
      id: 'g$i',
      settings: GameSettings(
          mode: GameMode.computer, computerLevel: 3, humanColor: i.isEven ? PieceColor.white : PieceColor.black),
      startFen: ChessPosition.initialFen,
      moves: i % 5 == 4 ? _foolsMate : _italian,
      pgn: '[Event "g$i"]\n\n1. e4 1-0',
      result: i % 3 == 0 ? '1-0' : '0-1',
      reason: 'resignation',
      startedAt: DateTime(2026, 11 + i % 2, 3 + i, 18),
      endedAt: DateTime(2026, 11 + i % 2, 3 + i, 18, 20),
      playMs: 1200000,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AppStrings.current = const StringsDe();
    ShopService.instance = ShopService(MemoryStore());
    SettingsService.instance = SettingsService(MemoryStore());
    SoundService.instance = SoundService(SilentSoundBackend());
    CollectionService.instance = CollectionService(MemoryStore());
    AppData.instance = AppData(MemoryStore());
    AppData.protectedGames = () => CollectionService.instance.protectedIds;
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
  });

  group('Gratis-Test', () {
    test('läuft genau einmal 7 Tage und endet von selbst', () async {
      var now = DateTime(2026, 12, 24, 12);
      final store = MemoryStore();
      final shop = ShopService(store, clock: () => now);
      expect(shop.trialAvailable, isTrue);
      expect(await shop.startTrial(), isTrue);
      expect(shop.premium && shop.onTrial && shop.owns('pack_art'), isTrue);
      expect(await shop.startTrial(), isFalse);
      final again = ShopService(store, clock: () => now);
      await again.load();
      expect(again.premium, isTrue);
      now = now.add(const Duration(days: 7, minutes: 1));
      expect(shop.premium, isFalse);
      expect(shop.trialAvailable, isFalse);
      expect(await shop.startTrial(), isFalse);
    });

    test('während des Tests lässt sich Premium kaufen', () async {
      final shop = ShopService(MemoryStore());
      await shop.startTrial();
      expect((await shop.buy(productById('premium_month')!)).status, PurchaseStatus.done);
      expect(shop.onTrial, isFalse);
      expect(shop.isOwned(productById('premium_month')!), isTrue);
    });
  });

  group('Statistik Plus', () {
    test('zählt Farben, Eröffnung, Monate und lässt Fremdes weg', () async {
      final games = [
        _rec('a', _italian),
        _rec('b', _italian, me: PieceColor.black),
        _rec('c', _foolsMate, result: '1/2-1/2', at: DateTime(2026, 10, 1, 9)),
        _rec('d', _italian, mode: GameMode.local),
        _rec('e', _italian, variant: 'antichess'),
      ];
      final f = filterForInsights(games, InsightPeriod.all);
      expect(f.length, 3);
      final i = await computeInsights(f);
      expect((i.total.wins, i.total.draws, i.total.losses), (1, 1, 1));
      expect(i.total.percent, 50);
      expect(i.byColor[PieceColor.black]!.losses, 1);
      expect(i.topOpenings.first.$1.id, 'italian');
      expect(i.topOpenings.first.$2.games, 2);
      expect(i.byPart[DayPart.morning]!.games, 1);
      expect(i.months.map((m) => m.month), [10, 11, 12]);
      expect(i.highlights, isEmpty, reason: 'zu wenige Partien für Aussagen');
      expect(filterForInsights(games, InsightPeriod.month, now: DateTime(2026, 12, 24)).length, 2);
    });

    test('Genauigkeit und verspielte Gewinnstellung aus der Analyse', () async {
      final r = _rec('x', _italian, result: '0-1');
      final store = MemoryStore({
        AnalysisService.keyAnalyses:
            '[{"id":"x","evals":[[0,"e2e4",5],[900,"e7e5",5],[900,"g1f3",5],[900,"b8c6",5],[900,"f1c4",5],[0,"f8c5",5],[0,null,5]]}]',
      });
      final s = AnalysisService(store);
      await s.load();
      final i = await computeInsights([r], analysis: s);
      expect(i.analysed, 1);
      expect(i.missedWins, 1);
      expect(i.accuracy, lessThan(100));
    });

    test('Matt-Werte stören nicht', () => expect(winPercent(kMateScore), 100));
  });

  group('Spiegelgegner', () {
    test('kennt nur eigene Züge und spielt nur Erlaubtes', () async {
      final p = await MirrorProfile.build(history: [
        for (var i = 0; i < 3; i++) _rec('w$i', _italian),
        _rec('b', ['d2d4', 'd7d5'], me: PieceColor.black),
      ]);
      expect(p.ready, isTrue);
      final start = ChessPosition.initial();
      expect(p.pick(start)!.uci, 'e2e4', reason: 'd2d4 war ein Zug des Gegners');
      final g = ChessGame()..play(parseSquare('d2'), parseSquare('d4'));
      expect(p.pick(g.position)!.uci, 'd7d5');
      final h = ChessGame()..play(parseSquare('a2'), parseSquare('a3'));
      expect(p.pick(h.position), isNull);
      expect(p.favorites[PieceColor.white]!.id, 'italian');
    });

    test('früheres Ich nimmt nur alte Partien', () async {
      final p = await MirrorProfile.build(
          age: MirrorAge.past, now: DateTime(2026, 12, 24), history: [
        _rec('neu', _italian),
        _rec('alt', _italian, at: DateTime(2026, 8, 1)),
      ]);
      expect(p.games, 1);
      expect(p.ready, isFalse);
    });

    test('Stärke steigt mit der Genauigkeit', () {
      var last = 0;
      for (var a = 40.0; a <= 100; a += 5) {
        final e = MirrorProfile.eloForAccuracy(a);
        expect(e, greaterThanOrEqualTo(last));
        last = e;
      }
    });

    testWidgets('Partie: Computer spielt meinen Zug, Fortsetzen bleibt Spiegel', (tester) async {
      await _fill(6);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.current,
        home: GamePage(
            computerLevel: _level, coachElo: 800, humanColor: PieceColor.black, rated: false, mirror: MirrorAge.now),
      ));
      for (var i = 0; i < 20 && AppData.instance.currentGame == null; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      final cur = AppData.instance.currentGame!;
      expect(['e2e4', 'f2f3'], contains(cur.moves.single));
      expect(cur.settings.mirror, 'now');
      expect(GamePage.resume(cur).mirror, MirrorAge.now);
      expect(find.text('Dein heutiges Ich'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('Sammlungen', () {
    test('Ordner, Stern, Notiz bleiben gespeichert', () async {
      final store = MemoryStore();
      final s = CollectionService(store);
      final f = (await s.addFolder(' Turnier '))!;
      expect((await s.addFolder('turnier'))!.id, f.id);
      await s.toggleFolder('a', f.id);
      await s.toggleStar('b');
      await s.setNote('b', ' stark ');
      final t = CollectionService(store);
      await t.load();
      expect(t.folders.single.name, 'Turnier');
      expect(t.markOf('b').note, 'stark');
      expect(t.protectedIds, {'a', 'b'});
      await t.removeFolder(f.id);
      expect(t.protectedIds, {'b'});
      expect(kBackupKeys, contains(CollectionService.keyCollections));
    });

    test('gemerkte Partien überleben das Aufräumen', () async {
      await _fill(1);
      await CollectionService.instance.toggleStar('g0');
      final old = AppData.instance.history.single.toJson();
      final store = MemoryStore({
        AppData.keyHistory:
            '[${[for (var i = 0; i < AppData.maxHistory; i++) _json({...old, 'id': 'n$i'}), _json(old)].join(',')}]',
      });
      AppData.instance = AppData(store);
      await AppData.instance.load();
      await _fill(0);
      await AppData.instance.recordFinished(
          id: 'neu', settings: const GameSettings(mode: GameMode.local), startFen: ChessPosition.initialFen,
          moves: _italian, pgn: '', result: '1-0', reason: 'resignation', startedAt: DateTime(2026));
      final ids = [for (final r in AppData.instance.history) r.id];
      expect(ids.length, AppData.maxHistory + 1);
      expect(ids.last, 'g0');
    });
  });

  test('Rückblick zählt nur den Zeitraum', () {
    final games = [
      _rec('a', _italian, level: 2),
      _rec('b', _italian, level: 6, at: DateTime(2026, 12, 21, 20)),
      _rec('c', _italian, at: DateTime(2026, 11, 2)),
      _rec('d', _italian, at: DateTime(2025, 11, 2)),
    ];
    expect(chroniclePeriods(games, months: false).map((p) => p.year), [2026, 2025]);
    final y = Chronicle.of(games, const ChroniclePeriod(2026));
    expect(y.games, 3);
    final m = Chronicle.of(games, const ChroniclePeriod(2026, 12));
    expect((m.games, m.days, m.streak), (2, 2, 2));
    expect(m.bestWin!.id, 'b');
    expect(m.opening!.id, 'italian');
    expect(m.playTime, '20 Min.');
  });

  test('Brett-Werkstatt und Klang fallen ohne Premium zurück', () async {
    final s = SettingsService.instance;
    await s.update((x) => x.copyWith(boardTheme: BoardTheme.customId, customLight: 0xFFAABBCC, soundPack: 'arcade'));
    expect(s.board.id, 'royal');
    expect(s.soundPack.id, 'classic');
    await ShopService.instance.startTrial();
    expect(s.board.light, const Color(0xFFAABBCC));
    expect(s.soundPack.id, 'arcade');
    for (final m in kBoardMixes) {
      expect(boardColorsClear(Color(m.$3), Color(m.$4)), isTrue, reason: m.$1);
    }
    expect(boardColorsClear(const Color(0xFF808080), const Color(0xFF888888)), isFalse);
    for (final p in SoundPack.all) {
      for (final g in GameSound.values) {
        await rootBundle.load('assets/${p.assetFor(g)}');
        expect(File('assets/${p.assetFor(g)}').lengthSync(), lessThan(200000));
      }
    }
  });

  final pages = <PremiumFeature, Widget>{
    PremiumFeature.stats: const StatsPlusPage(),
    PremiumFeature.mirror: const MirrorPage(),
    PremiumFeature.collections: const CollectionsPage(),
    PremiumFeature.chronicle: const ChroniclePage(),
    PremiumFeature.workshop: const BoardWorkshopPage(),
    PremiumFeature.sounds: const SoundPacksPage(),
  };

  // Kleines Handy, große Schrift, beide Sprachen: nichts darf überlaufen.
  for (final e in pages.entries) {
    testWidgets('Seite ${e.key.name}: gesperrt, offen, leer, klein, Englisch', (tester) async {
      tester.view.physicalSize = const Size(320, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> show() async {
        await tester.pumpWidget(MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.current,
          builder: (c, w) => MediaQuery(
              data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)), child: w!),
          home: e.value,
        ));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await show();
      await ShopService.instance.startTrial();
      await show();
      await tester.runAsync(() => _fill(12));
      await show();
      AppStrings.current = const StringsEn();
      await show();
      AppStrings.current = const StringsDe();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Übersicht: Gratis-Test starten öffnet die Extras', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(theme: AppTheme.current, home: const PremiumPage()));
    await tester.tap(find.byKey(const Key('premium_stats')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('teaser_stats')), findsOneWidget);
    await tester.tap(find.byKey(const Key('trial_start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('trial_confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stats_plus')), findsOneWidget);
  });

  testWidgets('Sammlung: Stern, neuer Ordner mit Notiz, Suche, Löschen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await ShopService.instance.startTrial();
    await _fill(4);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.current, home: const CollectionsPage()));
    await tester.tap(find.byKey(const Key('star_g1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('collection_star')));
    await tester.pumpAndSettle();
    expect(find.text('1 Partie'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sort_g1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sheet_new_folder')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('ask_text')), 'Lieblinge');
    await tester.tap(find.byKey(const Key('ask_ok')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('sheet_note')), 'Super Endspiel');
    await tester.tap(find.byKey(const Key('sheet_done')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('collection_all')));
    await tester.enterText(find.byKey(const Key('collections_search')), 'endspiel');
    await tester.pumpAndSettle();
    expect(find.text('1 Partie'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collection_Lieblinge')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('folder_edit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ask_delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('folder_delete_confirm')));
    await tester.pumpAndSettle();
    expect(CollectionService.instance.folders, isEmpty);
    expect(CollectionService.instance.markOf('g1').note, 'Super Endspiel');
  });

  testWidgets('Rückblick: Jahr gratis, Monat braucht Premium', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _fill(4);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.current, home: const ChroniclePage()));
    expect(find.byKey(const Key('chronicle_card')), findsOneWidget);
    await tester.tap(find.byKey(const Key('chronicle_2026_12')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chronicle_locked')), findsOneWidget);
  });

  testWidgets('Werkstatt: Mischung wählen und benutzen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await ShopService.instance.startTrial();
    await tester.pumpWidget(MaterialApp(theme: AppTheme.current, home: const BoardWorkshopPage()));
    await tester.tap(find.byKey(const Key('mix_Ocean')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('workshop_use')));
    await tester.pumpAndSettle();
    expect(SettingsService.instance.board.id, 'custom');
    expect(SettingsService.instance.value.customDark, 0xFF2F6F7E);
  });
}
