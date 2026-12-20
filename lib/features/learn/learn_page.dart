import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_list_page.dart';
import '../../core/l10n/strings.dart';
import '../puzzles/puzzle_hub_page.dart';
import '../academy/academy_page.dart';
import '../coach/coach_page.dart';
import '../library/library_page.dart';
import '../analysis/import_game_page.dart';
import '../home/showcase_widgets.dart';
import '../academy/academy_service.dart';
import '../academy/academy_content.dart';
import '../puzzles/puzzle_service.dart';
import '../../core/widgets/feature_tile.dart';
import '../treasury/treasury_widgets.dart';
import '../flashcards/flashcards_page.dart';

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  static List<MenuEntry> get entries => [
    MenuEntry(tx('Schachakademie', 'Chess academy'), Icons.school_outlined,
        subtitle: tx('Kurse vom Anfänger bis Fortgeschritten', 'Courses from beginner to advanced'),
        page: (_) => const AcademyPage()),
    MenuEntry(tx('Persönlicher Trainer', 'Personal coach'), Icons.support_agent,
        subtitle: tx('Tages- und Wochenplan, Chess DNA, Second Chance',
            'Daily and weekly plan, Chess DNA, Second Chance'),
        page: (_) => const CoachPage()),
    MenuEntry(tx('Taktikrätsel', 'Tactics puzzles'), Icons.extension_outlined,
        subtitle: tx('Tagesrätsel, Matt, Taktik, Zeit-Challenge',
            'Daily puzzle, mates, tactics, time challenge'),
        page: (_) => const PuzzleHubPage()),
    MenuEntry(tx('Partieanalyse', 'Game analysis'), Icons.analytics_outlined,
        subtitle: tx('Jeder Zug verständlich erklärt', 'Every move clearly explained'),
        page: (_) => const ImportGamePage()),
    MenuEntry(tx('Schatzkammer', 'Treasury'), Icons.diamond_outlined,
        subtitle: tx('Deine besten Züge als Bildkarten zum Teilen', 'Your best moves as picture cards to share'),
        page: (_) => const TreasuryPage()),
    MenuEntry(tx('Eröffnungs-Karteikarten', 'Opening flashcards'), Icons.style_outlined,
        subtitle: tx('Eröffnungen lernen wie Vokabeln', 'Learn openings like vocabulary'),
        page: (_) => const FlashcardsPage()),
    MenuEntry(tx('Bibliothek', 'Library'), Icons.menu_book_outlined,
        subtitle: tx('Eröffnungen, Begriffe, Klassiker, Repertoire',
            'Openings, terms, classics, repertoire'),
        page: (_) => const LibraryPage()),
  ];

  @override
  Widget build(BuildContext context) =>
      MenuListPage(
        overline: tx('Schachakademie', 'Chess academy'),
        title: tx('Lernen', 'Learn'),
        subtitle: tx('Vom ersten Zug bis zur Meisterklasse.', 'From your first move to master class.'),
        entries: entries,
        sectionTitle: tx('Bereiche', 'Areas'),
        hero: ListenableBuilder(
          listenable: Listenable.merge([AcademyService.instance, PuzzleService.instance]),
          builder: (context, _) {
            final a = AcademyService.instance;
            final ps = PuzzleService.instance.stats;
            final total = learningPaths.fold<int>(
                0, (n, p) => n + p.courses.fold<int>(0, (m, c) => m + c.lessons.length));
            final done = a.lessons.length;
            return HeroBanner(
              key: const Key('learn_hero'),
              overline: tx('Dein Lernstand', 'Your progress'),
              title: tx('$done von $total Lektionen', '$done of $total lessons'),
              text: tx('Kleine Schritte jeden Tag bringen am meisten.',
                  'Small steps every day get you furthest.'),
              stats: [
                StatCell(Icons.extension_outlined, '${ps.solved}', tx('Rätsel gelöst', 'Puzzles solved')),
                StatCell(Icons.trending_up, '${ps.rating}', tx('Rätselwertung', 'Puzzle rating')),
                StatCell(Icons.verified_outlined, '${a.certificates.length}', tx('Zertifikate', 'Certificates')),
              ],
              actions: [
                GhostButton(
                  label: done == 0 ? tx('Erste Lektion', 'First lesson') : tx('Weiterlernen', 'Continue'),
                  icon: Icons.school_outlined,
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const AcademyPage())),
                ),
              ],
              side: ProgressRing(value: total == 0 ? 0 : done / total),
              compactSide: true,
            );
          },
        ),
        footer: const [
          TileGrid(minTileWidth: 380, children: [DailyPuzzleCard(), TipOfTheDayCard()]),
        ],
      );
}
