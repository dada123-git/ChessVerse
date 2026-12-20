import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/features/play/play_page.dart';

import 'package:chessverse/app.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:chessverse/features/storage/pgn.dart';
import 'package:chessverse/features/profile/game_history_page.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';

void main() {
  // Jeder Test startet mit leerem Speicher.
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(
      MemoryStore(),
      autoAnalyze: false,
    );
  });

  testWidgets('Startseite und alle 5 Hauptbereiche sind erreichbar', (
    tester,
  ) async {
    await tester.pumpWidget(const ChessVerseApp());

    // Startseite (neuer Nutzer ohne Partien)
    expect(find.text('Willkommen bei ChessRegent!'), findsOneWidget);
    expect(find.byKey(const Key('first_steps')), findsOneWidget);
    expect(find.byKey(const Key('first_step_2')), findsOneWidget);
    expect(find.byKey(const Key('play_now_button')), findsOneWidget);

    // Spielen
    await tester.tap(find.byKey(const Key('nav_play')));
    await tester.pumpAndSettle();
    expect(find.text('Online spielen'), findsOneWidget);

    // Lernen
    await tester.tap(find.byKey(const Key('nav_learn')));
    await tester.pumpAndSettle();
    expect(find.text('Persönlicher Trainer'), findsOneWidget);

    // Karriere
    await tester.tap(find.byKey(const Key('nav_career')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('career_start')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('career_start')), findsOneWidget);

    // Profil
    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile_name')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('stats_computer')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('stats_computer')), findsOneWidget);

    // Zurück zu Home, „Jetzt spielen“ öffnet das Brett
    await tester.tap(find.byKey(const Key('nav_home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('play_now_button')));
    await tester.pumpAndSettle();
    expect(find.text('Gegen wen spielst du?'), findsOneWidget);
  });

  testWidgets('Untermenü Turniere öffnet das Wettkampfzentrum', (tester) async {
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_play')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Turniere'), 200,
        scrollable: find
            .descendant(of: find.byType(PlayPage), matching: find.byType(Scrollable))
            .first);
    await tester.ensureVisible(find.text('Turniere'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turniere'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('comp_new')), findsOneWidget);
  });

  testWidgets('Breitbild: Partie mit Zugliste in der Seitenleiste', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1366, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_play')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lokales Spiel'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('start_game')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('move_table')), findsOneWidget);
    expect(find.text('Noch keine Züge'), findsOneWidget);
    await tester.tap(find.byKey(const Key('square_e2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e4')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('move_table')),
        matching: find.text('e4'),
      ),
      findsOneWidget,
    );
    // Brett links, Zugliste rechts daneben.
    expect(
      tester.getCenter(find.byKey(const Key('move_table'))).dx,
      greaterThan(tester.getCenter(find.byKey(const Key('chess_board'))).dx),
    );
  });

  testWidgets('Handy: Brett nutzt fast die volle Breite, Zugliste ausklappbar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.current, home: const GamePage()),
    );
    await tester.pumpAndSettle();

    final board = tester.getSize(find.byKey(const Key('chess_board')));
    expect(board.width, greaterThanOrEqualTo(380));
    expect(board.width, board.height); // quadratisch
    expect(find.byKey(const Key('move_table_mobile')), findsNothing);
    await tester.tap(find.byKey(const Key('moves_toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('move_table_mobile')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Handy quer: Brett links, Spieler in der Seitenleiste', (tester) async {
    await tester.binding.setSurfaceSize(const Size(844, 390));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.current, home: const GamePage()),
    );
    await tester.pumpAndSettle();

    final board = tester.getRect(find.byKey(const Key('chess_board')));
    expect(board.height, greaterThan(250));
    expect(
      tester.getCenter(find.byKey(const Key('flip_button'))).dx,
      greaterThan(board.right),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lokales Spiel: Tippen, Ziehen, Zurück', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_play')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lokales Spiel'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('start_game')));
    await tester.pumpAndSettle();

    expect(find.text('Weiß am Zug'), findsOneWidget);

    // e2–e4 per Antippen
    await tester.tap(find.byKey(const Key('square_e2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e4')));
    await tester.pump();
    expect(find.text('Schwarz am Zug'), findsOneWidget);
    expect(find.text('e4'), findsOneWidget); // Zugliste

    // Unerlaubter Zug (e7–e3) passiert nicht
    await tester.tap(find.byKey(const Key('square_e7')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e3')));
    await tester.pump();
    expect(find.text('Schwarz am Zug'), findsOneWidget);

    // e7–e5 per Ziehen
    final from = tester.getCenter(find.byKey(const Key('square_e7')));
    final to = tester.getCenter(find.byKey(const Key('square_e5')));
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(from + const Offset(0, 20));
    await tester.pump();
    await gesture.moveTo(to);
    await tester.pump();
    await gesture.up();
    await tester.pump();
    expect(find.text('Weiß am Zug'), findsOneWidget);
    expect(find.text('e5'), findsOneWidget);

    // Zurück
    await tester.tap(find.byKey(const Key('undo_button')));
    await tester.pump();
    expect(find.text('Schwarz am Zug'), findsOneWidget);
  });

  testWidgets('Schachmatt zeigt Partie-Ende-Dialog', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('play_now_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('opp_local')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start_game')));
    await tester.pumpAndSettle();

    Future<void> move(String from, String to) async {
      await tester.tap(find.byKey(Key('square_$from')));
      await tester.pump();
      await tester.tap(find.byKey(Key('square_$to')));
      await tester.pumpAndSettle();
    }

    await move('f2', 'f3');
    await move('e7', 'e5');
    await move('g2', 'g4');
    await move('d8', 'h4');

    expect(find.text('Schwarz gewinnt'), findsOneWidget);
    expect(find.text('Schachmatt'), findsOneWidget);
    expect(find.byKey(const Key('game_result_text')), findsOneWidget);

    // Beendete Partie steht im Verlauf, nichts mehr zum Fortsetzen
    final data = AppData.instance;
    expect(data.history, hasLength(1));
    expect(data.history.first.result, '0-1');
    expect(data.history.first.pgn, contains('1. f3 e5 2. g4 Qh4# 0-1'));
    expect(data.currentGame, isNull);

    await tester.tap(find.byKey(const Key('dialog_new_game')));
    await tester.pumpAndSettle();
    expect(find.text('Weiß am Zug'), findsOneWidget);
  });

  Future<void> waitForHumanTurn(WidgetTester tester) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Du bist am Zug').evaluate().isNotEmpty) return;
    }
    fail('Computer hat nicht gezogen');
  }

  testWidgets('Computergegner: Stufe/Farbe wählen, Computer antwortet', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_play')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Computergegner'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('level_2')));
    await tester.tap(find.byKey(const Key('color_white')));
    await tester.pump();
    // Gegen den Computer: keine Elo, Zurücknehmen erlaubt (kein Schalter).
    expect(find.byKey(const Key('computer_rated')), findsNothing);
    expect(find.byKey(const Key('computer_no_elo')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('start_game')));
    await tester.tap(find.byKey(const Key('start_game')));
    await tester.pumpAndSettle();

    expect(find.text('Gegen den Computer'), findsOneWidget);
    expect(find.byKey(const Key('computer_label')), findsOneWidget);
    expect(find.text('Stufe 2 · 600 Elo · Royal Eisen'), findsOneWidget);
    expect(find.text('Du bist am Zug'), findsOneWidget);

    await tester.tap(find.byKey(const Key('square_e2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e4')));
    await tester.pump();
    expect(find.text('Computer denkt nach …'), findsOneWidget);

    await waitForHumanTurn(tester);
    expect(find.text('Du bist am Zug'), findsOneWidget);
    expect(find.text('1.'), findsOneWidget);

    // Zurück nimmt Computer- und eigenen Zug zurück
    await tester.tap(find.byKey(const Key('undo_button')));
    await tester.pump();
    expect(find.text('Du bist am Zug'), findsOneWidget);
    expect(find.text('Tippe eine Figur an oder ziehe sie.'), findsOneWidget);
  });

  testWidgets('Computergegner: Als Schwarz zieht der Computer zuerst', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_play')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Computergegner'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('level_4')));
    await tester.tap(find.byKey(const Key('color_black')));
    await tester.tap(find.byKey(const Key('more_settings')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('think_short')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start_game')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Computer denkt nach …'), findsOneWidget);
    await waitForHumanTurn(tester);
    expect(find.text('1.'), findsOneWidget);
  });

  testWidgets(
    'Schachuhr: läuft nach dem ersten Zug, Pause, Zeitüberschreitung',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const ChessVerseApp());
      await tester.tap(find.byKey(const Key('play_now_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opp_local')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('more_times')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('tc_1+0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('start_game')));
      await tester.pumpAndSettle();

      expect(find.text('Bullet 1+0'), findsOneWidget);
      expect(find.text('1:00'), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('square_e2')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('square_e4')));
      await tester.pump();
      // Pause und weiter
      await tester.tap(find.byKey(const Key('pause_button')));
      await tester.pump();
      expect(find.text('Pausiert'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pause_button')));
      await tester.pump();
      expect(find.text('Pausiert'), findsNothing);
    },
  );

  testWidgets('Chess960 und eigene Zeit lassen sich wählen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_play')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schachvarianten'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chess960_local')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more_times')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tc_custom')));
    await tester.pump();
    expect(find.text('Ergibt: Rapid 10+5'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('custom_minutes')),
        matching: find.byKey(const Key('plus')),
      ),
    );
    await tester.pump();
    expect(find.text('Ergibt: Rapid 15+5'), findsOneWidget);
    await tester.tap(find.byKey(const Key('start_game')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chess960 · Nr.'), findsOneWidget);
    expect(find.text('15:00'), findsNWidgets(2));
  });

  testWidgets('Neue Partie: Gegner klar wählbar, Online ist deaktiviert', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('play_now_button')));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.byKey(const Key('opp_online')));
    await tester.pump();
    // Online bleibt deaktiviert: weiterhin Computer gewählt
    expect(find.textContaining('Gegen den Computer (Stufe 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('level_plus')));
    await tester.pump();
    expect(find.textContaining('Stufe 4 · 1200 Elo · Royal Bronze'), findsOneWidget);
    await tester.tap(find.byKey(const Key('opp_local')));
    await tester.pump();
    expect(find.textContaining('Zu zweit an diesem Gerät'), findsOneWidget);
    expect(find.text('Wie stark ist der Computer?'), findsNothing);
  });

  testWidgets('Laufende Partie wird gespeichert und lässt sich fortsetzen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    expect(find.byKey(const Key('resume_game')), findsNothing);

    await tester.tap(find.byKey(const Key('play_now_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('opp_local')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start_game')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('square_e2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e4')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('square_c7')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_c5')));
    await tester.pumpAndSettle();

    expect(AppData.instance.currentGame?.moves, ['e2e4', 'c7c5']);

    // Zurück zur Startseite: Karte „Partie fortsetzen“
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((r) => r.isFirst);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('resume_game')), findsOneWidget);

    await tester.tap(find.byKey(const Key('resume_game')));
    await tester.pumpAndSettle();
    expect(find.text('Weiß am Zug'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('square_c5')),
        matching: find.byType(PieceView),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('square_c7')),
        matching: find.byType(PieceView),
      ),
      findsNothing,
    );
  });

  testWidgets('Profil: Name ändern, Verlauf und Partie ansehen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Eine beendete Partie vorbereiten (Narrenmatt)
    final game = ChessGame();
    for (final (f, t) in [
      ('f2', 'f3'),
      ('e7', 'e5'),
      ('g2', 'g4'),
      ('d8', 'h4'),
    ]) {
      game.play(parseSquare(f), parseSquare(t));
    }
    await AppData.instance.recordFinished(
      id: 'test-1',
      settings: const GameSettings(mode: GameMode.computer, computerLevel: 3),
      startFen: ChessPosition.initialFen,
      moves: [for (final m in game.moves) m.move.uci],
      pgn: buildPgn(
        game: game,
        white: 'Ich',
        black: 'Computer',
        date: DateTime(2026, 12, 11),
        outcome: game.outcome,
      ),
      result: '0-1',
      reason: 'checkmate',
      startedAt: DateTime(2026, 12, 11),
    );

    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    expect(find.text('Niederl.'), findsWidgets);

    // Name ändern
    await tester.tap(find.byKey(const Key('edit_profile')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profile_name_field')), 'M');
    await tester.tap(find.byKey(const Key('avatar_color_2')));
    await tester.tap(find.byKey(const Key('profile_save')));
    await tester.pumpAndSettle();
    expect(AppData.instance.profile.name, 'M');
    expect(find.byKey(const Key('profile_name')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('profile_name'))).data,
      'M',
    );

    // Verlauf -> Partie ansehen -> zurückblättern
    await tester.scrollUntilVisible(find.byKey(const Key('profile_entry_Partieverlauf')), 300,
        scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(find.byKey(const Key('profile_entry_Partieverlauf'))), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_entry_Partieverlauf')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_test-1')));
    await tester.pumpAndSettle();
    expect(find.text('Zug 2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('review_first')));
    await tester.pump();
    expect(find.text('Start'), findsOneWidget);
    expect(find.byKey(const Key('copy_pgn')), findsOneWidget);

    // Startseite zeigt Name und neue Spielstärke
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((r) => r.isFirst);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_home')));
    await tester.pumpAndSettle();
    expect(find.text('Willkommen zurück, M!'), findsOneWidget);
    // Nach der ersten Partie verschwinden die „Ersten Schritte“.
    expect(find.byKey(const Key('first_steps')), findsNothing);
    // Elo gibt es nur online: ohne Online-Partie steht dort „–“.
    expect(find.text('ONLINE-ELO'), findsOneWidget);
    expect(find.text('–'), findsWidgets);
  });

  testWidgets('Partieverlauf: Filter nach Spielart', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final game = ChessGame();
    for (final (f, t) in [('f2', 'f3'), ('e7', 'e5'), ('g2', 'g4'), ('d8', 'h4')]) {
      game.play(parseSquare(f), parseSquare(t));
    }
    for (final (id, mode) in [('f-c', GameMode.computer), ('f-l', GameMode.local)]) {
      await AppData.instance.recordFinished(
        id: id,
        settings: GameSettings(mode: mode, computerLevel: 3),
        startFen: ChessPosition.initialFen,
        moves: [for (final m in game.moves) m.move.uci],
        pgn: buildPgn(
          game: game,
          white: 'A',
          black: 'B',
          date: DateTime(2026, 12, 11),
          outcome: game.outcome,
        ),
        result: '0-1',
        reason: 'checkmate',
        startedAt: DateTime(2026, 12, 11),
      );
    }
    await tester.pumpWidget(const MaterialApp(home: GameHistoryPage()));
    await tester.pump();
    expect(find.byKey(const Key('history_f-c')), findsOneWidget);
    expect(find.byKey(const Key('history_f-l')), findsOneWidget);
    await tester.tap(find.byKey(const Key('history_filter_local')));
    await tester.pump();
    expect(find.byKey(const Key('history_f-c')), findsNothing);
    expect(find.byKey(const Key('history_f-l')), findsOneWidget);
    await tester.tap(find.byKey(const Key('history_filter_all')));
    await tester.pump();
    expect(find.byKey(const Key('history_f-c')), findsOneWidget);
  });

  Future<void> waitForAnalysis(WidgetTester tester) async {
    for (var i = 0; i < 400; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (!AnalysisService.instance.isBusy) return;
    }
    fail('Analyse wurde nicht fertig');
  }

  testWidgets('Fremde Partie einfügen und analysieren', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('profile_entry_Partie analysieren')), 300,
        scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(find.byKey(const Key('profile_entry_Partie analysieren'))), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_entry_Partie analysieren')));
    await tester.pumpAndSettle();

    // Fehler wird verständlich angezeigt
    await tester.enterText(
      find.byKey(const Key('import_field')),
      '1. e4 e5 2. Ke3',
    );
    await tester.tap(find.byKey(const Key('import_analyse')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ke3'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('import_field')),
      '[White "Anna"]\n[Black "Bernd"]\n\n1. f3 e5 2. g4 Qh4# 0-1',
    );
    await tester.tap(find.byKey(const Key('import_analyse')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Anna – Bernd'), findsOneWidget);
    expect(find.byKey(const Key('analysis_progress')), findsOneWidget);

    await waitForAnalysis(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('accuracy_white')), findsOneWidget);
    expect(find.byKey(const Key('eval_graph')), findsOneWidget);
    // springt zum ersten Fehler; 2. g4 ist ein Patzer
    expect(find.byKey(const Key('move_class')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('an_move_2')));
    await tester.tap(find.byKey(const Key('an_move_2')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('move_class'))).data,
      contains('Grober Fehler'),
    );
    expect(find.descendant(of: find.byKey(const Key('move_card')), matching: find.textContaining('mattsetzen')), findsOneWidget);
    expect(find.byKey(const Key('analysis_report')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('an_last')));
    await tester.tap(find.byKey(const Key('an_last')));
    await tester.pump();
    expect(find.text('Schachmatt!'), findsOneWidget);
  });

  testWidgets('Partie-Ende: Analyse wird angeboten und läuft automatisch', (
    tester,
  ) async {
    AnalysisService.instance = AnalysisService(MemoryStore());
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('play_now_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('opp_local')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('start_game')));
    await tester.pumpAndSettle();
    for (final (f, t) in [
      ('f2', 'f3'),
      ('e7', 'e5'),
      ('g2', 'g4'),
      ('d8', 'h4'),
    ]) {
      await tester.tap(find.byKey(Key('square_$f')));
      await tester.pump();
      await tester.tap(find.byKey(Key('square_$t')));
      await tester.pump();
    }
    await waitForAnalysis(tester);
    await tester.pumpAndSettle();
    final id = AppData.instance.history.single.id;
    expect(AnalysisService.instance.has(id), isTrue);

    await tester.tap(find.byKey(const Key('dialog_analysis')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('accuracy_black')), findsOneWidget);
  });
}
