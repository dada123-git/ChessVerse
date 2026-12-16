import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/profile/stats_page.dart';
import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/lifetime_stats.dart';
import 'package:chessverse/features/storage/models.dart';

Future<GameRecord> _rec(
  AppData d,
  String id,
  String result, {
  GameMode mode = GameMode.computer,
  int moves = 2,
  DateTime? ended,
  int? playMs,
  bool rated = true,
}) => d.recordFinished(
  id: id,
  settings: GameSettings(
    mode: mode,
    computerLevel: mode == GameMode.computer ? 4 : null,
    rated: rated,
  ),
  startFen: ChessPosition.initialFen,
  moves: List.filled(moves, 'e2e4'),
  pgn: '',
  result: result,
  reason: 'checkmate',
  startedAt: (ended ?? DateTime(2026, 12, 14, 12)).subtract(const Duration(minutes: 10)),
  endedAt: ended ?? DateTime(2026, 12, 14, 12),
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

  group('Dauerhafte Zähler', () {
    test('Partien, Siege, zu zweit getrennt, Spielzeit, nur gültige', () async {
      final d = AppData(MemoryStore());
      await _rec(d, 'a', '1-0', playMs: 60000);
      await _rec(d, 'b', '0-1', playMs: 30000);
      await _rec(d, 'c', '1-0', mode: GameMode.local, playMs: 120000);
      await _rec(d, 'd', '1-0', moves: 1); // ungültig: nur ein Zug
      final l = d.lifetime;
      expect(l.games, 2);
      expect(l.wins, 1);
      expect(l.localGames, 1);
      expect(l.playMs, 210000);
      // gleiche Partie nochmal: zählt nicht doppelt
      await _rec(d, 'a', '1-0', playMs: 60000);
      expect(l.games, 2);
      expect(l.playMs, 210000);
    });

    test('Alte Partien ohne Messung: Schätzung höchstens 45 Minuten', () async {
      final d = AppData(MemoryStore());
      final r = await _rec(d, 'a', '1-0');
      expect(r.playMs, isNull);
      expect(r.playTimeMs, 10 * 60000);
    });

    test('Serien: aktuell und beste, über Monatsgrenze', () {
      final s = LifetimeStats(days: {20261129, 20261130, 20261201, 20261205, 20261206});
      expect(s.bestStreak, 3);
      expect(s.currentStreak(DateTime(2026, 12, 6, 20)), 2);
      expect(s.currentStreak(DateTime(2026, 12, 7, 9)), 2); // heute noch offen
      expect(s.currentStreak(DateTime(2026, 12, 8, 9)), 0);
    });

    test('Online-Siegesserie nur gewertete Online-Partien', () async {
      final d = AppData(MemoryStore());
      Future<void> online(String id, String res, {bool rated = true}) =>
          _rec(d, id, res, mode: GameMode.online, rated: rated);
      await online('o1', '1-0');
      await online('o2', '1-0');
      await online('o3', '1-0', rated: false); // zählt nicht für die Serie
      expect(d.lifetime.onlineWinStreak, 2);
      await online('o4', '0-1');
      expect(d.lifetime.onlineWinStreak, 0);
      expect(d.lifetime.bestOnlineWinStreak, 2);
    });

    test('Speichern und Umstieg aus dem Verlauf', () async {
      final store = MemoryStore();
      final d = AppData(store);
      await _rec(d, 'a', '1-0', playMs: 5000);
      final again = AppData(store);
      await again.load();
      expect(again.lifetime.games, 1);
      expect(again.lifetime.playMs, 5000);
      final rebuilt = LifetimeStats.fromHistory(d.history);
      expect(rebuilt.games, 1);
      expect(rebuilt.isCounted('a'), isTrue);
    });
  });

  testWidgets('Statistik: Elo-Bereich, Kategorie wechseln, Aktivität', (t) async {
    await t.binding.setSurfaceSize(const Size(420, 3000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final d = AppData.instance;
    await _rec(d, 'a', '1-0', playMs: 3600000 + 5 * 60000);
    await _rec(d, 'b', '0-1');
    d.ratings.setOnline(RatingCategory.blitz,
        rating: 1405, rd: 70, games: 30, peak: 1450, last: DateTime.now());
    await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const StatsPage()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('rating_history')), findsOneWidget);
    expect(find.text('1 Std. 15 Min.'), findsOneWidget);
    expect(find.byKey(const Key('elo_gained')), findsOneWidget);
    // Blitz hat die meisten Partien -> zuerst gezeigt
    expect(
      t.widget<Text>(find.byKey(const Key('elo_current'))).data,
      '1405',
    );
    await t.tap(find.byKey(const Key('elo_tab_computer')));
    await t.pumpAndSettle();
    expect(
      t.widget<Text>(find.byKey(const Key('elo_current'))).data,
      '${d.rating}',
    );
    expect(find.text('Letzte Partien'), findsOneWidget);
  });

  testWidgets('Partie misst die Spielzeit', (t) async {
    await t.binding.setSurfaceSize(const Size(500, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const GamePage()));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('square_e2')));
    await t.pump();
    await t.tap(find.byKey(const Key('square_e4')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('resign_button')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('resign_confirm')));
    await t.pumpAndSettle();
    final r = AppData.instance.history.first;
    expect(r.playMs, isNotNull);
    expect(r.isValid, isFalse); // nur ein Zug: zählt nicht für Serien
  });
}
