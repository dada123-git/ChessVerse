import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_list_page.dart';

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  static const entries = [
    MenuEntry('Schachakademie', Icons.school_outlined,
        subtitle: 'Kurse vom Anfänger bis Fortgeschritten'),
    MenuEntry('Persönlicher Trainer', Icons.support_agent,
        subtitle: 'Pläne und Tipps für dein Niveau'),
    MenuEntry('Taktikrätsel', Icons.extension_outlined,
        subtitle: 'Täglich neue Aufgaben'),
    MenuEntry('Partieanalyse', Icons.analytics_outlined,
        subtitle: 'Jeder Zug verständlich erklärt'),
    MenuEntry('Bibliothek', Icons.menu_book_outlined,
        subtitle: 'Eröffnungen, Strategien, Klassiker'),
  ];

  @override
  Widget build(BuildContext context) =>
      const MenuListPage(
        overline: 'Schachakademie',
        title: 'Lernen',
        subtitle: 'Vom ersten Zug bis zur Meisterklasse.',
        entries: entries,
      );
}
