import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/analysis/pgn_import.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/settings/app_settings.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

/// Prüft die englische Oberfläche (Phase 6.9).
void main() {
  setUp(() async {
    SettingsService.instance = SettingsService(MemoryStore());
    await SettingsService.instance.update(
      (s) => s.copyWith(language: AppLanguage.en),
    );
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsEn();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance =
        AnalysisService(MemoryStore(), autoAnalyze: false);
  });

  tearDown(() => AppStrings.current = const StringsDe());

  test('Notation wird auf Englisch umgestellt', () {
    expect(san('Sf3'), 'Nf3');
    expect(san('Lxe5+'), 'Bxe5+');
    expect(san('Tad1'), 'Rad1');
    expect(san('Dxd8#'), 'Qxd8#');
    expect(san('exd8=D+'), 'exd8=Q+');
    expect(san('0-0-0'), 'O-O-O');
    expect(san('e4'), 'e4');
    AppStrings.current = const StringsDe();
    expect(san('Sf3'), 'Sf3');
  });

  test('Texte und Fehlermeldungen auf Englisch', () {
    expect(PieceColor.white.label, 'White');
    expect(GameEndReason.checkmate.label, 'Checkmate');
    expect(
      () => importGame(''),
      throwsA(isA<ImportException>()
          .having((e) => e.message, 'message', 'The field is empty.')),
    );
  });

  test('Standardname „Spieler“ heißt auf Englisch „Player“', () {
    final p = AppData.instance.profile;
    expect(p.name, 'Spieler');
    expect(p.displayName, 'Player');
    expect(p.initial, 'P');
    AppStrings.current = const StringsDe();
    expect(p.displayName, 'Spieler');
    expect(p.copyWith(name: 'Anna').displayName, 'Anna');
  });

  testWidgets('App startet auf Englisch, alle Tabs ohne Fehler', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChessVerseApp());
    await tester.pumpAndSettle();
    for (final tab in ['play', 'learn', 'career', 'profile', 'home']) {
      await tester.tap(find.byKey(Key('nav_$tab')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Profile'), findsWidgets);
  });
}
