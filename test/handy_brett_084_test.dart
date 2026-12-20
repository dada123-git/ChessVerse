import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/board/board_layout.dart';

/// 0.84: Brett auf dem Handy so breit wie möglich, beide Spielerzeilen sichtbar.
void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
  });

  test('Rechnung: kleines Handy nutzt fast die volle Breite', () {
    final l = BoardLayout.of(const BoxConstraints(maxWidth: 360, maxHeight: 504));
    expect(l.mode, BoardLayoutMode.portrait);
    expect(l.boardSize, greaterThanOrEqualTo(354));
  });

  for (final size in const [Size(360, 560), Size(390, 664), Size(412, 780)]) {
    testWidgets('Partie auf ${size.width.toInt()}x${size.height.toInt()}', (t) async {
      await t.binding.setSurfaceSize(size);
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(MaterialApp(
        theme: AppTheme.current,
        home: GamePage(computerLevel: EngineLevel.all[0], rated: false),
      ));
      await t.pumpAndSettle();
      final board = t.getRect(find.byKey(const Key('chess_board')));
      // ignore: avoid_print
      print('$size -> Brett ${board.width.toStringAsFixed(0)} px, unten bei ${board.bottom.toStringAsFixed(0)}');
      expect(board.width, greaterThanOrEqualTo(size.width - 6));
      // Spielerzeile unter dem Brett bleibt im Bild (ca. 46 px).
      expect(board.bottom + 40, lessThanOrEqualTo(size.height));
    });
  }
}
