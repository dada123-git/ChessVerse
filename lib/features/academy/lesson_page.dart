import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/analysis_widgets.dart';
import '../analysis/game_analysis.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../sound/sound_service.dart';
import 'academy_content.dart';
import '../../core/widgets/royal_alert.dart';
import 'academy_model.dart';
import 'academy_service.dart';
import 'placement.dart';
import 'certificate_page.dart';

/// Wofür die Schritte gespielt werden.
enum StepMode { lesson, exam, placement }

/// Spielt die Schritte einer Lektion, Prüfung oder des Einstufungstests ab.
class LessonPage extends StatefulWidget {
  const LessonPage({
    super.key,
    required this.title,
    required this.steps,
    required this.mode,
    this.lessonId,
    this.course,
    this.replyDelay = const Duration(milliseconds: 450),
    this.stepRatings,
  });

  /// Einstufungstest: Schwierigkeit je Schritt (null = Wissensfrage).
  final List<int?>? stepRatings;

  final String title;
  final List<LessonStep> steps;
  final StepMode mode;
  final String? lessonId;
  final Course? course;
  final Duration replyDelay;

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  int _index = 0;
  int _correct = 0;
  int _scored = 0;
  final Map<Topic, List<int>> _perTopic = {};
  // Einstufung: (Schwierigkeit, gelöst) der Brett-Aufgaben.
  final List<(int, bool)> _rated = [];
  int? _elo;
  // Test war schon gemacht: dieser Durchgang ist nur Übung.
  late final bool _practice =
      widget.mode == StepMode.placement && AcademyService.instance.placementDone;

  // Aufgabe
  TaskRun? _run;
  int? _selected;
  ChessMove? _hint;
  String? _feedback;
  bool? _feedbackGood;
  bool _busy = false;

  // Quiz
  int? _picked;

  // Ende
  bool _finished = false;
  bool? _passed;
  String? _recommended;

  bool get _strict => widget.mode != StepMode.lesson;
  LessonStep get _step => widget.steps[_index];

  @override
  void initState() {
    super.initState();
    _enter();
  }

  void _enter() {
    _selected = null;
    _hint = null;
    _feedback = null;
    _feedbackGood = null;
    _picked = null;
    _busy = false;
    final s = _step;
    _run = s is TaskStep ? TaskRun(s) : null;
  }

  void _score(Topic topic, bool ok) {
    _scored++;
    if (ok) _correct++;
    final rating = widget.stepRatings?.elementAtOrNull(_index);
    if (rating != null) _rated.add((rating, ok));
    final t = _perTopic.putIfAbsent(topic, () => [0, 0]);
    if (ok) t[0]++;
    t[1]++;
  }

  bool get _stepDone {
    final s = _step;
    if (s is InfoStep) return true;
    if (s is QuizStep) return _picked != null;
    final r = _run;
    return r != null && (r.done || (_strict && r.failed));
  }

  Future<void> _next() async {
    if (_index < widget.steps.length - 1) {
      setState(() {
        _index++;
        _enter();
      });
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    final service = AcademyService.instance;
    switch (widget.mode) {
      case StepMode.lesson:
        await service.completeLesson(
            widget.lessonId ?? widget.title, _correct, _scored, _perTopic);
      case StepMode.exam:
        _passed = await service.finishExam(
            widget.course!, _correct, _scored, _perTopic);
      case StepMode.placement:
        _elo = _rated.isEmpty ? null : estimatePlacementElo(_rated);
        _recommended = await service.finishPlacement(_correct, _perTopic,
            elo: _elo, total: _scored);
    }
    if (mounted) setState(() => _finished = true);
  }

  // ── Brett ────────────────────────────────────────────────────────────

  bool get _canMove {
    final r = _run;
    return r != null && !r.done && r.pendingReply == null && !_busy &&
        !(_strict && r.failed);
  }

  void _onSquareTap(int sq) {
    final r = _run;
    if (r == null || !_canMove) return;
    if (_selected != null && r.position.isLegal(_selected!, sq)) {
      _tryMove(_selected!, sq);
      return;
    }
    final piece = r.position.pieceAt(sq);
    setState(() => _selected = piece != null &&
            piece.color == r.position.sideToMove &&
            _selected != sq
        ? sq
        : null);
  }

  void _sound(ChessPosition after, ChessMove m) =>
      SoundService.instance.playForMove(
        capture: m.captured != null || m.isEnPassant,
        check: after.isInCheck(after.sideToMove),
        gameOver: after.isCheckmate,
      );

  void _tryMove(int from, int to) {
    final r = _run;
    if (r == null || !_canMove) return;
    final pos = r.position;
    if (!pos.isLegal(from, to)) {
      setState(() => _selected = null);
      return;
    }
    final exp = r.expected;
    final promo = pos.isPromotion(from, to)
        ? (exp != null && exp.from == from && exp.to == to
            ? exp.promotion
            : PieceType.queen)
        : null;
    final move = pos.legalMoves
        .firstWhere((m) => m.from == from && m.to == to && m.promotion == promo);
    final wasFailed = r.failed;
    final result = r.tryMove(move);
    final task = _step as TaskStep;
    setState(() {
      _selected = null;
      _hint = null;
    });
    switch (result) {
      case TaskResult.wrong:
        SoundService.instance.play(GameSound.check);
        if (_strict) {
          _score(task.topic, false);
          setState(() {
            _feedbackGood = false;
            _feedback = tx('Leider falsch. Weiter zur nächsten Aufgabe.',
                'Sorry, that is wrong. On to the next task.');
          });
        } else {
          if (!wasFailed) _score(task.topic, false);
          setState(() {
            _feedbackGood = false;
            _feedback = tx('Nicht ganz. Versuch es noch einmal.',
                'Not quite. Try again.');
          });
        }
      case TaskResult.correct:
        _sound(r.position, move);
        setState(() {
          _feedbackGood = true;
          _feedback = tx('Richtig! Weiter …', 'Correct! Keep going …');
          _busy = true;
        });
        Future<void>.delayed(widget.replyDelay, () {
          if (!mounted || _run != r) return;
          r.playReply();
          if (r.lastMove != null) _sound(r.position, r.lastMove!);
          setState(() {
            _busy = false;
            _feedbackGood = null;
            _feedback = tx('Und jetzt der nächste Zug.', 'And now the next move.');
          });
        });
      case TaskResult.done:
        _sound(r.position, move);
        if (!r.failed) _score(task.topic, true);
        setState(() {
          _feedbackGood = true;
          _feedback = task.success;
        });
    }
  }

  void _showHint() {
    final r = _run;
    final exp = r?.expected;
    if (r == null || exp == null) return;
    final task = _step as TaskStep;
    if (!r.failed) _score(task.topic, false);
    r.failed = true;
    setState(() {
      if (_selected != exp.from) {
        _selected = exp.from;
        _feedback = task.hint ??
            tx('Ziehe mit der markierten Figur.', 'Move the highlighted piece.');
      } else {
        _hint = exp;
        _feedback = tx('Der grüne Zug ist richtig.', 'The green move is correct.');
      }
      _feedbackGood = null;
    });
  }

  Future<void> _showSolution() async {
    final r = _run;
    if (r == null || r.done || _busy) return;
    final task = _step as TaskStep;
    if (!r.failed) _score(task.topic, false);
    setState(() {
      _busy = true;
      _hint = null;
      _selected = null;
    });
    while (mounted && _run == r && !r.done) {
      r.showNext();
      if (r.lastMove != null) _sound(r.position, r.lastMove!);
      setState(() {});
      if (r.done) break;
      await Future<void>.delayed(widget.replyDelay);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _feedbackGood = null;
      _feedback = task.success;
    });
  }

  // ── Quiz ─────────────────────────────────────────────────────────────

  void _pick(int i) {
    if (_picked != null) return;
    final q = _step as QuizStep;
    _score(q.topic, i == q.correct);
    setState(() => _picked = i);
  }

  // ── Aufbau ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(widget.title, style: AppText.display(20)),
        centerTitle: true,
      ),
      child: _finished ? _result() : _stepView(),
    );
  }

  Widget _board(ChessPosition pos, {bool interactive = false, ChessMove? show}) {
    return LayoutBuilder(builder: (context, c) {
      final size = c.maxWidth.clamp(240.0, 460.0).toDouble();
      final r = _run;
      return Center(
        child: SizedBox(
          width: size,
          child: ChessBoard(
            key: const Key('lesson_board'),
            position: pos,
            selected: interactive ? _selected : null,
            lastMove: interactive ? r?.lastMove : null,
            moveCount: interactive ? r?.moveCount : null,
            hint: interactive ? _hint : show,
            // Bei Aufgaben zählt die Seite, die anfängt (der Spieler). Sonst
            // würde sich das Brett nach jedem Zug drehen.
            flipped: interactive
                ? r?.playerSide == PieceColor.black
                : pos.sideToMove == PieceColor.black && _step is QuizStep,
            interactive: interactive && _canMove,
            onSquareTap: _onSquareTap,
            onDragStart: (sq) {
              if (_canMove) setState(() => _selected = sq);
            },
            onDrop: _tryMove,
          ),
        ),
      );
    });
  }

  Widget _stepView() {
    final s = _step;
    final total = widget.steps.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        Text(
          tx('Schritt ${_index + 1} von $total', 'Step ${_index + 1} of $total'),
          key: const Key('step_counter'),
          style: AppText.overline(color: AppColors.textMuted),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (_index + (_stepDone ? 1 : 0)) / total,
            minHeight: 6,
            color: AppColors.gold,
            backgroundColor: AppColors.track,
          ),
        ),
        const SizedBox(height: 16),
        ...switch (s) {
          InfoStep() => _info(s),
          TaskStep() => _task(s),
          QuizStep() => _quiz(s),
        },
        const SizedBox(height: 16),
        if (_stepDone)
          GoldButton(
            key: const Key('step_next'),
            label: _index < total - 1
                ? tx('Weiter', 'Next')
                : tx('Abschließen', 'Finish'),
            icon: Icons.arrow_forward,
            onPressed: _next,
          ),
      ],
    );
  }

  List<Widget> _info(InfoStep s) {
    ChessMove? show;
    ChessPosition? pos;
    if (s.fen != null) {
      pos = ChessPosition.fromFen(s.fen!);
      if (s.show != null) {
        show = pos.legalMoves.where((m) => m.uci == s.show).firstOrNull;
      }
    }
    return [
      Text(s.title, style: AppText.display(22, weight: 700)),
      const SizedBox(height: 8),
      Text(s.text,
          key: const Key('info_text'),
          style: const TextStyle(fontSize: 15.5, height: 1.45)),
      if (pos != null) ...[const SizedBox(height: 14), _board(pos, show: show)],
    ];
  }

  List<Widget> _task(TaskStep s) {
    final r = _run!;
    final color = switch (_feedbackGood) {
      true => moveClassColor(MoveClass.good),
      false => moveClassColor(MoveClass.blunder),
      null => AppColors.gold,
    };
    return [
      Text(s.prompt,
          key: const Key('task_prompt'),
          style: AppText.display(19, weight: 700)),
      const SizedBox(height: 4),
      Text(
        tx('Du spielst ${r.task.fen.split(' ')[1] == 'w' ? 'Weiß' : 'Schwarz'}',
            'You play ${r.task.fen.split(' ')[1] == 'w' ? 'White' : 'Black'}'),
        style: TextStyle(color: AppColors.textMuted, fontSize: 13),
      ),
      const SizedBox(height: 12),
      _board(r.position, interactive: true),
      if (_feedback != null) ...[
        const SizedBox(height: 12),
        LuxuryCard(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Icon(
              _feedbackGood == true
                  ? Icons.check_circle
                  : _feedbackGood == false
                      ? Icons.cancel
                      : Icons.lightbulb_outline,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_feedback!,
                  key: const Key('task_feedback'),
                  style: const TextStyle(fontSize: 14.5, height: 1.35)),
            ),
          ]),
        ),
      ],
      if (!_strict && !r.done) ...[
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton.icon(
              key: const Key('task_hint'),
              onPressed: _canMove ? _showHint : null,
              icon: const Icon(Icons.lightbulb_outline, size: 18),
              label: Text(tx('Tipp', 'Hint')),
            ),
            OutlinedButton.icon(
              key: const Key('task_solution'),
              onPressed: _busy ? null : _showSolution,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(tx('Lösung zeigen', 'Show solution')),
            ),
          ],
        ),
      ],
    ];
  }

  List<Widget> _quiz(QuizStep q) {
    return [
      Text(q.question,
          key: const Key('quiz_question'),
          style: AppText.display(19, weight: 700)),
      if (q.fen != null) ...[
        const SizedBox(height: 12),
        _board(ChessPosition.fromFen(q.fen!)),
      ],
      const SizedBox(height: 14),
      for (var i = 0; i < q.options.length; i++) ...[
        _QuizOption(
          key: Key('quiz_option_$i'),
          text: q.options[i],
          state: _picked == null
              ? null
              : i == q.correct
                  ? true
                  : i == _picked
                      ? false
                      : null,
          onTap: () => _pick(i),
        ),
        const SizedBox(height: 8),
      ],
      if (_picked != null) ...[
        const SizedBox(height: 6),
        Text(
          '${_picked == q.correct ? tx('Richtig! ', 'Correct! ') : tx('Leider falsch. ', 'Not quite. ')}'
          '${q.explanation}',
          key: const Key('quiz_explanation'),
          style: const TextStyle(fontSize: 14.5, height: 1.4),
        ),
      ],
    ];
  }

  Widget _result() {
    final p = AcademyService.percent(_correct, _scored);
    final (title, text) = switch (widget.mode) {
      StepMode.lesson => (
          tx('Lektion abgeschlossen', 'Lesson complete'),
          tx('$_correct von $_scored Aufgaben ohne Hilfe gelöst.',
              '$_correct of $_scored tasks solved without help.'),
        ),
      StepMode.exam => _passed == true
          ? (
              tx('Prüfung bestanden!', 'Exam passed!'),
              tx('$p % richtig. Dein App-Zertifikat ist bereit.',
                  '$p % correct. Your app certificate is ready.'),
            )
          : (
              tx('Noch nicht bestanden', 'Not passed yet'),
              tx('$p % richtig – nötig sind ${widget.course!.passPercent} %. '
                      'Wiederhole die Lektionen und versuch es nochmal.',
                  '$p % correct – ${widget.course!.passPercent} % are needed. '
                      'Review the lessons and try again.'),
            ),
      StepMode.placement => (
          tx('Einstufung fertig', 'Placement done'),
          [
            tx('$_correct von $_scored richtig.', '$_correct of $_scored correct.'),
            if (_elo != null)
              tx('Geschätzte Spielstärke: etwa $_elo Elo.',
                  'Estimated playing strength: about $_elo Elo.'),
            tx('Empfohlener Lernpfad: ${_pathTitle(_recommended)}.',
                'Recommended path: ${_pathTitle(_recommended)}.'),
            if (_practice)
              tx('Übungsdurchgang: Dein gespeichertes Ergebnis und deine Elo bleiben unverändert.',
                  'Practice run: your saved result and your Elo stay unchanged.'),
          ].join('\n'),
        ),
    };
    final cert = widget.course == null
        ? null
        : AcademyService.instance.certificates[widget.course!.id];
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 40, 22, 28),
      children: [
        Center(
          child: MedalIcon(
            widget.mode == StepMode.exam && _passed != true
                ? Icons.refresh
                : Icons.emoji_events,
            highlight: !(widget.mode == StepMode.exam && _passed != true),
            size: 84,
          ),
        ),
        if (widget.mode == StepMode.lesson && _scored > 0) ...[
          const SizedBox(height: 12),
          Row(
            key: const Key('result_stars'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Icon(
                    i < (p >= 90 ? 3 : p >= 60 ? 2 : 1)
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 34,
                    color: AppColors.gold,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Text(title,
            key: const Key('result_title'),
            textAlign: TextAlign.center,
            style: AppText.display(26, weight: 700)),
        const SizedBox(height: 10),
        Text(text,
            key: const Key('result_text'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15.5, height: 1.4)),
        const SizedBox(height: 26),
        if (widget.mode == StepMode.exam && _passed == true && cert != null) ...[
          GoldButton(
            key: const Key('open_certificate'),
            label: tx('Zertifikat ansehen', 'View certificate'),
            icon: Icons.workspace_premium_outlined,
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => CertificatePage(course: widget.course!, certificate: cert),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton(
          key: const Key('result_done'),
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(tx('Zurück zur Akademie', 'Back to the academy')),
        ),
      ],
    );
  }

  static String _pathTitle(String? id) =>
      learningPaths.where((p) => p.id == id).firstOrNull?.title ?? '';
}

class _QuizOption extends StatelessWidget {
  const _QuizOption({super.key, required this.text, required this.state, required this.onTap});
  final String text;
  final bool? state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      true => moveClassColor(MoveClass.good),
      false => moveClassColor(MoveClass.blunder),
      null => AppColors.divider,
    };
    return LuxuryCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        if (state != null)
          Icon(state! ? Icons.check_circle : Icons.cancel, color: color),
      ]),
    );
  }
}
