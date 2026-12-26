import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/rating/glicko.dart';
import 'package:chessverse/features/rating/ranks_page.dart';
import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/features/rating/royal_rank.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    AppData.instance = AppData(MemoryStore());
  });

  test('Grenzen laut Tabelle', () {
    expect(RoyalRank.forElo(0), RoyalRank.copper);
    expect(RoyalRank.forElo(999), RoyalRank.copper);
    expect(RoyalRank.forElo(1000), RoyalRank.bronze);
    expect(RoyalRank.forElo(1199), RoyalRank.bronze);
    expect(RoyalRank.forElo(1200), RoyalRank.silver);
    expect(RoyalRank.forElo(1400), RoyalRank.gold);
    expect(RoyalRank.forElo(1600), RoyalRank.platinum);
    expect(RoyalRank.forElo(1800), RoyalRank.emerald);
    expect(RoyalRank.forElo(2000), RoyalRank.diamond);
    expect(RoyalRank.forElo(2200), RoyalRank.master);
    expect(RoyalRank.forElo(2400), RoyalRank.imperial);
    expect(RoyalRank.forElo(2599), RoyalRank.imperial);
    expect(RoyalRank.forElo(2600), RoyalRank.legend);
    expect(RoyalRank.forElo(3200), RoyalRank.legend);
    expect([for (final r in RoyalRank.values) r.numeral],
        ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X']);
    expect(RoyalRank.bronze.rangeText, '1000–1199');
    expect(RoyalRank.legend.title, 'ChessRegent Legend');
  });

  test('Fortschritt zum nächsten Rang', () {
    expect(rankProgress(1300), (0.5, 100));
    expect(rankProgress(2700), (1.0, 0));
    expect(rankProgress(400).$1, 0.0);
  });

  test('Vorläufig = ohne Rang, öffentlich nur Online, Computer separat', () {
    final b = RatingBook();
    final now = DateTime(2026, 12, 14);
    b.setOnline(RatingCategory.blitz, rating: 1450, rd: 80, games: 4, last: now);
    expect(rankOf(b[RatingCategory.blitz], now), isNull); // < 10 Partien
    expect(publicRank(b, now), isNull);
    b.setOnline(RatingCategory.blitz, rating: 1450, rd: 80, games: 12, last: now);
    b.setOnline(RatingCategory.rapid, rating: 1620, rd: 90, games: 30, last: now);
    b.setOnline(RatingCategory.bullet, rating: 1900, rd: 200, games: 30, last: now); // unsicher
    expect(publicRank(b, now), (RatingCategory.rapid, RoyalRank.platinum));
    // Computer zählt nicht für den öffentlichen Rang.
    final c = b[RatingCategory.computer];
    c.value = const GlickoValue(2300, 60);
    c.games = 40;
    c.last = now;
    expect(rankOf(c, now), RoyalRank.master);
    expect(publicRank(b, now)!.$2, RoyalRank.platinum);
  });

  test('Belohnungen bleiben nach Abstieg (Rekord zählt)', () {
    final b = RatingBook();
    final now = DateTime(2026, 12, 14);
    b.setOnline(RatingCategory.blitz, rating: 1380, rd: 60, games: 50, peak: 1612, last: now);
    expect(rankOf(b[RatingCategory.blitz], now), RoyalRank.silver);
    expect(highestReachedRank(b), RoyalRank.platinum);
    expect(rankRewardUnlocked(b, RoyalRank.gold), isTrue);
    expect(rankRewardUnlocked(b, RoyalRank.emerald), isFalse);
    expect(highestReachedRank(RatingBook()), isNull);
  });

  testWidgets('Rangseite zeigt alle zehn Ränge', (tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.current, home: const RanksPage()));
    await tester.pump();
    expect(find.text('Noch ohne Online-Rang'), findsOneWidget);
    for (final r in RoyalRank.values) {
      expect(find.byKey(Key('rank_${r.name}')), findsOneWidget);
      expect(find.byKey(Key('rank_locked_${r.name}')), findsOneWidget);
    }
    expect(find.byKey(const Key('cat_rank_blitz')), findsOneWidget);
    expect(find.byKey(const Key('cat_rank_rapid')), findsOneWidget);
    expect(find.byKey(const Key('cat_rank_bullet')), findsNothing);
    expect(find.byKey(const Key('cat_rank_computer')), findsNothing);
    expect(find.text('1200'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Badges zeichnen in allen Größen ohne Fehler', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: Wrap(children: [
        for (final s in [16.0, 40.0, 96.0]) ...[
          RankBadge(rank: null, size: s),
          for (final r in RoyalRank.values) ...[
            RankBadge(rank: r, size: s),
            RankBadge(rank: r, size: s, locked: true),
          ],
        ],
      ]),
    ));
    expect(tester.takeException(), isNull);
  });
}
