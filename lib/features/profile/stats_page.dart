import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/analysis_service.dart';
import '../analysis/analysis_widgets.dart';
import '../analysis/game_analysis.dart';
import '../engine/chess_engine.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'profile_page.dart';
import '../../core/l10n/strings.dart';
import '../storage/rating.dart';
import '../online/online_service.dart';
import '../online/online_stats_page.dart';

/// Statistik: je Modus und je Computer-Stufe.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    return RoyalScaffold(
      appBar: AppBar(title: Text(tx('Statistiken', 'Statistics')), centerTitle: true),
      child: ListenableBuilder(
        listenable: Listenable.merge([data, AnalysisService.instance]),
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
                overline: tx('Dein Profil', 'Your profile'),
                title: tx('Statistiken', 'Statistics'),
                subtitle:
                    tx(
                        'Wertung ${data.points} · geschätzte Spielstärke '
                            '${data.rating} Elo · ${c.games + l.games} Partien',
                        'Rating ${data.points} · estimated strength '
                            '${data.rating} Elo · ${c.games + l.games} games'),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(builder: (context, box) {
                final computer = StatCard(
                      title: tx('Gegen Computer', 'Vs computer'),
                      icon: Icons.smart_toy_outlined,
                      lines: [
                        (tx('Partien', 'Games'), c.games),
                        (tx('Siege', 'Wins'), c.wins),
                        (tx('Remis', 'Draws'), c.draws),
                        (tx('Niederlagen', 'Losses'), c.losses),
                        (tx('Punkte in %', 'Score in %'), c.scorePercent),
                      ],
                    );
                final local = StatCard(
                      title: tx('Zu zweit', 'Two players'),
                      icon: Icons.people_outline,
                      lines: [
                        (tx('Partien', 'Games'), l.games),
                        (tx('Weiß gewinnt', 'White wins'), l.wins),
                        (tx('Remis', 'Draws'), l.draws),
                        (tx('Schwarz gewinnt', 'Black wins'), l.losses),
                      ],
                    );
                if (box.maxWidth < 440) {
                  return Column(children: [computer, const SizedBox(height: 12), local]);
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: computer),
                      const SizedBox(width: 12),
                      Expanded(child: local),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              _OnlineSummary(stats: data.statsFor(GameMode.online)),
              const SizedBox(height: 26),
              SectionHeader(tx('Spielstärke-Verlauf', 'Rating history')),
              const SizedBox(height: 12),
              _RatingHistory(history: data.history),
              const SizedBox(height: 26),
              SectionHeader(tx('Deine Fehler', 'Your mistakes')),
              const SizedBox(height: 12),
              _ErrorStats(history: data.history),
              const SizedBox(height: 26),
              SectionHeader(tx('Nach Computer-Stufe', 'By computer level')),
              const SizedBox(height: 12),
              if (levels.isEmpty)
                Text(
                  tx('Noch keine Partien gegen den Computer.', 'No games against the computer yet.'),
                  style: TextStyle(color: AppColors.textMuted),
                ),
              if (levels.isNotEmpty)
                LuxuryCard(
                  key: const Key('stats_levels'),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    children: [
                      for (var i = 0; i < levels.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 22,
                            color: AppColors.gold.withValues(alpha: 0.15),
                          ),
                        BalanceRow(
                          title:
                              '${tx('Stufe', 'Level')} ${levels[i]} · ${EngineLevel.all[levels[i] - 1].name}',
                          icon: Icons.smart_toy_outlined,
                          wins: perLevel[levels[i]]![0],
                          draws: perLevel[levels[i]]![1],
                          losses: perLevel[levels[i]]![2],
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RatingHistory extends StatelessWidget {
  const _RatingHistory({required this.history});

  final List<GameRecord> history;

  @override
  Widget build(BuildContext context) {
    final games = history.reversed
        .where((r) => r.pointsDelta != null)
        .toList(); // älteste zuerst
    if (games.isEmpty) {
      return Text(
        tx(
            'Spiel gegen den Computer, dann siehst du hier, wie sich deine '
                'Spielstärke entwickelt.',
            'Play against the computer to see how your rating develops.'),
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    final values = [kStartPoints, ...AppData.instance.pointsTimeline()];
    final change = values.last - values.first;
    return LuxuryCard(
      key: const Key('rating_history'),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${values.last}', style: AppText.display(26, weight: 700)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                isEnglish
                    ? '${change >= 0 ? '+' : ''}$change since the start · '
                        '${games.length} ${games.length == 1 ? 'game' : 'games'}'
                    : '${change >= 0 ? '+' : ''}$change seit Beginn · '
                        '${games.length} ${games.length == 1 ? 'Partie' : 'Partien'}',
                style: TextStyle(
                  color: change >= 0
                      ? const Color(0xFF8BC48A)
                      : const Color(0xFFE07A6A),
                  fontSize: 13,
                ),
              ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LineChart(values: values),
        ],
      ),
    );
  }
}

Map<MistakeKind, String> get _tips => {
  MistakeKind.hangsPiece: tx(
      'Frag dich vor jedem Zug: Kann der Gegner danach etwas schlagen?',
      'Before every move ask: can my opponent capture something next?'),
  MistakeKind.allowsMate: tx(
      'Achte auf Schachgebote und Drohungen gegen deinen König.',
      'Watch for checks and threats against your king.'),
  MistakeKind.missedMate: tx(
      'Suche zuerst nach Schachs, dann nach Schlagzügen, dann nach Drohungen.',
      'Look for checks first, then captures, then threats.'),
  MistakeKind.missedCapture: tx(
      'Prüfe, ob eine gegnerische Figur ungedeckt herumsteht.',
      'Check whether an enemy piece is left undefended.'),
  MistakeKind.positional: tx(
      'Entwickle deine Figuren, bring den König in Sicherheit, besetze das Zentrum.',
      'Develop your pieces, keep your king safe, control the centre.'),
};

class _ErrorStats extends StatelessWidget {
  const _ErrorStats({required this.history});

  final List<GameRecord> history;

  @override
  Widget build(BuildContext context) {
    final service = AnalysisService.instance;
    final computerGames = history
        .where((r) => r.mode == GameMode.computer)
        .toList();
    final counts = {for (final c in MoveClass.values) c: 0};
    final kinds = {for (final k in MistakeKind.values) k: 0};
    var accuracySum = 0.0;
    var analysed = 0;
    for (final r in computerGames) {
      final a = service.analysisOfRecord(r);
      if (a == null) continue;
      final mine = a.summary(r.settings.humanColor);
      if (mine.moves.isEmpty) continue;
      analysed++;
      accuracySum += mine.accuracy;
      for (final m in mine.moves) {
        counts[m.moveClass] = counts[m.moveClass]! + 1;
        if (m.moveClass.isError && m.kind != MistakeKind.none) {
          kinds[m.kind] = kinds[m.kind]! + 1;
        }
      }
    }
    if (analysed == 0) {
      return Text(
        tx(
            'Noch keine analysierten Partien gegen den Computer. Beendete '
                'Partien werden automatisch analysiert.',
            'No analysed games against the computer yet. Finished games are '
                'analysed automatically.'),
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    final top = kinds.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return LuxuryCard(
      key: const Key('error_stats'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${(accuracySum / analysed).round()} %',
                style: AppText.display(26, color: AppColors.gold),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEnglish
                      ? 'average accuracy in $analysed analysed '
                          '${analysed == 1 ? 'game' : 'games'}'
                      : 'durchschnittliche Genauigkeit in $analysed '
                          '${analysed == 1 ? 'analysierten Partie' : 'analysierten Partien'}',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              for (final c in [
                MoveClass.inaccuracy,
                MoveClass.mistake,
                MoveClass.blunder,
              ])
                Text(
                  '${counts[c]} ${c.label}',
                  style: TextStyle(
                    color: moveClassColor(c),
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          if (top.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              tx('Häufigste Fehlerarten', 'Most common mistakes'),
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            for (final e in top.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${e.key.label} (${e.value}×)',
                      style: TextStyle(color: AppColors.goldLight),
                    ),
                    Text(
                      _tips[e.key] ?? '',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Online-Partien aus dem eigenen Verlauf, mit Sprung zur Online-Statistik.
class _OnlineSummary extends StatelessWidget {
  const _OnlineSummary({required this.stats});
  final GameStats stats;

  @override
  Widget build(BuildContext context) {
    final ready = OnlineService.instance.ready;
    if (stats.games == 0 && !ready) return const SizedBox.shrink();
    return LuxuryCard(
      key: const Key('stats_online'),
      onTap: ready
          ? () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OnlineStatsPage()))
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.public, color: AppColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx('Online', 'Online'), style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  tx('${stats.games} Partien · ${stats.wins} S · ${stats.draws} R · ${stats.losses} N',
                      '${stats.games} games · ${stats.wins} W · ${stats.draws} D · ${stats.losses} L'),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (ready) ...[
            Text(tx('Details', 'Details'), style: TextStyle(color: AppColors.gold)),
            Icon(Icons.chevron_right, color: AppColors.gold),
          ],
        ],
      ),
    );
  }
}
