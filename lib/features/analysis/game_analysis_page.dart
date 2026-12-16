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
import '../coach/coach_service.dart';
import '../coach/coaches.dart';
import '../coach/practice_page.dart';
import '../puzzles/puzzle.dart';
import '../puzzles/puzzle_hub_page.dart';
import '../puzzles/puzzle_page.dart';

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
    this.focus,
  });

  /// Die Seite des Menschen: Bericht und Fehler beziehen sich auf sie.
  final PieceColor? focus;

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
      msPerPosition: _game.moves.isEmpty ? 2000 : null,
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
          final progress = _service.progressOf(widget.id);
          final partial = analysis == null
              ? _service.partialAnalysis(widget.id, _game)
              : null;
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
                if (analysis == null) ...[
                  _Progress(
                    progress: progress,
                    onCancel: () => _service.cancel(widget.id),
                  ),
                  if (partial != null && _game.moves.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    EvalGraph(
                      evals: partial.evals,
                      moves: partial.moves,
                      selectedPly: _ply.clamp(0, partial.moves.length).toInt(),
                      onSelect: _go,
                    ),
                  ],
                  if (progress == null && _game.moves.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _ModeButtons(
                      deep: false,
                      onQuick: () => _service.request(widget.id, _game,
                          persist: widget.persist),
                      onDeep: () => _service.request(widget.id, _game,
                          persist: widget.persist, mode: AnalysisMode.deep),
                    ),
                  ],
                ] else ...[
                  if (_game.moves.isNotEmpty) ...[
                    _DepthLine(
                      deep: _service.isDeep(widget.id),
                      running: progress,
                      onDeep: () => _service.request(widget.id, _game,
                          persist: widget.persist, mode: AnalysisMode.deep),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (_game.moves.isNotEmpty) ...[
                    _Summary(
                      analysis: analysis,
                      white: widget.white ?? tx('Weiß', 'White'),
                      black: widget.black ?? tx('Schwarz', 'Black'),
                    ),
                    const SizedBox(height: 12),
                    _EvalBar(scoreWhite: analysis.evals[_ply.clamp(0, analysis.evals.length - 1).toInt()].scoreWhite),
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
                if (analysis != null && _game.moves.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _PlayerReport(
                    analysis: analysis,
                    color: widget.focus ?? PieceColor.white,
                    name: widget.focus == null
                        ? null
                        : (widget.focus == PieceColor.white ? widget.white : widget.black),
                    onJump: _go,
                    onTrain: (list) => openPuzzles(context, PuzzleMode.own, list: list),
                    mistakePuzzles: () => _mistakePuzzles(analysis),
                  ),
                ],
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

  /// Übungsaufgaben aus den eigenen Fehlern dieser Partie.
  List<Puzzle> _mistakePuzzles(GameAnalysis a) {
    final me = widget.focus ?? PieceColor.white;
    return [
      for (final m in a.moves)
        if (m.mover == me && m.moveClass.isError && m.moveClass != MoveClass.inaccuracy && m.best != null)
          Puzzle(
            id: 'train-${widget.id}-${m.ply}',
            fen: a.game.positions[m.ply].toFen(),
            last: m.ply > 0 ? a.game.moves[m.ply - 1].move.uci : null,
            moves: [m.best!.uci],
            rating: m.moveClass == MoveClass.blunder ? 1000 : 1300,
            themes: const [PuzzleTheme.own],
            chess960: a.game.positions.first.chess960,
            playedInGame: m.playedSan,
          ),
    ];
  }

  Widget _board(GameAnalysis? analysis) {
    final position = _game.positions[_ply];
    final last = _ply == 0 ? null : _game.moves[_ply - 1].move;
    // Pfeile: gespielter Zug in Farbe der Einstufung, bester Zug in Grün.
    final arrows = <BoardArrow>[];
    final marks = <int, Color>{};
    if (analysis != null && _ply > 0 && _ply - 1 < analysis.moves.length) {
      final m = analysis.moves[_ply - 1];
      final c = moveClassColor(m.moveClass);
      marks[m.played.to] = c;
      if (m.moveClass.isError) arrows.add(BoardArrow(m.played.from, m.played.to, c));
    }
    if (analysis != null && _showBest && _ply < analysis.evals.length) {
      final uci = analysis.evals[_ply].bestUci;
      final best = uci == null ? null : position.legalMoves.where((m) => m.uci == uci).firstOrNull;
      if (best != null) arrows.add(BoardArrow(best.from, best.to, const Color(0xFF5FB86A)));
    }
    return ChessBoard(
      position: position,
      selected: null,
      lastMove: last,
      moveCount: _ply,
      arrows: arrows,
      marks: marks,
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

String _eta(Duration d) {
  final s = d.inSeconds;
  if (s < 60) return tx('noch ca. $s s', 'about $s s left');
  return tx('noch ca. ${(s / 60).ceil()} min', 'about ${(s / 60).ceil()} min left');
}

class _Progress extends StatelessWidget {
  const _Progress({required this.progress, required this.onCancel});
  final AnalysisProgress? progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final moves = p == null ? 0 : (p.total - 1).clamp(0, 9999);
    final done = p == null ? 0 : (p.done - 1).clamp(0, moves);
    final eta = p?.eta;
    final step = p == null
        ? tx('Analyse abgebrochen.', 'Analysis cancelled.')
        : p.waiting
            ? tx('Wartet auf eine andere Analyse …', 'Waiting for another analysis …')
            : done < moves
                ? tx('Prüfe Zug ${done ~/ 2 + 1} (${done + 1} von $moves Halbzügen)',
                    'Checking move ${done ~/ 2 + 1} (${done + 1} of $moves plies)')
                : tx('Fertig, Ergebnis wird erstellt …', 'Done, building the report …');
    return LuxuryCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            p == null
                ? step
                : '${p.deep ? tx('Gründliche Analyse', 'Deep analysis') : tx('Schnelle Analyse', 'Quick analysis')} · ${(p.value * 100).round()} %',
            key: const Key('analysis_progress'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: p?.value ?? 0,
              minHeight: 6,
              color: AppColors.gold,
              backgroundColor: AppColors.track,
            ),
          ),
          if (p != null) ...[
            const SizedBox(height: 8),
            Text(
              [step, if (eta != null) _eta(eta)].join(' · '),
              key: const Key('analysis_step'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              key: const Key('analysis_cancel'),
              onPressed: onCancel,
              icon: const Icon(Icons.close, size: 18),
              label: Text(tx('Abbrechen', 'Cancel')),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeButtons extends StatelessWidget {
  const _ModeButtons({required this.deep, required this.onQuick, required this.onDeep});
  final bool deep;
  final VoidCallback onQuick;
  final VoidCallback onDeep;

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            key: const Key('analysis_quick'),
            onPressed: onQuick,
            icon: const Icon(Icons.bolt, size: 18),
            label: Text(tx('Schnell', 'Quick')),
          ),
          OutlinedButton.icon(
            key: const Key('analysis_deep'),
            onPressed: onDeep,
            icon: const Icon(Icons.manage_search, size: 18),
            label: Text(tx('Gründlich', 'Deep')),
          ),
        ],
      );
}

/// Zeigt, wie genau die Analyse ist, und bietet die gründliche an.
class _DepthLine extends StatelessWidget {
  const _DepthLine({required this.deep, required this.running, required this.onDeep});
  final bool deep;
  final AnalysisProgress? running;
  final VoidCallback onDeep;

  @override
  Widget build(BuildContext context) {
    final r = running;
    final text = deep
        ? tx('Gründliche Analyse', 'Deep analysis')
        : r != null
            ? tx('Schnelle Analyse · gründliche läuft (${(r.value * 100).round()} %)',
                'Quick analysis · deep running (${(r.value * 100).round()} %)')
            : tx('Schnelle Analyse', 'Quick analysis');
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(deep ? Icons.verified_outlined : Icons.bolt,
            size: 16, color: AppColors.gold),
        const SizedBox(width: 6),
        Flexible(
          child: Text(text,
              key: const Key('analysis_depth'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        ),
        if (!deep && r == null)
          TextButton(
            key: const Key('analysis_deep'),
            onPressed: onDeep,
            child: Text(tx('Gründlich prüfen', 'Analyse deeper')),
          ),
      ],
    );
  }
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
                  MoveClass.miss,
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
      if (m != null) bestHere = plainMove(position, m);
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
                            '${move.moveClass.symbol} ${move.moveClass.label}',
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
            const SizedBox(height: 8),
            Text(
              '${move.mover.label}: ${plainMove(analysis.game.positions[move.ply], move.played, san(move.playedSan))}',
              key: const Key('played_plain'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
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


/// Bewertungsbalken: Anteil Weiß (links hell) gegen Schwarz.
class _EvalBar extends StatelessWidget {
  const _EvalBar({required this.scoreWhite});
  final int scoreWhite;

  @override
  Widget build(BuildContext context) {
    final w = (winPercent(scoreWhite) / 100).clamp(0.02, 0.98).toDouble();
    return Row(
      key: const Key('eval_bar'),
      children: [
        Text(formatEval(scoreWhite), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 12,
              child: Row(children: [
                Expanded(flex: (w * 1000).round(), child: const ColoredBox(color: Color(0xFFF2ECDF))),
                Expanded(flex: ((1 - w) * 1000).round(), child: const ColoredBox(color: Color(0xFF1B1B1F))),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bericht für den Menschen: Genauigkeit, eigene Fehler, verpasste Chancen,
/// Schlüsselmomente, Fehlertraining und persönliche Zusammenfassung.
MistakeKind? _topKind(PlayerSummary s) {
  final counts = <MistakeKind, int>{};
  for (final m in s.errors) {
    if (m.kind != MistakeKind.none) counts[m.kind] = (counts[m.kind] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;
  return (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
}

class _PlayerReport extends StatelessWidget {
  const _PlayerReport({
    required this.analysis,
    required this.color,
    required this.name,
    required this.onJump,
    required this.onTrain,
    required this.mistakePuzzles,
  });
  final GameAnalysis analysis;
  final PieceColor color;
  final String? name;
  final void Function(int ply) onJump;
  final void Function(List<Puzzle> list) onTrain;
  final List<Puzzle> Function() mistakePuzzles;

  @override
  Widget build(BuildContext context) {
    final s = analysis.summary(color);
    final errors = s.errors;
    final key = analysis.keyMoments();
    final train = mistakePuzzles();
    Widget stat(String label, int n, String k) => Column(children: [
          Text('$n', key: Key(k), style: AppText.display(20, color: n == 0 ? AppColors.textMuted : AppColors.gold)),
          Text(label, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ]);
    Widget moveRow(MoveAnalysis m, String prefix) => InkWell(
          key: Key('${prefix}_${m.ply}'),
          onTap: () => onJump(m.ply + 1),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 44,
                child: Text('${m.ply ~/ 2 + 1}${m.mover == PieceColor.white ? '.' : '…'}',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: moveClassColor(m.moveClass).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(m.moveClass.label,
                    style: TextStyle(color: moveClassColor(m.moveClass), fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(m.explanation, style: const TextStyle(fontSize: 13, height: 1.3)),
              ),
            ]),
          ),
        );
    return LuxuryCard(
      key: const Key('analysis_report'),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name == null ? tx('Dein Bericht', 'Your report') : tx('Bericht für $name', 'Report for $name'),
            style: AppText.display(19, weight: 700)),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          Column(children: [
            Text('${s.accuracy.round()} %', key: const Key('report_accuracy'),
                style: AppText.display(24, color: AppColors.gold)),
            Text(tx('Genauigkeit', 'Accuracy'), style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
          stat(tx('Fehler', 'Errors'), errors.length, 'report_errors'),
          stat(tx('Matt\nübersehen', 'Missed\nmates'), s.missedMates, 'report_missed_mates'),
          stat(tx('Material\nverpasst', 'Missed\nmaterial'), s.missedMaterial, 'report_missed_material'),
        ]),
        const SizedBox(height: 12),
        Text(s.personalSummary, key: const Key('report_summary'),
            style: const TextStyle(fontSize: 14, height: 1.4)),
        const SizedBox(height: 10),
        Row(key: const Key('report_coach'), crossAxisAlignment: CrossAxisAlignment.start, children: [
          CoachAvatar(CoachService.instance.persona, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              s.errors.isEmpty
                  ? tx('${CoachService.instance.persona.label}: Saubere Partie ohne Fehler – weiter so!',
                      '${CoachService.instance.persona.label}: A clean game without mistakes – keep it up!')
                  : CoachService.instance.persona.tipFor(_topKind(s)),
              style: TextStyle(fontSize: 13, height: 1.35, color: AppColors.textMuted),
            ),
          ),
        ]),
        if (key.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(tx('Schlüsselmomente', 'Key moments'), style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final m in key) moveRow(m, 'key_ply'),
        ],
        if (errors.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(tx('Deine Fehler', 'Your mistakes'), style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final m in errors.take(8)) moveRow(m, 'error_ply'),
        ],
        if (train.isNotEmpty) ...[
          const SizedBox(height: 12),
          Center(
            child: OutlinedButton.icon(
              key: const Key('train_mistakes'),
              onPressed: () => onTrain(train),
              icon: const Icon(Icons.fitness_center, size: 18),
              label: Text(tx('Fehler üben (${train.length})', 'Practise mistakes (${train.length})')),
            ),
          ),
        ],
      ]),
    );
  }
}
