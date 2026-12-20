import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  late SilentSoundBackend sounds;
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    sounds = SilentSoundBackend();
    SoundService.instance = SoundService(sounds);
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    GamePage.endPauseMs = 3500;
  });
  tearDown(() => GamePage.endPauseMs = null);

  testWidgets('Nach Matt bleibt das Brett 3,5 s sichtbar, dann kommt das Ergebnis', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const GamePage()));
    await t.pumpAndSettle();
    Future<void> move(String from, String to) async {
      await t.tap(find.byKey(Key('square_$from')));
      await t.pump();
      await t.tap(find.byKey(Key('square_$to')));
      await t.pump(const Duration(milliseconds: 400));
    }

    await move('f2', 'f3');
    await move('e7', 'e5');
    await move('g2', 'g4');
    await move('d8', 'h4');
    expect(find.byKey(const Key('end_pause_banner')), findsOneWidget);
    expect(find.byKey(const Key('game_result_text')), findsNothing);
    expect(sounds.played, contains(GameSound.win));
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('end_pause_banner')), findsNothing);
    expect(find.byKey(const Key('game_result_text')), findsOneWidget);
  });
}
