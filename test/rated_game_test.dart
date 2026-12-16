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

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance =
        AnalysisService(MemoryStore(), autoAnalyze: false);
  });

  Future<void> open(WidgetTester t, {required bool rated}) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: GamePage(computerLevel: EngineLevel.all[0], rated: rated),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('Gewertet: kein Zurücknehmen, Aufgeben = Niederlage', (t) async {
    await open(t, rated: true);
    expect(find.byKey(const Key('undo_button')), findsNothing);
    expect(find.byKey(const Key('resign_button')), findsOneWidget);
    await t.tap(find.byKey(const Key('resign_button')));
    await t.pumpAndSettle();
    expect(find.text('Die Partie zählt als verloren.'), findsOneWidget);
    await t.tap(find.byKey(const Key('resign_confirm')));
    await t.pumpAndSettle();
    final r = AppData.instance.history.first;
    expect(r.result, '0-1');
    expect(r.settings.rated, isTrue);
    expect(find.byKey(const Key('unrated_text')), findsNothing);
  });

  testWidgets('Frei: Zurücknehmen da, zählt nicht für Elo', (t) async {
    await open(t, rated: false);
    expect(find.byKey(const Key('undo_button')), findsOneWidget);
    final before = AppData.instance.rating;
    await t.tap(find.byKey(const Key('resign_button')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('resign_confirm')));
    await t.pumpAndSettle();
    final r = AppData.instance.history.first;
    expect(r.settings.rated, isFalse);
    expect(AppData.instance.rating, before);
    expect(find.byKey(const Key('unrated_text')), findsOneWidget);
  });
}
