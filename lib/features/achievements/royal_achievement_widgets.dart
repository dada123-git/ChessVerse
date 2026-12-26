import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/luxury_card.dart';
import '../storage/app_data.dart';
import 'royal_achievements.dart';

/// Rundes Abzeichen eines Erfolgs in der Farbe seiner Seltenheit.
class AchievementMedal extends StatelessWidget {
  const AchievementMedal({
    super.key,
    required this.achievement,
    this.size = 44,
    this.earned = true,
  });

  final RoyalAchievement achievement;
  final double size;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final c = achievement.rarity.color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: earned ? c.withValues(alpha: 0.16) : AppColors.track,
        border: Border.all(
          color: earned ? c : AppColors.textMuted.withValues(alpha: 0.3),
          width: earned ? 2 : 1,
        ),
      ),
      child: Icon(
        earned ? achievement.icon : Icons.lock_outline,
        size: size * 0.5,
        color: earned ? c : AppColors.textMuted,
      ),
    );
  }
}

/// Karte eines Royal Achievements mit Fortschritt oder Datum.
class RoyalAchievementCard extends StatelessWidget {
  const RoyalAchievementCard({super.key, required this.achievement});

  final RoyalAchievement achievement;

  @override
  Widget build(BuildContext context) {
    final d = AppData.instance;
    final a = achievement;
    final at = d.unlocked[a.id];
    final earned = at != null;
    final cur = a.current(d.lifetime, d.ratings);
    return LuxuryCard(
      key: Key('royal_${a.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          AchievementMedal(achievement: a, earned: earned),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        a.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: earned ? AppColors.text : AppColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      a.rarity.label,
                      style: TextStyle(
                        color: a.rarity.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  a.description,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 6),
                if (earned)
                  Text(
                    tx(
                      'Freigeschaltet am ${at.toLocal().day}.${at.toLocal().month}.${at.toLocal().year}',
                      'Unlocked on ${at.toLocal().year}-${at.toLocal().month}-${at.toLocal().day}',
                    ),
                    key: Key('unlocked_detail_${a.id}'),
                    style: TextStyle(color: a.rarity.color, fontSize: 11.5),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: a.progress(d.lifetime, d.ratings),
                      minHeight: 5,
                      color: a.rarity.color,
                      backgroundColor: AppColors.track,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (earned)
            Icon(Icons.verified, color: a.rarity.color)
          else
            Text(
              '${cur > a.target ? a.target : cur}/${a.target}',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

/// Kleine Zeile „Neuer Erfolg: First Victory“ (z. B. im Partie-Ende-Dialog).
class NewAchievementChip extends StatelessWidget {
  const NewAchievementChip({super.key, required this.achievement});

  final RoyalAchievement achievement;

  @override
  Widget build(BuildContext context) {
    final c = achievement.rarity.color;
    return Container(
      key: Key('new_achievement_${achievement.id}'),
      padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: c.withValues(alpha: 0.12),
        border: Border.all(color: c.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AchievementMedal(achievement: achievement, size: 28),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              tx('Neuer Erfolg: ${achievement.name}',
                  'New achievement: ${achievement.name}'),
              style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kompakte Serie (z. B. alle Partien-Erfolge) in einer Karte:
/// Medaillen nebeneinander, darunter der Weg zum nächsten Ziel.
class AchievementSeriesCard extends StatelessWidget {
  const AchievementSeriesCard({super.key, required this.metric});

  final AchievementMetric metric;

  static String title(AchievementMetric m) => switch (m) {
    AchievementMetric.games => tx('Partien', 'Games'),
    AchievementMetric.wins => tx('Siege', 'Wins'),
    AchievementMetric.onlineWinStreak => tx('Online-Siegesserie', 'Online win streak'),
    AchievementMetric.hours => tx('Spielzeit', 'Play time'),
    AchievementMetric.dayStreak => tx('Treue (Tage in Folge)', 'Loyalty (days in a row)'),
    AchievementMetric.onlineElo => tx('Bestätigte Online-Elo', 'Confirmed online Elo'),
  };

  static IconData icon(AchievementMetric m) => switch (m) {
    AchievementMetric.games => Icons.grid_view_rounded,
    AchievementMetric.wins => Icons.emoji_events_outlined,
    AchievementMetric.onlineWinStreak => Icons.bolt,
    AchievementMetric.hours => Icons.schedule,
    AchievementMetric.dayStreak => Icons.local_fire_department_outlined,
    AchievementMetric.onlineElo => Icons.trending_up,
  };

  static String unit(AchievementMetric m, int v) => switch (m) {
    AchievementMetric.games => tx('$v Partien', '$v games'),
    AchievementMetric.wins => tx('$v Siege', '$v wins'),
    AchievementMetric.onlineWinStreak => tx('beste $v', 'best $v'),
    AchievementMetric.hours => tx('$v Std.', '$v h'),
    AchievementMetric.dayStreak => tx('beste $v', 'best $v'),
    AchievementMetric.onlineElo => v == 0 ? '–' : '$v',
  };

  @override
  Widget build(BuildContext context) {
    final d = AppData.instance;
    final list = [for (final a in kRoyalAchievements) if (a.metric == metric) a];
    final cur = list.first.current(d.lifetime, d.ratings);
    final next = list.where((a) => !d.unlocked.containsKey(a.id)).firstOrNull;
    return LuxuryCard(
      key: Key('series_${metric.name}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon(metric), size: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title(metric),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w800),
                ),
              ),
              Text(unit(metric, cur), style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 4,
            runSpacing: 8,
            children: [
              for (final a in list) _MedalTile(achievement: a, at: d.unlocked[a.id]),
            ],
          ),
          const SizedBox(height: 8),
          if (next == null)
            Text(
              tx('Alle erreicht!', 'All done!'),
              style: TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w700),
            )
          else ...[
            Text(
              tx('Nächstes: ${next.name} · ${cur > next.target ? next.target : cur}/${next.target}',
                  'Next: ${next.name} · ${cur > next.target ? next.target : cur}/${next.target}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: next.progress(d.lifetime, d.ratings),
                minHeight: 5,
                color: next.rarity.color,
                backgroundColor: AppColors.track,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MedalTile extends StatelessWidget {
  const _MedalTile({required this.achievement, required this.at});

  static TextStyle _nameStyle(bool earned) => TextStyle(
    color: earned ? AppColors.text : AppColors.textMuted,
    fontSize: 10.5,
    height: 1.15,
    fontWeight: earned ? FontWeight.w700 : FontWeight.w500,
  );

  final RoyalAchievement achievement;
  final DateTime? at;

  @override
  Widget build(BuildContext context) {
    final a = achievement;
    final earned = at != null;
    return Tooltip(
      message: '${a.name} · ${a.description}',
      child: InkWell(
        key: Key('royal_${a.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          backgroundColor: AppColors.surface,
          builder: (_) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: RoyalAchievementCard(achievement: a),
          ),
        ),
        child: SizedBox(
          width: 58,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AchievementMedal(achievement: a, earned: earned, size: 40),
                  if (earned)
                    PositionedDirectional(
                      end: -3,
                      bottom: -3,
                      child: Icon(Icons.verified, key: Key('unlocked_${a.id}'), size: 16, color: a.rarity.color),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              if (a.name.contains(' '))
                Text(
                  a.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: _nameStyle(earned),
                )
              else
                // Ein Wort nie mitten im Wort umbrechen, lieber kleiner.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(a.name, maxLines: 1, style: _nameStyle(earned)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
