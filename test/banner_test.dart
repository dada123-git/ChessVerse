import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/achievements/royal_achievements.dart';
import 'package:chessverse/features/banner/banner_editor_page.dart';
import 'package:chessverse/features/banner/banner_model.dart';
import 'package:chessverse/features/banner/royal_banner.dart';
import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/features/rating/royal_rank.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

BannerProgress _p({int ach = 0, int games = 0, int wins = 0, int streak = 0, RoyalRank? rank}) =>
    BannerProgress(achievements: ach, games: games, wins: wins, bestStreak: streak, reachedRank: rank);

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    AppData.instance = AppData(MemoryStore());
  });

  test('Editionen nach Erfolgen', () {
    expect(editionFor(0), Rarity.common);
    expect(editionFor(4), Rarity.common);
    expect(editionFor(5), Rarity.rare);
    expect(editionFor(10), Rarity.epic);
    expect(editionFor(15), Rarity.legendary);
    expect(editionFor(20), Rarity.mythic);
  });

  test('Kollektionen: viele ohne hohe Elo erreichbar', () {
    final fresh = _p();
    expect([for (final s in BannerStyle.values) if (s.unlocked(fresh)) s],
        [BannerStyle.royalLuxury, BannerStyle.classic]);
    // Niedrige Elo, aber fleißig: 16 Erfolge, 7-Tage-Serie, Siege.
    final busy = _p(ach: 16, games: 300, wins: 120, streak: 7, rank: RoyalRank.copper);
    expect(BannerStyle.imperial.unlocked(busy), isTrue);
    expect(BannerStyle.obsidian.unlocked(busy), isTrue);
    expect(BannerStyle.legend.unlocked(busy), isFalse);
    // Oder über den Rang.
    expect(BannerStyle.crystal.unlocked(_p(rank: RoyalRank.diamond)), isTrue);
    expect(BannerStyle.legend.unlocked(_p(rank: RoyalRank.legend)), isTrue);
  });

  test('Rahmen: Kupfer immer, sonst höchster je erreichter Rang', () {
    expect(frameUnlocked(RoyalRank.copper, _p()), isTrue);
    expect(frameUnlocked(RoyalRank.bronze, _p()), isFalse);
    expect(frameUnlocked(RoyalRank.gold, _p(rank: RoyalRank.platinum)), isTrue);
    expect(frameUnlocked(RoyalRank.emerald, _p(rank: RoyalRank.platinum)), isFalse);
  });

  test('Auflösen: Gesperrtes fällt zurück, max. 3 Erfolge', () {
    const c = BannerConfig(
      style: BannerStyle.legend,
      frame: RoyalRank.master,
      motif: BannerMotif.queen,
      crest: BannerCrest.crown,
      edition: Rarity.mythic,
      achievements: ['first_move', 'nope', 'first_victory'],
    );
    final r = c.resolve(_p(ach: 2, rank: RoyalRank.silver), {'first_move', 'first_victory'});
    expect(r.style, BannerStyle.royalLuxury);
    expect(r.frame, RoyalRank.silver);
    expect(r.motif, BannerMotif.knight);
    expect(r.crest, BannerCrest.tower);
    expect(r.edition, Rarity.common);
    expect([for (final a in r.achievements) a.id], ['first_move', 'first_victory']);
  });

  test('JSON hin und zurück, Unbekanntes wird ignoriert', () {
    const c = BannerConfig(
      style: BannerStyle.artDeco,
      frame: RoyalRank.gold,
      motif: BannerMotif.rook,
      crest: BannerCrest.lion,
      edition: Rarity.rare,
      achievements: ['a', 'b', 'c'],
    );
    final back = BannerConfig.fromJson(c.toJson());
    expect(back.toJson(), c.toJson());
    final junk = BannerConfig.fromJson({'style': 'x', 'frame': 7, 'achievements': [1, 'a', 'b', 'c', 'd']});
    expect(junk.style, BannerStyle.royalLuxury);
    expect(junk.frame, isNull);
    expect(junk.achievements, ['a', 'b', 'c']);
  });

  test('AppData speichert das Banner dauerhaft', () async {
    final store = MemoryStore();
    final d = AppData(store);
    await d.load();
    await d.saveBanner(const BannerConfig(style: BannerStyle.classic, motif: BannerMotif.king));
    final d2 = AppData(store);
    await d2.load();
    expect(d2.banner.style, BannerStyle.classic);
    expect(d2.banner.motif, BannerMotif.king);
  });

  testWidgets('Alle Kollektionen, Rahmen und Editionen zeichnen ohne Fehler', (tester) async {
    for (final w in [320.0, 1000.0]) {
      tester.view.physicalSize = Size(w, 6000);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.current,
        home: ListView(children: [
          for (final s in BannerStyle.values)
            for (final r in [RoyalRank.copper, RoyalRank.values[s.index]])
              RoyalBanner(
                banner: ResolvedBanner(
                  style: s,
                  frame: r,
                  motif: BannerMotif.values[s.index % 7],
                  crest: BannerCrest.values[s.index % 5],
                  edition: Rarity.values[s.index % 5],
                  achievements: kRoyalAchievements.take(3).toList(),
                ),
                info: BannerInfo(
                  profile: AppData.instance.profile,
                  rank: s.index.isEven ? r : null,
                  eloLabel: 'Blitz-Elo 1234',
                  provisional: false,
                ),
              ),
        ]),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    tester.view.reset();
  });

  testWidgets('Editor: Auswahl wird gespeichert, Gesperrtes nicht wählbar', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await AppData.instance.load();
    await tester.pumpWidget(MaterialApp(theme: AppTheme.current, home: const BannerEditorPage()));
    await tester.pump();
    expect(find.byKey(const Key('banner_preview')), findsOneWidget);
    await tester.tap(find.byKey(const Key('style_classic')));
    await tester.pump();
    expect(AppData.instance.banner.style, BannerStyle.classic);
    await tester.tap(find.byKey(const Key('style_legend')));
    await tester.pump();
    expect(AppData.instance.banner.style, BannerStyle.classic);
    await tester.tap(find.byKey(const Key('motif_king')));
    await tester.pump();
    expect(AppData.instance.banner.motif, BannerMotif.king);
    expect(AppData.instance.resolvedBanner.frame, RoyalRank.copper);
    expect(find.text('Noch keine Erfolge. Spiel eine Partie, dann kannst du hier welche zeigen.'),
        findsOneWidget);
    expect(AppData.instance.ratings[RatingCategory.computer].games, 0);
    expect(tester.takeException(), isNull);
  });
}
