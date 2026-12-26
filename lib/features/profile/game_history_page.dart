import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/import_game_page.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'game_labels.dart';
import 'game_review_page.dart';
import '../../core/l10n/strings.dart';

/// Liste aller beendeten Partien (neueste zuerst).
class GameHistoryPage extends StatefulWidget {
  const GameHistoryPage({super.key});

  @override
  State<GameHistoryPage> createState() => _GameHistoryPageState();
}

class _GameHistoryPageState extends State<GameHistoryPage> {
  /// null = alle Partien.
  GameMode? _filter;

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Partieverlauf', 'Game history')),
        centerTitle: true,
        actions: [
          IconButton(
            key: const Key('history_import'),
            tooltip: tx('Fremde Partie analysieren', 'Analyse another game'),
            icon: const Icon(Icons.post_add),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ImportGamePage())),
          ),
        ],
      ),
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) {
          final all = data.history;
          final modes = {for (final g in all) g.mode};
          final filter = modes.contains(_filter) ? _filter : null;
          final games = filter == null
              ? all
              : [for (final g in all) if (g.mode == filter) g];
          String chipLabel(GameMode m) => switch (m) {
                GameMode.computer => tx('Computer', 'Computer'),
                GameMode.local => tx('Zu zweit', 'Two players'),
                GameMode.online => tx('Online', 'Online'),
              };
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              PageHeader(
                overline: tx('Dein Profil', 'Your profile'),
                title: tx('Partieverlauf', 'Game history'),
                subtitle: all.isEmpty
                    ? tx(
                        'Noch keine beendeten Partien. Spiel eine Partie zu Ende, '
                            'dann erscheint sie hier.',
                        'No finished games yet. Finish a game and it will '
                            'appear here.')
                    : tx(
                        '${all.length} beendete '
                            '${all.length == 1 ? 'Partie' : 'Partien'} auf diesem Gerät.',
                        '${all.length} finished '
                            '${all.length == 1 ? 'game' : 'games'} on this device.'),
              ),
              if (modes.length > 1) ...[
                const SizedBox(height: 16),
                Wrap(
                  key: const Key('history_filter'),
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      key: const Key('history_filter_all'),
                      label: Text('${tx('Alle', 'All')} (${all.length})'),
                      selected: filter == null,
                      onSelected: (_) => setState(() {
                        _filter = null;
                      }),
                    ),
                    for (final m in GameMode.values)
                      if (modes.contains(m))
                        ChoiceChip(
                          key: Key('history_filter_${m.name}'),
                          label: Text(
                              '${chipLabel(m)} (${all.where((g) => g.mode == m).length})'),
                          selected: filter == m,
                          onSelected: (_) => setState(() {
                            _filter = m;
                          }),
                        ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              for (final g in games) ...[
                _GameTile(record: g),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile({required this.record});

  final GameRecord record;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final label = resultLabel(r);
    final score = r.playerScore;
    final color = switch (score) {
      1 => const Color(0xFF6FBF73),
      0 => const Color(0xFFE07A6A),
      _ => AppColors.gold,
    };
    final delta = r.pointsChange;
    return LuxuryCard(
      key: Key('history_${r.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => GameReviewPage(record: r)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.6)),
            ),
            child: Text(
              r.result == '1/2-1/2' ? '½' : r.result,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label · ${opponentLabel(r.settings)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${dateLabel(r.endedAt)} · ${movesLabel(r.moves.length)} · '
                  '${reasonLabel(r.reason)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (delta != null) ...[
            const SizedBox(width: 8),
            Text(
              ltr('${delta >= 0 ? '+' : ''}$delta'),
              style: TextStyle(
                color: delta >= 0
                    ? const Color(0xFF6FBF73)
                    : const Color(0xFFE07A6A),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          Icon(
            Icons.chevron_right,
            color: AppColors.gold.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}
