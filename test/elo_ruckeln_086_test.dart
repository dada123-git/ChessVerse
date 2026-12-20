// 0.86: Coach-Stärke stimmt überall, keine Elo gegen Computer, ruhige
// Denk-Anzeige statt Dauer-Animation.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/core/widgets/calm_thinking.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/coach/coach_elo.dart';
import 'package:chessverse/features/coach/coach_service.dart';
import 'package:chessverse/features/coach/coaches.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/play/game_setup_page.dart';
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
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    CoachService.instance = CoachService(MemoryStore());
  });

  test('Coach 2000 spielt mit der stärksten Stufe', () {
    expect(coachEngineLevel(2000).number, 9);
    expect(coachEngineLevel(1800).number, 7);
    expect(coachEloFor(Persona.henrik.profile.elo).elo, 2000);
  });

  testWidgets('Henrik: Setup startet mit 2000, im Spiel steht dieselbe Stärke', (t) async {
    await t.binding.setSurfaceSize(const Size(1280, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await CoachService.instance.setPersona(Persona.henrik);
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: const GameSetupPage(opponent: Opponent.coach),
    ));
    await t.pumpAndSettle();
    final chip = t.widget<ChoiceChip>(find.byKey(const Key('coach_elo_2000')));
    expect(chip.selected, isTrue);
    expect(find.byKey(const Key('computer_rated')), findsNothing);

    await t.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: GamePage(
        computerLevel: coachEngineLevel(2000),
        coach: Persona.henrik,
        coachElo: 2000,
        humanColor: PieceColor.black,
      ),
    ));
    await t.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('2350'), findsNothing);
    expect(find.textContaining('1850'), findsNothing);
    expect(find.text('2000 Elo · Royal Diamond'), findsOneWidget);
    // Computer rechnet: ruhige Anzeige statt Lade-Kreis
    expect(find.byType(CalmThinking), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 20));
  });
}
