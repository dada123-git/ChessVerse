import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_list_page.dart';
import '../board/local_game_page.dart';
import '../engine/computer_setup_page.dart';

class PlayPage extends StatelessWidget {
  const PlayPage({super.key});

  static const entries = [
    MenuEntry('Online spielen', Icons.public, subtitle: 'Gegen echte Spieler'),
    MenuEntry('Computergegner', Icons.smart_toy_outlined,
        subtitle: 'Offline, 9 Schwierigkeitsstufen', page: _computer),
    MenuEntry('Lokales Spiel', Icons.people_outline,
        subtitle: 'Zu zweit an einem Gerät', page: _localGame),
    MenuEntry('Turniere', Icons.emoji_events_outlined,
        subtitle: 'Turniere und Ligen'),
    MenuEntry('Schachvarianten', Icons.shuffle,
        subtitle: 'Chess960', page: _variants),
  ];

  static Widget _variants(BuildContext context) =>
      const LocalGamePage(chess960: true);
  static Widget _computer(BuildContext context) => const ComputerSetupPage();
  static Widget _localGame(BuildContext context) => const LocalGamePage();

  @override
  Widget build(BuildContext context) =>
      const MenuListPage(
        overline: 'Partie starten',
        title: 'Spielen',
        subtitle: 'Online, gegen den Computer oder zu zweit.',
        entries: entries,
      );
}
