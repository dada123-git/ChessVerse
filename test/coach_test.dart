import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/academy/academy_service.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/analysis/game_analysis.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/coach/chess_dna.dart';
import 'package:chessverse/features/coach/coach_page.dart';
import 'package:chessverse/features/coach/coach_service.dart';
import 'package:chessverse/features/coach/dna_page.dart';
import 'package:chessverse/features/coach/practice_page.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/puzzles/puzzle.dart';
import 'package:chessverse/features/puzzles/puzzle_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';

const _mate1 = Puzzle(
  id: 'm1',
  fen: '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1',
  moves: ['a1a8'],
  rating: 800,
  themes: [PuzzleTheme.mate1],
);

/// Weiß (Mensch) verliert durch das Narrenmatt gegen Stufe 3.
Future<void> foolsMateLost(String id) async {
  const moves = ['f2f3', 'e7e5', 'g2g4', 'd8h4'];
  final r = await AppData.instance.recordFinished(
    id: id,
    settings: const GameSettings(
      mode: GameMode.computer,
      computerLevel: 3,
      humanColor: PieceColor.white,
    ),
    startFen: ChessPosition.initialFen,
    moves: moves,
    pgn: '',
    result: '0-1',
    reason: 'checkmate',
    startedAt: DateTime(2026, 12, 11),
  );
  AnalysisService.instance.request(
      r.id, replayGame(r.startFen, r.moves), msPerPosition: 60);
  await AnalysisService.instance.idle();
}

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance =
        AnalysisService(MemoryStore(), autoAnalyze: false);
    PuzzleService.instance =
        PuzzleService(MemoryStore(), puzzles: [_mate1], random: Random(1));
    AcademyService.instance = AcademyService(MemoryStore());
    CoachService.instance = CoachService(MemoryStore());
  });

  group('Chess DNA', () {
    test('Ohne Partien: Entdecker, keine Werte', () {
      final d = computeDna();
      expect(d.hasData, isFalse);
      expect(d.style, PlayStyle.newcomer);
    });

    test('Analysierte Partie liefert Werte und Fehlerarten', () async {
      await foolsMateLost('g1');
      final d = computeDna();
      expect(d.games, 1);
      expect(d.moves, 2);
      expect(d.traits[Trait.accuracy], isNotNull);
      expect(d.traits[Trait.accuracy], inInclusiveRange(0, 100));
      expect(d.mistakes.keys, contains(MistakeKind.allowsMate));
    });
  });

  group('Trainer', () {
    test('Second Chance findet den Patzer g4', () async {
      await foolsMateLost('g1');
      final c = CoachService.instance.secondChances();
      expect(c, hasLength(1));
      expect(c.first.played, 'g4');
      expect(c.first.ply, 2);
      expect(c.first.position.sideToMove, PieceColor.white);
    });

    test('Tagesplan: Aufgaben und Erledigt-Status aus echten Daten', () async {
      final day = DateTime(2026, 12, 11, 12);
      var plan = CoachService.instance.dayPlan(now: day);
      final kinds = plan.map((p) => p.kind).toList();
      expect(kinds, containsAll([PlanKind.dailyPuzzle, PlanKind.puzzles,
          PlanKind.lesson, PlanKind.game]));
      expect(plan.every((p) => !p.done), isTrue);
      expect(plan.firstWhere((p) => p.kind == PlanKind.lesson).lesson!.id,
          'a1-board');

      await PuzzleService.instance.record(_mate1,
          success: true, daily: true, now: day);
      await AcademyService.instance
          .completeLesson('a1-board', 2, 2, {}, now: day);
      plan = CoachService.instance.dayPlan(now: day);
      expect(plan.firstWhere((p) => p.kind == PlanKind.dailyPuzzle).done, isTrue);
      expect(plan.firstWhere((p) => p.kind == PlanKind.lesson).lesson!.id,
          isNot('a1-board'));

      final week = CoachService.instance.weekGoals(now: day);
      expect(week[1].value, 1); // ein Rätsel gelöst
      expect(week[3].value, 1); // ein Tagesrätsel
    });

    test('Passende Stufe liegt etwas über der Spielstärke', () {
      expect(CoachService.suggestedLevel(), 4); // 1200 + 100 → 1300, am nächsten Stufe 4 (1200)
    });

    test('Trainer und Ziel werden gespeichert', () async {
      final store = MemoryStore();
      final c = CoachService(store);
      await c.setPersona(Persona.vera);
      await c.setGoal(CoachGoal.puzzles100);
      final d = CoachService(store);
      await d.load();
      expect(d.persona, Persona.vera);
      expect(d.goal, CoachGoal.puzzles100);
      for (final p in Persona.values) {
        expect(p.greeting(0, 4), isNotEmpty);
        expect(p.tipFor(MistakeKind.hangsPiece), contains('Figuren'));
      }
    });
  });

  group('Oberfläche', () {
    Widget app(Widget child) =>
        MaterialApp(theme: AppTheme.current, home: child);

    testWidgets('Trainer-Seite zeigt Plan, Woche und Ziel', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 2400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const CoachPage()));
      await t.pump();
      expect(find.byKey(const Key('plan_dailyPuzzle')), findsOneWidget);
      expect(find.byKey(const Key('plan_game')), findsOneWidget);
      expect(find.byKey(const Key('week_goals')), findsOneWidget);
      await t.tap(find.byKey(const Key('persona_bruno')));
      await t.pump();
      expect(CoachService.instance.persona, Persona.bruno);
      await t.tap(find.byKey(const Key('open_dna')));
      await t.pumpAndSettle();
      expect(find.byType(DnaPage), findsOneWidget);
      expect(find.text('Entdecker'), findsOneWidget);
    });

    testWidgets('What If: Zug, Bewertung, Zurück', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 1400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(PracticePage(
        start: ChessPosition.initial(),
        title: 'What If?',
        evalMs: 50,
      )));
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.pump();
      expect(find.textContaining('Bewertung: '), findsOneWidget);
      await t.tap(find.byKey(const Key('square_e2')));
      await t.pump();
      await t.tap(find.byKey(const Key('square_e4')));
      await t.pump();
      expect(find.byKey(const Key('practice_undo')), findsOneWidget);
      await t.tap(find.byKey(const Key('practice_undo')));
      await t.pump();
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.pumpWidget(const SizedBox());
      for (var i = 0; i < 50; i++) {
        await t.pump(const Duration(milliseconds: 20));
      }
    });

    testWidgets('Second Chance: Computer antwortet', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 1400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.runAsync(() => foolsMateLost('g1'));
      final c = CoachService.instance.secondChances().first;
      await t.pumpWidget(app(PracticePage(
        start: c.position,
        human: PieceColor.white,
        level: EngineLevel.all[0],
        bestHint: c.best,
        title: 'Second Chance',
        evalMs: 50,
      )));
      await t.pump();
      await t.tap(find.byKey(const Key('square_e2')));
      await t.pump();
      await t.tap(find.byKey(const Key('square_e3')));
      await t.pump();
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      // Nach dem Computerzug ist wieder Weiß am Zug.
      final board = t.widget<PracticePage>(find.byType(PracticePage));
      expect(board.start.sideToMove, PieceColor.white);
      expect(find.byKey(const Key('practice_hint')), findsOneWidget);
      await t.tap(find.byKey(const Key('practice_hint')));
      await t.pump();
      expect(find.byKey(const Key('practice_hint_text')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      for (var i = 0; i < 50; i++) {
        await t.pump(const Duration(milliseconds: 20));
      }
    });
  });
}
