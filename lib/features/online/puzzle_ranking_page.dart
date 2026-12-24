import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../puzzles/puzzle_service.dart';
import 'online_api.dart';
import 'online_service.dart';
import 'online_social_page.dart';

/// Zuletzt gemeldete Werte (Wertung, Bestwert, gelöst, Rekord), um doppelte Meldungen zu sparen.
(int, int, int, int)? _lastSent;

/// Für Tests: gemerkte Meldung vergessen.
void resetPuzzleScoreSync() => _lastSent = null;

/// Eigene Rätsel-Werte an den Server melden, wenn online und etwas neu ist.
/// Gibt true zurück, wenn gemeldet wurde.
Future<bool> syncPuzzleScore({bool force = false}) async {
  final s = OnlineService.instance;
  if (!s.ready) return false;
  final st = PuzzleService.instance.stats;
  if (st.solved == 0 && st.rushBest == 0) return false;
  final now = (st.rating, st.bestRating, st.solved, st.rushBest);
  if (!force && now == _lastSent) return false;
  try {
    await s.api.submitPuzzleScore(
      rating: st.rating,
      bestRating: st.bestRating,
      solved: st.solved,
      rushBest: st.rushBest,
    );
    _lastSent = now;
    return true;
  } catch (_) {
    return false;
  }
}

/// Rätsel-Rangliste: Wertung oder Zeit-Challenge, weltweit oder unter Freunden.
class PuzzleRankingPage extends StatefulWidget {
  const PuzzleRankingPage({super.key});

  @override
  State<PuzzleRankingPage> createState() => _PuzzleRankingPageState();
}

class _PuzzleRankingPageState extends State<PuzzleRankingPage> {
  PuzzleRankBy _by = PuzzleRankBy.rating;
  bool _friends = false;
  late Future<List<PuzzleScore>> _future = _load(sync: true);

  Future<List<PuzzleScore>> _load({bool sync = false}) async {
    if (sync) await syncPuzzleScore();
    return OnlineService.instance.api.puzzleRanking(by: _by, friendsOnly: _friends);
  }

  void _reload() {
    final f = _load();
    setState(() { _future = f; });
  }

  @override
  Widget build(BuildContext context) {
    final meId = OnlineService.instance.api.userId;
    final rush = _by == PuzzleRankBy.rush;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Rätsel-Rangliste', 'Puzzle ranking'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: RefreshIndicator(
        color: AppColors.gold,
        onRefresh: () async {
          final f = _load(sync: true);
          setState(() { _future = f; });
          await f;
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            PageHeader(
              overline: tx('Rätsel', 'Puzzles'),
              title: rush ? tx('Zeit-Challenge', 'Time challenge') : tx('Rätsel-Wertung', 'Puzzle rating'),
              subtitle: rush
                  ? tx('Bester Lauf: so viele Rätsel wie möglich gegen die Uhr.',
                      'Best run: as many puzzles as possible against the clock.')
                  : tx('Deine Wertung aus dem Taktiktraining (Start bei 1000).',
                      'Your rating from tactics training (start at 1000).'),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('pz_rank_rating'),
                  label: Text(tx('Wertung', 'Rating')),
                  selected: !rush,
                  onSelected: (_) {
                    _by = PuzzleRankBy.rating;
                    _reload();
                  },
                ),
                ChoiceChip(
                  key: const Key('pz_rank_rush'),
                  label: Text(tx('Zeit-Challenge', 'Time challenge')),
                  selected: rush,
                  onSelected: (_) {
                    _by = PuzzleRankBy.rush;
                    _reload();
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('pz_rank_all'),
                  label: Text(tx('Alle', 'Everyone')),
                  selected: !_friends,
                  onSelected: (_) {
                    _friends = false;
                    _reload();
                  },
                ),
                ChoiceChip(
                  key: const Key('pz_rank_friends'),
                  label: Text(tx('Freunde', 'Friends')),
                  selected: _friends,
                  onSelected: (_) {
                    _friends = true;
                    _reload();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<PuzzleScore>>(
              future: _future,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Text(snap.error.toString(), style: TextStyle(color: AppColors.textMuted));
                }
                if (!snap.hasData || snap.connectionState != ConnectionState.done) {
                  return Padding(
                    padding: const EdgeInsets.all(30),
                    child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
                  );
                }
                final list = snap.data!;
                final mine = list.indexWhere((e) => e.player.id == meId);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (list.isEmpty)
                      Text(
                        _friends
                            ? tx('Noch keine Ergebnisse von dir oder deinen Freunden. Löse ein paar Rätsel!',
                                'No results from you or your friends yet. Solve a few puzzles!')
                            : tx('Noch keine Ergebnisse. Löse ein paar Rätsel!',
                                'No results yet. Solve a few puzzles!'),
                        key: const Key('pz_rank_empty'),
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    if (mine >= 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          tx('Du bist auf Platz ${mine + 1}.', 'You are in place ${mine + 1}.'),
                          key: const Key('pz_rank_me'),
                          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600),
                        ),
                      ),
                    for (final (i, e) in list.indexed) ...[
                      _row(i, e, e.player.id == meId, rush),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      tx('Deine Werte werden automatisch gemeldet, wenn du online angemeldet bist.',
                          'Your results are sent automatically while you are signed in online.'),
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(int i, PuzzleScore e, bool me, bool rush) => LuxuryCard(
    key: Key('pz_row_${e.player.name}'),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => OnlinePlayerPage(player: e.player)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    background: me ? LinearGradient(colors: [AppColors.cardWarm, AppColors.surfaceHigh]) : null,
    child: Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            i < 3 ? ['🥇', '🥈', '🥉'][i] : '${i + 1}.',
            style: AppText.display(16, weight: 700, color: AppColors.gold),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(e.player.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                rush
                    ? tx('Wertung ${e.rating} · ${e.solved} gelöst', 'Rating ${e.rating} · ${e.solved} solved')
                    : tx('Bestwert ${e.bestRating} · ${e.solved} gelöst',
                        'Best ${e.bestRating} · ${e.solved} solved'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
        Text(
          rush ? '${e.rushBest}' : '${e.rating}',
          key: Key('pz_value_${e.player.name}'),
          style: AppText.display(18, weight: 700, color: AppColors.gold),
        ),
      ],
    ),
  );
}
