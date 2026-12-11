import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'puzzle.dart';
import 'puzzle_page.dart';
import 'puzzle_service.dart';

/// Öffnet eine Rätsel-Seite.
Future<void> openPuzzles(
  BuildContext context,
  PuzzleMode mode, {
  PuzzleFilter filter = PuzzleFilter.all,
  List<Puzzle>? list,
}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PuzzlePage(mode: mode, filter: filter, list: list),
    ));

/// Übersicht: Tagesrätsel, Training, Mattaufgaben, Zeit-Challenge,
/// eigene Fehler und Rekorde.
class PuzzleHubPage extends StatelessWidget {
  const PuzzleHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PuzzleService.instance;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Rätsel', 'Puzzles'), style: AppText.display(22)),
        centerTitle: true,
      ),
      child: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final s = service.stats;
          final daily = service.dailyResult();
          final own = service.ownMistakes();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              PageHeader(
                overline: tx('Taktik', 'Tactics'),
                title: tx('Rätsel und Training', 'Puzzles and training'),
                subtitle: tx(
                  'Finde den besten Zug. Die Schwierigkeit passt sich deiner '
                      'Wertung an.',
                  'Find the best move. The difficulty adapts to your rating.',
                ),
              ),
              const SizedBox(height: 18),
              _StatsCard(stats: s, dailyStreak: service.dailyStreak()),
              const SizedBox(height: 18),
              FeatureTile(
                key: const Key('hub_daily'),
                title: tx('Tagesrätsel', 'Daily puzzle'),
                subtitle: daily == null
                    ? tx('Heute noch offen: ${service.daily()?.theme.label ?? ''}',
                        'Still open today: ${service.daily()?.theme.label ?? ''}')
                    : daily
                        ? tx('Heute gelöst ✓', 'Solved today ✓')
                        : tx('Heute versucht – morgen gibt es ein neues',
                            'Tried today – a new one tomorrow'),
                icon: Icons.today_outlined,
                onTap: () => openPuzzles(context, PuzzleMode.daily),
              ),
              const SizedBox(height: 12),
              FeatureTile(
                key: const Key('hub_training'),
                title: tx('Taktiktraining', 'Tactics training'),
                subtitle: tx('Endlos – passend zu deiner Wertung',
                    'Endless – matched to your rating'),
                icon: Icons.extension_outlined,
                onTap: () => openPuzzles(context, PuzzleMode.training,
                    filter: PuzzleFilter.tactics),
              ),
              const SizedBox(height: 12),
              LuxuryCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx('Mattaufgaben', 'Checkmate puzzles'),
                        style: AppText.display(18, weight: 700)),
                    const SizedBox(height: 4),
                    Text(
                      tx('Setze den König matt – vom ersten Matt bis zu drei Zügen.',
                          'Checkmate the king – from mate in one to three moves.'),
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        for (final (f, n) in [
                          (PuzzleFilter.mate1, 1),
                          (PuzzleFilter.mate2, 2),
                          (PuzzleFilter.mate3, 3),
                        ])
                          OutlinedButton(
                            key: Key('hub_mate$n'),
                            onPressed: () => openPuzzles(
                                context, PuzzleMode.training,
                                filter: f),
                            child: Text(tx('Matt in $n', 'Mate in $n')),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              FeatureTile(
                key: const Key('hub_own'),
                title: tx('Aus deinen Fehlern', 'From your mistakes'),
                subtitle: own.isEmpty
                    ? tx('Noch keine – spiel gegen den Computer',
                        'None yet – play against the computer')
                    : tx('${own.length} Stellungen aus deinen Partien',
                        '${own.length} positions from your games'),
                icon: Icons.replay,
                onTap: () =>
                    openPuzzles(context, PuzzleMode.own, list: own),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats, required this.dailyStreak});
  final PuzzleStats stats;
  final int dailyStreak;

  @override
  Widget build(BuildContext context) {
    Widget item(String key, String value, String label) => Expanded(
          child: Column(
            children: [
              Text(value,
                  key: Key('pstat_$key'),
                  style: AppText.display(22, weight: 700)),
              const SizedBox(height: 2),
              Text(label.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: AppText.overline(color: AppColors.textMuted)),
            ],
          ),
        );
    final rate = stats.attempts == 0
        ? '–'
        : '${(100 * stats.solved / stats.attempts).round()} %';
    return LuxuryCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          Row(
            children: [
              item('rating', '${stats.rating}', tx('Wertung', 'Rating')),
              item('solved', '${stats.solved}', tx('Gelöst', 'Solved')),
              item('rate', rate, tx('Quote', 'Success')),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              item('best', '${stats.bestRating}',
                  tx('Beste Wertung', 'Best rating')),
              item('streak', '${stats.bestStreak}',
                  tx('Beste Serie', 'Best streak')),
              item('daily', '$dailyStreak',
                  tx('Tage in Folge', 'Days in a row')),
            ],
          ),
        ],
      ),
    );
  }
}
