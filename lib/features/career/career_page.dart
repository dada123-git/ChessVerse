import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_list_page.dart';

class CareerPage extends StatelessWidget {
  const CareerPage({super.key});

  static const entries = [
    MenuEntry('Meine Karriere', Icons.workspace_premium_outlined,
        subtitle: 'Status, Titel und Ziele'),
    MenuEntry('Nächstes Turnier', Icons.flag_outlined,
        subtitle: 'Dein nächster Auftritt'),
    MenuEntry('Turnierkalender', Icons.calendar_month_outlined,
        subtitle: 'Nationale und internationale Events'),
    MenuEntry('Rivalen', Icons.sports_kabaddi_outlined,
        subtitle: 'Deine härtesten Gegner'),
    MenuEntry('Sponsoren', Icons.handshake_outlined,
        subtitle: 'Virtuelle Partner und Prämien'),
    MenuEntry('Karrierebilanz', Icons.leaderboard_outlined,
        subtitle: 'Erfolge und Weltrangliste'),
  ];

  @override
  Widget build(BuildContext context) =>
      const MenuListPage(
        overline: 'Career World',
        title: 'Karriere',
        subtitle: 'Dein Weg vom Amateur zum virtuellen Großmeister.',
        entries: entries,
      );
}
