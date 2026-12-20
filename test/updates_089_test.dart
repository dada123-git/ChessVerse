import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/coach/coach_analyst.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/flashcards/flashcards.dart';
import 'package:chessverse/features/flashcards/flashcards_page.dart';
import 'package:chessverse/features/library/library_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

/// Alpha 0.89: sanftes Drehen zu zweit, Coach-Pfeile + Gewinnchance,
/// Eröffnungs-Karteikarten.
void main() {
  late MemoryStore fcStore;

  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    LibraryService.instance = LibraryService(MemoryStore());
    fcStore = MemoryStore();
    FlashcardService.instance = FlashcardService(fcStore);
    FlashcardDrillPage.autoDelayMs = 50;
  });

  Widget app(Widget child) => MaterialApp(theme: AppTheme.current, home: child);

  group('Brett dreht sich sanft', () {
    bool flipped(WidgetTester t) => t.widget<ChessBoard>(find.byKey(const Key('chess_board'))).flipped;
    double opacity(WidgetTester t) =>
        t.widget<AnimatedOpacity>(find.byKey(const Key('board_turn_fade'))).opacity;

    testWidgets('erst Zug zeigen, dann ausblenden, drehen, einblenden', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 1000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const GamePage(autoRotate: true)));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('square_e2')));
      await t.pump();
      await t.tap(find.byKey(const Key('square_e4')));
      await t.pump();
      // Direkt nach dem Zug: noch nicht gedreht, Ausblenden beginnt.
      expect(flipped(t), isFalse);
      expect(opacity(t), 0);
      await t.pump(const Duration(milliseconds: 200));
      expect(flipped(t), isFalse);
      await t.pumpAndSettle();
      expect(flipped(t), isTrue);
      expect(opacity(t), 1);
    });

    testWidgets('ohne automatisches Drehen bleibt alles ruhig', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 1000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const GamePage(autoRotate: false)));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('square_e2')));
      await t.pump();
      await t.tap(find.byKey(const Key('square_e4')));
      await t.pump();
      expect(opacity(t), 1);
      await t.pumpAndSettle();
      expect(flipped(t), isFalse);
    });
  });

  group('Coach: Gewinnchance und Pfeile', () {
    test('Gewinnchance in Prozent', () {
      expect(winChance(0), 50);
      expect(winChance(100), inInclusiveRange(58, 60));
      expect(winChance(300), inInclusiveRange(74, 76));
      expect(winChance(-300), inInclusiveRange(24, 26));
      expect(winChance(ChessEngine.mateScore - 3), 100);
      expect(winChanceWords(0), contains('50 %'));
    });

    test('Fehler: grüner und roter Pfeil, Gewinnchance erklärt', () {
      // 1.e4 e5 2.Sf3 Sc6 3.Lc4 Sd4? – Schwarz (Spieler) zieht, Coach ist Weiß.
      final g = ChessGame();
      for (final m in [['e2', 'e4'], ['e7', 'e5'], ['g1', 'f3'], ['b8', 'c6'], ['f1', 'c4']]) {
        g.play(parseSquare(m[0]), parseSquare(m[1]));
      }
      final before = g.position;
      final played = before.legalMoves.firstWhere((m) => squareName(m.from) == 'd8' && squareName(m.to) == 'h4');
      final bestMove = before.legalMoves.firstWhere((m) => squareName(m.from) == 'g8' && squareName(m.to) == 'f6');
      final after = before.after(played);
      final reply = after.legalMoves.firstWhere((m) => squareName(m.from) == 'f3' && squareName(m.to) == 'h4');
      final fb = reviewMove(
        before: before,
        played: played,
        best: EngineResult(bestMove, 20, 6, 0),
        reply: EngineResult(reply, 800, 6, 0),
        studentElo: 600,
        friendly: true,
      );
      expect(fb.quality, MoveQuality.blunder);
      expect(fb.showArrows, isTrue);
      expect(fb.better, bestMove);
      expect(fb.threat, reply);
      final chance = fb.points.firstWhere((p) => p.label == 'Gewinnchance');
      expect(chance.text, contains('Vor deinem Zug etwa 52 %'));
      expect(fb.points.any((p) => p.label == 'Pfeile' && p.text.contains('rote Pfeil')), isTrue);
      expect(fb.spoken, isNot(contains('Pfeil')));
    });

    test('Bester Zug: keine Pfeile', () {
      final p = ChessPosition.initial();
      final m = p.legalMoves.firstWhere((m) => squareName(m.from) == 'e2' && squareName(m.to) == 'e4');
      final reply = p.after(m).legalMoves.first;
      final fb = reviewMove(
        before: p,
        played: m,
        best: EngineResult(m, 30, 6, 0),
        reply: EngineResult(reply, -30, 6, 0),
        studentElo: 600,
        friendly: true,
      );
      expect(fb.showArrows, isFalse);
      expect(fb.threat, isNull);
      expect(fb.points.any((p) => p.label == 'Gewinnchance'), isTrue);
    });
  });

  group('Eröffnungs-Karteikarten', () {
    final day = DateTime(2026, 12, 20, 10);

    test('Fächer: gewusst = weiter, Fehler = Fach 1', () async {
      final s = FlashcardService.instance;
      var st = await s.record('opening:italian', correct: true, now: day);
      expect(st.box, 2);
      expect(st.due, DateTime(2026, 12, 21));
      st = await s.record('opening:italian', correct: true, now: DateTime(2026, 12, 21));
      expect(st.box, 3);
      expect(st.due, DateTime(2026, 12, 24));
      st = await s.record('opening:italian', correct: true, now: DateTime(2026, 12, 24));
      expect(st.box, 4);
      expect(st.due, DateTime(2026, 12, 31));
      st = await s.record('opening:italian', correct: false, now: DateTime(2026, 12, 24));
      expect(st.box, 1);
      expect(st.lapses, 1);
      // Gespeichert und wieder geladen.
      final again = FlashcardService(fcStore);
      await again.load();
      expect(again.stateOf('opening:italian')!.box, 1);
    });

    test('Übung: fällige zuerst, höchstens 3 neue, eigenes Repertoire dabei', () async {
      await LibraryService.instance.addLine('Mein London', PieceColor.white, '1. d4 d5 2. Bf4');
      final all = allFlashcards();
      expect(all.first.own, isTrue);
      expect(all.firstWhere((c) => c.id == 'opening:sicilian').side, PieceColor.black);
      expect(all.firstWhere((c) => c.id == 'opening:italian').side, PieceColor.white);
      final s = FlashcardService.instance;
      await s.record('opening:french', correct: true, now: day.subtract(const Duration(days: 1)));
      final session = s.session(all, day);
      expect(session.first.id, 'opening:french');
      expect(session.length, 1 + kNewPerSession);
    });

    testWidgets('Karte spielen: Fehler zeigt den richtigen Zug, Karte kommt noch einmal', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 1100));
      addTearDown(() => t.binding.setSurfaceSize(null));
      const card = Flashcard(
          id: 'opening:test', name: 'Testeröffnung', moves: '1. e4 e5 2. Nf3', side: PieceColor.white);
      await t.pumpWidget(app(FlashcardDrillPage(cards: const [card], now: day)));
      await t.pumpAndSettle();
      Future<void> move(String a, String b) async {
        await t.tap(find.byKey(Key('square_$a')));
        await t.pump();
        await t.tap(find.byKey(Key('square_$b')));
        await t.pump();
      }

      // Falscher Zug d2-d4: Hinweis mit Klartext.
      await move('d2', 'd4');
      expect(find.textContaining('Bauer von e2 nach e4'), findsOneWidget);
      await move('e2', 'e4');
      await t.pump(const Duration(milliseconds: 100));
      await t.pumpAndSettle();
      await move('g1', 'f3');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('fc_next')), findsOneWidget);
      expect(FlashcardService.instance.stateOf('opening:test')!.box, 1);
      expect(find.text('Nächste Karte'), findsOneWidget); // kommt noch einmal

      await t.tap(find.byKey(const Key('fc_next')));
      await t.pumpAndSettle();
      await move('e2', 'e4');
      await t.pump(const Duration(milliseconds: 100));
      await t.pumpAndSettle();
      await move('g1', 'f3');
      await t.pumpAndSettle();
      expect(find.textContaining('Gewusst!'), findsOneWidget);
      await t.tap(find.byKey(const Key('fc_next')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('fc_summary')), findsOneWidget);
      expect(find.textContaining('0 von 1'), findsOneWidget);
    });

    testWidgets('Schwarz: Weiß zieht von selbst, Brett von unten Schwarz', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 1100));
      addTearDown(() => t.binding.setSurfaceSize(null));
      const card = Flashcard(id: 'opening:x', name: 'X', moves: '1. e4 c5', side: PieceColor.black);
      await t.pumpWidget(app(FlashcardDrillPage(cards: const [card], now: day)));
      await t.pump(const Duration(milliseconds: 100));
      await t.pumpAndSettle();
      final board = t.widget<ChessBoard>(find.byKey(const Key('fc_board')));
      expect(board.flipped, isTrue);
      expect(find.text('Weiß spielt Bauer von e2 nach e4. Dein Zug.'), findsOneWidget);
      expect(board.position.pieceAt(parseSquare('e4')), isNotNull);
      await t.tap(find.byKey(const Key('square_c7')));
      await t.pump();
      await t.tap(find.byKey(const Key('square_c5')));
      await t.pumpAndSettle();
      expect(find.textContaining('Gewusst!'), findsOneWidget);
      expect(FlashcardService.instance.stateOf('opening:x')!.box, 2);
    });

    testWidgets('Übersicht zeigt Fächer und Start', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 1400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(FlashcardsPage(now: day)));
      await t.pumpAndSettle();
      expect(find.text('Heute: 0 fällig, 3 neu'), findsOneWidget);
      expect(find.byKey(const Key('fc_box_5')), findsOneWidget);
      await t.tap(find.byKey(const Key('fc_start')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('fc_board')), findsOneWidget);
    });
  });
}
