import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/game_analysis.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../engine/chess_engine.dart';
import '../engine/engine_runner.dart';
import '../sound/sound_service.dart';

/// Übungsbrett für „What If?“ (frei erkunden, Computer bewertet) und
/// „Second Chance“ (kritischen Moment nochmal gegen den Computer spielen).
/// Partien hier zählen nicht für die Wertung und werden nicht gespeichert.
class PracticePage extends StatefulWidget {
  const PracticePage({
    super.key,
    required this.start,
    required this.title,
    this.intro,
    this.human,
    this.level,
    this.bestHint,
    this.onStarted,
    this.evalMs = 400,
  });

  final ChessPosition start;
  final String title;
  final String? intro;

  /// Second Chance: deine Farbe (der Computer antwortet). null = What If.
  final PieceColor? human;
  final EngineLevel? level;

  /// Bester Zug (als Tipp, deutsche Notation).
  final String? bestHint;
  final VoidCallback? onStarted;
  final int evalMs;

  bool get isSecondChance => human != null;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  late ChessGame _game = ChessGame(widget.start.copy());
  final _engine = EngineRunner();
  int? _selected;
  int? _evalWhite;
  bool _thinking = false;
  bool _evaluating = false;
  bool _showHint = false;
  int _token = 0;
  Future<void> _busy = Future.value();

  /// Only one engine search at a time: the in-process engine shares one
  /// board, so overlapping searches would corrupt it.
  Future<EngineResult?> _search(ChessPosition pos, EngineLevel level,
      {int? maxTimeMs}) {
    _engine.cancel();
    final history = List.of(_game.positions);
    final f = _busy.then((_) => _engine.findMove(pos.copy(), level,
        history: history, maxTimeMs: maxTimeMs));
    _busy = f.then((_) {}, onError: (_) {});
    return f;
  }

  ChessPosition get _pos => _game.position;
  bool get _computerToMove =>
      widget.isSecondChance && _pos.sideToMove != widget.human;
  bool get _canMove => _game.outcome == null && !_thinking && !_computerToMove;

  @override
  void initState() {
    super.initState();
    widget.onStarted?.call();
    if (_computerToMove && _game.outcome == null) {
      _computerMove();
    } else {
      _evaluate();
    }
  }

  @override
  void dispose() {
    _token++;
    _engine.cancel();
    _engine.dispose();
    super.dispose();
  }

  Future<void> _evaluate() async {
    final t = ++_token;
    if (_game.outcome != null) {
      final o = _game.outcome!;
      setState(() => _evalWhite = o.winner == null
          ? 0
          : (o.winner == PieceColor.white ? kMateScore : -kMateScore));
      return;
    }
    setState(() => _evaluating = true);
    final r = await _search(_pos, EngineLevel.all.last,
        maxTimeMs: widget.evalMs);
    if (!mounted || t != _token) return;
    setState(() {
      _evaluating = false;
      if (r != null) {
        _evalWhite = _pos.sideToMove == PieceColor.white ? r.score : -r.score;
      }
    });
  }

  void _afterMove() {
    final m = _game.lastMove?.move;
    if (m != null) {
      SoundService.instance.playForMove(
        capture: m.captured != null || m.isEnPassant,
        check: _pos.isInCheck(_pos.sideToMove),
        gameOver: _game.outcome != null,
      );
    }
    if (_computerToMove && _game.outcome == null) {
      _computerMove();
    } else {
      _evaluate();
    }
  }

  Future<void> _computerMove() async {
    final t = ++_token;
    setState(() {
      _thinking = true;
      _evaluating = false;
    });
    final r = await _search(_pos, widget.level ?? EngineLevel.all[5]);
    if (!mounted || t != _token) return;
    setState(() {
      _thinking = false;
      if (r != null) {
        _game.play(r.move.from, r.move.to, promotion: r.move.promotion);
      }
    });
    if (r != null) _afterMove();
  }

  void _onTap(int sq) {
    if (!_canMove) return;
    if (_selected != null && _pos.isLegal(_selected!, sq)) {
      _move(_selected!, sq);
      return;
    }
    final p = _pos.pieceAt(sq);
    setState(() => _selected =
        p != null && p.color == _pos.sideToMove && _selected != sq ? sq : null);
  }

  void _move(int from, int to) {
    if (!_canMove || !_pos.isLegal(from, to)) {
      setState(() => _selected = null);
      return;
    }
    final promo = _pos.isPromotion(from, to) ? PieceType.queen : null;
    setState(() {
      _game.play(from, to, promotion: promo);
      _selected = null;
    });
    _afterMove();
  }

  void _undo() {
    _token++;
    _engine.cancel();
    setState(() {
      _thinking = false;
      _game.undo();
      // Bei Second Chance auch den Computerzug zurücknehmen.
      if (widget.isSecondChance && _pos.sideToMove != widget.human) _game.undo();
      _selected = null;
    });
    _evaluate();
  }

  void _reset() {
    _token++;
    _engine.cancel();
    setState(() {
      _thinking = false;
      _game = ChessGame(widget.start.copy());
      _selected = null;
    });
    _evaluate();
  }

  String _evalLabel() {
    final e = _evalWhite;
    if (e == null) return '…';
    final mine = widget.human ?? PieceColor.white;
    final forMe = mine == PieceColor.white ? e : -e;
    final word = forMe > 150
        ? tx('Du stehst besser', 'You are better')
        : forMe < -150
            ? tx('Du stehst schlechter', 'You are worse')
            : tx('Ungefähr ausgeglichen', 'Roughly equal');
    return widget.isSecondChance
        ? '${formatEval(e)} · $word'
        : formatEval(e);
  }

  @override
  Widget build(BuildContext context) {
    final outcome = _game.outcome;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(widget.title, style: AppText.display(20)),
        centerTitle: true,
      ),
      child: LayoutBuilder(builder: (context, c) {
        final size = (c.maxHeight - 300).clamp(240.0, c.maxWidth - 32).toDouble();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            if (widget.intro != null) ...[
              Text(widget.intro!,
                  key: const Key('practice_intro'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14.5, height: 1.35)),
              const SizedBox(height: 10),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.query_stats, color: AppColors.gold, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${tx('Bewertung', 'Evaluation')}: ${_evalLabel()}',
                    key: const Key('practice_eval'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (_evaluating || _thinking) ...[
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Center(
              child: SizedBox(
                width: size,
                child: ChessBoard(
                  key: const Key('practice_board'),
                  position: _pos,
                  selected: _selected,
                  lastMove: _game.lastMove?.move,
                  moveCount: _game.moves.length,
                  flipped: (widget.human ?? widget.start.sideToMove) == PieceColor.black,
                  interactive: _canMove,
                  onSquareTap: _onTap,
                  onDragStart: (sq) {
                    if (_canMove) setState(() => _selected = sq);
                  },
                  onDrop: _move,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (outcome != null)
              LuxuryCard(
                key: const Key('practice_outcome'),
                padding: const EdgeInsets.all(12),
                child: Text(
                  '${outcome.title} – ${outcome.reason.label}',
                  textAlign: TextAlign.center,
                  style: AppText.display(17, weight: 700),
                ),
              ),
            if (_showHint && widget.bestHint != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  tx('Tipp: Der Computer empfahl ${san(widget.bestHint!)}.',
                      'Hint: the computer recommended ${san(widget.bestHint!)}.'),
                  key: const Key('practice_hint_text'),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  key: const Key('practice_undo'),
                  onPressed: _game.canUndo && !_thinking ? _undo : null,
                  icon: const Icon(Icons.undo, size: 18),
                  label: Text(tx('Zurück', 'Undo')),
                ),
                OutlinedButton.icon(
                  key: const Key('practice_reset'),
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: Text(tx('Neu starten', 'Restart')),
                ),
                if (!widget.isSecondChance)
                  OutlinedButton.icon(
                    key: const Key('practice_engine'),
                    onPressed: _canMove ? _computerMove : null,
                    icon: const Icon(Icons.smart_toy_outlined, size: 18),
                    label: Text(tx('Computer zieht', 'Computer moves')),
                  ),
                if (widget.bestHint != null && !_showHint)
                  OutlinedButton.icon(
                    key: const Key('practice_hint'),
                    onPressed: () => setState(() => _showHint = true),
                    icon: const Icon(Icons.lightbulb_outline, size: 18),
                    label: Text(tx('Tipp', 'Hint')),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              tx('Übung: zählt nicht für die Wertung und wird nicht gespeichert.',
                  'Practice: does not count for your rating and is not saved.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        );
      }),
    );
  }
}
