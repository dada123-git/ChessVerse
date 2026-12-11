import 'package:material_ui/material_ui.dart';

import '../play/game_setup_page.dart';

/// Neue Partie mit vorausgewähltem Gegner „Computer“.
class ComputerSetupPage extends StatelessWidget {
  const ComputerSetupPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const GameSetupPage(opponent: Opponent.computer);
}
