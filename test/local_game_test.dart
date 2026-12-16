import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/play/game_setup_page.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';

void main() {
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

  Widget app(Widget child) => MaterialApp(theme: AppTheme.current, home: child);

  bool flipped(WidgetTester t) =>
      t.widget<ChessBoard>(find.byKey(const Key('chess_board'))).flipped;

  Future<void> move(WidgetTester t, String from, String to) async {
    await t.tap(find.byKey(Key('square_$from')));
    await t.pump();
    await t.tap(find.byKey(Key('square_$to')));
    await t.pumpAndSettle();
  }

  testWidgets('Einrichtung: Namen und Schalter werden übernommen und gemerkt',
      (t) async {
    await t.binding.setSurfaceSize(const Size(500, 2400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const GameSetupPage(opponent: Opponent.local)));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('local_white_name')), 'Anna');
    await t.enterText(find.byKey(const Key('local_black_name')), 'Ben');
    await t.tap(find.byKey(const Key('local_allow_undo')));
    await t.pump();
    await t.tap(find.byKey(const Key('start_game')));
    await t.pumpAndSettle();

    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('Ben'), findsOneWidget);
    expect(find.text('Anna am Zug'), findsOneWidget);
    expect(find.byKey(const Key('undo_button')), findsNothing);
    final s = SettingsService.instance.value;
    expect(s.localWhiteName, 'Anna');
    expect(s.localBlackName, 'Ben');
    expect(s.localAllowUndo, isFalse);
  });

  testWidgets('Brett dreht sich automatisch und lässt sich abschalten',
      (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const GamePage(autoRotate: true)));
    await t.pumpAndSettle();
    expect(flipped(t), isFalse);
    await move(t, 'e2', 'e4');
    expect(flipped(t), isTrue); // Schwarz sitzt jetzt unten
    await move(t, 'e7', 'e5');
    expect(flipped(t), isFalse);

    // Abschalten im Menü „Mehr“
    await t.tap(find.byKey(const Key('more_button')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('auto_rotate_toggle')));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(10, 10)); // Menü schließen
    await t.pumpAndSettle();
    await move(t, 'g1', 'f3');
    expect(flipped(t), isFalse);
    expect(SettingsService.instance.value.localAutoRotate, isFalse);
  });

  testWidgets('Remis anbieten, annehmen, Revanche tauscht die Farben',
      (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      app(const GamePage(whiteName: 'Anna', blackName: 'Ben')),
    );
    await t.pumpAndSettle();
    await move(t, 'e2', 'e4');
    await t.tap(find.byKey(const Key('draw_button')));
    await t.pumpAndSettle();
    expect(find.textContaining('Ben bietet Remis an'), findsOneWidget);
    await t.tap(find.byKey(const Key('draw_accept')));
    await t.pumpAndSettle();
    expect(find.text('Remis'), findsWidgets);
    expect(find.text('Remis vereinbart'), findsOneWidget);

    final rec = AppData.instance.history.first;
    expect(rec.settings.mode, GameMode.local);
    expect(rec.pointsDelta, isNull); // keine Wertung
    expect(rec.pgn, contains('[White "Anna"]'));

    await t.tap(find.byKey(const Key('dialog_rematch')));
    await t.pumpAndSettle();
    expect(find.text('Ben am Zug'), findsOneWidget); // Ben hat jetzt Weiß
  });

  testWidgets('Aufgeben: die Seite am Zug verliert', (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const GamePage()));
    await t.pumpAndSettle();
    await move(t, 'e2', 'e4');
    await t.tap(find.byKey(const Key('resign_button')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('resign_confirm')));
    await t.pumpAndSettle();
    expect(find.text('Weiß gewinnt'), findsOneWidget);
    expect(AppData.instance.history.first.result, '1-0');
  });

  testWidgets('Fortsetzen behält Namen und Drehung', (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const GamePage(
      whiteName: 'Anna',
      blackName: 'Ben',
      autoRotate: true,
    )));
    await t.pumpAndSettle();
    await move(t, 'd2', 'd4');
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
    final saved = AppData.instance.currentGame!;
    expect(saved.settings.whiteName, 'Anna');
    await t.pumpWidget(app(GamePage.resume(saved)));
    await t.pumpAndSettle();
    expect(find.text('Ben am Zug'), findsOneWidget);
    expect(flipped(t), isTrue);
  });
}
