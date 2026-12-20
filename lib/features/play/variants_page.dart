import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'game_setup_page.dart';

/// „Schachvarianten“: Chess960 und Räuberschach.
class VariantsPage extends StatelessWidget {
  const VariantsPage({super.key});

  void _open(BuildContext context, Widget page) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Schachvarianten', 'Chess variants'),
            style: AppText.display(22)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _VariantCard(
            key: const Key('variant_card_antichess'),
            icon: Icons.local_fire_department_outlined,
            title: tx('Räuberschach', 'Antichess'),
            text: tx(
                'Alles ist verkehrt herum: Wer zuerst alle Figuren los ist, gewinnt.',
                'Everything is upside down: the first to lose all pieces wins.'),
            rules: [
              tx('Kannst du schlagen, MUSST du schlagen. Gibt es mehrere Schlagzüge, darfst du einen aussuchen.',
                  'If you can capture, you MUST capture. With several captures you may pick one.'),
              tx('Der König ist eine ganz normale Figur: kein Schach, kein Matt, er darf geschlagen werden.',
                  'The king is an ordinary piece: no check, no mate, it can be captured.'),
              tx('Keine Rochade. Ein Bauer darf sich auch in einen König verwandeln.',
                  'No castling. A pawn may also promote to a king.'),
              tx('Du gewinnst, wenn du keine Figuren mehr hast oder nicht mehr ziehen kannst.',
                  'You win when you have no pieces left or cannot move.'),
            ],
            actions: [
              FilledButton.icon(
                key: const Key('antichess_computer'),
                onPressed: () => _open(
                    context,
                    const GameSetupPage(
                        opponent: Opponent.computer, antichess: true)),
                icon: const Icon(Icons.smart_toy_outlined, size: 18),
                label: Text(tx('Gegen den Computer', 'Against the computer')),
              ),
              OutlinedButton.icon(
                key: const Key('antichess_local'),
                onPressed: () => _open(
                    context,
                    const GameSetupPage(
                        opponent: Opponent.local, antichess: true)),
                icon: const Icon(Icons.people_outline, size: 18),
                label: Text(tx('Zu zweit am Gerät', 'Two players, one device')),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _VariantCard(
            key: const Key('variant_card_960'),
            icon: Icons.shuffle,
            title: 'Chess960',
            text: tx(
                'Normales Schach, aber die Figuren der Grundreihe stehen zufällig (960 Möglichkeiten).',
                'Normal chess, but the back-rank pieces start in a random order (960 possibilities).'),
            rules: const [],
            actions: [
              FilledButton.icon(
                key: const Key('chess960_computer'),
                onPressed: () => _open(
                    context,
                    const GameSetupPage(
                        opponent: Opponent.computer, chess960: true)),
                icon: const Icon(Icons.smart_toy_outlined, size: 18),
                label: Text(tx('Gegen den Computer', 'Against the computer')),
              ),
              OutlinedButton.icon(
                key: const Key('chess960_local'),
                onPressed: () => _open(
                    context,
                    const GameSetupPage(
                        opponent: Opponent.local, chess960: true)),
                icon: const Icon(Icons.people_outline, size: 18),
                label: Text(tx('Zu zweit am Gerät', 'Two players, one device')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.rules,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String text;
  final List<String> rules;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: AppText.display(20, color: AppColors.gold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(color: AppColors.text, fontSize: 14.5)),
          if (rules.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final r in rules)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5, right: 8),
                      child: Icon(Icons.circle, size: 6, color: AppColors.gold),
                    ),
                    Expanded(
                      child: Text(r,
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 13.5)),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: actions),
        ],
      ),
    );
  }
}
