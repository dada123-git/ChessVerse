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

/// Statistik: je Modus und je Computer-Stufe.
class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    return RoyalScaffold(
      appBar: AppBar(title: const Text('Statistiken'), centerTitle: true),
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
              const SectionHeader('Spielstärke-Verlauf'),
              const SizedBox(height: 12),
              _RatingHistory(history: data.history),
              const SizedBox(height: 26),
              const SectionHeader('Deine Fehler'),
              const SizedBox(height: 12),
              _ErrorStats(history: data.history),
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

class _RatingHistory extends StatelessWidget {
  const _RatingHistory({required this.history});

  final List<GameRecord> history;

  @override
  Widget build(BuildContext context) {
    final games = history.reversed
        .where((r) => r.ratingBefore != null)
        .toList(); // älteste zuerst
    if (games.isEmpty) {
      return const Text(
        'Spiel gegen den Computer, dann siehst du hier, wie sich deine '
        'Spielstärke entwickelt.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    final values = [
      games.first.ratingBefore!,
      ...games.map((r) => r.ratingAfter),
    ];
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
              Text(
                '${change >= 0 ? '+' : ''}$change seit Beginn · '
                '${games.length} ${games.length == 1 ? 'Partie' : 'Partien'}',
                style: TextStyle(
                  color: change >= 0
                      ? const Color(0xFF8BC48A)
                      : const Color(0xFFE07A6A),
                  fontSize: 13,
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

const _tips = {
  MistakeKind.hangsPiece:
      'Frag dich vor jedem Zug: Kann der Gegner danach etwas schlagen?',
  MistakeKind.allowsMate:
      'Achte auf Schachgebote und Drohungen gegen deinen König.',
  MistakeKind.missedMate:
      'Suche zuerst nach Schachs, dann nach Schlagzügen, dann nach Drohungen.',
  MistakeKind.missedCapture:
      'Prüfe, ob eine gegnerische Figur ungedeckt herumsteht.',
  MistakeKind.positional: 'Entwickle deine Figuren, bring den König in Sicherheit, besetze das Zentrum.',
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
      return const Text(
        'Noch keine analysierten Partien gegen den Computer. Beendete '
        'Partien werden automatisch analysiert.',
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
                  'durchschnittliche Genauigkeit in $analysed '
                  '${analysed == 1 ? 'analysierten Partie' : 'analysierten Partien'}',
                  style: const TextStyle(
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
            const Text(
              'Häufigste Fehlerarten',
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
                      style: const TextStyle(color: AppColors.goldLight),
                    ),
                    Text(
                      _tips[e.key] ?? '',
                      style: const TextStyle(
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
