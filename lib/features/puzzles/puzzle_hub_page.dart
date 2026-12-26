import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_position.dart';
import '../home/showcase_widgets.dart';
import '../online/online_service.dart';
import '../online/leaderboard_page.dart';
import '../online/online_api.dart';
import 'puzzle.dart';
import 'puzzle_page.dart';
import 'puzzle_service.dart';

/// Öffnet eine Rätsel-Seite.
Future<void> openPuzzles(
  BuildContext context,
  PuzzleMode mode, {
  PuzzleFilter filter = PuzzleFilter.all,
  List<Puzzle>? list,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => PuzzlePage(mode: mode, filter: filter, list: list),
  ),
);

/// Übersicht: Tagesrätsel, Training, Mattaufgaben, Zeit-Challenge,
/// eigene Fehler und Rekorde.
class PuzzleHubPage extends StatelessWidget {
  const PuzzleHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PuzzleService.instance;
    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      appBar: AppBar(
        title: Text(tx('Rätsel', 'Puzzles'), style: AppText.display(22)),
        centerTitle: true,
      ),
      child: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final s = service.stats;
          final daily = service.dailyResult();
          final dailyPuzzle = service.daily();
          final own = service.ownMistakes();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              HeroBanner(
                key: const Key('hub_hero'),
                overline: tx('Taktik', 'Tactics'),
                title: tx('Rätsel und Training', 'Puzzles and training'),
                text: tx(
                  'Finde den besten Zug. Tagesrätsel passend zu deiner Elo '
                      '${service.playerElo()}: '
                      '${PuzzleService.tierFor(service.playerElo()).label}.',
                  'Find the best move. Daily puzzle for your Elo '
                      '${service.playerElo()}: '
                      '${PuzzleService.tierFor(service.playerElo()).label}.',
                ),
                compactSide: true,
                side: dailyPuzzle == null
                    ? null
                    : MiniBoard(
                        position: ChessPosition.fromFen(dailyPuzzle.fen),
                        size: 150,
                        flipped:
                            ChessPosition.fromFen(dailyPuzzle.fen).sideToMove ==
                            PieceColor.black,
                      ),
                stats: [
                  StatCell(
                    Icons.trending_up,
                    '${s.rating}',
                    tx('Wertung', 'Rating'),
                    key: const Key('pstat_rating'),
                  ),
                  StatCell(
                    Icons.check_circle_outline,
                    '${s.solved}',
                    tx('Gelöst', 'Solved'),
                  ),
                  StatCell(
                    Icons.local_fire_department_outlined,
                    '${service.dailyStreak()}',
                    tx('Tage in Folge', 'Days in a row'),
                  ),
                ],
                actions: [
                  if (daily == null && dailyPuzzle != null)
                    GoldButton(
                      key: const Key('hub_hero_daily'),
                      label: tx('Tagesrätsel lösen', 'Solve daily puzzle'),
                      icon: Icons.today_outlined,
                      onPressed: () => openPuzzles(context, PuzzleMode.daily),
                    )
                  else
                    GoldButton(
                      key: const Key('hub_hero_training'),
                      label: tx('Training starten', 'Start training'),
                      icon: Icons.extension_outlined,
                      onPressed: () => openPuzzles(
                        context,
                        PuzzleMode.training,
                        filter: PuzzleFilter.tactics,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _StatsCard(stats: s),
              const SizedBox(height: 22),
              SectionHeader(tx('Trainieren', 'Train')),
              const SizedBox(height: 10),
              ListenableBuilder(
                listenable: OnlineService.instance,
                builder: (context, _) => TileGrid(
                  minTileWidth: 400,
                  children: [
                    FeatureTile(
                      key: const Key('hub_daily'),
                      title: tx('Tagesrätsel', 'Daily puzzle'),
                      subtitle: daily == null
                          ? tx(
                              'Heute noch offen: ${dailyPuzzle?.theme.label ?? ''}',
                              'Still open today: ${dailyPuzzle?.theme.label ?? ''}',
                            )
                          : daily
                          ? tx('Heute gelöst ✓', 'Solved today ✓')
                          : tx(
                              'Heute versucht – morgen gibt es ein neues',
                              'Tried today – a new one tomorrow',
                            ),
                      icon: Icons.today_outlined,
                      onTap: () => openPuzzles(context, PuzzleMode.daily),
                    ),
                    FeatureTile(
                      key: const Key('hub_training'),
                      title: tx('Taktiktraining', 'Tactics training'),
                      subtitle: tx(
                        'Endlos – passend zu deiner Wertung',
                        'Endless – matched to your rating',
                      ),
                      icon: Icons.extension_outlined,
                      onTap: () => openPuzzles(
                        context,
                        PuzzleMode.training,
                        filter: PuzzleFilter.tactics,
                      ),
                    ),
                    FeatureTile(
                      key: const Key('hub_rush'),
                      title: tx('Zeit-Challenge', 'Time challenge'),
                      subtitle: tx(
                        '3 Minuten, 3 Leben – Rekord: ${s.rushBest}',
                        '3 minutes, 3 lives – record: ${s.rushBest}',
                      ),
                      icon: Icons.timer_outlined,
                      onTap: () => openPuzzles(context, PuzzleMode.rush),
                    ),
                    FeatureTile(
                      key: const Key('hub_own'),
                      title: tx('Aus deinen Fehlern', 'From your mistakes'),
                      subtitle: own.isEmpty
                          ? tx(
                              'Noch keine – spiel gegen den Computer',
                              'None yet – play against the computer',
                            )
                          : tx(
                              '${own.length} Stellungen aus deinen Partien',
                              '${own.length} positions from your games',
                            ),
                      icon: Icons.replay,
                      onTap: () =>
                          openPuzzles(context, PuzzleMode.own, list: own),
                    ),
                    if (OnlineService.instance.ready)
                      FeatureTile(
                        key: const Key('hub_ranking'),
                        title: tx('Rätsel-Rangliste', 'Puzzle ranking'),
                        subtitle: tx(
                          'Vergleiche dich weltweit und mit Freunden',
                          'Compare yourself worldwide and with friends',
                        ),
                        icon: Icons.leaderboard_outlined,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LeaderboardPage(start: LeaderBoard.puzzle),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SectionHeader(tx('Gezielt üben', 'Focused practice')),
              const SizedBox(height: 10),
              TileGrid(
                minTileWidth: 420,
                children: [
                  _ChipCard(
                    icon: Icons.flag_outlined,
                    title: tx('Mattaufgaben', 'Checkmate puzzles'),
                    text: tx(
                      'Setze den König matt – vom ersten Matt bis zu drei Zügen.',
                      'Checkmate the king – from mate in one to three moves.',
                    ),
                    buttons: [
                      for (final (f, n) in [
                        (PuzzleFilter.mate1, 1),
                        (PuzzleFilter.mate2, 2),
                        (PuzzleFilter.mate3, 3),
                      ])
                        OutlinedButton(
                          key: Key('hub_mate$n'),
                          onPressed: () => openPuzzles(
                            context,
                            PuzzleMode.training,
                            filter: f,
                          ),
                          child: Text(tx('Matt in $n', 'Mate in $n')),
                        ),
                    ],
                  ),
                  _ChipCard(
                    key: const Key('hub_motifs'),
                    icon: Icons.auto_awesome_outlined,
                    title: tx('Taktik-Motive', 'Tactical motifs'),
                    text: tx(
                      'Übe gezielt ein Muster. Tipp: Lies vorher den Begriff in der Bibliothek.',
                      'Practise one pattern at a time. Tip: read the term in the library first.',
                    ),
                    buttons: [
                      for (final f in const [
                        PuzzleFilter.fork,
                        PuzzleFilter.pin,
                        PuzzleFilter.skewer,
                        PuzzleFilter.discoveredAttack,
                        PuzzleFilter.backRankMate,
                      ])
                        if (service.count(f) > 0)
                          OutlinedButton(
                            key: Key('hub_motif_${f.name}'),
                            onPressed: () => openPuzzles(
                              context,
                              PuzzleMode.training,
                              filter: f,
                            ),
                            child: Text(
                              '${f.motif!.label} (${service.count(f)})',
                            ),
                          ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Karte mit Symbol, Titel, Text und einer Reihe Knöpfe.
class _ChipCard extends StatelessWidget {
  const _ChipCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.buttons,
  });

  final IconData icon;
  final String title;
  final String text;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: AppText.display(18, weight: 700)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 8, children: buttons),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});
  final PuzzleStats stats;

  @override
  Widget build(BuildContext context) {
    Widget item(String key, IconData icon, String value, String label) =>
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              children: [
                Icon(icon, size: 18, color: AppColors.gold),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    key: Key('pstat_$key'),
                    style: AppText.display(20, weight: 700),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: AppText.overline(color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        );
    final rate = stats.attempts == 0
        ? '–'
        : '${(100 * stats.solved / stats.attempts).round()} %';
    return LuxuryCard(
      key: const Key('hub_records'),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          item(
            'best',
            Icons.emoji_events_outlined,
            '${stats.bestRating}',
            tx('Beste Wertung', 'Best rating'),
          ),
          item(
            'streak',
            Icons.bolt_outlined,
            '${stats.bestStreak}',
            tx('Beste Serie', 'Best streak'),
          ),
          item('rate', Icons.percent, rate, tx('Quote', 'Success')),
          item(
            'rush',
            Icons.timer_outlined,
            '${stats.rushBest}',
            tx('Zeit-Rekord', 'Time record'),
          ),
        ],
      ),
    );
  }
}
