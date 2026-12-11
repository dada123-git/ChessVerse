import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'achievements.dart';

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
          Text(tx('🔥 $streak Tage', '🔥 $streak days'), key: const Key('goal_streak')),
        ]),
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
    return RoyalScaffold(
      appBar: AppBar(title: Text(tx('Erfolge', 'Achievements'), style: AppText.display(20)), centerTitle: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          PageHeader(
            overline: tx('Abzeichen', 'Badges'),
            title: tx('$earned von ${all.length} erreicht', '$earned of ${all.length} earned'),
            subtitle: tx('Nur durch Spielen und Lernen erreichbar. Nichts davon kann man kaufen.',
                'Only earned by playing and learning. None of it can be bought.'),
          ),
          const SizedBox(height: 14),
          const DailyGoalsCard(),
          for (final g in BadgeGroup.values) ...[
            const SizedBox(height: 18),
            SectionHeader(g.label),
            const SizedBox(height: 8),
            for (final b in all.where((b) => b.group == g)) ...[
              LuxuryCard(
                key: Key('badge_${b.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(children: [
                  Icon(b.icon, size: 28, color: b.earned ? AppColors.gold : AppColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.title,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: b.earned ? AppColors.text : AppColors.textMuted)),
                      Text(b.description, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      const SizedBox(height: 4),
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
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}
