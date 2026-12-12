import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/academy/academy_service.dart';
import 'package:chessverse/features/achievements/achievements.dart';
import 'package:chessverse/features/achievements/achievements_page.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/career/career_service.dart';
import 'package:chessverse/features/competition/competition_page.dart';
import 'package:chessverse/features/competition/competition_service.dart';
import 'package:chessverse/features/library/library_service.dart';
import 'package:chessverse/features/online/online_models.dart';
import 'package:chessverse/features/online/online_page.dart';
import 'package:chessverse/features/puzzles/puzzle_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:chessverse/features/tournament/tournament_core.dart';

Future<void> winGame(String id, {DateTime? at}) => AppData.instance.recordFinished(
      id: id,
      settings: const GameSettings(mode: GameMode.computer, computerLevel: 5, humanColor: PieceColor.black),
      startFen: ChessPosition.initialFen,
      moves: const ['f2f3', 'e7e5', 'g2g4', 'd8h4'],
      pgn: '',
      result: '0-1',
      reason: 'checkmate',
      startedAt: at ?? DateTime(2026, 12, 11),
      endedAt: at,
    );

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    PuzzleService.instance = PuzzleService(MemoryStore(), puzzles: const [], random: Random(1));
    AcademyService.instance = AcademyService(MemoryStore());
    CareerService.instance = CareerService(MemoryStore(), seed: 1);
    LibraryService.instance = LibraryService(MemoryStore());
    CompetitionService.instance = CompetitionService(MemoryStore(), random: Random(9));
    ClanDraftService.instance = ClanDraftService(MemoryStore());
  });

  group('Wettkampfzentrum', () {
    test('Schweizer Turnier bis zum Ende, Bestenliste, Speichern', () async {
      final store = MemoryStore();
      final s = CompetitionService(store, random: Random(3));
      final t = await s.start(
          format: TournamentFormat.swiss, players: 8, rounds: 3, strength: FieldStrength.easier, myRating: 1200);
      expect(t.entrants.length, 8);
      expect(t.entrants.where((e) => !e.isMe).every((e) => (e.rating - 950).abs() < 600), isTrue);
      while (s.active != null) {
        await s.recordGame(1);
      }
      expect(s.results.single.place, 1);
      expect(s.results.single.points, 3);
      final l = CompetitionService(store);
      await l.load();
      expect(l.results.single.place, 1);
      expect(l.leaderboard().first.place, 1);
    });

    test('Arena: beste Serie wird gemerkt', () async {
      final s = CompetitionService.instance;
      await s.start(format: TournamentFormat.arena, players: 6, rounds: 5, strength: FieldStrength.equal);
      for (final r in [1.0, 1.0, 1.0, 0.0, 1.0]) {
        await s.recordGame(r);
      }
      expect(s.active, isNull);
      expect(s.bestArenaStreak, 3);
      expect(s.results.single.points, 2 + 2 + 4 + 0 + 2);
    });

    test('Rundenturnier und Aufgeben', () async {
      final s = CompetitionService.instance;
      final t = await s.start(format: TournamentFormat.roundRobin, players: 6, rounds: 0,
          strength: FieldStrength.harder);
      expect(t.totalRounds, 5);
      await s.recordGame(0.5);
      await s.withdraw();
      expect(s.results.single.points, 0.5);
    });
  });

  group('Erfolge und Tagesziele', () {
    test('Ohne Daten nichts erreicht, nach einem Sieg die ersten Abzeichen', () async {
      expect(computeBadges().where((b) => b.earned), isEmpty);
      await winGame('g1');
      final earned = {for (final b in computeBadges()) if (b.earned) b.id};
      expect(earned, containsAll(['first_game', 'first_win', 'level_5']));
      expect(earned.contains('level_9'), isFalse);
      final ids = computeBadges().map((b) => b.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('Tagesziele und Serie aus echten Daten', () async {
      final day = DateTime(2026, 12, 11, 12);
      expect(dailyGoals(day).where((g) => g.done), isEmpty);
      await winGame('g1', at: day);
      PuzzleService.instance.stats.days[PuzzleService.dateKey(day)] = 3;
      AcademyService.instance.lessonDates['x'] = PuzzleService.dateKey(day);
      expect(dailyGoals(day).every((g) => g.done), isTrue);
      expect(dailyGoalStreak(day), 1);
      final before = day.subtract(const Duration(days: 1));
      await winGame('g0', at: before);
      PuzzleService.instance.stats.days[PuzzleService.dateKey(before)] = 5;
      PuzzleService.instance.stats.daily[PuzzleService.dateKey(before)] = true;
      expect(dailyGoalStreak(day), 2);
      // Heute noch offen: Serie bis gestern zählt weiter.
      expect(dailyGoalStreak(day.add(const Duration(days: 1))), 2);
    });
  });

  group('Online-Vorbereitung', () {
    test('Clan-Entwurf prüfen und speichern', () async {
      final store = MemoryStore();
      final c = ClanDraftService(store);
      expect(await c.saveDraft(name: 'Ro', tag: 'RO'), contains('3 Zeichen'));
      expect(await c.saveDraft(name: 'Rochade Riders', tag: 'r!'), contains('Kürzel'));
      expect(await c.saveDraft(name: 'Rochade Riders', tag: 'roch', motto: 'Erst rochieren!'), isNull);
      final l = ClanDraftService(store);
      await l.load();
      expect(l.draft!.tag, 'ROCH');
      expect(l.draft!.members.single.role, ClanRole.leader);
      const b = OfflineBackend();
      expect(b.available, isFalse);
      expect(await b.globalRanking(), isEmpty);
      expect(() => b.createClan(l.draft!), throwsA(isA<OnlineUnavailable>()));
    });
  });

  group('Oberfläche', () {
    Widget app(Widget child) => MaterialApp(theme: AppTheme.current, home: child);

    testWidgets('Turnier anlegen und Tabelle sehen', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 2400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const CompetitionPage()));
      expect(find.byKey(const Key('daily_goals')), findsOneWidget);
      await t.tap(find.byKey(const Key('comp_new')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('format_arena')));
      await t.pump();
      await t.tap(find.byKey(const Key('comp_start')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('comp_next')), findsOneWidget);
      expect(find.byKey(const Key('standings')), findsOneWidget);
      expect(CompetitionService.instance.active!.format, TournamentFormat.arena);
      await t.tap(find.byKey(const Key('comp_withdraw')));
      await t.pumpAndSettle();
      // Erst nachfragen …
      expect(find.text('Turnier beenden?'), findsOneWidget);
      await t.tap(find.byKey(const Key('comp_withdraw_ok')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('comp_done')), findsOneWidget);
    });

    testWidgets('Erfolge-Seite zeigt alle Abzeichen', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 5000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.runAsync(() => winGame('g1'));
      await t.pumpWidget(app(const AchievementsPage()));
      expect(find.byKey(const Key('earned_first_win')), findsOneWidget);
      expect(find.byKey(const Key('badge_level_9')), findsOneWidget);
      expect(find.byKey(const Key('earned_level_9')), findsNothing);
    });

    testWidgets('Online-Vorschau und Clan-Entwurf', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 2400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const OnlinePreviewPage()));
      expect(find.text('Bald online'), findsNWidgets(5));
      await t.tap(find.byKey(const Key('open_clan_draft')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('clan_name')), 'Rochade Riders');
      await t.enterText(find.byKey(const Key('clan_tag')), 'x');
      await t.tap(find.byKey(const Key('clan_save')));
      await t.pump();
      expect(find.byKey(const Key('clan_error')), findsOneWidget);
      await t.enterText(find.byKey(const Key('clan_tag')), 'ROCH');
      await t.tap(find.byKey(const Key('clan_save')));
      await t.pump();
      expect(find.byKey(const Key('clan_preview')), findsOneWidget);
      expect(find.text('[ROCH] Rochade Riders'), findsOneWidget);
    });
  });
}
