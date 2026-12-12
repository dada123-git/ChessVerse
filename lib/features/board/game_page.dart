import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/analysis_service.dart';
import '../analysis/open_analysis.dart';
import '../engine/chess_engine.dart';
import '../engine/engine_runner.dart';
import '../settings/settings_service.dart';
import '../sound/sound_service.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import '../storage/pgn.dart';
import 'chess_board.dart';
import 'chess_clock.dart';
import 'chess_position.dart';
import 'move_strip.dart';
import '../../core/widgets/royal_alert.dart';
import '../../core/l10n/strings.dart';

/// Eine Partie: lokal zu zweit oder gegen den Computer.
class GamePage extends StatefulWidget {
  const GamePage({
    super.key,
    this.computerLevel,
    this.humanColor = PieceColor.white,
    this.thinkTime = ThinkTime.normal,
    this.timeControl,
    this.chess960 = false,
    this.resume,
    this.event,
  });

  /// Gespeicherte, unterbrochene Partie fortsetzen.
  factory GamePage.resume(SavedGame saved, {Key? key}) {
    final s = saved.settings;
    return GamePage(
      key: key,
      computerLevel: s.computerLevel == null
          ? null
          : EngineLevel.all[(s.computerLevel! - 1).clamp(0, 8)],
      humanColor: s.humanColor,
      thinkTime: ThinkTime.values.firstWhere(
        (t) => t.name == s.thinkTime,
        orElse: () => ThinkTime.normal,
      ),
      timeControl: s.timeBase == null
          ? null
          : TimeControl(s.timeBase!, s.timeIncrement ?? 0),
      chess960: s.chess960,
      resume: saved,
    );
  }

  /// null = lokales Spiel zu zweit.
  final EngineLevel? computerLevel;

  /// Farbe des Menschen bei einer Partie gegen den Computer.
  final PieceColor humanColor;

  /// Bedenkzeit des Computers.
  final ThinkTime thinkTime;

  /// Schachuhr; null = ohne Uhr.
  final TimeControl? timeControl;

  /// Chess960 (zufällige Startstellung).
  final bool chess960;

  final SavedGame? resume;

  /// Turnier- oder Karrierepartie (Gegnername, Titel, Ergebnis-Rückmeldung).
  final GameEvent? event;

  @override
  State<GamePage> createState() => _GamePageState();
}

/// Partie in einem Turnier oder in der Karriere. Kein Zurücknehmen,
/// kein Fortsetzen-Speicher; das Ergebnis geht an [onFinished].
class GameEvent {
  const GameEvent({
    required this.title,
    required this.opponent,
    required this.onFinished,
  });

  /// z. B. „Stadtmeisterschaft · Runde 2“.
  final String title;

  /// Name des virtuellen Gegners.
  final String opponent;

  /// Punkte für dich: 1, 0.5 oder 0.
  final void Function(double score, GameRecord record) onFinished;
}

class _GamePageState extends State<GamePage> {
  late ChessGame _game;
  ChessClock? _clock;
  Timer? _ticker;
  int? _number960;
  int? _selected;

  // Speichern: jede Partie hat eine eigene ID.
  late String _gameId;
  late DateTime _startedAt;
  SavedGame? _resumeOnce;
  AppData get _data => AppData.instance;
  late bool _flipped = widget.humanColor == PieceColor.black;
  final _moveScroll = ScrollController();
  // Rechnet im Hintergrund (Web Worker / Isolate), damit nichts ruckelt.
  final _engine = EngineRunner();

  /// Wird bei jedem Abbruch hochgezählt; alte Rechnungen werden verworfen.
  int _searchId = 0;
  bool _thinking = false;

  ChessPosition get _position => _game.position;
  bool get _vsComputer => widget.computerLevel != null;
  bool get _computerToMove =>
      _vsComputer && _position.sideToMove != widget.humanColor;
  bool get _paused => _clock?.isPaused ?? false;
  bool get _canInteract =>
      _game.outcome == null && !_thinking && !_computerToMove && !_paused;

  @override
  void initState() {
    super.initState();
    _resumeOnce = widget.resume;
    _setupGame();
    if (_computerToMove) _startComputer();
  }

  void _setupGame() {
    final resume = _resumeOnce;
    _resumeOnce = null;
    if (resume != null) {
      // Unterbrochene Partie wiederherstellen
      _gameId = resume.id;
      _startedAt = resume.startedAt;
      _number960 = resume.settings.chess960Number;
      _game = replayGame(
        resume.startFen,
        resume.moves,
        chess960: resume.settings.chess960,
      );
    } else {
      _gameId = newId();
      _startedAt = DateTime.now();
      if (widget.chess960) {
        _number960 = Random().nextInt(960);
        _game = ChessGame(ChessPosition.chess960(_number960!));
      } else {
        _number960 = null;
        _game = ChessGame();
      }
    }
    _ticker?.cancel();
    _clock = null;
    final tc = widget.timeControl;
    if (tc != null) {
      final clock = ChessClock(tc);
      _clock = clock;
      if (resume != null && resume.whiteMs != null && resume.blackMs != null) {
        clock.setRemaining(resume.whiteMs!, resume.blackMs!);
        if (_game.moves.isNotEmpty && _game.outcome == null) {
          clock.start(_position.sideToMove);
          // Lokal: erst weiterlaufen lassen, wenn beide bereit sind.
          if (!_vsComputer) clock.pause();
        }
      }
      _ticker = Timer.periodic(const Duration(milliseconds: 100), _tick);
    }
  }

  // ── Speichern ─────────────────────────────────────────────────────────

  GameSettings get _settings => GameSettings(
    mode: _vsComputer ? GameMode.computer : GameMode.local,
    computerLevel: widget.computerLevel?.number,
    humanColor: widget.humanColor,
    thinkTime: widget.thinkTime.name,
    timeBase: widget.timeControl?.baseSeconds,
    timeIncrement: widget.timeControl?.incrementSeconds,
    chess960Number: _number960,
  );

  List<String> get _uciMoves => [for (final m in _game.moves) m.move.uci];

  String get _startFen => _game.positions.first.toFen();

  /// Speichert den aktuellen Stand: laufende Partie zum Fortsetzen oder
  /// beendete Partie im Verlauf. Liefert bei beendeter Partie den Eintrag.
  Future<GameRecord?> _persist() async {
    final outcome = _game.outcome;
    if (outcome != null) {
      final name = _data.profile.name;
      final level = widget.computerLevel;
      final computer = level == null
          ? null
          : widget.event != null
          ? '${widget.event!.opponent} (${tx('Computer, Stufe', 'computer, level')} ${level.number})'
          : tx(
              'ChessVerse Computer (Stufe ${level.number})',
              'ChessVerse Computer (level ${level.number})',
            );
      final white = _vsComputer
          ? (widget.humanColor == PieceColor.white ? name : computer!)
          : tx('Weiß', 'White');
      final black = _vsComputer
          ? (widget.humanColor == PieceColor.black ? name : computer!)
          : tx('Schwarz', 'Black');
      final record = await _data.recordFinished(
        id: _gameId,
        settings: _settings,
        startFen: _startFen,
        moves: _uciMoves,
        pgn: buildPgn(
          game: _game,
          white: white,
          black: black,
          date: _startedAt,
          outcome: outcome,
          timeBase: widget.timeControl?.baseSeconds,
          timeIncrement: widget.timeControl?.incrementSeconds,
        ),
        result: pgnResult(outcome),
        reason: outcome.reason.name,
        startedAt: _startedAt,
      );
      await _data.clearCurrent(id: _gameId);
      // Partie automatisch im Hintergrund analysieren
      AnalysisService.instance.onGameFinished(record);
      widget.event?.onFinished(record.playerScore ?? 0.5, record);
      return record;
    }
    if (widget.event != null)
      return null; // Turnierpartien nicht zwischenspeichern
    if (_game.moves.isEmpty) {
      await _data.clearCurrent(id: _gameId);
      return null;
    }
    final clock = _clock;
    await _data.saveCurrent(
      SavedGame(
        id: _gameId,
        settings: _settings,
        startFen: _startFen,
        moves: _uciMoves,
        startedAt: _startedAt,
        updatedAt: DateTime.now(),
        whiteMs: clock?.timeLeft(PieceColor.white),
        blackMs: clock?.timeLeft(PieceColor.black),
      ),
    );
    return null;
  }

  /// Partie beendet: speichern, dann Ergebnis anzeigen.
  Future<void> _finish(GameOutcome outcome) async {
    SoundService.instance.play(GameSound.end);
    final record = await _persist();
    if (mounted) _showGameOver(outcome, record);
  }

  void _tick(Timer _) {
    final clock = _clock;
    if (clock == null || !mounted) return;
    if (!clock.isRunning) return;
    final flagged = clock.flagged;
    if (flagged != null && _game.outcome == null) {
      _cancelComputer();
      _game.flag(flagged);
      clock.stop();
      setState(() => _selected = null);
      _finish(_game.outcome!);
      return;
    }
    setState(() {}); // Anzeige aktualisieren
  }

  /// Uhr nach einem Zug weiterschalten.
  void _clockAfterMove() {
    final clock = _clock;
    if (clock == null) return;
    if (_game.outcome != null) {
      clock.stop();
      return;
    }
    final mover = _position.sideToMove.opposite;
    if (_game.moves.length == 1) {
      // Der erste Zug von Weiß kostet keine Zeit; jetzt startet Schwarz.
      clock.start(_position.sideToMove);
    } else {
      clock.onMove(mover);
    }
  }

  void _togglePause() {
    final clock = _clock;
    if (clock == null) return;
    setState(() {
      if (clock.isPaused) {
        clock.resume();
      } else {
        clock.pause();
        _selected = null;
      }
    });
  }

  @override
  void dispose() {
    // Uhrzeiten der laufenden Partie sichern, falls die Seite verlassen wird.
    // Erst nach dem Abbau speichern (Listener dürfen jetzt nicht neu bauen).
    if (_game.outcome == null) Future.microtask(_persist);
    _searchId++;
    _engine.dispose();
    _ticker?.cancel();
    _moveScroll.dispose();
    super.dispose();
  }

  void _onSquareTap(int sq) {
    if (!_canInteract) return;
    final piece = _position.pieceAt(sq);
    if (_selected != null && _position.isLegal(_selected!, sq)) {
      _tryMove(_selected!, sq);
      return;
    }
    setState(() {
      if (piece != null &&
          piece.color == _position.sideToMove &&
          _selected != sq) {
        _selected = sq;
      } else {
        _selected = null;
      }
    });
  }

  void _onDragStart(int sq) => setState(() => _selected = sq);

  Future<void> _tryMove(int from, int to) async {
    if (!_canInteract) return;
    PieceType? promotion;
    if (_position.isPromotion(from, to)) {
      // Auto-Dame (Einstellungen): ohne Auswahl-Fenster eine Dame.
      promotion = SettingsService.instance.value.autoQueen
          ? PieceType.queen
          : await _askPromotion(_position.sideToMove);
      if (promotion == null) {
        setState(() => _selected = null); // abgebrochen
        return;
      }
    }
    setState(() {
      _game.play(from, to, promotion: promotion);
      _selected = null;
    });
    _afterMove();
  }

  void _afterMove() {
    final last = _game.lastMove?.move;
    if (last != null && _game.outcome == null) {
      SoundService.instance.playForMove(
        capture: last.captured != null || last.isEnPassant,
        check: _position.isInCheck(_position.sideToMove),
        gameOver: false,
      );
    }
    _clockAfterMove();
    _scrollMovesToEnd();
    final outcome = _game.outcome;
    if (outcome != null) {
      _finish(outcome);
    } else {
      _persist();
      if (_computerToMove) _startComputer();
    }
  }

  Future<void> _startComputer() async {
    final id = ++_searchId;
    setState(() => _thinking = true);
    bool cancelled() => id != _searchId || !mounted;
    // Mit Uhr: etwa 1/30 der Restzeit plus den Großteil des Inkrements.
    int? budget;
    final clock = _clock;
    if (clock != null) {
      final left = clock.timeLeft(_position.sideToMove);
      budget = left ~/ 30 + (clock.control.incrementSeconds * 800);
      if (budget > left ~/ 3) budget = left ~/ 3;
    }
    final minDelay = clock == null ? 500 : min(300, (budget ?? 300) ~/ 2);
    final results = await Future.wait([
      _engine.findMove(
        _position,
        widget.computerLevel!,
        history: _game.positions,
        thinkTime: widget.thinkTime,
        maxTimeMs: budget,
      ),
      // Kurze Mindest-Bedenkzeit, damit der Zug nicht „aus dem Nichts“ kommt.
      Future<void>.delayed(Duration(milliseconds: minDelay)),
    ]);
    if (cancelled()) return;
    final result = results.first as EngineResult?;
    setState(() {
      _thinking = false;
      if (result != null) {
        _game.play(
          result.move.from,
          result.move.to,
          promotion: result.move.promotion,
        );
      }
    });
    _afterMove();
  }

  void _cancelComputer() {
    _searchId++;
    _engine.cancel();
    _thinking = false;
  }

  void _scrollMovesToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_moveScroll.hasClients) {
        _moveScroll.animateTo(
          _moveScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<PieceType?> _askPromotion(PieceColor color) {
    return showDialog<PieceType>(
      context: context,
      builder: (context) => _RoyalDialog(
        title: tx('Bauernumwandlung', 'Pawn promotion'),
        subtitle: tx('Wähle die neue Figur', 'Choose the new piece'),
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final t in const [
                PieceType.queen,
                PieceType.rook,
                PieceType.bishop,
                PieceType.knight,
              ])
                Padding(
                  padding: const EdgeInsets.all(5),
                  child: Material(
                    color: AppColors.lightSquare,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      key: Key('promote_${t.name}'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Navigator.of(context).pop(t),
                      child: SizedBox(
                        width: 62,
                        height: 62,
                        child: PieceView(Piece(t, color), size: 62),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showGameOver(GameOutcome outcome, [GameRecord? record]) {
    final delta = record?.pointsDelta;
    final after = record == null
        ? null
        : AppData.instance.pointsAfter(record.id);
    final before = delta == null || after == null ? null : after - delta;
    showDialog<void>(
      context: context,
      builder: (context) => _RoyalDialog(
        title: outcome.winner == null || !_vsComputer
            ? outcome.title
            : outcome.winner == widget.humanColor
            ? tx('Du gewinnst!', 'You win!')
            : tx('Der Computer gewinnt', 'The computer wins'),
        subtitle: outcome.reason.label,
        icon: outcome.winner == null
            ? Icons.handshake_outlined
            : (!_vsComputer || outcome.winner == widget.humanColor)
            ? Icons.emoji_events
            : Icons.flag_outlined,
        highlight: outcome.winner != null &&
            (!_vsComputer || outcome.winner == widget.humanColor),
        children: [
          Text(
            outcome.result,
            key: const Key('game_result_text'),
            style: AppText.display(34, color: AppColors.gold),
          ),
          Text(
            tx(
              '${(_game.moves.length + 1) ~/ 2} Züge',
              '${(_game.moves.length + 1) ~/ 2} moves',
            ),
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          if (before != null && after != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: (delta! >= 0
                        ? const Color(0xFF6FBF73)
                        : const Color(0xFFE07A6A))
                    .withValues(alpha: 0.14),
                border: Border.all(
                  color: (delta >= 0
                          ? const Color(0xFF6FBF73)
                          : const Color(0xFFE07A6A))
                      .withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                '${tx('Wertung', 'Rating')} ${before < 0 ? 0 : before} → $after '
                '(${delta >= 0 ? '+' : ''}$delta)',
                key: const Key('rating_change_text'),
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tx(
                'Nach der Analyse gibt es einen Bonus für starke Züge.',
                'After the analysis you get a bonus for strong moves.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              _ActionChip(
                key: const Key('dialog_view_board'),
                icon: Icons.visibility_outlined,
                label: tx('Brett ansehen', 'View board'),
                onTap: () => Navigator.of(context).pop(),
              ),
              if (record != null)
                _ActionChip(
                  key: const Key('dialog_analysis'),
                  icon: Icons.query_stats,
                  label: tx('Analyse', 'Analysis'),
                  onTap: () {
                    Navigator.of(context).pop();
                    openRecordAnalysis(this.context, record);
                  },
                ),
              if (widget.event != null)
                _ActionChip(
                  key: const Key('dialog_continue'),
                  icon: Icons.arrow_forward,
                  label: tx('Weiter', 'Continue'),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(this.context).pop();
                  },
                )
              else
                _ActionChip(
                  key: const Key('dialog_new_game'),
                  icon: Icons.refresh,
                  label: tx('Neue Partie', 'New game'),
                  onTap: () {
                    Navigator.of(context).pop();
                    _newGame();
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _undo() {
    if (!_game.canUndo) return;
    setState(() {
      if (_thinking) {
        // Computer rechnet noch: eigenen letzten Zug zurücknehmen.
        _cancelComputer();
        _game.undo();
      } else {
        _game.undo();
        // Gegen den Computer bis zum eigenen Zug zurückgehen.
        if (_vsComputer && _computerToMove && _game.canUndo) _game.undo();
      }
      _selected = null;
      // Uhr: Die Restzeiten bleiben, es läuft die Seite am Zug.
      final clock = _clock;
      if (clock != null) {
        if (_game.moves.isEmpty) {
          clock.stop();
        } else {
          clock.start(_position.sideToMove);
        }
      }
    });
    _persist();
    if (_computerToMove) _startComputer();
  }

  void _newGame() {
    // Bewusst neu angefangen: die alte, unbeendete Partie verwerfen.
    if (_game.outcome == null) _data.clearCurrent(id: _gameId);
    setState(() {
      _cancelComputer();
      _setupGame();
      _selected = null;
    });
    if (_computerToMove) _startComputer();
  }

  @override
  Widget build(BuildContext context) {
    final outcome = _game.outcome;
    final level = widget.computerLevel;
    final topColor = _flipped ? PieceColor.white : PieceColor.black;
    final bottomColor = topColor.opposite;

    Widget strip(PieceColor color) => _PlayerStrip(
      color: color,
      opponentName: widget.event?.opponent,
      isComputer: _vsComputer && color != widget.humanColor,
      isHuman: _vsComputer && color == widget.humanColor,
      level: level,
      active: outcome == null && _position.sideToMove == color,
      thinking: _thinking && _position.sideToMove == color,
      clockMs: _clock?.timeLeft(color),
      clockRunning: _clock?.running == color && !_paused,
      clockLow: _clock?.isLow(color) ?? false,
    );

    final modeParts = [
      if (widget.chess960) 'Chess960 · Nr. $_number960',
      widget.timeControl?.longLabel ?? tx('Ohne Uhr', 'No clock'),
    ];

    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      appBar: AppBar(
        title: Text(
          widget.event != null
              ? widget.event!.title
              : _vsComputer
              ? tx('Gegen den Computer', 'Against the computer')
              : tx('Lokales Spiel', 'Local game'),
          style: AppText.display(22),
        ),
        centerTitle: true,
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 860;
          // Brett so groß wie möglich, aber Platz für Status und Buttons lassen.
          final boardSize = wide
              ? (c.maxHeight - 158).clamp(320.0, 640.0).toDouble()
              : (c.maxHeight - 300).clamp(260.0, c.maxWidth - 32).toDouble();
          final statusBlock = <Widget>[
            _StatusBar(
              side: _position.sideToMove,
              inCheck: _position.isInCheck(_position.sideToMove),
              moveNumber: _position.fullmoveNumber,
              outcome: outcome,
              thinking: _thinking,
              vsComputer: _vsComputer,
              humanColor: widget.humanColor,
            ),
            const SizedBox(height: 4),
            Text(
              modeParts.join(' · '),
              key: const Key('mode_text'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ];
          final boardBlock = <Widget>[
            SizedBox(width: boardSize, child: strip(topColor)),
            const SizedBox(height: 8),
            SizedBox(
              width: boardSize,
              child: Stack(
                children: [
                  ChessBoard(
                    key: const Key('chess_board'),
                    position: _position,
                    selected: _selected,
                    lastMove: _game.lastMove?.move,
                    moveCount: _game.moves.length,
                    flipped: _flipped,
                    interactive: _canInteract,
                    onSquareTap: _onSquareTap,
                    onDragStart: _onDragStart,
                    onDrop: _tryMove,
                  ),
                  if (_paused)
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: _togglePause,
                        child: Container(
                          key: const Key('pause_overlay'),
                          decoration: BoxDecoration(
                            color: AppColors.background.withValues(alpha: 0.82),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.pause_circle_outline,
                                color: AppColors.gold,
                                size: 56,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                tx('Pausiert', 'Paused'),
                                style: AppText.display(28),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tx('Tippen zum Fortsetzen', 'Tap to continue'),
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(width: boardSize, child: strip(bottomColor)),
          ];
          final actions = Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              if (widget.event == null)
                _ActionChip(
                  key: const Key('undo_button'),
                  icon: Icons.undo,
                  label: tx('Zurück', 'Undo'),
                  onTap: _game.canUndo ? _undo : null,
                ),
              if (_clock != null && !_vsComputer)
                _ActionChip(
                  key: const Key('pause_button'),
                  icon: _paused ? Icons.play_arrow : Icons.pause,
                  label: _paused
                      ? tx('Weiter', 'Resume')
                      : tx('Pause', 'Pause'),
                  onTap: outcome == null && (_clock!.running != null)
                      ? _togglePause
                      : null,
                ),
              _ActionChip(
                key: const Key('flip_button'),
                icon: Icons.swap_vert,
                label: tx('Brett drehen', 'Flip board'),
                onTap: () => setState(() => _flipped = !_flipped),
              ),
              if (widget.event == null)
                _ActionChip(
                  key: const Key('new_game_button'),
                  icon: Icons.refresh,
                  label: tx('Neue Partie', 'New game'),
                  onTap: _newGame,
                ),
            ],
          );
          if (wide) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: boardSize,
                    child: Column(children: boardBlock),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          ...statusBlock,
                          const SizedBox(height: 16),
                          MoveTable(
                            key: const Key('move_table'),
                            moves: _game.moves,
                            height: (boardSize * 0.55)
                                .clamp(180.0, 340.0)
                                .toDouble(),
                          ),
                          const SizedBox(height: 16),
                          actions,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            child: Column(
              children: [
                ...statusBlock,
                const SizedBox(height: 10),
                ...boardBlock,
                const SizedBox(height: 10),
                SizedBox(
                  width: boardSize,
                  child: MoveStrip(moves: _game.moves, controller: _moveScroll),
                ),
                const SizedBox(height: 14),
                actions,
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Spielerzeile über/unter dem Brett. Der Computer ist klar gekennzeichnet.
class _PlayerStrip extends StatelessWidget {
  const _PlayerStrip({
    required this.color,
    required this.isComputer,
    required this.isHuman,
    required this.level,
    required this.active,
    required this.thinking,
    this.clockMs,
    this.clockRunning = false,
    this.clockLow = false,
    this.opponentName,
  });

  final String? opponentName;
  final int? clockMs;
  final bool clockRunning;
  final bool clockLow;
  final PieceColor color;
  final bool isComputer;
  final bool isHuman;
  final EngineLevel? level;
  final bool active;
  final bool thinking;

  @override
  Widget build(BuildContext context) {
    final white = color == PieceColor.white;
    final name = isComputer
        ? (opponentName ?? 'Computer')
        : isHuman
        ? tx('Du', 'You')
        : color.label;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? AppColors.surfaceHigh : AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: active ? 0.6 : 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: white ? const Color(0xFFFBF7EE) : const Color(0xFF1B1A1F),
              border: Border.all(color: AppColors.gold, width: 1.5),
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            isComputer ? Icons.smart_toy_outlined : Icons.person_outline,
            size: 20,
            color: AppColors.gold,
          ),
          const SizedBox(width: 6),
          Text(
            name,
            key: isComputer ? const Key('computer_label') : null,
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          if (isComputer && level != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${tx('Stufe', 'Level')} ${level!.number} · ${level!.name}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          const Spacer(),
          if (thinking)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.gold,
              ),
            ),
          if (clockMs != null) ...[
            const SizedBox(width: 10),
            _ClockFace(
              key: Key('clock_${color.name}'),
              ms: clockMs!,
              running: clockRunning,
              low: clockLow,
            ),
          ],
        ],
      ),
    );
  }
}

/// Anzeige der Restzeit. Läuft = hell hervorgehoben, wenig Zeit = rot.
class _ClockFace extends StatelessWidget {
  const _ClockFace({
    super.key,
    required this.ms,
    required this.running,
    required this.low,
  });

  final int ms;
  final bool running;
  final bool low;

  @override
  Widget build(BuildContext context) {
    const warn = Color(0xFFE0452F);
    final bg = low && running
        ? warn
        : running
        ? AppColors.text
        : AppColors.surfaceLow;
    final fg = low && running
        ? Colors.white
        : running
        ? AppColors.background
        : low
        ? const Color(0xFFE8705C)
        : AppColors.textMuted;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Text(
        ChessClock.format(ms),
        style: TextStyle(
          color: fg,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.side,
    required this.inCheck,
    required this.moveNumber,
    required this.outcome,
    required this.thinking,
    required this.vsComputer,
    required this.humanColor,
  });

  final PieceColor side;
  final bool inCheck;
  final int moveNumber;
  final GameOutcome? outcome;
  final bool thinking;
  final bool vsComputer;
  final PieceColor humanColor;

  @override
  Widget build(BuildContext context) {
    if (outcome != null) {
      return Text(
        '${outcome!.title} · ${outcome!.reason.label}',
        key: const Key('turn_text'),
        textAlign: TextAlign.center,
        style: AppText.display(20, color: AppColors.gold),
      );
    }
    final white = side == PieceColor.white;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: white ? const Color(0xFFFBF7EE) : const Color(0xFF1B1A1F),
              border: Border.all(color: AppColors.gold, width: 1.5),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            !vsComputer
                ? tx('${side.label} am Zug', '${side.label} to move')
                : side == humanColor
                ? tx('Du bist am Zug', 'Your move')
                : tx('Computer denkt nach …', 'Computer is thinking …'),
            key: const Key('turn_text'),
            style: AppText.display(20),
          ),
          if (inCheck) ...[
            const SizedBox(width: 10),
            Text(
              tx('Schach!', 'Check!'),
              style: AppText.display(20, color: const Color(0xFFE8705C)),
            ),
          ],
          const SizedBox(width: 14),
          Text(
            tx('Zug $moveNumber', 'Move $moveNumber'),
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

/// Dialog im Royal-Luxury-Stil.
class _RoyalDialog extends StatelessWidget {
  const _RoyalDialog({
    required this.title,
    required this.subtitle,
    required this.children,
    this.icon,
    this.highlight = false,
  });

  /// Großes Symbol oben (statt der Krone), z. B. Pokal bei Sieg.
  final IconData? icon;

  /// Gold-Verlauf hinter dem Symbol (Sieg).
  final bool highlight;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon == null)
              const CrownMark(size: 26)
            else
              MedalIcon(icon!, highlight: highlight),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.display(26),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 15),
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: AppColors.surfaceHigh,
        shape: StadiumBorder(
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: AppColors.gold),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
