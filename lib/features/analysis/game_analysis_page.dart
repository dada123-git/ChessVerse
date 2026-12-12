import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import 'analysis_service.dart';
import 'analysis_widgets.dart';
import 'game_analysis.dart';
import '../../core/l10n/strings.dart';
import '../coach/practice_page.dart';

/// Analyse einer Partie: Genauigkeit, Bewertungsgraph, Einstufung und
/// Erklärung je Zug, bester Alternativzug auf dem Brett.
class GameAnalysisPage extends StatefulWidget {
  const GameAnalysisPage({
    super.key,
    required this.id,
    required this.game,
    this.white,
    this.black,
    this.subtitle,
    this.flipped = false,
    this.persist = true,
  });

  /// Eindeutige ID (Partie-ID aus dem Verlauf oder „import-…“).
  final String id;
  final ChessGame game;
  final String? white;
  final String? black;
  final String? subtitle;
  final bool flipped;

  /// Ergebnis speichern (nur für Partien aus dem Verlauf).
  final bool persist;

  @override
  State<GameAnalysisPage> createState() => _GameAnalysisPageState();
}

class _GameAnalysisPageState extends State<GameAnalysisPage> {
  final _service = AnalysisService.instance;
  late int _ply = 0;
  late bool _flipped = widget.flipped;
  bool _showBest = true;
  bool _jumped = false;

  ChessGame get _game => widget.game;

  @override
  void initState() {
    super.initState();
    // Eine einzelne Stellung bekommt mehr Rechenzeit.
    _service.request(
      widget.id,
      _game,
      msPerPosition: _game.moves.isEmpty ? 2000 : 250,
      persist: widget.persist,
    );
  }

  void _go(int ply) =>
      setState(() => _ply = ply.clamp(0, _game.moves.length).toInt());

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      appBar: AppBar(title: Text(tx('Analyse', 'Analysis')), centerTitle: true),
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          final analysis = _service.analysisFor(widget.id, _game);
          final progress = _service.progress(widget.id);
          // Nach fertiger Analyse direkt zum ersten Fehler springen.
          if (analysis != null && !_jumped) {
            _jumped = true;
            final firstError = analysis.moves
                .where((m) => m.moveClass.isError)
                .firstOrNull;
            if (firstError != null) _ply = firstError.ply + 1;
          }
          return LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 860;
              final boardSize = wide
                  ? (c.maxHeight - 110).clamp(320.0, 600.0).toDouble()
                  : (c.maxHeight - 330)
                        .clamp(260.0, c.maxWidth - 32)
                        .toDouble();
              final header = <Widget>[
                Text(
                  '${widget.white ?? tx('Weiß', 'White')} – ${widget.black ?? tx('Schwarz', 'Black')}',
                  textAlign: TextAlign.center,
                  style: AppText.display(22),
                ),
                if (widget.subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 12),
                if (analysis == null)
                  _Progress(value: progress)
                else ...[
                  if (_game.moves.isNotEmpty) ...[
                    _Summary(
                      analysis: analysis,
                      white: widget.white ?? tx('Weiß', 'White'),
                      black: widget.black ?? tx('Schwarz', 'Black'),
                    ),
                    const SizedBox(height: 12),
                    EvalGraph(
                      evals: analysis.evals,
                      moves: analysis.moves,
                      selectedPly: _ply,
                      onSelect: _go,
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ];
              final boardNav = <Widget>[
                _board(analysis),
                const SizedBox(height: 8),
                _nav(),
                const SizedBox(height: 8),
              ];
              final rest = <Widget>[
                if (analysis != null)
                  _MoveCard(
                    analysis: analysis,
                    ply: _ply,
                    showBest: _showBest,
                    onToggleBest: () => setState(() => _showBest = !_showBest),
                  ),
                const SizedBox(height: 12),
                if (_game.moves.isNotEmpty)
                  _MoveList(
                    game: _game,
                    analysis: analysis,
                    ply: _ply,
                    onSelect: _go,
                  ),
              ];
              if (wide) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: boardSize,
                        child: Column(children: boardNav),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(children: [...header, ...rest]),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                child: Center(
                  child: SizedBox(
                    width: boardSize,
                    child: Column(children: [...header, ...boardNav, ...rest]),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _board(GameAnalysis? analysis) {
    final position = _game.positions[_ply];
    final last = _ply == 0 ? null : _game.moves[_ply - 1].move;
    // Vorschlag: bester Zug in der gezeigten Stellung
    ChessMove? hint;
    if (analysis != null && _showBest && _ply < analysis.evals.length) {
      final uci = analysis.evals[_ply].bestUci;
      if (uci != null) {
        hint = position.legalMoves.where((m) => m.uci == uci).firstOrNull;
      }
    }
    return ChessBoard(
      position: position,
      selected: null,
      lastMove: last,
      moveCount: _ply,
      hint: hint,
      flipped: _flipped,
      interactive: false,
      onSquareTap: (_) {},
      onDragStart: (_) {},
      onDrop: (_, __) {},
    );
  }

  Widget _nav() {
    final n = _game.moves.length;
    Widget btn(IconData icon, String key, VoidCallback? onTap) => IconButton(
      key: Key(key),
      onPressed: onTap,
      icon: Icon(icon),
      color: AppColors.gold,
      disabledColor: AppColors.textMuted.withValues(alpha: 0.4),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          btn(Icons.first_page, 'an_first', _ply > 0 ? () => _go(0) : null),
          btn(
            Icons.chevron_left,
            'an_back',
            _ply > 0 ? () => _go(_ply - 1) : null,
          ),
          SizedBox(
            width: 80,
            child: Text(
              _ply == 0 ? 'Start' : '${tx('Zug', 'Move')} ${(_ply + 1) ~/ 2}',
              key: const Key('an_ply'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          btn(
            Icons.chevron_right,
            'an_forward',
            _ply < n ? () => _go(_ply + 1) : null,
          ),
          btn(Icons.last_page, 'an_last', _ply < n ? () => _go(n) : null),
          btn(
            Icons.swap_vert,
            'an_flip',
            () => setState(() => _flipped = !_flipped),
          ),
          btn(
            Icons.alt_route,
            'an_whatif',
            () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PracticePage(
                  start: _game.positions[_ply],
                  title: 'What If?',
                  intro: tx(
                    'Probiere hier andere Züge aus. Der Computer bewertet jede Stellung '
                        'und zieht auf Wunsch für die andere Seite.',
                    'Try other moves here. The computer evaluates every position and '
                        'moves for the other side if you like.',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value});
  final double? value;

  @override
  Widget build(BuildContext context) => LuxuryCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Text(
          value == null
              ? tx('Analyse wird vorbereitet …', 'Preparing analysis …')
              : '${tx('Der Computer prüft jeden Zug …', 'The computer checks every move …')} ${((value ?? 0) * 100).round()} %',
          key: const Key('analysis_progress'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            color: AppColors.gold,
            backgroundColor: AppColors.track,
          ),
        ),
      ],
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.analysis,
    required this.white,
    required this.black,
  });

  final GameAnalysis analysis;
  final String white;
  final String black;

  @override
  Widget build(BuildContext context) {
    Widget column(PieceColor c, String name) {
      final s = analysis.summary(c);
      return Expanded(
        child: Padding(
         padding: const EdgeInsets.symmetric(horizontal: 6),
         child: Column(
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              '${s.accuracy.round()} %',
              key: Key('accuracy_${c.name}'),
              style: AppText.display(28, color: AppColors.gold),
            ),
            Text(
              tx('Genauigkeit', 'Accuracy'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                for (final mc in [
                  MoveClass.inaccuracy,
                  MoveClass.mistake,
                  MoveClass.blunder,
                ])
                  Text(
                    '${s.count(mc)} ${mc.label}',
                    style: TextStyle(
                      color: moveClassColor(mc),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
        ),
       ),
      );
    }

    return LuxuryCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: IntrinsicHeight(
        child: Row(
          children: [
            column(PieceColor.white, white),
            Container(width: 1, color: AppColors.divider),
            column(PieceColor.black, black),
          ],
        ),
      ),
    );
  }
}

class _MoveCard extends StatelessWidget {
  const _MoveCard({
    required this.analysis,
    required this.ply,
    required this.showBest,
    required this.onToggleBest,
  });

  final GameAnalysis analysis;
  final int ply;
  final bool showBest;
  final VoidCallback onToggleBest;

  @override
  Widget build(BuildContext context) {
    final evals = analysis.evals;
    final position = analysis.game.positions[ply];
    String? bestHere;
    final uci = ply < evals.length ? evals[ply].bestUci : null;
    if (uci != null) {
      final m = position.legalMoves.where((m) => m.uci == uci).firstOrNull;
      if (m != null) bestHere = san(position.copy().notation(m));
    }
    final evalText = ply < evals.length
        ? formatEval(evals[ply].scoreWhite)
        : '';
    final move = ply == 0 ? null : analysis.moves[ply - 1];

    return LuxuryCard(
      key: const Key('move_card'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: move != null
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: moveClassColor(move.moveClass)
                                .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: moveClassColor(move.moveClass),
                            ),
                          ),
                          child: Text(
                            '${san(move.playedSan)}  ${move.moveClass.symbol} ${move.moveClass.label}',
                            key: const Key('move_class'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: moveClassColor(move.moveClass),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : Text(
                          tx('Startstellung', 'Starting position'),
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                evalText,
                key: const Key('eval_text'),
                style: AppText.display(20, weight: 700),
              ),
            ],
          ),
          if (move != null) ...[
            const SizedBox(height: 10),
            Text(
              move.explanation,
              key: const Key('explanation'),
              style: const TextStyle(fontSize: 14.5, height: 1.35),
            ),
          ],
          if (bestHere != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${tx('Bester Zug jetzt', 'Best move now')}: $bestHere',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ),
                TextButton(
                  key: const Key('toggle_best'),
                  onPressed: onToggleBest,
                  child: Text(
                    showBest ? tx('Ausblenden', 'Hide') : tx('Zeigen', 'Show'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MoveList extends StatelessWidget {
  const _MoveList({
    required this.game,
    required this.analysis,
    required this.ply,
    required this.onSelect,
  });

  final ChessGame game;
  final GameAnalysis? analysis;
  final int ply;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final moves = game.moves;
    final startWhite = game.positions.first.sideToMove == PieceColor.white;
    final startNo = game.positions.first.fullmoveNumber;
    return LuxuryCard(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (var i = 0; i < moves.length; i++)
            Builder(
              builder: (context) {
                final white = startWhite ? i.isEven : i.isOdd;
                final no = startNo + (i + (startWhite ? 0 : 1)) ~/ 2;
                final a = analysis?.moves[i];
                final selected = i + 1 == ply;
                final color = a == null || !a.moveClass.isError
                    ? (selected ? AppColors.goldLight : AppColors.text)
                    : moveClassColor(a.moveClass);
                return InkWell(
                  key: Key('an_move_$i'),
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => onSelect(i + 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.gold.withValues(alpha: 0.25)
                          : null,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${white ? '$no. ' : (i == 0 ? '$no… ' : '')}'
                      '${san(moves[i].notation)}'
                      '${a != null && a.moveClass.isError ? a.moveClass.symbol : ''}',
                      style: TextStyle(
                        color: color,
                        fontSize: 13.5,
                        fontWeight: a != null && a.moveClass.isError
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
