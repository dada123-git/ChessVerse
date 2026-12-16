import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../storage/app_data.dart';
import 'glicko.dart';
import 'rating_book.dart';
import 'rating_widgets.dart';
import 'royal_rank.dart';

/// Übersicht: eigener Rang je Kategorie und alle zehn Royal-Ränge.
class RanksPage extends StatelessWidget {
  const RanksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    return RoyalScaffold(
      appBar: AppBar(title: Text(tx('Ränge', 'Ranks')), centerTitle: true),
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) {
          final book = data.ratings;
          final reached = highestReachedRank(book);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              PageHeader(
                overline: tx('Royal-Ränge', 'Royal ranks'),
                title: tx('Dein Rang', 'Your rank'),
                subtitle: tx(
                  'Jede Wertung hat ihren eigenen Rang. Dein Profil zeigt den besten bestätigten Online-Rang.',
                  'Each rating has its own rank. Your profile shows your best confirmed online rank.',
                ),
              ),
              const SizedBox(height: 18),
              PublicRankCard(book: book),
              const SizedBox(height: 22),
              SectionHeader(tx('Rang je Wertung', 'Rank per rating')),
              const SizedBox(height: 10),
              for (final c in RatingCategory.values) ...[
                _CategoryRankRow(category: c, rating: book[c]),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 18),
              SectionHeader(tx('Alle Ränge', 'All ranks')),
              const SizedBox(height: 6),
              Text(
                tx(
                  'Belohnungen bleiben freigeschaltet, auch wenn du später wieder absteigst.',
                  'Rewards stay unlocked even if you drop a rank later.',
                ),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 10),
              for (final r in RoyalRank.values.reversed) ...[
                _RankRow(
                  rank: r,
                  unlocked: reached != null && reached.index >= r.index,
                  isBest: reached == r,
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Großer Kasten mit dem öffentlichen Rang und dem Weg zum nächsten.
class PublicRankCard extends StatelessWidget {
  const PublicRankCard({super.key, required this.book});

  final RatingBook book;

  @override
  Widget build(BuildContext context) {
    final pub = publicRank(book);
    final RoyalRank? rank = pub?.$2;
    final String title;
    final String sub;
    double? progress;
    String? progressText;
    if (pub != null) {
      final elo = book[pub.$1].rating;
      title = rank!.title;
      sub = tx('Rang ${rank.numeral} · ${pub.$1.label}-Elo $elo',
          'Rank ${rank.numeral} · ${pub.$1.label} Elo $elo');
      final (p, missing) = rankProgress(elo);
      progress = p;
      progressText = rank.next == null
          ? tx('Höchster Rang erreicht.', 'Highest rank reached.')
          : tx('Noch $missing Punkte bis ${rank.next!.title}',
              '$missing points to ${rank.next!.title}');
    } else {
      title = tx('Noch ohne Online-Rang', 'No online rank yet');
      final best = _closestOnline(book);
      final left = best == null ? kProvisionalGames : max(0, kProvisionalGames - book[best].games);
      sub = left > 0
          ? tx('Spiele $left gewertete Online-Partien in einer Kategorie, dann bekommst du deinen Rang.',
              'Play $left rated online games in one category to get your rank.')
          : tx('Deine Wertung ist noch unsicher. Ein paar Partien mehr, dann steht dein Rang fest.',
              'Your rating is still uncertain. A few more games and your rank is set.');
    }
    final computer = book[RatingCategory.computer];
    final cRank = rankOf(computer);
    return LuxuryCard(
      key: const Key('public_rank'),
      radius: 20,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RankBadge(rank: rank, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      key: const Key('public_rank_title'),
                      style: AppText.display(24),
                    ),
                    const SizedBox(height: 4),
                    Text(sub, style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                key: const Key('rank_progress'),
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.surfaceLow,
                color: rank!.next?.color ?? rank.color,
              ),
            ),
            const SizedBox(height: 6),
            Text(progressText!, style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          ],
          const SizedBox(height: 12),
          Divider(color: AppColors.gold.withValues(alpha: 0.18), height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              RankBadge(rank: cRank, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  cRank == null
                      ? tx('Computer-Rang: noch vorläufig', 'Computer rank: provisional')
                      : tx('Computer-Rang: ${cRank.title}', 'Computer rank: ${cRank.title}'),
                  key: const Key('computer_rank'),
                  style: TextStyle(color: AppColors.text, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static RatingCategory? _closestOnline(RatingBook book) {
    RatingCategory? best;
    for (final c in RatingCategory.online) {
      if (best == null || book[c].games > book[best].games) best = c;
    }
    return best;
  }
}

class _CategoryRankRow extends StatelessWidget {
  const _CategoryRankRow({required this.category, required this.rating});

  final RatingCategory category;
  final CategoryRating rating;

  @override
  Widget build(BuildContext context) {
    final rank = rankOf(rating);
    final left = max(0, kProvisionalGames - rating.games);
    return Container(
      key: Key('cat_rank_${category.name}'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          RankBadge(rank: rank, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(categoryIcon(category), size: 15, color: AppColors.gold),
                    const SizedBox(width: 5),
                    Text(category.label,
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  rank?.title ??
                      (left > 0
                          ? tx('Vorläufig · noch $left ${left == 1 ? 'Partie' : 'Partien'}',
                              'Provisional · $left more ${left == 1 ? 'game' : 'games'}')
                          : tx('Vorläufig · Wertung noch unsicher', 'Provisional · rating uncertain')),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Text(
            eloText(rating),
            style: TextStyle(
              color: AppColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.unlocked, required this.isBest});

  final RoyalRank rank;
  final bool unlocked;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('rank_${rank.name}'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: isBest ? rank.color.withValues(alpha: 0.1) : AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isBest ? rank.color.withValues(alpha: 0.7) : AppColors.gold.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: 28, child: Text(rank.numeral,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w700))),
          RankBadge(rank: rank, size: 34, locked: !unlocked),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rank.title,
                  style: TextStyle(
                    color: unlocked ? AppColors.text : AppColors.textMuted,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${rank.rangeText} · ${rank.reward}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            unlocked ? Icons.check_circle : Icons.lock_outline,
            key: Key(unlocked ? 'rank_unlocked_${rank.name}' : 'rank_locked_${rank.name}'),
            size: 18,
            color: unlocked ? AppColors.gold : AppColors.textMuted.withValues(alpha: 0.6),
          ),
        ],
      ),
    );
  }
}
