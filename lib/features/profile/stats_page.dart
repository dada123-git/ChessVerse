import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../engine/chess_engine.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'profile_page.dart';

/// Statistik: je Modus und je Computer-Stufe.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    return RoyalScaffold(
      appBar: AppBar(title: const Text('Statistiken'), centerTitle: true),
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) {
          final c = data.statsFor(GameMode.computer);
          final l = data.statsFor(GameMode.local);
          final perLevel = <int, List<int>>{}; // Stufe -> [S, R, N]
          for (final r in data.history) {
            final lvl = r.settings.computerLevel;
            if (r.mode != GameMode.computer || lvl == null) continue;
            final s = perLevel.putIfAbsent(lvl, () => [0, 0, 0]);
            switch (r.playerScore) {
              case 1:
                s[0]++;
              case 0.5:
                s[1]++;
              default:
                s[2]++;
            }
          }
          final levels = perLevel.keys.toList()..sort();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              PageHeader(
                overline: 'Dein Profil',
                title: 'Statistiken',
                subtitle:
                    'Spielstärke ${data.rating} (geschätzt aus Partien '
                    'gegen den Computer) · ${c.games + l.games} Partien',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Gegen Computer',
                      icon: Icons.smart_toy_outlined,
                      lines: [
                        ('Partien', c.games),
                        ('Siege', c.wins),
                        ('Remis', c.draws),
                        ('Niederlagen', c.losses),
                        ('Punkte in %', c.scorePercent),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Zu zweit',
                      icon: Icons.people_outline,
                      lines: [
                        ('Partien', l.games),
                        ('Weiß gewinnt', l.wins),
                        ('Remis', l.draws),
                        ('Schwarz gewinnt', l.losses),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              const SectionHeader('Nach Computer-Stufe'),
              const SizedBox(height: 12),
              if (levels.isEmpty)
                const Text(
                  'Noch keine Partien gegen den Computer.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              for (final lvl in levels) ...[
                LuxuryCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Stufe $lvl · ${EngineLevel.all[lvl - 1].name}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${perLevel[lvl]![0]} S · ${perLevel[lvl]![1]} R · '
                        '${perLevel[lvl]![2]} N',
                        style: AppText.display(15, weight: 700),
                      ),
                    ],
                  ),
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
