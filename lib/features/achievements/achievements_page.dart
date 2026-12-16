import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'achievements.dart';
import '../storage/app_data.dart';
import 'royal_achievements.dart';
import 'royal_achievement_widgets.dart';

/// Tagesziele mit Haken (für Wettkampfzentrum und Erfolge-Seite).
class DailyGoalsCard extends StatelessWidget {
  const DailyGoalsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final goals = dailyGoals();
    final streak = dailyGoalStreak();
    return LuxuryCard(
      key: const Key('daily_goals'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(tx('Tagesziele', 'Daily goals'), style: AppText.display(17, weight: 700))),
          Tooltip(
            message: tx('Tage in Folge, an denen du alle Tagesziele geschafft hast',
                'Days in a row on which you completed all daily goals'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
              ),
              child: Text(
                isEnglish
                    ? '🔥 Goal streak $streak'
                    : '🔥 Ziel-Serie $streak',
                key: const Key('goal_streak'),
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            key: const Key('goals_progress'),
            value: goals.isEmpty ? 0 : goals.where((g) => g.done).length / goals.length,
            minHeight: 5,
            backgroundColor: AppColors.track,
            color: AppColors.gold,
          ),
        ),
        const SizedBox(height: 8),
        for (final g in goals)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Icon(g.done ? Icons.check_circle : Icons.radio_button_unchecked,
                  key: Key('goal_${g.id}_${g.done ? 'done' : 'open'}'),
                  color: g.done ? AppColors.gold : AppColors.textMuted, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(g.title)),
              Text('${g.current > g.target ? g.target : g.current}/${g.target}',
                  style: TextStyle(color: AppColors.textMuted)),
            ]),
          ),
      ]),
    );
  }
}

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final all = computeBadges();
    final earned = all.where((b) => b.earned).length;
    final royal = AppData.instance.unlocked.length;
    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      appBar: AppBar(title: Text(tx('Erfolge', 'Achievements'), style: AppText.display(20)), centerTitle: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          PageHeader(
            overline: tx('Erfolge · $earned Abzeichen', 'Achievements · $earned badges'),
            title: tx('$royal von ${kRoyalAchievements.length} Erfolgen',
                '$royal of ${kRoyalAchievements.length} achievements'),
            subtitle: tx('Nur durch Spielen und Lernen erreichbar. Nichts davon kann man kaufen.',
                'Only earned by playing and learning. None of it can be bought.'),
          ),
          const SizedBox(height: 14),
          SectionHeader(tx('Royal Achievements · $royal / ${kRoyalAchievements.length}',
              'Royal Achievements · $royal / ${kRoyalAchievements.length}')),
          const SizedBox(height: 8),
          TileGrid(
            key: const Key('royal_achievements'),
            minTileWidth: 300,
            gap: 8,
            children: [
              for (final m in AchievementMetric.values) AchievementSeriesCard(metric: m),
            ],
          ),
          const SizedBox(height: 18),
          const DailyGoalsCard(),
          const SizedBox(height: 8),
          SectionHeader(tx('Weitere Abzeichen', 'More badges')),
          for (final g in BadgeGroup.values) ...[
            const SizedBox(height: 18),
            SectionHeader(g.label),
            const SizedBox(height: 8),
            TileGrid(
              minTileWidth: 300,
              gap: 8,
              children: [
                for (final b in all.where((b) => b.group == g)) _BadgeCard(b),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard(this.b);

  final Achievement b;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      key: Key('badge_${b.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      background: b.earned
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.cardWarm, AppColors.surface],
            )
          : null,
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: b.earned ? AppColors.goldGradient : null,
            color: b.earned ? null : AppColors.track,
            border: b.earned
                ? null
                : Border.all(color: AppColors.textMuted.withValues(alpha: 0.3)),
          ),
          child: Icon(b.icon,
              size: 22, color: b.earned ? AppColors.onGold : AppColors.textMuted),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(b.title,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: b.earned ? AppColors.text : AppColors.textMuted)),
            Text(b.description, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: b.progress, minHeight: 5, color: AppColors.gold,
                  backgroundColor: AppColors.track),
            ),
          ]),
        ),
        const SizedBox(width: 10),
        b.earned
            ? Icon(Icons.verified, color: AppColors.gold, key: Key('earned_${b.id}'))
            : Text('${b.current > b.target ? b.target : b.current}/${b.target}',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ]),
    );
  }
}
