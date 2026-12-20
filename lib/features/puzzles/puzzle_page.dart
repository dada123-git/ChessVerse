import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/analysis_widgets.dart';
import '../analysis/game_analysis.dart';
import '../board/board_layout.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../sound/sound_service.dart';
import '../../core/widgets/royal_alert.dart';
import 'puzzle.dart';
import 'puzzle_explain.dart';
import 'puzzle_service.dart';

/// Wie die Rätsel ausgewählt werden.
enum PuzzleMode { daily, training, own, rush }

/// Rätsel lösen: Tagesrätsel, Training, eigene Fehler oder Zeit-Challenge.
class PuzzlePage extends StatefulWidget {
  const PuzzlePage({
    super.key,
    required this.mode,
    this.filter = PuzzleFilter.all,
    this.list,
    this.rushSeconds = 180,
    this.replyDelay = const Duration(milliseconds: 450),
  });

  final PuzzleMode mode;
  final PuzzleFilter filter;

  /// Feste Liste (eigene Fehler).
  final List<Puzzle>? list;

  /// Dauer der Zeit-Challenge.
  final int rushSeconds;

  /// Pause vor dem Gegenzug.
  final Duration replyDelay;

  @override
  State<PuzzlePage> createState() => _PuzzlePageState();
}

enum _Tone { info, good, bad }

class _PuzzlePageState extends State<PuzzlePage> {
  final _service = PuzzleService.instance;
  PuzzleRun? _run;
  int? _selected;
  ChessMove? _hint;
  int _hintLevel = 0;
  String _message = '';
  _Tone _tone = _Tone.info;
  bool _recorded = false;
  int? _delta;
  bool _busy = false;
  final Set<String> _seen = {};
  int _listIndex = 0;

  /// Falsche Versuche dieses Rätsels: Stellung, Zug, erwarteter Zug.
  final List<(ChessPosition, ChessMove, ChessMove)> _wrongTries = [];

  // Zeit-Challenge
  Timer? _timer;
  late int _secondsLeft = widget.rushSeconds;
  int _lives = 3;
  int _score = 0;
  int _rushTarget = 700;
  bool _rushOver = false;

  bool get _rush => widget.mode == PuzzleMode.rush;

  @override
  void initState() {
    super.initState();
    _loadNext();
    if (_rush) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _rushOver) return;
        setState(() => _secondsLeft--);
        if (_secondsLeft <= 0) _endRush();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Puzzle? _pick() {
    switch (widget.mode) {
      case PuzzleMode.daily:
        return _seen.isEmpty ? _service.daily() : null;
      case PuzzleMode.own:
        final list = widget.list ?? const [];
        return _listIndex < list.length ? list[_listIndex++] : null;
      case PuzzleMode.training:
        return _service.next(filter: widget.filter, exclude: _seen);
      case PuzzleMode.rush:
        return _service.next(target: _rushTarget, exclude: _seen);
    }
  }

  void _loadNext() {
    final p = _pick();
    setState(() {
      _selected = null;
      _hint = null;
      _hintLevel = 0;
      _recorded = false;
      _delta = null;
      _busy = false;
      _wrongTries.clear();
      if (p == null) {
        _run = null;
        return;
      }
      _seen.add(p.id);
      _run = PuzzleRun(p);
      _tone = _Tone.info;
      _message = p.playedInGame != null
          ? tx('In deiner Partie hast du hier ${san(p.playedInGame!)} gespielt. '
                  'Finde einen besseren Zug.',
              'In your game you played ${san(p.playedInGame!)} here. '
                  'Find a better move.')
          : p.theme.explanation;
    });
  }

  Future<void> _record(bool success) async {
    if (_recorded || _rush) return;
    _recorded = true;
    final run = _run!;
    final d = await _service.record(
      run.puzzle,
      success: success,
      daily: widget.mode == PuzzleMode.daily,
      rated: widget.mode != PuzzleMode.own,
    );
    if (mounted && widget.mode != PuzzleMode.own) setState(() => _delta = d);
  }

  void _sound(ChessMove m, ChessPosition after) {
    SoundService.instance.playForMove(
      capture: m.captured != null || m.isEnPassant,
      check: after.isInCheck(after.sideToMove),
      gameOver: after.isCheckmate,
    );
  }

  bool get _canMove {
    final r = _run;
    return r != null && !r.solved && !r.opponentToMove && !_busy && !_rushOver;
  }

  void _onSquareTap(int sq) {
    final run = _run;
    if (!_canMove || run == null) return;
    final pos = run.position;
    if (_selected != null && pos.isLegal(_selected!, sq)) {
      _tryMove(_selected!, sq);
      return;
    }
    final piece = pos.pieceAt(sq);
    setState(() {
      _selected = piece != null &&
              piece.color == pos.sideToMove &&
              _selected != sq
          ? sq
          : null;
    });
  }

  void _tryMove(int from, int to) {
    final run = _run;
    if (!_canMove || run == null) return;
    final pos = run.position;
    if (!pos.isLegal(from, to)) {
      setState(() => _selected = null);
      return;
    }
    PieceType? promotion;
    if (pos.isPromotion(from, to)) {
      final exp = run.expected;
      promotion = exp != null && exp.from == from && exp.to == to
          ? exp.promotion
          : PieceType.queen;
    }
    final move = pos.legalMoves.firstWhere((m) =>
        m.from == from && m.to == to && m.promotion == promotion);
    final result = run.tryMove(move);
    setState(() {
      _selected = null;
      _hint = null;
    });
    switch (result) {
      case PuzzleStep.wrong:
        _onWrong(move);
      case PuzzleStep.correct:
        _sound(move, run.position);
        setState(() {
          _tone = _Tone.good;
          _message = tx('Richtig! Weiter so …', 'Correct! Keep going …');
          _busy = true;
        });
        Future<void>.delayed(widget.replyDelay, () {
          if (!mounted || _run != run) return;
          run.playOpponent();
          if (run.lastMove != null) _sound(run.lastMove!, run.position);
          setState(() {
            _busy = false;
            _message = tx('Und jetzt? Finde den nächsten Zug.',
                'And now? Find the next move.');
            _tone = _Tone.info;
          });
        });
      case PuzzleStep.solved:
        _sound(move, run.position);
        _onSolved();
    }
  }

  void _onWrong(ChessMove move) {
    final run = _run!;
    SoundService.instance.play(GameSound.check);
    if (_rush) {
      setState(() {
        _lives--;
        _tone = _Tone.bad;
        _message = tx('Falsch – ein Leben weniger.', 'Wrong – one life lost.');
        _busy = true;
      });
      if (_lives <= 0) {
        _endRush();
      } else {
        Future<void>.delayed(const Duration(milliseconds: 700), () {
          if (mounted && !_rushOver) {
            _rushTarget = (_rushTarget - 50).clamp(600, 2400);
            _loadNext();
          }
        });
      }
      return;
    }
    _record(false);
    final exp = run.expected;
    final why = exp == null
        ? const <String>[]
        : explainWrong(run.position, move, exp,
            mateExpected: run.puzzle.theme.isMate, revealBest: false);
    setState(() {
      if (exp != null) _wrongTries.add((run.position.copy(), move, exp));
      _tone = _Tone.bad;
      _message = tx(
        '${san(run.position.copy().notation(move))} ist nicht der beste Zug. '
            '${why.isEmpty ? '' : '${why.first} '}'
            'Versuch es noch einmal oder nimm einen Tipp.',
        '${san(run.position.copy().notation(move))} is not the best move. '
            '${why.isEmpty ? '' : '${why.first} '}'
            'Try again or take a hint.',
      );
    });
  }

  void _onSolved() {
    final run = _run!;
    if (_rush) {
      setState(() {
        _score++;
        _rushTarget += 60;
        _tone = _Tone.good;
        _message = tx('Gelöst!', 'Solved!');
        _busy = true;
      });
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted && !_rushOver) _loadNext();
      });
      return;
    }
    _record(!run.failed);
    setState(() {
      _tone = run.failed ? _Tone.info : _Tone.good;
      _message = run.failed
          ? tx('Gelöst – mit Hilfe. Beim nächsten Mal klappt es allein!',
              'Solved – with help. Next time on your own!')
          : tx('Richtig! Rätsel gelöst.', 'Correct! Puzzle solved.');
    });
  }

  void _showHint() {
    final run = _run;
    final exp = run?.expected;
    if (run == null || exp == null || !_canMove) return;
    run.failed = true;
    run.usedHint = true;
    _record(false);
    setState(() {
      _hintLevel++;
      if (_hintLevel == 1) {
        _selected = exp.from;
        _message = tx('Tipp: Ziehe mit der markierten Figur.',
            'Hint: move the highlighted piece.');
      } else {
        _hint = exp;
        _message = tx('Tipp: Der grüne Zug ist die Lösung.',
            'Hint: the green move is the solution.');
      }
      _tone = _Tone.info;
    });
  }

  Future<void> _showSolution() async {
    final run = _run;
    if (run == null || run.solved || _busy) return;
    _record(false);
    setState(() {
      _busy = true;
      _hint = null;
      _selected = null;
    });
    while (mounted && _run == run && !run.solved) {
      final more = run.showNext();
      if (run.lastMove != null) _sound(run.lastMove!, run.position);
      setState(() {});
      if (!more) break;
      await Future<void>.delayed(widget.replyDelay);
    }
    if (!mounted || _run != run) return;
    setState(() {
      _busy = false;
      _tone = _Tone.info;
      _message = tx('So geht die Lösung. Schau sie dir in Ruhe an.',
          'That is the solution. Take a moment to look at it.');
    });
  }

  Future<void> _endRush() async {
    if (_rushOver) return;
    _timer?.cancel();
    setState(() => _rushOver = true);
    final record = await _service.recordRush(_score);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => royalAlert(
        key: const Key('rush_result'),
        icon: record ? Icons.emoji_events : Icons.timer_outlined,
        highlight: record,
        title: record
            ? tx('Neuer Rekord!', 'New record!')
            : tx('Zeit-Challenge vorbei', 'Time challenge over'),
        content: tx(
          'Du hast $_score Rätsel gelöst. Dein Rekord: ${_service.stats.rushBest}.',
          'You solved $_score puzzles. Your record: ${_service.stats.rushBest}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(tx('Fertig', 'Done')),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).maybePop();
  }

  String get _title => switch (widget.mode) {
        PuzzleMode.daily => tx('Tagesrätsel', 'Daily puzzle'),
        PuzzleMode.training => switch (widget.filter) {
            PuzzleFilter.mate1 => tx('Matt in 1', 'Mate in 1'),
            PuzzleFilter.mate2 => tx('Matt in 2', 'Mate in 2'),
            PuzzleFilter.mate3 => tx('Matt in 3', 'Mate in 3'),
            final f when f.motif != null => f.motif!.label,
            _ => tx('Taktiktraining', 'Tactics training'),
          },
        PuzzleMode.own => tx('Aus deinen Fehlern', 'From your mistakes'),
        PuzzleMode.rush => tx('Zeit-Challenge', 'Time challenge'),
      };

  @override
  Widget build(BuildContext context) {
    final run = _run;
    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      appBar: AppBar(
        title: Text(_title, style: AppText.display(22)),
        centerTitle: true,
      ),
      child: run == null ? _empty() : _body(run),
    );
  }

  Widget _empty() => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            widget.mode == PuzzleMode.own
                ? tx('Keine weiteren Rätsel aus deinen Partien. Spiel gegen den '
                        'Computer – nach der Analyse entstehen hier neue Aufgaben.',
                    'No more puzzles from your games. Play against the computer – '
                        'new puzzles appear here after the analysis.')
                : tx('Keine weiteren Rätsel vorhanden.', 'No more puzzles available.'),
            key: const Key('puzzle_empty'),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );

  Widget _body(PuzzleRun run) {
    final p = run.puzzle;
    final solver = p.solver;
    final last = run.lastMove ??
        (p.last != null && p.last!.length >= 4
            ? ChessMove(parseSquare(p.last!.substring(0, 2)),
                parseSquare(p.last!.substring(2, 4)))
            : null);
    final toneColor = switch (_tone) {
      _Tone.good => moveClassColor(MoveClass.good),
      _Tone.bad => moveClassColor(MoveClass.blunder),
      _Tone.info => AppColors.gold,
    };
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 860;
      final boardSize = wide
          ? (c.maxHeight - 60).clamp(320.0, 600.0).toDouble()
          : narrowBoardSize(c, reserve: 200);
      final info = <Widget>[
            if (_rush) _rushBar() else _infoBar(p),
            const SizedBox(height: 6),
            Text(
              tx('Du spielst ${solver.label}', 'You play ${solver.label}'),
              key: const Key('puzzle_side'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
      ];
      final board =
            SizedBox(
              width: boardSize,
              child: ChessBoard(
                key: const Key('puzzle_board'),
                position: run.position,
                selected: _selected,
                lastMove: last,
                moveCount: run.moveCount,
                hint: _hint,
                flipped: solver == PieceColor.black,
                interactive: _canMove,
                onSquareTap: _onSquareTap,
                onDragStart: (sq) {
                  if (_canMove) setState(() => _selected = sq);
                },
                onDrop: _tryMove,
              ),
            );
      final message =
            SizedBox(
              width: boardSize,
              child: LuxuryCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      switch (_tone) {
                        _Tone.good => Icons.check_circle,
                        _Tone.bad => Icons.cancel,
                        _Tone.info => Icons.lightbulb_outline,
                      },
                      color: toneColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _message,
                        key: const Key('puzzle_message'),
                        style: const TextStyle(fontSize: 14.5, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            );
      if (wide) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              board,
              const SizedBox(width: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      ...info,
                      const SizedBox(height: 18),
                      SizedBox(width: double.infinity, child: message),
                      const SizedBox(height: 14),
                      if (!_rush) _buttons(run),
                      if (!_rush) ...[
                        const SizedBox(height: 14),
                        SizedBox(width: double.infinity, child: _explainPanel(run)),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 24),
        child: Column(
          children: [
            ...info,
            const SizedBox(height: 10),
            board,
            const SizedBox(height: 12),
            message,
            const SizedBox(height: 12),
            if (!_rush) _buttons(run),
            if (!_rush && run.solved) ...[
              const SizedBox(height: 12),
              SizedBox(width: boardSize, child: _explainPanel(run)),
            ],
          ],
        ),
      );
    });
  }

  /// Erklärung neben dem Brett: Motiv, falsche Versuche, nach dem Lösen die
  /// komplette Lösung und warum naheliegende Alternativen schwächer sind.
  Widget _explainPanel(PuzzleRun run) {
    final p = run.puzzle;
    final done = run.solved;
    TextStyle head() => AppText.display(15, weight: 700);
    const body = TextStyle(fontSize: 13.5, height: 1.4);
    Widget line(String? move, String text, Color color, IconData icon) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  if (move != null)
                    TextSpan(
                        text: '$move  ',
                        style: TextStyle(fontWeight: FontWeight.w700, color: color)),
                  TextSpan(text: text),
                ]), style: body),
              ),
            ],
          ),
        );
    final good = moveClassColor(MoveClass.good);
    final bad = moveClassColor(MoveClass.blunder);
    final children = <Widget>[
      Text(tx('Erklärung', 'Explanation'), style: head()),
      const SizedBox(height: 8),
      line(null, '${p.theme.label}: ${p.theme.explanation}', AppColors.gold,
          Icons.school_outlined),
    ];
    if (!done) {
      for (final (pos, m, best) in _wrongTries) {
        for (final w in explainWrong(pos, m, best,
            mateExpected: p.theme.isMate, revealBest: false)) {
          children.add(line(null, w, bad, Icons.close));
        }
      }
    } else {
      children
        ..add(const SizedBox(height: 4))
        ..add(Text(tx('Die Lösung Schritt für Schritt', 'The solution step by step'),
            style: head()))
        ..add(const SizedBox(height: 8));
      for (final l in explainSolution(p)) {
        children.add(line(
            l.move,
            l.text,
            l.good ? good : l.opponent ? AppColors.textMuted : AppColors.gold,
            l.good ? Icons.check_circle_outline : l.opponent ? Icons.reply : Icons.flag_outlined));
      }
      final tried = <String>{};
      final whyNot = <Widget>[];
      for (final (pos, m, best) in _wrongTries) {
        final txt = san(pos.notation(m));
        if (!tried.add(txt)) continue;
        whyNot.add(line(txt,
            explainWrong(pos, m, best, mateExpected: p.theme.isMate).join(' '),
            bad, Icons.close));
      }
      for (final (txt, why) in explainAlternatives(p)) {
        if (!tried.add(txt) || why.isEmpty) continue;
        whyNot.add(line(txt, why.join(' '), AppColors.textMuted, Icons.help_outline));
      }
      if (whyNot.isNotEmpty) {
        children
          ..add(const SizedBox(height: 4))
          ..add(Text(tx('Warum nicht …?', 'Why not …?'), style: head()))
          ..add(const SizedBox(height: 8))
          ..addAll(whyNot);
      }
    }
    return LuxuryCard(
      key: const Key('puzzle_explain'),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _infoBar(Puzzle p) {
    final stats = _service.stats;
    final d = _delta;
    return Column(
      children: [
        Text(p.theme.label,
            textAlign: TextAlign.center,
            style: AppText.display(18, weight: 700)),
        if (widget.mode != PuzzleMode.own)
          Text(
            '${tx('Schwierigkeit', 'Difficulty')} ${p.rating}  ·  '
            '${tx('Deine Wertung', 'Your rating')} ${stats.rating}'
            '${d == null || d == 0 ? '' : (d > 0 ? ' (+$d)' : ' ($d)')}',
            key: const Key('puzzle_rating'),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
      ],
    );
  }

  Widget _rushBar() {
    final m = (_secondsLeft ~/ 60).toString();
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(Icons.timer_outlined, color: AppColors.gold, size: 20),
        const SizedBox(width: 4),
        Text('$m:$s',
            key: const Key('rush_time'),
            style: AppText.display(20, weight: 700)),
        const SizedBox(width: 22),
        for (var i = 0; i < 3; i++)
          Icon(i < _lives ? Icons.favorite : Icons.favorite_border,
              color: moveClassColor(MoveClass.blunder), size: 20),
        const SizedBox(width: 22),
        Text('${tx('Gelöst', 'Solved')}: $_score',
            key: const Key('rush_score'),
            style: AppText.display(18, weight: 700)),
      ],
    );
  }

  Widget _buttons(PuzzleRun run) {
    final done = run.solved;
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        if (!done) ...[
          OutlinedButton.icon(
            key: const Key('puzzle_hint'),
            onPressed: _canMove ? _showHint : null,
            icon: const Icon(Icons.lightbulb_outline, size: 18),
            label: Text(tx('Tipp', 'Hint')),
          ),
          OutlinedButton.icon(
            key: const Key('puzzle_solution'),
            onPressed: _busy ? null : _showSolution,
            icon: const Icon(Icons.visibility_outlined, size: 18),
            label: Text(tx('Lösung zeigen', 'Show solution')),
          ),
        ],
        if (done && widget.mode != PuzzleMode.daily)
          FilledButton.icon(
            key: const Key('puzzle_next'),
            onPressed: _loadNext,
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: Text(tx('Nächstes Rätsel', 'Next puzzle')),
          ),
        if (done && widget.mode == PuzzleMode.daily)
          FilledButton.icon(
            key: const Key('puzzle_done'),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.check, size: 18),
            label: Text(tx('Fertig – bis morgen!', 'Done – see you tomorrow!')),
          ),
      ],
    );
  }
}
