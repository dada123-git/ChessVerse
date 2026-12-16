import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/puzzles/puzzle.dart';
import 'package:chessverse/features/puzzles/puzzle_hub_page.dart';
import 'package:chessverse/features/puzzles/puzzle_page.dart';
import 'package:chessverse/features/puzzles/puzzle_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

/// Matt in 1 auf der Grundreihe (Ta8#).
const backRank = Puzzle(
  id: 't-mate1',
  fen: '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1',
  moves: ['a1a8'],
  rating: 800,
  themes: [PuzzleTheme.mate1],
);

/// Ablauf mit Gegenzug (nur zum Testen der Mechanik).
const threeMoves = Puzzle(
  id: 't-flow',
  fen: ChessPosition.initialFen,
  last: null,
  moves: ['e2e4', 'e7e5', 'g1f3'],
  rating: 1200,
  themes: [PuzzleTheme.material],
);

/// Schwarz am Zug: Matt in 1 (Dh4# nach f3/g4).
const foolsMate = Puzzle(
  id: 't-black',
  fen: 'rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq g3 0 2',
  last: 'g2g4',
  moves: ['d8h4'],
  rating: 700,
  themes: [PuzzleTheme.mate1],
);

List<Puzzle> pool() => [
      backRank,
      threeMoves,
      foolsMate,
      for (var i = 0; i < 20; i++)
        Puzzle(
          id: 'x$i',
          fen: backRank.fen,
          moves: backRank.moves,
          rating: 600 + i * 100,
          themes: const [PuzzleTheme.hanging],
        ),
    ];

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
        PuzzleService(MemoryStore(), puzzles: pool(), random: Random(1));
  });

  group('PuzzleRun', () {
    ChessMove mv(PuzzleRun r, String uci) =>
        r.position.legalMoves.firstWhere((m) => m.uci == uci);

    test('Richtiger Zug löst Matt in 1', () {
      final r = PuzzleRun(backRank);
      expect(r.tryMove(mv(r, 'a1a8')), PuzzleStep.solved);
      expect(r.solved, isTrue);
      expect(r.failed, isFalse);
      expect(r.position.isCheckmate, isTrue);
    });

    test('Falscher Zug wird nicht ausgeführt und zählt als Fehler', () {
      final r = PuzzleRun(backRank);
      expect(r.tryMove(mv(r, 'a1a7')), PuzzleStep.wrong);
      expect(r.failed, isTrue);
      expect(r.position.toFen(), backRank.fen);
      expect(r.tryMove(mv(r, 'a1a8')), PuzzleStep.solved);
    });

    test('Gegenzug wird gespielt, dann ist der Spieler wieder dran', () {
      final r = PuzzleRun(threeMoves);
      expect(r.tryMove(mv(r, 'e2e4')), PuzzleStep.correct);
      expect(r.opponentToMove, isTrue);
      expect(r.expected, isNull);
      r.playOpponent();
      expect(r.lastMove!.uci, 'e7e5');
      expect(r.expected!.uci, 'g1f3');
      expect(r.tryMove(mv(r, 'g1f3')), PuzzleStep.solved);
      expect(r.moveCount, 3);
    });

    test('Lösung zeigen spielt alle Züge und gilt als nicht gelöst', () {
      final r = PuzzleRun(threeMoves);
      var steps = 0;
      while (r.showNext()) {
        steps++;
      }
      expect(steps, 2);
      expect(r.solved, isTrue);
      expect(r.failed, isTrue);
      expect(r.moveCount, 3);
    });

    test('Beim letzten Zug zählt jedes Matt', () {
      // Zwei Türme: Ta8# und Tb8# sind beide matt.
      const p = Puzzle(
        id: 'two',
        fen: '6k1/5ppp/8/8/8/8/8/RR4K1 w - - 0 1',
        moves: ['a1a8'],
        rating: 800,
        themes: [PuzzleTheme.mate1],
      );
      final r = PuzzleRun(p);
      expect(r.tryMove(mv(r, 'b1b8')), PuzzleStep.solved);
    });
  });

  group('PuzzleService', () {
    test('Wertung steigt beim Lösen, nur der erste Versuch zählt', () async {
      final s = PuzzleService(MemoryStore(), puzzles: pool());
      final d = await s.record(backRank, success: true);
      expect(d, greaterThan(0));
      expect(s.stats.rating, PuzzleService.startRating + d);
      final again = await s.record(backRank, success: false);
      expect(again, 0);
      expect(s.stats.rating, PuzzleService.startRating + d);
      expect(s.stats.solved, 1);
      expect(s.stats.failed, 1);
      expect(s.stats.streak, 0);
      expect(s.stats.bestStreak, 1);
    });

    test('Fortschritt wird gespeichert und wieder geladen', () async {
      final store = MemoryStore();
      final s = PuzzleService(store, puzzles: pool());
      await s.record(threeMoves, success: false, daily: true,
          now: DateTime(2026, 12, 11));
      await s.recordRush(7);
      final t = PuzzleService(store, puzzles: pool());
      await t.load();
      expect(t.stats.failed, 1);
      expect(t.stats.rushBest, 7);
      expect(t.stats.attempted, contains('t-flow'));
      expect(t.stats.daily['2026-12-11'], isFalse);
      expect(t.stats.byTheme['material'], [0, 1]);
    });

    test('Nächstes Rätsel liegt nahe an der Wertung und ist neu', () async {
      final s =
          PuzzleService(MemoryStore(), puzzles: pool(), random: Random(3));
      for (var i = 0; i < 10; i++) {
        final p = s.next(filter: PuzzleFilter.tactics)!;
        expect(p.theme.isMate, isFalse);
        expect((p.rating - s.stats.rating).abs(), lessThanOrEqualTo(600));
        expect(s.stats.attempted, isNot(contains(p.id)));
        await s.record(p, success: true);
      }
      expect(s.next(filter: PuzzleFilter.mate1), isNotNull);
      expect(s.next(target: 2000)!.rating, greaterThanOrEqualTo(1700));
    });

    test('Tagesrätsel ist pro Tag fest, Serie zählt Tage', () async {
      final s = PuzzleService(MemoryStore(), puzzles: pool());
      final day1 = DateTime(2026, 12, 10);
      final day2 = DateTime(2026, 12, 11);
      expect(s.daily(day1)!.id, s.daily(day1)!.id);
      expect(s.dailyStreak(day2), 0);
      await s.record(s.daily(day1)!, success: true, daily: true, now: day1);
      expect(s.dailyStreak(day2), 1); // heute noch offen, gestern gelöst
      await s.record(s.daily(day2)!, success: true, daily: true, now: day2);
      expect(s.dailyStreak(day2), 2);
      expect(s.dailyResult(day2), isTrue);
    });

    test('Rekord der Zeit-Challenge', () async {
      final s = PuzzleService(MemoryStore(), puzzles: pool());
      expect(await s.recordRush(5), isTrue);
      expect(await s.recordRush(3), isFalse);
      expect(s.stats.rushBest, 5);
      expect(s.stats.rushRuns, 2);
    });
  });

  group('Mitgelieferte Rätsel', () {
    final file = File('assets/puzzles/puzzles.json');
    final list = [
      for (final e in jsonDecode(file.readAsStringSync()) as List)
        Puzzle.fromJson((e as Map).cast<String, Object?>()),
    ];

    test('Genug Rätsel jeder Art', () {
      expect(list.length, greaterThanOrEqualTo(80));
      expect(list.map((p) => p.id).toSet().length, list.length);
      expect(list.where((p) => p.theme.isMate), isNotEmpty);
      expect(list.where((p) => !p.theme.isMate), isNotEmpty);
    });

    test('Alle Lösungen sind legal, Mattaufgaben enden im Matt', () {
      for (final p in list) {
        expect(p.moves.length.isOdd, isTrue, reason: p.id);
        var pos = p.start;
        for (final uci in p.moves) {
          final m = pos.legalMoves.where((m) => m.uci == uci).firstOrNull;
          expect(m, isNotNull, reason: '${p.id}: $uci');
          pos = pos.after(m!);
        }
        if (p.theme.isMate) {
          expect(pos.isCheckmate, isTrue, reason: p.id);
          final n = int.parse(p.theme.name.substring(4));
          expect(p.playerMoves, n, reason: p.id);
        }
      }
    });
  });

  group('Oberfläche', () {
    Widget app(Widget child) => MaterialApp(
          theme: AppTheme.current,
          home: child,
        );

    Future<void> move(WidgetTester t, String from, String to) async {
      await t.tap(find.byKey(Key('square_$from')));
      await t.pump();
      await t.tap(find.byKey(Key('square_$to')));
      await t.pump();
    }

    testWidgets('Rätsel lösen: falsch, dann richtig, Wertung sinkt einmal',
        (t) async {
      await t.binding.setSurfaceSize(const Size(800, 1300));
      addTearDown(() => t.binding.setSurfaceSize(null));
      PuzzleService.instance = PuzzleService(MemoryStore(),
          puzzles: [backRank], random: Random(1));
      await t.pumpWidget(app(const PuzzlePage(
        mode: PuzzleMode.training,
        replyDelay: Duration(milliseconds: 10),
      )));
      await t.pump();
      expect(find.text('Du spielst Weiß'), findsOneWidget);

      await move(t, 'a1', 'a7');
      expect(
        t.widget<Text>(find.byKey(const Key('puzzle_message'))).data,
        contains('nicht der beste Zug'),
      );
      expect(PuzzleService.instance.stats.failed, 1);
      final ratingAfterFail = PuzzleService.instance.stats.rating;
      expect(ratingAfterFail, lessThan(PuzzleService.startRating));

      await move(t, 'a1', 'a8');
      await t.pump(const Duration(milliseconds: 600));
      expect(
        t.widget<Text>(find.byKey(const Key('puzzle_message'))).data,
        contains('Gelöst – mit Hilfe'),
      );
      expect(PuzzleService.instance.stats.rating, ratingAfterFail);
      expect(find.byKey(const Key('puzzle_next')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('Gegenzug kommt automatisch, Schwarz spielt von unten',
        (t) async {
      await t.binding.setSurfaceSize(const Size(800, 1300));
      addTearDown(() => t.binding.setSurfaceSize(null));
      PuzzleService.instance = PuzzleService(MemoryStore(),
          puzzles: [threeMoves], random: Random(1));
      await t.pumpWidget(app(const PuzzlePage(
        mode: PuzzleMode.training,
        replyDelay: Duration(milliseconds: 50),
      )));
      await t.pump();
      await move(t, 'e2', 'e4');
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(milliseconds: 600));
      await move(t, 'g1', 'f3');
      await t.pump(const Duration(milliseconds: 600));
      expect(PuzzleService.instance.stats.solved, 1);
      expect(PuzzleService.instance.stats.rating,
          greaterThan(PuzzleService.startRating));
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('Tipp markiert die Figur, Lösung spielt sie vor', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 1300));
      addTearDown(() => t.binding.setSurfaceSize(null));
      PuzzleService.instance = PuzzleService(MemoryStore(),
          puzzles: [foolsMate], random: Random(1));
      await t.pumpWidget(app(const PuzzlePage(
        mode: PuzzleMode.training,
        replyDelay: Duration(milliseconds: 10),
      )));
      await t.pump();
      expect(find.text('Du spielst Schwarz'), findsOneWidget);
      await t.tap(find.byKey(const Key('puzzle_hint')));
      await t.pump();
      expect(
        t.widget<Text>(find.byKey(const Key('puzzle_message'))).data,
        contains('markierten Figur'),
      );
      await t.tap(find.byKey(const Key('puzzle_solution')));
      await t.pump(const Duration(milliseconds: 600));
      expect(PuzzleService.instance.stats.failed, 1);
      expect(find.byKey(const Key('puzzle_next')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('Zeit-Challenge endet nach Ablauf der Zeit', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 1300));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const PuzzlePage(
        mode: PuzzleMode.rush,
        rushSeconds: 2,
        replyDelay: Duration(milliseconds: 10),
      )));
      await t.pump();
      expect(find.byKey(const Key('rush_time')), findsOneWidget);
      // Ein Rätsel lösen (im Pool ist jedes Rätsel außer dem Ablauf-Test
      // ein Grundreihen-Matt oder das Narrenmatt).
      await t.pump(const Duration(seconds: 3));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('rush_result')), findsOneWidget);
      expect(PuzzleService.instance.stats.rushRuns, 1);
      await t.tap(find.text('Fertig'));
      await t.pumpAndSettle();
    });

    testWidgets('Übersicht zeigt Wertung und alle Bereiche', (t) async {
      await t.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const PuzzleHubPage()));
      await t.pump();
      expect(find.byKey(const Key('pstat_rating')), findsOneWidget);
      for (final k in [
        'hub_daily', 'hub_training', 'hub_mate1', 'hub_mate2', 'hub_mate3',
        'hub_rush', 'hub_own',
      ]) {
        expect(find.byKey(Key(k)), findsOneWidget, reason: k);
      }
      await t.tap(find.byKey(const Key('hub_mate1')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('puzzle_board')), findsOneWidget);
    });
  });

  test('Tagesrätsel passt zur Elo, jedes Matt zählt', () {
    final all = [
      Puzzle(id: 'a', fen: '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1', moves: const ['a1a8'], rating: 700, themes: const [PuzzleTheme.mate1]),
      for (var i = 0; i < 6; i++)
        Puzzle(id: 's$i', fen: '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1', moves: const ['a1a8'], rating: 650 + i, themes: const [PuzzleTheme.mate1]),
      for (var i = 0; i < 6; i++)
        Puzzle(id: 'c$i', fen: '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1', moves: const ['a1a7', 'g8f8', 'a7a8'], rating: 1100 + i, themes: const [PuzzleTheme.material]),
      for (var i = 0; i < 6; i++)
        Puzzle(id: 'm$i', fen: '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1', moves: const ['a1a7', 'g8f8', 'a7a8', 'f8e7', 'a8e8'], rating: 1900 + i, themes: const [PuzzleTheme.material]),
    ];
    final s = PuzzleService(MemoryStore(), puzzles: all);
    final day = DateTime(2026, 12, 16);
    expect(s.daily(day, 600)!.moves, hasLength(1));
    expect(s.daily(day, 1200)!.moves, hasLength(3));
    expect(s.daily(day, 2000)!.rating, greaterThanOrEqualTo(1600));
    expect(PuzzleService.tierFor(600), DailyTier.simple);
    // Anderes Matt als vorgesehen wird angenommen.
    final run = PuzzleRun(all[13]);
    final p = run.position;
    final mate = p.legalMoves.firstWhere((m) => m.uci == 'a1a8');
    expect(run.tryMove(mate), PuzzleStep.solved);
  });
}
