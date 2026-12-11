import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'chess_dna.dart';

/// Chess DNA: Spielstil, Stärken, Schwächen, wiederkehrende Fehler.
class DnaPage extends StatelessWidget {
  const DnaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dna = computeDna();
    return RoyalScaffold(
      appBar: AppBar(title: Text('Chess DNA', style: AppText.display(20)), centerTitle: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          PageHeader(
            overline: tx('Dein Spielstil', 'Your playing style'),
            title: dna.style.label,
            subtitle: dna.style.description,
          ),
          const SizedBox(height: 8),
          Text(
            tx('Grundlage: ${dna.games} analysierte Partien, ${dna.moves} Züge, dazu deine Rätsel.',
                'Based on ${dna.games} analysed games, ${dna.moves} moves and your puzzles.'),
            key: const Key('dna_basis'),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 18),
          if (dna.traits.isNotEmpty)
            LuxuryCard(
              key: const Key('dna_traits'),
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                for (final t in Trait.values)
                  if (dna.traits[t] case final v?) ...[
                    Row(children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(t.description,
                                style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text('$v', key: Key('trait_${t.name}'),
                          style: AppText.display(20, weight: 700)),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: v / 100,
                        minHeight: 7,
                        color: AppColors.gold,
                        backgroundColor: AppColors.track,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
              ]),
            ),
          if (dna.strengths.isNotEmpty || dna.weaknesses.isNotEmpty) ...[
            const SizedBox(height: 18),
            SectionHeader(tx('Stärken und Schwächen', 'Strengths and weaknesses')),
            const SizedBox(height: 8),
            if (dna.strengths.isNotEmpty)
              Text('💪 ${dna.strengths.map((t) => t.label).join(', ')}',
                  key: const Key('dna_strengths')),
            if (dna.weaknesses.isNotEmpty)
              Text('🎯 ${dna.weaknesses.map((t) => t.label).join(', ')}',
                  key: const Key('dna_weaknesses')),
          ],
          if (dna.mistakes.isNotEmpty) ...[
            const SizedBox(height: 18),
            SectionHeader(tx('Wiederkehrende Fehler', 'Recurring mistakes')),
            const SizedBox(height: 8),
            for (final e in dna.mistakes.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('${e.key.label}: ${e.value}×'),
              ),
          ],
          const SizedBox(height: 18),
          Text(
            tx('Basisversion: einfache Regeln aus deinen Partien. Je mehr du spielst, '
                    'desto genauer wird dein Profil.',
                'Basic version: simple rules from your games. The more you play, the '
                    'more accurate your profile becomes.'),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
