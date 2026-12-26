import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../analysis/analysis_widgets.dart';
import '../storage/lifetime_stats.dart';
import 'rating_book.dart';
import 'royal_rank.dart';
import 'rating_widgets.dart';

/// Kennzahlen einer Kategorie aus dem Elo-Verlauf.
class CategorySummary {
  CategorySummary(List<RatingEntry> entries) {
    for (final e in entries) {
      if (e.change > 0) gained += e.change;
      if (e.change < 0) lost -= e.change;
      if (e.score == 1 &&
          e.opponentRating != null &&
          (bestWin == null || e.opponentRating! > bestWin!.opponentRating!)) {
        bestWin = e;
      }
      if (e.score == 1) wins++;
      if (e.score == 0.5) draws++;
      if (e.score == 0) losses++;
    }
  }

  /// Summe aller Plus- und Minuspunkte.
  int gained = 0;
  int lost = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;

  /// Sieg gegen den stärksten Gegner.
  RatingEntry? bestWin;
}

/// Statistik-Bereich „Elo-Wertungen“: Kacheln, Verlauf, Zahlen, letzte Partien.
class EloStatsSection extends StatefulWidget {
  const EloStatsSection({super.key, required this.book, this.initial});

  final RatingBook book;
  final RatingCategory? initial;

  @override
  State<EloStatsSection> createState() => _EloStatsSectionState();
}

class _EloStatsSectionState extends State<EloStatsSection> {
  late RatingCategory _cat = widget.initial ?? _firstPlayed();

  RatingCategory _firstPlayed() {
    // Die Kategorie mit den meisten Partien zuerst zeigen.
    var best = RatingCategory.rapid;
    for (final c in kEloCategories) {
      if (widget.book[c].games > widget.book[best].games) best = c;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final state = book[_cat];
    final entries = book.entriesFor(_cat);
    final sum = CategorySummary(entries);
    final values = [
      if (entries.isNotEmpty) entries.first.before,
      for (final e in entries) e.after,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RatingTiles(
          key: const Key('stats_rating_tiles'),
          book: book,
          onTap: (c) => setState(() => _cat = c),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in visibleEloCategories(book))
              ChoiceChip(
                key: Key('elo_tab_${c.name}'),
                avatar: Icon(categoryIcon(c), size: 16),
                label: Text(c.label),
                selected: _cat == c,
                onSelected: (_) => setState(() => _cat = c),
              ),
          ],
        ),
        const SizedBox(height: 12),
        LuxuryCard(
          key: const Key('rating_history'),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    eloText(state),
                    key: const Key('elo_current'),
                    style: AppText.display(30, weight: 700),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        state.games == 0
                            ? '${tx('${_cat.label}-Elo', '${_cat.label} Elo')} · ${tx('Noch keine Wertung', 'No rating yet')}'
                            : state.provisional()
                            ? tx('${_cat.label}-Elo · vorläufig',
                                '${_cat.label} Elo · provisional')
                            : tx('${_cat.label}-Elo · ± ${state.current().rd.round()}',
                                '${_cat.label} Elo · ± ${state.current().rd.round()}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _RankLine(state: state),
              const SizedBox(height: 10),
              if (values.length >= 2)
                LineChart(values: values)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    _cat.isOnline
                        ? tx('Noch keine gewertete ${_cat.label}-Partie online.',
                            'No rated ${_cat.label} game online yet.')
                        : tx('Spiel gegen den Computer (ohne Zurücknehmen), dann siehst du hier deinen Verlauf.',
                            'Play the computer (without take-backs) to see your history here.'),
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 18,
                runSpacing: 10,
                children: [
                  _Figure(tx('Rekord', 'Best'),
                      state.peak == null ? '–' : '${state.peak}',
                      key: const Key('elo_peak')),
                  _Figure(tx('Partien', 'Games'), '${state.games}'),
                  _Figure(tx('Gewonnen', 'Gained'), signed(sum.gained),
                      color: kGainColor, key: const Key('elo_gained')),
                  _Figure(tx('Verloren', 'Lost'), signed(-sum.lost),
                      color: kLossColor, key: const Key('elo_lost')),
                  _Figure(tx('Bester Sieg', 'Best win'),
                      sum.bestWin == null ? '–' : '${sum.bestWin!.opponentRating}'),
                ],
              ),
              if (entries.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(tx('Letzte Partien', 'Recent games'),
                    style: AppText.overline()),
                const SizedBox(height: 6),
                for (final e in entries.reversed.take(8)) _EntryRow(entry: e),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, {super.key, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        value,
        style: TextStyle(
          color: color ?? AppColors.text,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
    ],
  );
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final RatingEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final (icon, color) = switch (e.score) {
      1 => (Icons.check_circle_outline, kGainColor),
      0.5 => (Icons.drag_handle, AppColors.textMuted),
      _ => (Icons.cancel_outlined, kLossColor),
    };
    final d = e.date.toLocal();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${e.opponent}${e.opponentRating == null ? '' : ' (${e.opponentRating})'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.text, fontSize: 13.5),
            ),
          ),
          Text(
            '${d.day}.${d.month}.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 44,
            child: Text(
              signed(e.change),
              textAlign: TextAlign.end,
              style: TextStyle(
                color: e.change >= 0 ? kGainColor : kLossColor,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 44,
            child: Text(
              '${e.after}${e.provisional ? '?' : ''}',
              textAlign: TextAlign.end,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// „12 Std. 5 Min.“
String formatPlayTime(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return tx('$m Min.', '$m min');
  return tx('$h Std. $m Min.', '${h}h ${m}min');
}

/// Karte „Aktivität“: Spielzeit, Serien, Partien, zu zweit.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.stats});

  final LifetimeStats stats;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Wrap(
        spacing: 22,
        runSpacing: 12,
        children: [
          _Figure(tx('Spielzeit', 'Play time'), formatPlayTime(stats.playTime),
              key: const Key('stat_playtime')),
          _Figure(tx('Serie (Tage)', 'Streak (days)'), '${stats.currentStreak()}',
              key: const Key('stat_streak')),
          _Figure(tx('Beste Serie', 'Best streak'), '${stats.bestStreak}'),
          _Figure(tx('Partien', 'Games'), '${stats.games}',
              key: const Key('stat_games')),
          _Figure(tx('Siege', 'Wins'), '${stats.wins}'),
          _Figure(tx('Zu zweit', 'Two players'), '${stats.localGames}',
              key: const Key('stat_local')),
          _Figure(tx('Online-Siege in Folge', 'Online wins in a row'),
              tx('${stats.onlineWinStreak} (Rekord ${stats.bestOnlineWinStreak})',
                  '${stats.onlineWinStreak} (best ${stats.bestOnlineWinStreak})')),
        ],
      ),
    );
  }
}

/// Rang der gewählten Kategorie und Abstand zum nächsten.
class _RankLine extends StatelessWidget {
  const _RankLine({required this.state});

  final CategoryRating state;

  @override
  Widget build(BuildContext context) {
    final rank = rankOf(state);
    final String text;
    if (rank == null) {
      text = tx('Noch ohne Rang (vorläufig)', 'Unranked (provisional)');
    } else {
      final (_, missing) = rankProgress(state.rating);
      text = rank.next == null
          ? rank.title
          : tx('${rank.title} · noch $missing bis ${rank.next!.title}',
              '${rank.title} · $missing to ${rank.next!.title}');
    }
    return Row(
      key: const Key('elo_rank_line'),
      children: [
        RankBadge(rank: rank, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: rank?.color ?? AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
