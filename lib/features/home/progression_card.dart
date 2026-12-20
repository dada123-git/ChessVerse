import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../achievements/achievements_page.dart';
import '../achievements/royal_achievements.dart';
import '../banner/banner_editor_page.dart';
import '../banner/banner_model.dart';
import '../rating/rating_book.dart';
import '../rating/ranks_page.dart';
import '../rating/royal_rank.dart';
import '../storage/app_data.dart';

/// Home: Royal Progression auf einen Blick (Rang, nächster Rang, Erfolge,
/// Banner-Edition) mit Wegen zu Rängen, Erfolgen und Banner.
class RoyalProgressionCard extends StatelessWidget {
  const RoyalProgressionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final d = AppData.instance;
    final pub = publicRank(d.ratings);
    // Ränge gibt es nur online (gegen den Computer keine Elo).
    final cat = pub?.$1 ?? RatingCategory.rapid;
    final state = d.ratings[cat];
    final rank = pub?.$2;
    final achieved = d.unlocked.length;
    final edition = editionFor(achieved);
    final (p, missing) = rankProgress(state.rating);
    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return LuxuryCard(
      key: const Key('home_progression'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tx('ROYAL PROGRESSION', 'ROYAL PROGRESSION'), style: AppText.overline()),
          const SizedBox(height: 10),
          Row(
            children: [
              RankBadge(rank: rank, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rank?.title ?? tx('Noch ohne Rang', 'Unranked'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(20).copyWith(color: rank?.color ?? AppColors.text),
                    ),
                    Text(
                      rank == null
                          ? (pub == null
                              ? tx('Ränge gibt es für Online-Partien.', 'Ranks come from online games.')
                              : tx('${cat.label}: noch vorläufig – weiterspielen!',
                                  '${cat.label}: still provisional – keep playing!'))
                          : rank.next == null
                              ? tx('${cat.label}-Elo ${state.rating} · höchster Rang',
                                  '${cat.label} Elo ${state.rating} · top rank')
                              : tx('${cat.label}-Elo ${state.rating} · noch $missing bis ${rank.next!.title}',
                                  '${cat.label} Elo ${state.rating} · $missing to ${rank.next!.title}'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (rank != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: p,
                minHeight: 5,
                color: rank.next?.color ?? rank.color,
                backgroundColor: AppColors.track,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            tx('$achieved von ${kRoyalAchievements.length} Erfolgen · Banner: ${editionName(edition)}',
                '$achieved of ${kRoyalAchievements.length} achievements · Banner: ${editionName(edition)}'),
            key: const Key('home_progression_text'),
            style: TextStyle(color: AppColors.text, fontSize: 12.5),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                key: const Key('home_prog_ranks'),
                onPressed: () => open(const RanksPage()),
                icon: Icon(Icons.workspace_premium_outlined, size: 16, color: AppColors.gold),
                label: Text(tx('Ränge', 'Ranks'), style: TextStyle(color: AppColors.gold)),
              ),
              TextButton.icon(
                key: const Key('home_prog_achievements'),
                onPressed: () => open(const AchievementsPage()),
                icon: Icon(Icons.military_tech_outlined, size: 16, color: AppColors.gold),
                label: Text(tx('Erfolge', 'Achievements'), style: TextStyle(color: AppColors.gold)),
              ),
              TextButton.icon(
                key: const Key('home_prog_banner'),
                onPressed: () => open(const BannerEditorPage()),
                icon: Icon(Icons.brush_outlined, size: 16, color: AppColors.gold),
                label: Text(tx('Banner', 'Banner'), style: TextStyle(color: AppColors.gold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
