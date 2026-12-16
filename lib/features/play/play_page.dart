import 'package:material_ui/material_ui.dart';
import '../rating/rating_book.dart';
import '../rating/rating_widgets.dart';

import '../../core/widgets/menu_list_page.dart';
import '../board/local_game_page.dart';
import '../engine/computer_setup_page.dart';
import '../../core/l10n/strings.dart';
import '../online/online_hub_page.dart';
import '../online/online_alerts.dart';
import '../online/online_service.dart';
import '../../core/theme/app_colors.dart';
import '../competition/competition_page.dart';
import '../home/showcase_widgets.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import '../board/chess_position.dart';

class PlayPage extends StatelessWidget {
  const PlayPage({super.key});

  static List<MenuEntry> get entries => [
    MenuEntry(tx('Online spielen', 'Play online'), Icons.public, subtitle: OnlineService.instance.configured
            ? tx('Gegen echte Spieler, mit Freunden und Clans', 'Against real players, with friends and clans')
            : tx('Gegen echte Spieler (bald online)', 'Against real players (coming soon)'),
        trailing: AlertBadge(
          AlertKind.total,
          fallback: Icon(Icons.chevron_right, color: AppColors.gold.withValues(alpha: 0.7)),
        ),
        page: (_) => const OnlineHubPage()),
    MenuEntry(tx('Computergegner', 'Computer opponent'), Icons.smart_toy_outlined,
        subtitle: tx('Offline, 9 Schwierigkeitsstufen', 'Offline, 9 difficulty levels'), page: _computer),
    MenuEntry(tx('Lokales Spiel', 'Local game'), Icons.people_outline,
        subtitle: tx('Zu zweit an einem Gerät', 'Two players, one device'), page: _localGame),
    MenuEntry(tx('Turniere', 'Tournaments'), Icons.emoji_events_outlined,
        subtitle: tx('Wettkampfzentrum: Schweizer System, Rundenturnier, Arena',
            'Competition centre: Swiss, round robin, arena'),
        page: (_) => const CompetitionPage()),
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
        sectionTitle: tx('Spielarten', 'Ways to play'),
        hero: ListenableBuilder(
          listenable: AppData.instance,
          builder: (context, _) {
            final d = AppData.instance;
            final games = d.history.where((r) => r.settings.mode == GameMode.computer).toList();
            final wins = games.where((r) => r.playerScore == 1).length;
            return HeroBanner(
              key: const Key('play_hero'),
              overline: tx('Deine Spielstärke', 'Your strength'),
              title: tx('Computer-Elo ${eloText(d.ratings[RatingCategory.computer])}',
                  'Computer Elo ${eloText(d.ratings[RatingCategory.computer])}'),
              text: tx('Gewertet nach dem Glicko-System. Ohne Zurücknehmen zählt jede Partie gegen den Computer.',
                  'Rated with the Glicko system. Every computer game without take-backs counts.'),
              stats: [
                StatCell(Icons.sports_esports_outlined, '${d.history.length}', tx('Partien', 'Games')),
                StatCell(Icons.emoji_events_outlined, '$wins', tx('Siege', 'Wins')),
                StatCell(Icons.local_fire_department_outlined, '${d.streakDays()}', tx('Tage Serie', 'Day streak')),
              ],
              actions: [
                GhostButton(
                  label: tx('Schnellpartie', 'Quick game'),
                  icon: Icons.bolt,
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const ComputerSetupPage())),
                ),
                GhostButton(
                  label: tx('Turnier', 'Tournament'),
                  icon: Icons.emoji_events_outlined,
                  onPressed: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const CompetitionPage())),
                ),
              ],
              side: MiniBoard(position: ChessPosition.initial(), size: 150),
            );
          },
        ),
        footer: const [RecentGamesCard(limit: 5)],
      );
}
