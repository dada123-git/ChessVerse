import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../premium/collections_page.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/left_to_right.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/open_analysis.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../storage/models.dart';
import 'game_labels.dart';
import '../../core/l10n/strings.dart';
import '../library/library_widgets.dart';

/// Eine beendete Partie nachspielen (vor/zurück) und als PGN kopieren.
class GameReviewPage extends StatefulWidget {
  const GameReviewPage({super.key, required this.record});

  final GameRecord record;

  @override
  State<GameReviewPage> createState() => _GameReviewPageState();
}

class _GameReviewPageState extends State<GameReviewPage> {
  late final ChessGame _game = replayGame(
    widget.record.startFen,
    widget.record.moves,
    chess960: widget.record.settings.chess960,
        antichess: widget.record.settings.antichess,
  );
  late int _ply = _game.moves.length;
  late bool _flipped =
      widget.record.settings.mode != GameMode.local &&
      widget.record.settings.humanColor == PieceColor.black;

  void _go(int ply) =>
      setState(() => _ply = ply.clamp(0, _game.moves.length).toInt());

  Future<void> _copyPgn() async {
    await Clipboard.setData(ClipboardData(text: widget.record.pgn));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tx('PGN kopiert – du kannst sie z. B. auf Lichess einfügen.', 'PGN copied – you can paste it on Lichess, for example.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final moves = _game.moves;
    final position = _game.positions[_ply];
    final last = _ply == 0 ? null : moves[_ply - 1].move;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Partie ansehen', 'View game')),
        centerTitle: true,
        actions: [FavoriteButton('game:${widget.record.id}')],
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final boardSize = (c.maxHeight - 290)
              .clamp(260.0, c.maxWidth - 32)
              .toDouble();
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              children: [
                Text(
                  '${resultLabel(r)} · ${r.result.replaceAll('1/2', '½')}',
                  style: AppText.display(24),
                ),
                const SizedBox(height: 4),
                Text(
                  '${opponentLabel(r.settings)} · ${settingsDetails(r.settings)}\n'
                  '${dateLabel(r.endedAt)} · ${reasonLabel(r.reason)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: boardSize,
                  child: ChessBoard(
                    position: position,
                    selected: null,
                    lastMove: last,
                    moveCount: _ply,
                    flipped: _flipped,
                    interactive: false,
                    onSquareTap: (_) {},
                    onDragStart: (_) {},
                    onDrop: (_, __) {},
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _NavButton(
                      Icons.first_page,
                      'review_first',
                      _ply > 0 ? () => _go(0) : null,
                    ),
                    _NavButton(
                      Icons.chevron_left,
                      'review_back',
                      _ply > 0 ? () => _go(_ply - 1) : null,
                    ),
                    SizedBox(
                      width: 90,
                      child: Text(
                        _ply == 0
                            ? tx('Start', 'Start')
                            : tx('Zug ${fullMoves(_ply)}', 'Move ${fullMoves(_ply)}'),
                        key: const Key('review_ply'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    _NavButton(
                      Icons.chevron_right,
                      'review_forward',
                      _ply < moves.length ? () => _go(_ply + 1) : null,
                    ),
                    _NavButton(
                      Icons.last_page,
                      'review_last',
                      _ply < moves.length ? () => _go(moves.length) : null,
                    ),
                    _NavButton(
                      Icons.swap_vert,
                      'review_flip',
                      () => setState(() => _flipped = !_flipped),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: boardSize,
                  child: LuxuryCard(
                    padding: const EdgeInsets.all(12),
                    child: LeftToRight(
                        child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (var i = 0; i < moves.length; i++)
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => _go(i + 1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: i + 1 == _ply
                                    ? AppColors.gold.withValues(alpha: 0.25)
                                    : null,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${i.isEven ? '${i ~/ 2 + 1}. ' : ''}${san(moves[i].notation)}',
                                style: TextStyle(
                                  color: i + 1 == _ply
                                      ? AppColors.goldLight
                                      : AppColors.text,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    )),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    if (!r.settings.antichess)
                    FilledButton.icon(
                      key: const Key('open_analysis'),
                      onPressed: () => openRecordAnalysis(context, r),
                      icon: const Icon(Icons.query_stats, size: 18),
                      label: Text(tx('Analyse', 'Analysis')),
                    ),
                    OutlinedButton.icon(
                      key: const Key('copy_pgn'),
                      onPressed: _copyPgn,
                      icon: const Icon(Icons.copy, size: 18),
                      label: Text(tx('PGN kopieren', 'Copy PGN')),
                    ),
                    OutlinedButton.icon(
                      key: const Key('mark_game'),
                      onPressed: () => openMarkSheet(context, r),
                      icon: const Icon(Icons.star_border, size: 18),
                      label: Text(tx('Merken', 'Keep')),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton(this.icon, this.keyName, this.onTap);

  final IconData icon;
  final String keyName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    key: Key(keyName),
    onPressed: onTap,
    icon: Icon(icon),
    color: AppColors.gold,
    disabledColor: AppColors.textMuted.withValues(alpha: 0.4),
  );
}
