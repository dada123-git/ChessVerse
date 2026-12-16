import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/achievements/achievements_page.dart';
import 'package:chessverse/features/achievements/royal_achievements.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/lifetime_stats.dart';
import 'package:chessverse/features/storage/models.dart';

Future<GameRecord> _rec(AppData d, String id, String result,
        {GameMode mode = GameMode.computer, int? playMs, DateTime? ended}) =>
    d.recordFinished(
      id: id,
      settings: GameSettings(mode: mode, computerLevel: mode == GameMode.computer ? 3 : null),
      startFen: ChessPosition.initialFen,
      moves: const ['e2e4', 'e7e5'],
      pgn: '',
      result: result,
      reason: 'checkmate',
      startedAt: DateTime(2026, 12, 14),
      endedAt: ended,
      playMs: playMs,
    );

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
  });

  test('Genau die 20 Erfolge aus dem Auftrag, IDs eindeutig', () {
    expect(kRoyalAchievements, hasLength(20));
    expect(kRoyalAchievements.map((a) => a.id).toSet(), hasLength(20));
    expect(kRoyalAchievements.map((a) => a.name), [
      'First Move', 'Rising Player', 'Chess Veteran', 'Royal Warrior', 'Eternal Player',
      'First Victory', 'Victory Hunter', 'Champion', 'Conqueror', 'Unstoppable',
      'Dedicated Mind', 'Chess Enthusiast', 'True Passion',
      'Royal Loyalty', 'Loyal Knight', 'Eternal Loyalty',
      'Golden Mind', 'Diamond Mind', 'Imperial Mind', 'Living Legend',
    ]);
  });

  test('Schwellen werden richtig gemessen', () {
    final l = LifetimeStats(
      games: 100,
      wins: 25,
      playMs: 5 * 3600000,
      days: {20261201, 20261202, 20261203, 20261204, 20261205, 20261206, 20261207},
      bestOnlineWinStreak: 10,
    );
    final r = RatingBook();
    r.setOnline(RatingCategory.blitz, rating: 1450, rd: 60, games: 40, peak: 1450);
    final got = newlyReached(const {}, l, r).map((a) => a.id).toSet();
    expect(got, {
      'first_move', 'rising_player', 'chess_veteran',
      'first_victory', 'victory_hunter', 'unstoppable',
      'dedicated_mind', 'royal_loyalty', 'golden_mind',
    });
  });

  test('Vorläufige Online-Elo zählt nicht, Zu-zweit zählt nicht als Partie', () async {
    final d = AppData(MemoryStore());
    d.ratings.setOnline(RatingCategory.bullet, rating: 2100, rd: 300, games: 3);
    await _rec(d, 'l', '1-0', mode: GameMode.local);
    expect(d.unlocked, isEmpty);
    await _rec(d, 'c', '1-0');
    expect(d.unlocked.keys.toSet(), {'first_move', 'first_victory'});
    expect(d.recentlyUnlocked.map((a) => a.id).toSet(), {'first_move', 'first_victory'});
  });

  test('Freigeschaltet bleibt freigeschaltet (gespeichert)', () async {
    final store = MemoryStore();
    final d = AppData(store);
    await _rec(d, 'a', '1-0');
    final t = d.unlocked['first_move'];
    final again = AppData(store);
    await again.load();
    expect(again.unlocked['first_move']!.isAtSameMomentAs(t!), isTrue);
    // Zweite Partie: nichts Neues
    await again.recordFinished(
      id: 'b',
      settings: const GameSettings(mode: GameMode.computer, computerLevel: 3),
      startFen: ChessPosition.initialFen,
      moves: const ['e2e4', 'e7e5'],
      pgn: '',
      result: '0-1',
      reason: 'checkmate',
      startedAt: DateTime(2026, 12, 14),
    );
    expect(again.recentlyUnlocked, isEmpty);
  });

  testWidgets('Erfolgsseite zeigt die 20, Partie-Ende zeigt neue', (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const GamePage()));
    await t.pumpAndSettle();
    for (final (a, b) in [('e2', 'e4'), ('e7', 'e5')]) {
      await t.tap(find.byKey(Key('square_$a')));
      await t.pump();
      await t.tap(find.byKey(Key('square_$b')));
      await t.pumpAndSettle();
    }
    // Zu zweit: kein Erfolg für „Partien“
    await t.tap(find.byKey(const Key('resign_button')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('resign_confirm')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('new_achievement_first_move')), findsNothing);

    // Gegen den Computer gewonnen (Aufgabe des Computers simuliert)
    await _rec(AppData.instance, 'x', '1-0');
    await t.binding.setSurfaceSize(const Size(500, 4000));
    await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const AchievementsPage()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('royal_first_move')), findsOneWidget);
    expect(find.byKey(const Key('unlocked_first_move')), findsOneWidget);
    expect(find.byKey(const Key('unlocked_champion')), findsNothing);
    expect(find.text('2 von 20 Erfolgen'), findsOneWidget);
  });
}
