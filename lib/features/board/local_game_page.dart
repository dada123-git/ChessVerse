import 'package:material_ui/material_ui.dart';

import '../play/game_setup_page.dart';

/// Neue Partie mit vorausgewähltem Gegner „Freund am selben Gerät“.
class LocalGamePage extends StatelessWidget {
  const LocalGamePage({super.key, this.chess960 = false});

  final bool chess960;

  @override
  Widget build(BuildContext context) =>
      GameSetupPage(opponent: Opponent.local, chess960: chess960);
}
