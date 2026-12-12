import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/academy/academy_content.dart';
import 'package:chessverse/features/academy/academy_model.dart';
import 'package:chessverse/features/academy/academy_page.dart';
import 'package:chessverse/features/academy/academy_service.dart';
import 'package:chessverse/features/academy/lesson_page.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/puzzles/puzzle.dart';
import 'package:chessverse/features/puzzles/puzzle_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

Iterable<(String, LessonStep)> allSteps() sync* {
  for (final p in learningPaths) {
    for (final c in p.courses) {
      for (final l in c.lessons) {
        for (final s in l.steps) {
          yield (l.id, s);
        }
      }
      for (final s in c.exam) {
        yield ('${c.id}-exam', s);
      }
    }
  }
  for (final s in placementTest) {
    yield ('placement', s);
  }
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
    PuzzleService.instance = PuzzleService(MemoryStore(), puzzles: []);
    AcademyService.instance = AcademyService(MemoryStore());
  });

  group('Inhalte', () {
    test('Drei Lernpfade, neun Kurse, eindeutige IDs', () {
      expect(learningPaths, hasLength(3));
      final courses = [for (final p in learningPaths) ...p.courses];
      expect(courses, hasLength(9));
      final ids = [
        for (final c in courses) ...[c.id, for (final l in c.lessons) l.id],
      ];
      expect(ids.toSet().length, ids.length);
      for (final c in courses) {
        expect(c.exam.where((s) => s is! InfoStep).length, greaterThanOrEqualTo(4),
            reason: c.id);
      }
      expect(placementTest.where((s) => s is! InfoStep), hasLength(8));
    });

    test('Jede Stellung und jeder Lösungszug ist legal', () {
      for (final (where, s) in allSteps()) {
        switch (s) {
          case InfoStep():
            if (s.fen != null) {
              final p = ChessPosition.fromFen(s.fen!);
              if (s.show != null) {
                expect(p.legalMoves.any((m) => m.uci == s.show), isTrue,
                    reason: '$where: ${s.show}');
              }
            }
          case QuizStep():
            expect(s.correct, inInclusiveRange(0, s.options.length - 1),
                reason: where);
          case TaskStep():
            var p = ChessPosition.fromFen(s.fen);
            for (final tm in s.moves) {
              for (final u in tm.accept) {
                expect(p.legalMoves.any((m) => m.uci == u), isTrue,
                    reason: '$where: $u in ${s.fen}');
              }
              final mates = p.legalMoves.where((m) => p.after(m).isCheckmate);
              if (tm.mate) {
                expect(mates, isNotEmpty, reason: '$where: kein Matt');
              }
              final first = tm.accept.isNotEmpty
                  ? p.legalMoves.firstWhere((m) => m.uci == tm.accept.first)
                  : mates.first;
              p = p.after(first);
              if (tm.reply != null) {
                expect(p.legalMoves.any((m) => m.uci == tm.reply), isTrue,
                    reason: '$where: Antwort ${tm.reply}');
                p = p.after(p.legalMoves.firstWhere((m) => m.uci == tm.reply));
              }
            }
        }
      }
    });

    test('Akzeptierte Matt-Züge setzen wirklich matt', () {
      for (final (where, s) in allSteps()) {
        if (s is! TaskStep) continue;
        final tm = s.moves.last;
        if (!tm.mate || tm.accept.isNotEmpty) continue;
        final run = TaskRun(s);
        var result = TaskResult.correct;
        for (var i = 0; i < s.moves.length && result != TaskResult.done; i++) {
          result = run.tryMove(run.expected!);
          run.playReply();
        }
        expect(result, TaskResult.done, reason: where);
        expect(run.position.isCheckmate, isTrue, reason: where);
      }
    });

    test('Auch auf Englisch vollständig', () {
      AppStrings.current = const StringsEn();
      for (final (where, s) in allSteps()) {
        final texts = switch (s) {
          InfoStep() => [s.title, s.text],
          TaskStep() => [s.prompt, s.success],
          QuizStep() => [s.question, s.explanation, ...s.options],
        };
        for (final t in texts) {
          expect(t.trim(), isNotEmpty, reason: where);
          expect(RegExp('[äöüß]').hasMatch(t), isFalse, reason: '$where: $t');
        }
      }
      AppStrings.current = const StringsDe();
    });
  });

  group('Aufgaben-Ablauf', () {
    test('Gabel mit Gegenzug', () {
      final task = placementTest.whereType<TaskStep>()
          .firstWhere((t) => t.moves.length == 2);
      final run = TaskRun(task);
      ChessMove mv(String u) =>
          run.position.legalMoves.firstWhere((m) => m.uci == u);
      expect(run.tryMove(mv('b5a7')), TaskResult.wrong);
      expect(run.tryMove(mv('b5c7')), TaskResult.correct);
      expect(run.expected, isNull);
      run.playReply();
      expect(run.tryMove(mv('c7a8')), TaskResult.done);
      expect(run.failed, isTrue);
    });
  });

  group('AcademyService', () {
    test('Prüfung: bestanden gibt Zertifikat, durchgefallen nicht', () async {
      final s = AcademyService(MemoryStore());
      final c = learningPaths.first.courses.first;
      expect(await s.finishExam(c, 3, 5, {}), isFalse);
      expect(s.certificates, isEmpty);
      expect(await s.finishExam(c, 4, 5, {}), isTrue);
      expect(s.certificates[c.id]!.percent, 80);
      expect(s.exams[c.id], 80);
    });

    test('Fortschritt wird gespeichert', () async {
      final store = MemoryStore();
      final s = AcademyService(store);
      final c = learningPaths.first.courses.first;
      await s.completeLesson(c.lessons.first.id, 2, 2, {Topic.rules: [2, 2]});
      expect(await s.finishPlacement(5, {Topic.tactics: [1, 3]}), 'improver');
      await s.finishExam(c, 5, 5, {});
      final t = AcademyService(store);
      await t.load();
      expect(t.lessons[c.lessons.first.id], 100);
      expect(t.placementPath, 'improver');
      expect(t.certificates.keys, [c.id]);
      expect(t.topics['tactics'], [1, 3]);
      expect(t.progress(c), 1 / c.lessons.length);
    });

    test('Schwächen aus Akademie und Rätseln', () async {
      final s = AcademyService(MemoryStore());
      await s.completeLesson('x', 0, 0, {Topic.endgame: [1, 4], Topic.rules: [5, 5]});
      final ps = PuzzleService(MemoryStore(), puzzles: []);
      PuzzleService.instance = ps;
      const p = Puzzle(id: 'p', fen: ChessPosition.initialFen, moves: ['e2e4'],
          rating: 1000, themes: [PuzzleTheme.mate2]);
      for (var i = 0; i < 3; i++) {
        await ps.record(p, success: false);
      }
      expect(s.weakTopics(), [Topic.mate, Topic.endgame]);
      expect(s.reviewLessons().map((l) => l.topic).toSet(),
          {Topic.mate, Topic.endgame});
    });

    test('Einstufung: Punkte zu Lernpfad', () {
      expect(pathForPlacement(2), 'beginner');
      expect(pathForPlacement(5), 'improver');
      expect(pathForPlacement(8), 'advanced');
    });
  });

  group('Oberfläche', () {
    Widget app(Widget child) => MaterialApp(theme: AppTheme.current, home: child);

    Future<void> tapKey(WidgetTester t, String k) async {
      final f = find.byKey(Key(k));
      await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await t.pump();
    }

    Future<void> move(WidgetTester t, String from, String to) async {
      await tapKey(t, 'square_$from');
      await tapKey(t, 'square_$to');
    }

    testWidgets('Lektion durchspielen: Info, Aufgabe, Quiz', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 1400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      const lesson = Lesson(id: 'demo', title: 'Demo', summary: '', topic: Topic.rules, steps: [
        InfoStep('Info', 'Text'),
        TaskStep('Setze matt.', '6k1/5ppp/8/8/8/8/8/R5K1 w - - 0 1', [TaskMove.mate()],
            success: 'Matt!', topic: Topic.mate),
        QuizStep('Frage?', ['A', 'B'], 1, explanation: 'Weil.', topic: Topic.rules),
      ]);
      await t.pumpWidget(app(LessonPage(
        title: lesson.title, steps: lesson.steps, mode: StepMode.lesson,
        lessonId: 'demo', replyDelay: const Duration(milliseconds: 10),
      )));
      expect(find.text('Schritt 1 von 3'), findsOneWidget);
      await tapKey(t, 'step_next');
      expect(find.byKey(const Key('step_next')), findsNothing);
      await move(t, 'a1', 'a7');
      expect(find.text('Nicht ganz. Versuch es noch einmal.'), findsOneWidget);
      await move(t, 'a1', 'a8');
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Matt!'), findsOneWidget);
      await tapKey(t, 'step_next');
      await tapKey(t, 'quiz_option_1');
      expect(find.textContaining('Richtig! Weil.'), findsOneWidget);
      await tapKey(t, 'step_next');
      await t.pumpAndSettle();
      expect(find.text('Lektion abgeschlossen'), findsOneWidget);
      expect(find.text('1 von 2 Aufgaben ohne Hilfe gelöst.'), findsOneWidget);
      expect(AcademyService.instance.lessons['demo'], 50);
      // 50 % = 1 von 3 Sternen.
      expect(
        find.descendant(of: find.byKey(const Key('result_stars')), matching: find.byIcon(Icons.star_rounded)),
        findsOneWidget,
      );
    });

    testWidgets('Prüfung bestanden: Zertifikat mit Hinweis', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 1400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final course = learningPaths.first.courses.first; // Grundlagen
      await t.pumpWidget(app(LessonPage(
        title: 'Prüfung', steps: course.exam, mode: StepMode.exam, course: course,
        replyDelay: const Duration(milliseconds: 10),
      )));
      // 1: Quiz Läufer = 3
      await tapKey(t, 'quiz_option_1');
      await tapKey(t, 'step_next');
      // 2: Springer schlägt Turm
      await move(t, 'd4', 'e6');
      await tapKey(t, 'step_next');
      // 3: kurze Rochade
      await move(t, 'e1', 'g1');
      await tapKey(t, 'step_next');
      // 4: Umwandlung
      await move(t, 'e7', 'e8');
      await tapKey(t, 'step_next');
      // 5: Grundreihenmatt – absichtlich falsch (80 % reichen)
      await move(t, 'a1', 'a7');
      expect(find.text('Leider falsch. Weiter zur nächsten Aufgabe.'), findsOneWidget);
      await tapKey(t, 'step_next');
      await t.pumpAndSettle();
      expect(find.text('Prüfung bestanden!'), findsOneWidget);
      await tapKey(t, 'open_certificate');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('certificate_note')), findsOneWidget);
      expect(find.textContaining('Kein offizieller Schachtitel'), findsOneWidget);
    });

    testWidgets('Akademie-Übersicht zeigt alle Kurse', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 2600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await AcademyService.instance.finishPlacement(7, {});
      await t.pumpWidget(app(const AcademyPage()));
      await t.pump();
      for (final p in learningPaths) {
        for (final c in p.courses) {
          expect(find.byKey(Key('course_${c.id}')), findsOneWidget);
        }
      }
      expect(find.byKey(const Key('recommended_advanced')), findsOneWidget);
      await tapKey(t, 'course_tactics');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('course_exam')), findsOneWidget);
      await tapKey(t, 'lesson_b2-fork');
      await t.pumpAndSettle();
      expect(find.text('Die Gabel'), findsWidgets);
    });
  });
}
