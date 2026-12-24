import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/board/game_show.dart';
import 'package:chessverse/features/career/career_content.dart';
import 'package:chessverse/features/career/career_page.dart';
import 'package:chessverse/features/career/career_service.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/tournament/tournament_core.dart';

List<Entrant> field(int n) => [
      const Entrant(Entrant.meId, 'Ich', 1000),
      for (var i = 1; i < n; i++) Entrant('p$i', 'Spieler $i', 800 + i * 40),
    ];

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    CareerService.instance = CareerService(MemoryStore(), seed: 42);
  });

  group('Turnier-Kern', () {
    test('Schweizer System: jede Runde alle gepaart, keine Wiederholung', () {
      final t = Tournament.create(
          id: 't', name: 'T', format: TournamentFormat.swiss, entrants: field(8), rounds: 3, seed: 1);
      final rnd = Random(3);
      while (!t.isFinished) {
        expect(t.myPairing, isNotNull);
        t.recordMyResult([0.0, 0.5, 1.0][rnd.nextInt(3)]);
      }
      expect(t.rounds.length, 3);
      for (final e in t.entrants) {
        final opps = [
          for (final r in t.rounds)
            for (final p in r)
              if (p.involves(e.id)) p.opponentOf(e.id)
        ];
        expect(opps.length, 3, reason: e.id);
        expect(opps.toSet().length, 3, reason: e.id);
      }
      final total = t.standings().fold(0.0, (a, s) => a + s.points);
      expect(total, 12); // 4 Partien × 3 Runden
    });

    test('Schweizer System mit ungerader Zahl: Freilos', () {
      final t = Tournament.create(
          id: 't', name: 'T', format: TournamentFormat.swiss, entrants: field(7), rounds: 3, seed: 2);
      while (!t.isFinished) {
        if (t.myPairing == null) break;
        t.recordMyResult(1);
      }
      expect(t.isFinished, isTrue);
      final byes = t.rounds.expand((r) => r).where((p) => p.isBye).map((p) => p.white).toList();
      expect(byes.length, 3);
      expect(byes.toSet().length, 3);
    });

    test('Rundenturnier: jeder gegen jeden genau einmal', () {
      final t = Tournament.create(
          id: 't', name: 'T', format: TournamentFormat.roundRobin, entrants: field(6), rounds: 0, seed: 3);
      expect(t.totalRounds, 5);
      while (!t.isFinished) {
        t.recordMyResult(0.5);
      }
      final pairs = <String>{};
      for (final p in t.rounds.expand((r) => r)) {
        final key = ([p.white, p.black!]..sort()).join('-');
        expect(pairs.add(key), isTrue, reason: key);
      }
      expect(pairs.length, 15);
    });

    test('Arena: Serienbonus und Speichern', () {
      final t = Tournament.create(
          id: 'a', name: 'A', format: TournamentFormat.arena, entrants: field(6), rounds: 4, seed: 4);
      t.recordMyResult(1);
      t.recordMyResult(1);
      t.recordMyResult(1);
      expect(t.pointsOf(Entrant.meId), 2 + 2 + 4);
      expect(t.streakOf(Entrant.meId), 3);
      final copy = Tournament.fromJson(
          (jsonDecode(jsonEncode(t.toJson())) as Map).cast<String, Object?>());
      expect(copy.pointsOf(Entrant.meId), 8);
      copy.recordMyResult(0);
      expect(copy.isFinished, isTrue);
      expect(copy.pointsOf(Entrant.meId), 8);
    });

    test('Aufgeben zählt den Rest als verloren', () {
      final t = Tournament.create(
          id: 't', name: 'T', format: TournamentFormat.swiss, entrants: field(8), rounds: 4, seed: 5);
      t.recordMyResult(1);
      t.forfeitRest();
      expect(t.isFinished, isTrue);
      expect(t.pointsOf(Entrant.meId), 1);
    });

    test('Stufe passend zur Wertung', () {
      expect(levelForRating(600), 1);
      expect(levelForRating(1300), 4);
      expect(levelForRating(2700), 9);
    });
  });

  group('Karriere', () {
    test('Start, Turnier, Preisgeld, Woche', () async {
      final c = CareerService.instance;
      await c.create(name: 'Mia', country: 'DE', style: CareerStyle.attacker);
      expect(c.rating, CareerService.startRating);
      expect(c.title.label, 'Amateur');
      expect(c.rivalId, isNotNull);
      expect(c.entryBlocker(eventById('national_champ')!), contains('1450'));
      final club = eventById('club_open')!;
      expect(await c.enter(club), isNull);
      expect(c.active, isNotNull);
      expect(c.entryBlocker(eventById('club_league')!), isNotNull);
      expect(c.nextOpponent, isNotNull);
      while (c.active != null) {
        await c.recordGame(1);
      }
      expect(c.results.single.place, 1);
      expect(c.money, 200 + (200 * (1 + 50 / 200)).round());
      expect(c.rating, greaterThan(CareerService.startRating));
      expect(c.week, 2);
      expect(c.playedThisSeason(club), isTrue);
      expect(c.news.first.text, isNotEmpty);
      expect(c.title.label, 'Amateur');

      final again = CareerService(MemoryStore());
      expect(again.started, isFalse);
    });

    test('Speichern und Laden', () async {
      final store = MemoryStore();
      final c = CareerService(store, seed: 7);
      await c.create(name: 'Mia', country: 'AT', style: CareerStyle.positional);
      await c.enter(eventById('club_open')!);
      await c.recordGame(0.5);
      final l = CareerService(store);
      await l.load();
      expect(l.name, 'Mia');
      expect(l.country, 'AT');
      expect(l.active!.currentRound, c.active!.currentRound);
      expect(l.rating, c.rating);
      expect(l.headToHead.values.single, [0, 1, 0]);
      await l.withdraw();
      expect(l.active, isNull);
      expect(l.results.single.points, 0.5);
    });

    test('Wochenaktionen, Saisonende, Titel, Sponsoren', () async {
      final c = CareerService.instance;
      await c.create(name: 'Mia', country: 'DE', style: CareerStyle.allrounder);
      await c.doWeekAction(WeekAction.training);
      expect(c.form, 65);
      expect(c.energy, 90);
      expect(await c.doWeekAction(WeekAction.coach), isNull);
      expect(c.money, 50);
      expect(await c.doWeekAction(WeekAction.coach), 'Nicht genug Taler.');
      for (var i = 0; i < 7; i++) {
        await c.doWeekAction(WeekAction.rest);
      }
      expect(c.season, 1);
      await c.doWeekAction(WeekAction.media);
      expect(c.season, 2);
      expect(c.week, 1);
      expect(c.news.any((n) => n.de.startsWith('Saison 1 beendet')), isTrue);

      // Titel nach Wertung
      c.rating = 1290;
      c.money = 1000;
      expect(await c.enter(eventById('regional_open')!), isNull);
      while (c.active != null) {
        await c.recordGame(1);
      }
      expect(c.peakRating, greaterThanOrEqualTo(1300));
      expect(c.title.short, 'CR-R');
      expect(c.news.any((n) => n.de.contains('kein offizieller FIDE-Titel')), isTrue);

      c.fame = 25;
      expect(await c.signSponsor(sponsorById('sport')!), isNull);
      expect(await c.signSponsor(sponsorById('cafe')!), isNull);
      expect(await c.signSponsor(sponsorById('tea')!), 'Noch zu wenig Ruhm.');
      c.fame = 50;
      expect(await c.signSponsor(sponsorById('tea')!), contains('Höchstens'));
    });

    test('Weltrangliste enthält dich und alle 40 Gegner', () async {
      final c = CareerService.instance;
      await c.create(name: 'Mia', country: 'DE', style: CareerStyle.allrounder);
      final r = c.ranking();
      expect(r.length, 41);
      expect(r.where((e) => e.isMe).length, 1);
      expect(c.worldRank, greaterThan(30));
    });
  });

  group('Karriere-Oberfläche', () {
    Widget app(Widget child) => MaterialApp(theme: AppTheme.current, home: child);

    testWidgets('Karriere erstellen, Turnier starten, aufgeben', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 3000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const CareerPage()));
      await t.tap(find.byKey(const Key('career_start')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('career_name')), 'Mia');
      await t.tap(find.byKey(const Key('style_attacker')));
      await t.tap(find.byKey(const Key('career_create')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('career_status')), findsOneWidget);
      expect(find.text('Mia'), findsOneWidget);
      expect(find.text('800'), findsWidgets);

      await t.tap(find.byKey(const Key('event_club_open')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('next_opponent')), findsOneWidget);
      expect(find.byKey(const Key('standings')), findsOneWidget);
      await t.tap(find.byKey(const Key('withdraw')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('withdraw_ok')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('tournament_done')), findsOneWidget);
      await t.tap(find.byKey(const Key('tournament_done')));
      await t.pumpAndSettle();
      expect(find.textContaining('Gespielt: Platz'), findsOneWidget);
    });

    testWidgets('Turnierpartie: Gegnername, kein Zurücknehmen', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 1400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(GamePage(
        computerLevel: EngineLevel.all[0],
        event: GameEvent(title: 'Stadtmeisterschaft', opponent: 'Paul Brenner', onFinished: (_, _) {}),
      )));
      await t.pump();
      // Spielanfang (Tor mit den Namen) antippen = überspringen.
      expect(find.byType(GameIntro), findsOneWidget);
      await t.tap(find.byType(GameIntro), warnIfMissed: false);
      await t.pump();
      expect(find.text('Stadtmeisterschaft'), findsOneWidget);
      expect(find.text('Paul Brenner'), findsOneWidget);
      expect(find.byKey(const Key('undo_button')), findsNothing);
      expect(find.byKey(const Key('new_game_button')), findsNothing);
      await t.pumpWidget(const SizedBox());
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 20));
      }
    });
  });
}
