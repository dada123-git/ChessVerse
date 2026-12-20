import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/coach/coach_service.dart';
import 'package:chessverse/features/coach/coaches.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/settings/app_settings.dart';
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

  test('9 Trainer mit vollständigem Profil und allen Spezialgebieten', () {
    expect(Persona.values, hasLength(9));
    final specs = {for (final p in Persona.values) p.profile.specialty};
    expect(specs, CoachSpecialty.values.toSet());
    for (final p in Persona.values) {
      final c = p.profile;
      expect(c.elo, inInclusiveRange(100, 2600));
      expect(c.level, inInclusiveRange(1, 9));
      expect(c.personality, isNotEmpty);
      expect(c.playStyle, isNotEmpty);
      expect(c.speech, isNotEmpty);
      for (final m in CoachMoment.values) {
        expect(coachComment(p, m), isNotEmpty);
      }
      expect(p.tipFor(null), isNotEmpty);
    }
  });

  test('Besiegte Trainer und Stimme werden gespeichert', () async {
    final store = MemoryStore();
    final s = CoachService(store);
    await s.recordBeaten(Persona.nika);
    final t = CoachService(store);
    await t.load();
    expect(t.beaten, contains('nika'));
    final a = const AppSettings().copyWith(coachVoice: false, coachVolume: 0.3);
    final b = AppSettings.fromJson(a.toJson());
    expect(b.coachVoice, isFalse);
    expect(b.coachVolume, 0.3);
  });

  Future<void> open(WidgetTester t, {required bool rated}) async {
    await t.binding.setSurfaceSize(const Size(500, 1100));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: GamePage(computerLevel: EngineLevel.all[0], coach: Persona.vera, rated: rated),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('Trainer als Gegner: Begrüßung, immer Trainingspartie ohne Elo', (t) async {
    // Seit 0.86 gibt es gegen Coaches keine Elo: auch „rated“ wird Training.
    await open(t, rated: true);
    expect(find.byKey(const Key('coach_panel')), findsOneWidget);
    expect(find.byKey(const Key('coach_avatar_vera')), findsWidgets);
    expect(find.textContaining('Meisterin Vera'), findsWidgets);
    expect(find.byKey(const Key('coach_hint')), findsOneWidget);
  });

  testWidgets('Freie Partie: Trainer gibt einen Tipp', (t) async {
    await open(t, rated: false);
    expect(find.byKey(const Key('coach_hint')), findsOneWidget);
    await t.tap(find.byKey(const Key('coach_hint')));
    await t.pumpAndSettle();
    expect(find.textContaining('Hinweis 1/4'), findsOneWidget);
  });
}
