import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/library/library_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';

/// Beta 0.94: Tischmodus dreht nach jedem Zug das GANZE Brett um 180°
/// zu der Person, die am Zug ist.
void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    LibraryService.instance = LibraryService(MemoryStore());
  });

  Widget app(Widget child) => MaterialApp(theme: AppTheme.current, home: child);
  ChessBoard board(WidgetTester t) =>
      t.widget<ChessBoard>(find.byKey(const Key('chess_board')));
  int turnedPieces(WidgetTester t) =>
      t.widgetList<PieceView>(find.byType(PieceView)).where((v) => v.turned).length;

  Future<void> move(WidgetTester t, String from, String to) async {
    await t.tap(find.byKey(Key('square_$from')));
    await t.pump();
    await t.tap(find.byKey(Key('square_$to')));
    await t.pump();
    await t.pumpAndSettle();
  }

  testWidgets('ganzes Brett dreht sich zur Person am Zug', (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const GamePage(tableMode: true)));
    await t.pumpAndSettle();
    // Weiß am Zug: normal, keine Figur auf dem Kopf.
    expect(board(t).flipped, isFalse);
    expect(board(t).turnAll, isFalse);
    expect(turnedPieces(t), 0);
    expect(find.byKey(const Key('table_top_strip')), findsOneWidget);

    await move(t, 'e2', 'e4');
    // Schwarz am Zug: Brett 180° gedreht = gespiegelt + ALLE Figuren gedreht.
    expect(board(t).flipped, isTrue);
    expect(board(t).turnAll, isTrue);
    expect(turnedPieces(t), 32);

    await move(t, 'e7', 'e5');
    expect(board(t).flipped, isFalse);
    expect(board(t).turnAll, isFalse);
    expect(turnedPieces(t), 0);
  });

  testWidgets('ohne Tischmodus dreht sich nichts', (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const GamePage()));
    await t.pumpAndSettle();
    await move(t, 'e2', 'e4');
    expect(board(t).turnAll, isFalse);
    expect(turnedPieces(t), 0);
    expect(find.byKey(const Key('table_top_strip')), findsNothing);
  });

  testWidgets('Figuren drehen: Brett bleibt, alle Figuren drehen sich', (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const GamePage(pieceFlip: true)));
    await t.pumpAndSettle();
    expect(board(t).flipped, isFalse);
    expect(turnedPieces(t), 0);

    await move(t, 'e2', 'e4');
    // Schwarz am Zug: Brett NICHT gespiegelt, aber alle 32 Figuren gedreht.
    expect(board(t).flipped, isFalse);
    expect(board(t).turnLabels, isFalse);
    expect(turnedPieces(t), 32);
    expect(find.byKey(const Key('table_top_strip')), findsNothing);

    await move(t, 'e7', 'e5');
    expect(board(t).flipped, isFalse);
    expect(turnedPieces(t), 0);
  });

  test('Figuren drehen wird gespeichert', () {
    expect(GameSettings.fromJson(
            const GameSettings(mode: GameMode.local, pieceFlip: true).toJson())
        .pieceFlip, isTrue);
  });
}
