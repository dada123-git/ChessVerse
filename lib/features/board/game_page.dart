import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../coach/coach_service.dart';
import '../coach/coach_voice.dart';
import '../coach/coaches.dart';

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
import '../achievements/royal_achievement_widgets.dart';
import '../rating/rating_widgets.dart';
import 'board_layout.dart';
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
    this.whiteName,
    this.blackName,
    this.autoRotate = false,
    this.allowUndo = true,
    this.rated = true,
    this.coach,
  });

  /// Gegner ist ein Trainer (kommentiert die Partie).
  final Persona? coach;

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
      whiteName: s.whiteName,
      blackName: s.blackName,
      autoRotate: s.autoRotate,
      allowUndo: s.allowUndo,
      rated: s.rated,
      coach: Persona.values.where((p) => p.name == s.coach).firstOrNull,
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

  /// Zu zweit am Gerät: Spielernamen (null = „Weiß“/„Schwarz“).
  final String? whiteName;
  final String? blackName;

  /// Zu zweit am Gerät: Brett dreht sich nach jedem Zug zur Seite am Zug.
  final bool autoRotate;

  /// Zurücknehmen erlaubt (gegen den Computer immer).
  final bool allowUndo;

  /// Gegen den Computer: gewertete Partie (ohne Zurücknehmen und Hilfen).
  /// Ungewertet = freie Partie, Zurücknehmen erlaubt.
  final bool rated;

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
  late bool _autoRotate = widget.autoRotate;

  /// Gegen den Computer: Zug zurückgenommen = Partie ungewertet.
  bool _usedUndo = false;

  /// Aktive Spielzeit (ohne Pause), für Statistik und Erfolge.
  final _playWatch = Stopwatch();
  int _playBase = 0;
  int get _playMs => _playBase + _playWatch.elapsedMilliseconds;
  late String? _whiteName = _clean(widget.whiteName);
  late String? _blackName = _clean(widget.blackName);

  static String? _clean(String? n) =>
      n == null || n.trim().isEmpty ? null : n.trim();

  /// Anzeigename einer Seite im lokalen Spiel.
  String _localName(PieceColor c) =>
      (c == PieceColor.white ? _whiteName : _blackName) ?? c.label;

  bool get _undoAllowed =>
      widget.event == null && (_vsComputer ? _usedUndo : widget.allowUndo);

  /// Automatische Drehung: Die Seite am Zug sitzt unten.
  void _applyAutoRotate() {
    if (_vsComputer || !_autoRotate) return;
    _flipped = _position.sideToMove == PieceColor.black;
  }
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
    if (widget.coach != null && widget.resume == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _coachSay(CoachMoment.start));
    }
  }

  void _setupGame() {
    final resume = _resumeOnce;
    _resumeOnce = null;
    // Gewertet steht beim Start fest; Zurücknehmen gibt es nur in freien Partien.
    _usedUndo = resume != null ? !resume.settings.rated : !widget.rated;
    _playBase = resume?.playMs ?? 0;
    _playWatch.reset();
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
    _applyAutoRotate();
    if (_game.outcome == null) _playWatch.start();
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
    whiteName: _vsComputer ? null : _whiteName,
    blackName: _vsComputer ? null : _blackName,
    autoRotate: !_vsComputer && _autoRotate,
    allowUndo: _vsComputer || widget.allowUndo,
    rated: !(_vsComputer && _usedUndo),
    coach: widget.coach?.name,
  );

  List<String> get _uciMoves => [for (final m in _game.moves) m.move.uci];

  String get _startFen => _game.positions.first.toFen();

  /// Speichert den aktuellen Stand: laufende Partie zum Fortsetzen oder
  /// beendete Partie im Verlauf. Liefert bei beendeter Partie den Eintrag.
  Future<GameRecord?> _persist() async {
    final outcome = _game.outcome;
    if (outcome != null) {
      final name = _data.profile.displayName;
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
          : _localName(PieceColor.white);
      final black = _vsComputer
          ? (widget.humanColor == PieceColor.black ? name : computer!)
          : _localName(PieceColor.black);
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
        playMs: _playMs,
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
        playMs: _playMs,
      ),
    );
    return null;
  }

  /// Partie beendet: speichern, dann Ergebnis anzeigen.
  Future<void> _finish(GameOutcome outcome) async {
    _playWatch.stop();
    final coach = widget.coach;
    if (coach != null) {
      final won = outcome.winner == widget.humanColor;
      _coachSay(outcome.winner == null
          ? CoachMoment.draw
          : won
              ? CoachMoment.win
              : CoachMoment.loss);
      if (won && !_usedUndo) CoachService.instance.recordBeaten(coach);
    }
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
        _playWatch.start();
      } else {
        clock.pause();
        _playWatch.stop();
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
      if (_game.outcome == null) _applyAutoRotate();
    });
    _afterMove();
  }

  // ── Trainer als Gegner ───────────────────────────────────────────
  String? _coachLine;
  ChessMove? _coachHint;

  void _coachSay(CoachMoment m) {
    final c = widget.coach;
    if (c == null || !mounted) return;
    final text = coachComment(c, m, seed: _game.moves.length);
    setState(() => _coachLine = text);
    CoachVoice.instance.say(text, c);
  }

  void _coachReact() {
    final c = widget.coach;
    final played = _game.lastMove;
    if (c == null || played == null) return;
    final byHuman = _position.sideToMove != widget.humanColor;
    final captured = played.move.captured;
    if (_game.outcome != null) return;
    if (_position.isInCheck(_position.sideToMove) && !byHuman) {
      _coachSay(CoachMoment.check);
    } else if (captured != null && captured.type != PieceType.pawn) {
      _coachSay(byHuman ? CoachMoment.bigCapture : CoachMoment.lostPiece);
    } else if (captured != null && _game.moves.length % 3 == 0) {
      _coachSay(CoachMoment.capture);
    }
  }

  /// Tipp vom Trainer – nur in freien (ungewerteten) Partien.
  Future<void> _coachTip() async {
    if (!_usedUndo || !_canInteract) return;
    final r = await _engine.findMove(_position, EngineLevel.all[5],
        history: _game.positions, maxTimeMs: 600);
    if (!mounted || r == null) return;
    setState(() => _coachHint = r.move);
    _coachSay(CoachMoment.hint);
  }

  void _afterMove() {
    _coachHint = null;
    _coachReact();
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
    final entry = record == null
        ? null
        : AppData.instance.ratings.entryFor(record.id);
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
        highlight:
            outcome.winner != null &&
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
          if (entry != null) ...[
            const SizedBox(height: 12),
            EloChangePill(key: const Key('rating_change_text'), entry: entry),
            if (entry.provisional) ...[
              const SizedBox(height: 4),
              Text(
                tx(
                  'Vorläufige Wertung: Sie wird nach 10 Partien genauer.',
                  'Provisional rating: it gets more precise after 10 games.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
            ],
          ] else if (record != null && _vsComputer && _usedUndo) ...[
            const SizedBox(height: 12),
            Text(
              tx(
                'Freie Partie – zählt nicht für deine Elo.',
                'Casual game – does not count for your Elo.',
              ),
              key: const Key('unrated_text'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
          if (record != null)
            for (final a in AppData.instance.recentlyUnlocked) ...[
              const SizedBox(height: 10),
              NewAchievementChip(achievement: a),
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
              else ...[
                if (!_vsComputer)
                  _ActionChip(
                    key: const Key('dialog_rematch'),
                    icon: Icons.swap_horiz,
                    label: tx('Revanche', 'Rematch'),
                    onTap: () {
                      Navigator.of(context).pop();
                      _rematch();
                    },
                  ),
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
      _applyAutoRotate();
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

  /// Zu zweit: Die Seite am Zug bietet Remis an, die andere entscheidet.
  Future<void> _offerDraw() async {
    if (_game.outcome != null) return;
    final from = _position.sideToMove;
    final ok = await confirmRoyal(
      context,
      icon: Icons.handshake_outlined,
      title: tx('Remis-Angebot', 'Draw offer'),
      content: tx(
        '${_localName(from)} bietet Remis an.\n${_localName(from.opposite)}, nimmst du an?',
        '${_localName(from)} offers a draw.\n${_localName(from.opposite)}, do you accept?',
      ),
      yesLabel: tx('Annehmen', 'Accept'),
      noLabel: tx('Ablehnen', 'Decline'),
      yesKey: const Key('draw_accept'),
    );
    if (!ok || !mounted || _game.outcome != null) return;
    setState(() {
      _game.agreeDraw();
      _clock?.stop();
      _selected = null;
    });
    _finish(_game.outcome!);
  }

  /// Remis beanspruchen (dreifache Wiederholung / 50-Züge-Regel).
  void _claimDraw() {
    if (!_game.claimDraw()) return;
    setState(() {
      _cancelComputer();
      _clock?.stop();
      _selected = null;
    });
    _finish(_game.outcome!);
  }

  /// Aufgeben: gegen den Computer gibst du auf, zu zweit die Seite am Zug.
  Future<void> _resign() async {
    if (_game.outcome != null) return;
    final loser = _vsComputer ? widget.humanColor : _position.sideToMove;
    final ok = await confirmRoyal(
      context,
      icon: Icons.flag_outlined,
      title: tx('Aufgeben?', 'Resign?'),
      content: _vsComputer
          ? tx('Die Partie zählt als verloren.', 'The game counts as a loss.')
          : tx('${_localName(loser)} gibt die Partie auf.',
              '${_localName(loser)} resigns the game.'),
      yesLabel: tx('Aufgeben', 'Resign'),
      noLabel: tx('Weiterspielen', 'Keep playing'),
      yesKey: const Key('resign_confirm'),
    );
    if (!ok || !mounted || _game.outcome != null) return;
    setState(() {
      _cancelComputer();
      _game.resign(loser);
      _clock?.stop();
      _selected = null;
    });
    _finish(_game.outcome!);
  }

  /// Revanche zu zweit: gleiche Einstellungen, Farben (Namen) getauscht.
  void _rematch() {
    setState(() {
      final w = _whiteName;
      _whiteName = _blackName;
      _blackName = w;
    });
    _newGame();
  }

  void _showMore() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_vsComputer)
                SwitchListTile(
                  key: const Key('auto_rotate_toggle'),
                  secondary: Icon(Icons.screen_rotation_alt,
                      color: AppColors.gold),
                  title: Text(tx('Brett automatisch drehen', 'Rotate board automatically')),
                  subtitle: Text(tx('Nach jedem Zug sitzt die Seite am Zug unten.',
                      'After each move the side to move is at the bottom.')),
                  value: _autoRotate,
                  activeThumbColor: AppColors.onGold,
                  activeTrackColor: AppColors.gold,
                  onChanged: (v) {
                    setSheet(() {});
                    setState(() {
                      _autoRotate = v;
                      _applyAutoRotate();
                    });
                    SettingsService.instance
                        .update((x) => x.copyWith(localAutoRotate: v));
                    _persist();
                  },
                ),
              if (widget.event == null)
                ListTile(
                  key: const Key('new_game_button'),
                  leading: Icon(Icons.refresh, color: AppColors.gold),
                  title: Text(tx('Neue Partie', 'New game')),
                  onTap: () {
                    Navigator.of(sheet).pop();
                    _newGame();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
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
      localName: _vsComputer ? null : _localName(color),
      opponentName: widget.event?.opponent ??
          (widget.coach == null ? null : '${widget.coach!.label} (${widget.coach!.profile.elo})'),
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
      if (_vsComputer) _usedUndo ? tx('Frei (ungewertet)', 'Casual (unrated)') : tx('Gewertet', 'Rated'),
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
          final layout = BoardLayout.of(c);
          final boardSize = layout.boardSize;
          final status = _StatusBar(
            side: _position.sideToMove,
            inCheck: _position.isInCheck(_position.sideToMove),
            moveNumber: _position.fullmoveNumber,
            outcome: outcome,
            thinking: _thinking,
            vsComputer: _vsComputer,
            humanColor: widget.humanColor,
            sideName: _vsComputer ? null : _localName(_position.sideToMove),
          );
          final modeText = Text(
            modeParts.join(' · '),
            key: const Key('mode_text'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          );
          final board = SizedBox(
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
                  hint: _coachHint,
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
          );
          final coachBubble = widget.coach == null || _coachLine == null
              ? null
              : CoachBubble(persona: widget.coach!, text: _coachLine!);
          final tools = <Widget>[
            if (widget.coach != null && _usedUndo)
              BoardToolButton(
                key: const Key('coach_hint'),
                icon: Icons.lightbulb_outline,
                label: tx('Tipp', 'Tip'),
                onTap: _canInteract ? _coachTip : null,
              ),
            if (_undoAllowed)
              BoardToolButton(
                key: const Key('undo_button'),
                icon: Icons.undo,
                label: tx('Zurück', 'Undo'),
                onTap: _game.canUndo ? _undo : null,
              ),
            if (_clock != null && !_vsComputer)
              BoardToolButton(
                key: const Key('pause_button'),
                icon: _paused ? Icons.play_arrow : Icons.pause,
                label: _paused ? tx('Weiter', 'Resume') : tx('Pause', 'Pause'),
                onTap: outcome == null && (_clock!.running != null)
                    ? _togglePause
                    : null,
              ),
            BoardToolButton(
              key: const Key('flip_button'),
              icon: Icons.swap_vert,
              label: tx('Drehen', 'Flip'),
              onTap: () => setState(() => _flipped = !_flipped),
            ),
            if (!_vsComputer)
              BoardToolButton(
                key: const Key('draw_button'),
                icon: Icons.handshake_outlined,
                label: tx('Remis', 'Draw'),
                onTap: outcome == null && _game.moves.isNotEmpty && !_paused
                    ? _offerDraw
                    : null,
              ),
            if (outcome == null && _game.claimableDraw != null && _canInteract)
              BoardToolButton(
                key: const Key('claim_draw'),
                icon: Icons.balance,
                label: tx('Remis fordern', 'Claim draw'),
                onTap: _claimDraw,
              ),
            BoardToolButton(
              key: const Key('resign_button'),
              icon: Icons.flag_outlined,
              label: tx('Aufgeben', 'Resign'),
              onTap: outcome == null && !_paused ? _resign : null,
            ),
            if (widget.event == null || !_vsComputer)
              BoardToolButton(
                key: const Key('more_button'),
                icon: Icons.more_horiz,
                label: tx('Mehr', 'More'),
                onTap: _showMore,
              ),
          ];

          switch (layout.mode) {
            case BoardLayoutMode.side:
              // Querformat (Handy quer, Tablet, PC): Brett links, rechts alles
              // andere. Bei wenig Höhe stehen die Spieler in der Seitenleiste.
              return BoardSideLayout(
                layout: layout,
                board: board,
                topStrip: strip(topColor),
                bottomStrip: strip(bottomColor),
                header: [status, const SizedBox(height: 2), modeText, if (coachBubble != null) coachBubble],
                moves: _game.moves,
                moveTableKey: const Key('move_table'),
                tools: tools,
              );
            case BoardLayoutMode.portrait:
              return BoardPortraitLayout(
                layout: layout,
                board: board,
                topStrip: strip(topColor),
                bottomStrip: strip(bottomColor),
                header: [status, modeText, if (coachBubble != null) coachBubble],
                moves: _game.moves,
                moveController: _moveScroll,
                tools: tools,
              );
          }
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
    this.localName,
  });

  final String? opponentName;

  /// Name im Spiel zu zweit (eigener Name oder „Weiß“/„Schwarz“).
  final String? localName;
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
        : localName ?? color.label;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    name,
                    key: isComputer ? const Key('computer_label') : null,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (isComputer && level != null) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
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
              ],
            ),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Text(
        ChessClock.format(ms),
        style: TextStyle(
          color: fg,
          fontSize: 17,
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
    this.sideName,
  });

  /// Zu zweit: Name der Seite am Zug.
  final String? sideName;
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
                ? tx('${sideName ?? side.label} am Zug',
                    '${sideName ?? side.label} to move')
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
