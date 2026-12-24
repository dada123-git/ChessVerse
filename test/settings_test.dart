import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/settings/app_settings.dart';
import 'package:chessverse/features/settings/board_themes.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';

void main() {
  late SilentSoundBackend sounds;

  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    sounds = SilentSoundBackend();
    SoundService.instance = SoundService(sounds);
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance =
        AnalysisService(MemoryStore(), autoAnalyze: false);
  });

  group('AppSettings', () {
    test('JSON hin und zurück', () {
      const s = AppSettings(
        themeMode: AppThemeMode.light,
        boardTheme: 'emerald',
        pieceSet: 'fantasy',
        animations: false,
        animationSpeed: AnimationSpeed.fast,
        sound: false,
        volume: 0.3,
        showLegalMoves: false,
        showCoordinates: false,
        showLastMove: false,
        autoQueen: true,
        language: AppLanguage.en,
        textSize: TextSize.extraLarge,
        highContrast: true,
      );
      final back = AppSettings.fromJson(
          (jsonDecode(jsonEncode(s.toJson())) as Map).cast<String, Object?>());
      expect(back, s);
      expect(back.moveDuration, Duration.zero);
    });

    test('Kaputte oder fehlende Werte werden zum Standard', () {
      final s = AppSettings.fromJson({
        'themeMode': 'lila',
        'volume': 7,
        'sound': 'ja',
        'textSize': 42,
      });
      expect(s.themeMode, AppThemeMode.dark);
      expect(s.volume, 1.0);
      expect(s.sound, isTrue);
      expect(s.textSize, TextSize.normal);
      expect(s.boardTheme, 'royal');
    });

    test('Unbekanntes Brett oder Figurensatz fällt auf Standard zurück', () {
      expect(BoardTheme.byId('gibtsnicht').id, 'royal');
      expect(PieceSet.byId('gibtsnicht').id, 'celtic');
      expect(PieceView.assetFor(const Piece(PieceType.king, PieceColor.white),
          PieceSet.byId('chessnut')), 'assets/pieces/chessnut/wK.png');
    });
  });

  test('Einstellungen werden gespeichert und wieder geladen', () async {
    final store = MemoryStore();
    final a = SettingsService(store);
    await a.load();
    await a.update((s) => s.copyWith(
        themeMode: AppThemeMode.light,
        language: AppLanguage.en,
        highContrast: true));
    expect(store.data.containsKey(SettingsService.key), isTrue);
    expect(AppColors.palette, AppPalette.lightContrast);
    expect(tr.navPlay, 'Play');

    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    final b = SettingsService(store);
    await b.load();
    expect(b.value.themeMode, AppThemeMode.light);
    expect(b.value.language, AppLanguage.en);
    expect(AppColors.palette, AppPalette.lightContrast);
    expect(tr.navPlay, 'Play');
  });

  test('„Wie Gerät“ folgt der Hell/Dunkel-Einstellung des Geräts', () async {
    final s = SettingsService(MemoryStore());
    await s.load();
    await s.update((x) => x.copyWith(themeMode: AppThemeMode.system));
    s.setPlatformBrightness(Brightness.light);
    expect(AppColors.isDark, isFalse);
    s.setPlatformBrightness(Brightness.dark);
    expect(AppColors.isDark, isTrue);
  });

  Future<void> openProfileEntry(WidgetTester tester, String title) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.tap(find.byKey(const Key('nav_profile')));
    await tester.pumpAndSettle();
    final entry = find.byKey(Key('profile_entry_$title'));
    await tester.scrollUntilVisible(entry, 300, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(tester.element(entry), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
  }

  testWidgets('Sprache Englisch: Navigation und Menüs wechseln sofort', (
    tester,
  ) async {
    await openProfileEntry(tester, 'Einstellungen');
    expect(find.text('Spiel'.toUpperCase()), findsOneWidget);

    final en = find.byKey(const Key('lang_en'));
    await tester.ensureVisible(en);
    await tester.tap(en);
    await tester.pumpAndSettle();
    expect(SettingsService.instance.value.language, AppLanguage.en);
    await tester.scrollUntilVisible(find.text('GAME'), -300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('GAME'), findsOneWidget); // offene Seite schaltet um

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Play'), findsOneWidget); // Navigation
    expect(find.text('Settings'), findsOneWidget); // Profil-Menü
  });

  testWidgets('Personalisierung: Hell, Brett und Figuren wählen', (
    tester,
  ) async {
    await openProfileEntry(tester, 'Personalisierung');
    expect(find.byKey(const Key('preview_board')), findsOneWidget);

    await tester.tap(find.byKey(const Key('theme_light')));
    await tester.pumpAndSettle();
    expect(AppColors.isDark, isFalse);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.backgroundColor ?? AppTheme.current.scaffoldBackgroundColor,
        AppPalette.light.background);

    final emerald = find.byKey(const Key('board_emerald'));
    await tester.ensureVisible(emerald);
    await tester.pumpAndSettle();
    await tester.tap(emerald);
    await tester.pumpAndSettle();
    expect(SettingsService.instance.value.boardTheme, 'emerald');
    // Ein dunkles Feld der Vorschau hat jetzt die Smaragd-Farbe
    final a1 = find.descendant(
      of: find.byKey(const Key('square_a1')),
      matching: find.byType(ColoredBox),
    );
    expect(
      tester.widgetList<ColoredBox>(a1).first.color,
      BoardTheme.byId('emerald').dark,
    );

    final fantasy = find.byKey(const Key('pieces_fantasy'));
    await tester.ensureVisible(fantasy);
    await tester.pumpAndSettle();
    await tester.tap(fantasy);
    await tester.pumpAndSettle();
    expect(SettingsService.instance.value.pieceSet, 'fantasy');
    final img = tester.widget<Image>(find.descendant(
      of: find.byKey(const Key('square_e1')),
      matching: find.byType(Image),
    ));
    expect((img.image as AssetImage).assetName,
        'assets/pieces/fantasy/wK.png');
  });

  Widget gameWith(String fen) => MaterialApp(
        theme: AppTheme.current,
        home: GamePage.resume(SavedGame(
          id: 'test',
          settings: const GameSettings(mode: GameMode.local),
          startFen: fen,
          moves: const [],
          startedAt: DateTime(2026),
          updatedAt: DateTime(2026),
        )),
      );

  const promoFen = '8/P6k/8/8/8/8/8/K7 w - - 0 1';

  Future<void> promote(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(gameWith(promoFen));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('square_a7')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_a8')));
    await tester.pumpAndSettle();
  }

  testWidgets('Ohne Auto-Dame fragt die App nach der Figur', (tester) async {
    await promote(tester);
    expect(find.byKey(const Key('promote_queen')), findsOneWidget);
  });

  testWidgets('Auto-Dame: Bauer wird ohne Nachfrage zur Dame, mit Sound', (
    tester,
  ) async {
    await SettingsService.instance.update((s) => s.copyWith(autoQueen: true));
    await promote(tester);
    expect(find.byKey(const Key('promote_queen')), findsNothing);
    final img = tester.widget<Image>(find.descendant(
      of: find.byKey(const Key('square_a8')),
      matching: find.byType(Image),
    ));
    expect((img.image as AssetImage).assetName, 'assets/pieces/wQ.png');
    expect(sounds.played, [GameSound.move]);
  });

  testWidgets('Sound aus: nichts wird abgespielt', (tester) async {
    await SettingsService.instance
        .update((s) => s.copyWith(sound: false, autoQueen: true));
    await promote(tester);
    expect(sounds.played, isEmpty);
  });

  testWidgets('Zug-Animation: Figur gleitet, danach liegt sie im Ziel', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(gameWith(ChessPosition.initialFen));
    await tester.pumpAndSettle();
    expect(find.byType(PieceView), findsNWidgets(32));

    await tester.tap(find.byKey(const Key('square_e2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e4')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(PieceView), findsNWidgets(33)); // + gleitende Figur
    await tester.pumpAndSettle();
    expect(find.byType(PieceView), findsNWidgets(32));

    // Animation aus: keine gleitende Figur
    await SettingsService.instance.update((s) => s.copyWith(animations: false));
    await tester.tap(find.byKey(const Key('square_e7')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(PieceView), findsNWidgets(32));
  });

  testWidgets('Animation läuft trotz tickender Schachuhr zu Ende', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await SettingsService.instance
        .update((s) => s.copyWith(animationSpeed: AnimationSpeed.slow));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: GamePage.resume(SavedGame(
        id: 'uhr',
        settings: const GameSettings(
            mode: GameMode.local, timeBase: 300, timeIncrement: 0),
        startFen: ChessPosition.initialFen,
        moves: const ['e2e4'],
        startedAt: DateTime(2026),
        updatedAt: DateTime(2026),
        whiteMs: 300000,
        blackMs: 300000,
      )),
    ));
    await tester.pump();
    // Fortgesetzte lokale Partie mit Uhr startet pausiert -> fortsetzen
    await tester.tap(find.byKey(const Key('pause_overlay')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e7')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('square_e5')));
    await tester.pump();
    expect(find.text('Weiß am Zug'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 250)); // 2 Uhr-Ticks
    expect(find.byType(PieceView), findsNWidgets(33));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PieceView), findsNWidgets(32));
    // Seite schließen (Uhr-Timer beenden)
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Koordinaten lassen sich ausblenden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(gameWith(ChessPosition.initialFen));
    await tester.pumpAndSettle();
    Finder label(String t) => find.descendant(
        of: find.byKey(const Key('chess_board')), matching: find.text(t));
    expect(label('a'), findsOneWidget);
    await SettingsService.instance
        .update((s) => s.copyWith(showCoordinates: false));
    await tester.pumpAndSettle();
    expect(label('a'), findsNothing);
    expect(label('1'), findsNothing);
  });

  testWidgets('Große Schrift vergrößert den Text', (tester) async {
    await SettingsService.instance
        .update((s) => s.copyWith(textSize: TextSize.extraLarge));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byKey(const Key('nav_home')));
    expect(MediaQuery.textScalerOf(ctx).scale(10), closeTo(13, 0.01));
  });
}
