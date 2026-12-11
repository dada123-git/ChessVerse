import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_list_page.dart';
import '../../core/l10n/strings.dart';

class CareerPage extends StatelessWidget {
  const CareerPage({super.key});

  static List<MenuEntry> get entries => [
    MenuEntry(tx('Meine Karriere', 'My career'), Icons.workspace_premium_outlined,
        subtitle: tx('Status, Titel und Ziele', 'Status, titles and goals')),
    MenuEntry(tx('Nächstes Turnier', 'Next tournament'), Icons.flag_outlined,
        subtitle: tx('Dein nächster Auftritt', 'Your next appearance')),
    MenuEntry(tx('Turnierkalender', 'Tournament calendar'), Icons.calendar_month_outlined,
        subtitle: tx('Nationale und internationale Events', 'National and international events')),
    MenuEntry(tx('Rivalen', 'Rivals'), Icons.sports_kabaddi_outlined,
        subtitle: tx('Deine härtesten Gegner', 'Your toughest opponents')),
    MenuEntry(tx('Sponsoren', 'Sponsors'), Icons.handshake_outlined,
        subtitle: tx('Virtuelle Partner und Prämien', 'Virtual partners and rewards')),
    MenuEntry(tx('Karrierebilanz', 'Career record'), Icons.leaderboard_outlined,
        subtitle: tx('Erfolge und Weltrangliste', 'Achievements and world ranking')),
  ];

  @override
  Widget build(BuildContext context) =>
      MenuListPage(
        overline: 'Career World',
        title: tx('Karriere', 'Career'),
        subtitle: tx('Dein Weg vom Amateur zum virtuellen Großmeister.', 'Your path from amateur to virtual grandmaster.'),
        entries: entries,
      );
}
