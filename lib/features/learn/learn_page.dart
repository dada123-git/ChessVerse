import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_list_page.dart';
import '../../core/l10n/strings.dart';

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  static List<MenuEntry> get entries => [
    MenuEntry(tx('Schachakademie', 'Chess academy'), Icons.school_outlined,
        subtitle: tx('Kurse vom Anfänger bis Fortgeschritten', 'Courses from beginner to advanced')),
    MenuEntry(tx('Persönlicher Trainer', 'Personal coach'), Icons.support_agent,
        subtitle: tx('Pläne und Tipps für dein Niveau', 'Plans and tips for your level')),
    MenuEntry(tx('Taktikrätsel', 'Tactics puzzles'), Icons.extension_outlined,
        subtitle: tx('Täglich neue Aufgaben', 'New puzzles every day')),
    MenuEntry(tx('Partieanalyse', 'Game analysis'), Icons.analytics_outlined,
        subtitle: tx('Jeder Zug verständlich erklärt', 'Every move clearly explained')),
    MenuEntry(tx('Bibliothek', 'Library'), Icons.menu_book_outlined,
        subtitle: tx('Eröffnungen, Strategien, Klassiker', 'Openings, strategy, classics')),
  ];

  @override
  Widget build(BuildContext context) =>
      MenuListPage(
        overline: tx('Schachakademie', 'Chess academy'),
        title: tx('Lernen', 'Learn'),
        subtitle: tx('Vom ersten Zug bis zur Meisterklasse.', 'From your first move to master class.'),
        entries: entries,
      );
}
