import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_list_page.dart';
import '../board/local_game_page.dart';
import '../engine/computer_setup_page.dart';
import '../../core/l10n/strings.dart';

class PlayPage extends StatelessWidget {
  const PlayPage({super.key});

  static List<MenuEntry> get entries => [
    MenuEntry(tx('Online spielen', 'Play online'), Icons.public, subtitle: tx('Gegen echte Spieler', 'Against real players')),
    MenuEntry(tx('Computergegner', 'Computer opponent'), Icons.smart_toy_outlined,
        subtitle: tx('Offline, 9 Schwierigkeitsstufen', 'Offline, 9 difficulty levels'), page: _computer),
    MenuEntry(tx('Lokales Spiel', 'Local game'), Icons.people_outline,
        subtitle: tx('Zu zweit an einem Gerät', 'Two players, one device'), page: _localGame),
    MenuEntry(tx('Turniere', 'Tournaments'), Icons.emoji_events_outlined,
        subtitle: tx('Turniere und Ligen', 'Tournaments and leagues')),
    MenuEntry(tx('Schachvarianten', 'Chess variants'), Icons.shuffle,
        subtitle: 'Chess960', page: _variants),
  ];

  static Widget _variants(BuildContext context) =>
      const LocalGamePage(chess960: true);
  static Widget _computer(BuildContext context) => const ComputerSetupPage();
  static Widget _localGame(BuildContext context) => const LocalGamePage();

  @override
  Widget build(BuildContext context) =>
      MenuListPage(
        overline: tx('Partie starten', 'Start a game'),
        title: tx('Spielen', 'Play'),
        subtitle: tx('Online, gegen den Computer oder zu zweit.', 'Online, against the computer or with a friend.'),
        entries: entries,
      );
}
