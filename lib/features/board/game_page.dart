import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../coach/coach_service.dart';
import '../coach/coach_voice.dart';
import '../coach/coaches.dart';
import '../coach/coach_analyst.dart';
import '../coach/coach_elo.dart';
import '../coach/coach_panel.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/calm_thinking.dart';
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
    this.antichess = false,
    this.resume,
    this.event,
    this.whiteName,
    this.blackName,
    this.autoRotate = false,
    this.tableMode = false,
    this.allowUndo = true,
    this.rated = true,
    this.coach,
    this.coachElo,
  });

  /// Gegner ist ein Trainer (kommentiert die Partie).
  final Persona? coach;

  /// Trainerpartie: gewählte Spielstärke (Elo) des Trainers.
  final int? coachElo;

  /// Gespeicherte, unterbrochene Partie fortsetzen.
  factory GamePage.resume(SavedGame saved, {Key? key}) {
    final s = saved.settings;
    return GamePage(
      key: key,
      computerLevel: s.coachElo != null
          ? coachEngineLevel(s.coachElo!)
          : s.computerLevel == null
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
      antichess: s.antichess,
      resume: saved,
      whiteName: s.whiteName,
      blackName: s.blackName,
      autoRotate: s.autoRotate,
      tableMode: s.tableMode,
      allowUndo: s.allowUndo,
      rated: s.rated,
      coach: Persona.values.where((p) => p.name == s.coach).firstOrNull,
      coachElo: s.coachElo,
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

  /// Räuberschach: Schlagen ist Pflicht, wer alle Figuren los ist, gewinnt.
  final bool antichess;

  final SavedGame? resume;

  /// Turnier- oder Karrierepartie (Gegnername, Titel, Ergebnis-Rückmeldung).
  final GameEvent? event;

  /// Zu zweit am Gerät: Spielernamen (null = „Weiß“/„Schwarz“).
  final String? whiteName;
  final String? blackName;

  /// Zu zweit am Gerät: Brett dreht sich nach jedem Zug zur Seite am Zug.
  final bool autoRotate;

  /// Tischmodus: Handy liegt zwischen zwei gegenüber sitzenden Spielern.
  /// Nur die Figuren der oberen Seite werden um 180° gedreht.
  final bool tableMode;

  /// Zurücknehmen erlaubt (gegen den Computer immer).
  final bool allowUndo;

  /// Gegen den Computer: gewertete Partie (ohne Zurücknehmen und Hilfen).
  /// Ungewertet = freie Partie, Zurücknehmen erlaubt.
  final bool rated;

  /// Pause nach Partieende in ms (null = 3500, in Tests 0).
  static int? endPauseMs;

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
  late bool _autoRotate = widget.autoRotate && !widget.tableMode;
  late bool _tableMode = widget.tableMode;

  /// Tischmodus: Farbe, deren Figuren auf dem Kopf stehen (die obere Seite).
  PieceColor? get _turnedColor => _vsComputer || !_tableMode
      ? null
      : (_flipped ? PieceColor.white : PieceColor.black);

  /// Gegen den Computer: Zug zurückgenommen = Partie ungewertet.
  bool _usedUndo = false;

  /// Zurückgenommen, korrigiert oder Hinweis genutzt (zählt dann nicht
  /// als „Coach besiegt“).
  bool _helpUsed = false;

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
  void _applyAutoRotate({bool animated = false}) {
    if (_vsComputer || !_autoRotate) return;
    final target = _position.sideToMove == PieceColor.black;
    if (target == _flipped) {
      _turning = false;
      return;
    }
    if (animated) {
      // Erst kurz den Zug zeigen, dann sanft ausblenden, drehen, einblenden.
      _turning = true;
    } else {
      _turning = false;
      _flipped = target;
    }
  }

  /// Sanfte Drehung läuft (lokales Spiel zu zweit).
  bool _turning = false;

  void _finishTurn() {
    if (!_turning || !mounted) return;
    setState(() {
      _turning = false;
      if (!_vsComputer && _autoRotate) {
        _flipped = _position.sideToMove == PieceColor.black;
      }
    });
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
    if (widget.coach != null) {
      _coachEngine = EngineRunner();
      _prepareCoach();
      if (widget.resume == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _coachSay(CoachMoment.start);
          if (_coachTraining && !_computerToMove) _giveAdvice(null, null);
        });
      }
    }
  }

  void _setupGame() {
    final resume = _resumeOnce;
    _resumeOnce = null;
    // Gewertet steht beim Start fest; Zurücknehmen gibt es nur in freien Partien.
    // Gegen Computer und Coach gibt es keine Elo mehr: Zurücknehmen ist
    // immer erlaubt, die Partie zählt nie für die Wertung.
    _usedUndo = _vsComputer ||
        (resume != null ? !resume.settings.rated : !widget.rated);
    _helpUsed = false;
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
        antichess: resume.settings.antichess,
      );
    } else {
      _gameId = newId();
      _startedAt = DateTime.now();
      if (widget.antichess) {
        _number960 = null;
        _game = ChessGame(ChessPosition.antichessStart());
      } else if (widget.chess960) {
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
    tableMode: !_vsComputer && _tableMode,
    allowUndo: _vsComputer || widget.allowUndo,
    rated: !(_vsComputer && _usedUndo),
    coach: widget.coach?.name,
    coachElo: widget.coachElo,
    variant: widget.antichess ? 'antichess' : null,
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
              'ChessRegent Computer (Stufe ${level.number})',
              'ChessRegent Computer (level ${level.number})',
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
      if (won && !_helpUsed) CoachService.instance.recordBeaten(coach);
    }
    final humanSide = _vsComputer || widget.event != null;
    SoundService.instance.play(outcome.winner == null
        ? GameSound.draw
        : !humanSide
            ? GameSound.win
            : outcome.winner == widget.humanColor
                ? GameSound.win
                : GameSound.loss);
    final record = await _persist();
    // Erst den letzten Zug zeigen (3,5 s), dann das Ergebnis – antippen
    // überspringt die Pause.
    final byMove = outcome.reason != GameEndReason.resignation &&
        outcome.reason != GameEndReason.agreement &&
        _game.lastMove != null;
    final pauseMs = GamePage.endPauseMs ??
        (WidgetsBinding.instance.runtimeType.toString().contains('Test') ? 0 : 3500);
    if (byMove && mounted && pauseMs > 0) {
      final done = Completer<void>();
      setState(() => _endPause = done);
      await Future.any([done.future, Future<void>.delayed(Duration(milliseconds: pauseMs))]);
      if (mounted) setState(() => _endPause = null);
    }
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
    // Nur neu aufbauen, wenn sich die angezeigte Zeit ändert (meist 1x pro
    // Sekunde statt 10x) – spart viel Rechenzeit auf schwachen Geräten.
    final key = '${ChessClock.format(clock.timeLeft(PieceColor.white))}|'
        '${ChessClock.format(clock.timeLeft(PieceColor.black))}|'
        '${clock.isLow(PieceColor.white)}${clock.isLow(PieceColor.black)}';
    if (key == _clockKey) return;
    _clockKey = key;
    setState(() {}); // Anzeige aktualisieren
  }

  String? _clockKey;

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
    _coachEngine?.dispose();
    CoachVoice.instance.skip();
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
      if (_game.outcome == null) _applyAutoRotate(animated: true);
    });
    _afterMove();
  }

  // ── Trainer als Gegner ───────────────────────────────────────────
  String? _coachLine;

  /// Pause nach Partieende, damit man den letzten Zug sieht.
  Completer<void>? _endPause;
  ChessMove? _coachHint;
  EngineRunner? _coachEngine;

  /// Beste Fortsetzung für den Spieler in der aktuellen Stellung.
  Future<EngineResult?>? _bestFuture;
  String? _bestFen;
  CoachFeedback? _feedback;
  String? _ownMoveNote;
  CoachHint? _hint;
  bool _awaitCorrection = false;
  bool _coachChecking = false;
  int _ownMoveCount = 0;
  String? _advice;
  int? _badgeSquare;

  /// Trainingspartie mit Trainer: Hinweise, Kommentare, Korrektur.
  bool get _coachTraining => widget.coach != null && _usedUndo;
  int get _studentElo => widget.coachElo ?? widget.coach?.profile.elo ?? 1200;

  void _coachSay(CoachMoment m) {
    final c = widget.coach;
    if (c == null || !mounted) return;
    var text = coachComment(c, m, seed: _game.moves.length);
    if (m == CoachMoment.start) {
      final w = CoachService.instance.topWeakness;
      if (w != null && _coachTraining) {
        text += tx(' Heute achten wir besonders auf: ${w.label}.', ' Today we focus on: ${w.label}.');
      }
    }
    setState(() => _coachLine = text);
    CoachVoice.instance.say(text, c);
  }

  /// Rechnet im Hintergrund den besten Zug für den Spieler voraus
  /// (für Hinweise und die Bewertung seines nächsten Zuges).
  void _prepareCoach() {
    final eng = _coachEngine;
    if (eng == null || !_coachTraining || _game.outcome != null || _computerToMove) return;
    final pos = _position;
    if (_bestFen == pos.toFen() && _bestFuture != null) return;
    _bestFen = pos.toFen();
    _bestFuture = eng.findMove(pos, kAnalysisLevel, history: _game.positions);
  }

  Future<EngineResult?> _bestFor(ChessPosition pos) async {
    if (_bestFen != pos.toFen() || _bestFuture == null) {
      _bestFen = pos.toFen();
      _bestFuture = _coachEngine!.findMove(pos, kAnalysisLevel, history: _game.positions);
    }
    return _bestFuture;
  }

  /// Nach einem Zug des Spielers: bewerten, kommentieren, ggf. Korrektur
  /// anbieten. Erst danach zieht der Trainer.
  Future<void> _reviewHumanMove() async {
    final c = widget.coach!;
    final played = _game.lastMove!.move;
    final before = _game.positions[_game.positions.length - 2];
    final after = _position;
    final moveNo = _game.moves.length;
    setState(() => _coachChecking = true);
    EngineResult? best;
    EngineResult? reply;
    try {
      best = await _bestFor(before);
      if (!mounted || _game.moves.length != moveNo) return;
      reply = await _coachEngine!.findMove(after, kAnalysisLevel, history: _game.positions);
    } catch (_) {}
    if (!mounted || _game.moves.length != moveNo) return;
    final fb = reviewMove(
      before: before,
      played: played,
      best: best,
      reply: reply,
      studentElo: _studentElo,
      friendly: c.friendly,
      seed: moveNo,
    );
    CoachService.instance.recordWeaknesses(fb.weaknesses);
    setState(() {
      _coachChecking = false;
      _feedback = fb;
      _badgeSquare = played.to;
      _awaitCorrection = fb.offerCorrection && _game.outcome == null;
    });
    CoachVoice.instance.say(fb.spoken, c);
    // Kurz Zeit zum Lesen, bevor der Coach antwortet.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted || _game.moves.length != moveNo) return;
    if (!_awaitCorrection && _computerToMove && _game.outcome == null) _startComputer();
  }

  /// Fehler korrigieren: letzten eigenen Zug zurücknehmen.
  void _correctMove({bool withHint = false}) {
    if (!_game.canUndo) return;
    _helpUsed = true;
    setState(() {
      _game.undo();
      _awaitCorrection = false;
      _feedback = null;
      _hint = null;
      _coachHint = null;
      _badgeSquare = null;
      _selected = null;
      final clock = _clock;
      if (clock != null && _game.moves.isNotEmpty) clock.start(_position.sideToMove);
    });
    _persist();
    if (withHint) _coachTip();
  }

  void _continueAfterMistake() {
    setState(() => _awaitCorrection = false);
    if (_computerToMove && _game.outcome == null) _startComputer();
  }

  /// Gestufter Hinweis – nur in Trainingspartien (ungewertet).
  Future<void> _coachTip() async {
    if (!_coachTraining || !_canInteract || _coachEngine == null) return;
    _helpUsed = true;
    final pos = _position;
    final best = await _bestFor(pos);
    if (!mounted || best == null || pos != _position) return;
    final stage = ((_hint?.stage ?? 0) + 1).clamp(1, 4);
    final h = hintFor(pos, best, stage);
    setState(() {
      _hint = h;
      _coachHint = null;
    });
    CoachVoice.instance.say(h.text, widget.coach!);
  }

  /// Gewertete Trainerpartie: nur neutrale Kommentare, keine Hilfen.
  void _coachReactRated() {
    final c = widget.coach;
    final played = _game.lastMove;
    if (c == null || played == null || _game.outcome != null) return;
    final byHuman = _position.sideToMove != widget.humanColor;
    final captured = played.move.captured;
    if (_position.isInCheck(_position.sideToMove) && !byHuman) {
      _coachSay(CoachMoment.check);
    } else if (captured != null && captured.type != PieceType.pawn) {
      _coachSay(byHuman ? CoachMoment.bigCapture : CoachMoment.lostPiece);
    }
  }

  void _afterCoachMove(ChessPosition before, ChessMove m) {
    final note = explainOwnMove(before, m);
    _ownMoveCount++;
    setState(() {
      _ownMoveNote = note;
      _advice = null;
    });
    if (_coachTraining) {
      _giveAdvice(note, m);
      return;
    }
    final notable = m.captured != null || m.isCastling || _position.isInCheck(_position.sideToMove);
    if (note != null && widget.coach != null && (notable || _ownMoveCount % 3 == 0)) {
      CoachVoice.instance.say(note, widget.coach!);
    }
  }

  /// Trainingspartie: Der Coach sagt an, worauf du jetzt achten solltest.
  Future<void> _giveAdvice(String? note, ChessMove? last) async {
    if (_coachEngine == null || _game.outcome != null) return;
    final pos = _position;
    final moveNo = _game.moves.length;
    final best = await _bestFor(pos);
    if (!mounted || _game.moves.length != moveNo) return;
    final adv = adviceFor(pos, best, last, studentElo: _studentElo);
    setState(() => _advice = adv);
    final text = [if (note != null) '${tx('Mein Zug:', 'My move:')} $note', '${tx('Jetzt du:', 'Your turn:')} $adv'].join(' ');
    CoachVoice.instance.say(text, widget.coach!, queue: true);
  }


  void _afterMove() {
    _coachHint = null;
    _hint = null;
    _advice = null;
    final byHuman = _vsComputer && _game.lastMove != null &&
        _position.sideToMove != widget.humanColor;
    if (widget.coach != null && !byHuman && _game.moves.isNotEmpty) {
      final mv = _game.lastMove!.move;
      _afterCoachMove(_game.positions[_game.positions.length - 2], mv);
    }
    if (!_coachTraining) _coachReactRated();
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
      if (_coachTraining && byHuman) {
        _reviewHumanMove();
      } else if (_computerToMove) {
        _startComputer();
      } else {
        _prepareCoach();
      }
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
                'Gegen den Computer gibt es keine Elo. Elo zählt nur online.',
                'Computer games do not count for Elo. Only online games do.',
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
              if (record != null && !widget.antichess)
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
    _helpUsed = true;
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
      _feedback = null;
      _hint = null;
      _coachHint = null;
      _awaitCorrection = false;
      _coachChecking = false;
      _badgeSquare = null;
      _advice = null;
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
    if (_computerToMove) {
      _startComputer();
    } else {
      _prepareCoach();
    }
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
                      if (v) _tableMode = false;
                      _applyAutoRotate();
                    });
                    SettingsService.instance.update((x) => x.copyWith(
                        localAutoRotate: v,
                        localTableMode: v ? false : null));
                    _persist();
                  },
                ),
              if (!_vsComputer)
                SwitchListTile(
                  key: const Key('table_mode_toggle'),
                  secondary: Icon(Icons.table_restaurant,
                      color: AppColors.gold),
                  title: Text(tx('Tischmodus', 'Table mode')),
                  subtitle: Text(tx(
                      'Handy liegt zwischen euch: Die Figuren der oberen Seite stehen auf dem Kopf.',
                      'Phone lies between you: the pieces of the top side are upside down.')),
                  value: _tableMode,
                  activeThumbColor: AppColors.onGold,
                  activeTrackColor: AppColors.gold,
                  onChanged: (v) {
                    setSheet(() {});
                    setState(() {
                      _tableMode = v;
                      if (v) _autoRotate = false;
                    });
                    SettingsService.instance.update((x) => x.copyWith(
                        localTableMode: v,
                        localAutoRotate: v ? false : null));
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
          (widget.coach == null ? null : widget.coach!.label),
      isComputer: _vsComputer && color != widget.humanColor,
      isHuman: _vsComputer && color == widget.humanColor,
      level: level,
      levelText: widget.coach != null && widget.coachElo != null
          ? '${widget.coachElo} Elo · ${coachEloFor(widget.coachElo!).label}'
          : null,
      active: outcome == null && _position.sideToMove == color,
      thinking: _thinking && _position.sideToMove == color,
      clockMs: _clock?.timeLeft(color),
      clockRunning: _clock?.running == color && !_paused,
      clockLow: _clock?.isLow(color) ?? false,
    );

    final mustCapture = widget.antichess && outcome == null && _position.mustCapture;
    final modeParts = [
      if (mustCapture) tx('Schlagpflicht!', 'You must capture!'),
      if (widget.antichess) tx('Räuberschach', 'Antichess'),
      if (widget.chess960) 'Chess960 · Nr. $_number960',
      widget.timeControl?.longLabel ?? tx('Ohne Uhr', 'No clock'),
      if (widget.coach != null && widget.coachElo != null) '${coachEloFor(widget.coachElo!).label} · ${widget.coachElo} Elo',
      if (_vsComputer) widget.coach != null ? tx('Trainingspartie', 'Training game') : tx('Ohne Elo', 'No Elo'),
    ];

    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      appBar: AppBar(
        title: Text(
          widget.event != null
              ? widget.event!.title
              : widget.coach != null
              ? widget.coach!.label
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
            style: mustCapture
                ? TextStyle(color: AppColors.gold, fontSize: 12.5, fontWeight: FontWeight.w700)
                : TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          );
          final board = SizedBox(
            width: boardSize,
            child: Stack(
              children: [
                AnimatedOpacity(
                  key: const Key('board_turn_fade'),
                  // Drehen: 0,35 s den Zug zeigen, dann ausblenden, drehen, einblenden.
                  opacity: _turning ? 0 : 1,
                  duration: Duration(milliseconds: _turning ? 600 : 250),
                  curve: _turning
                      ? const Interval(0.58, 1, curve: Curves.easeIn)
                      : Curves.easeOut,
                  onEnd: _finishTurn,
                  child: ChessBoard(
                  key: const Key('chess_board'),
                  position: _position,
                  selected: _selected,
                  lastMove: _game.lastMove?.move,
                  moveCount: _game.moves.length,
                  flipped: _flipped,
                  turnedColor: _turnedColor,
                  interactive: _canInteract,
                  hint: _coachHint,
                  marks: {
                    if (_hint?.mark != null) _hint!.mark!: AppColors.gold.withValues(alpha: 0.55),
                    if (outcome?.reason == GameEndReason.checkmate &&
                        _position.kingSquare(_position.sideToMove) != null)
                      _position.kingSquare(_position.sideToMove)!: const Color(0xAAE06B5F),
                  },
                  arrows: [
                    if (_hint?.arrow != null)
                      BoardArrow(_hint!.arrow!.from, _hint!.arrow!.to, AppColors.gold),
                    // Coach: grün = besserer Zug, rot = gefährliche Antwort.
                    if (_hint?.arrow == null && _feedback != null && _feedback!.showArrows) ...[
                      if (_feedback!.better != null)
                        BoardArrow(_feedback!.better!.from, _feedback!.better!.to, const Color(0xFF6FBF73)),
                      if (_feedback!.threat != null)
                        BoardArrow(_feedback!.threat!.from, _feedback!.threat!.to, const Color(0xFFE06B5F)),
                    ],
                  ],
                  onSquareTap: _onSquareTap,
                  onDragStart: _onDragStart,
                  onDrop: _tryMove,
                ),
                ),
                if (_badgeSquare != null && !_turning && _feedback?.quality != null)
                  _MoveBadge(
                    square: _badgeSquare!,
                    flipped: _flipped,
                    boardSize: boardSize,
                    quality: _feedback!.quality!,
                  ),
                if (_endPause != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: Center(
                      child: Material(
                        color: AppColors.background.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          key: const Key('end_pause_banner'),
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            final c = _endPause;
                            if (c != null && !c.isCompleted) c.complete();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Text(
                              '${outcome?.reason.label ?? ''} · ${tx('Tippen für das Ergebnis', 'Tap for the result')}',
                              style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ),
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
          final coachPanel = widget.coach == null
              ? null
              : CoachPanel(
                  persona: widget.coach!,
                  elo: widget.coachElo,
                  training: _coachTraining,
                  greeting: _coachLine,
                  feedback: _feedback,
                  ownMove: _ownMoveNote,
                  advice: _advice,
                  hint: _hint,
                  checking: _coachChecking,
                  awaitCorrection: _awaitCorrection,
                  focus: CoachService.instance.topWeakness,
                  compact: layout.mode == BoardLayoutMode.portrait,
                  maxHeight: layout.mode == BoardLayoutMode.portrait ? 320 : boardSize * 0.62,
                  onHint: _coachTraining && _canInteract && (_hint?.stage ?? 0) < 4 ? _coachTip : null,
                  onCorrect: () => _correctMove(),
                  onCorrectWithHint: () => _correctMove(withHint: true),
                  onContinue: _continueAfterMistake,
                );
          final tools = <Widget>[
            if (_coachTraining)
              BoardToolButton(
                key: const Key('coach_hint'),
                icon: Icons.lightbulb_outline,
                label: tx('Hinweis', 'Hint'),
                onTap: _canInteract && (_hint?.stage ?? 0) < 4 ? _coachTip : null,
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
              onTap: () => setState(() {
                _turning = false;
                _flipped = !_flipped;
              }),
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
                header: [status, const SizedBox(height: 2), modeText, if (coachPanel != null) coachPanel],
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
                header: [status, modeText],
                underBoard: [if (coachPanel != null) coachPanel],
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
    this.levelText,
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

  /// Eigener Text für das Stärke-Schild (Coach: gewählte Elo + Rang).
  final String? levelText;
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
                        levelText ?? '${tx('Stufe', 'Level')} ${level!.number} · ${level!.name}',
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
          if (thinking) const CalmThinking(size: 16),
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


/// Bewertungs-Symbol am Zielfeld des letzten eigenen Zuges (Coach-Partie).
class _MoveBadge extends StatelessWidget {
  const _MoveBadge({
    required this.square,
    required this.flipped,
    required this.boardSize,
    required this.quality,
  });
  final int square;
  final bool flipped;
  final double boardSize;
  final MoveQuality quality;

  @override
  Widget build(BuildContext context) {
    final cell = boardSize / 8;
    final col = flipped ? 7 - fileOf(square) : fileOf(square);
    final row = flipped ? rankOf(square) : 7 - rankOf(square);
    final (Color color, IconData icon) = switch (quality) {
      MoveQuality.best => (const Color(0xFF4CAF7A), Icons.star),
      MoveQuality.good => (const Color(0xFF6FBF73), Icons.thumb_up),
      MoveQuality.inaccuracy => (const Color(0xFFE6C34A), Icons.priority_high),
      MoveQuality.mistake => (const Color(0xFFE8A04A), Icons.help_outline),
      MoveQuality.blunder => (const Color(0xFFE06B5F), Icons.close),
    };
    final size = (cell * 0.42).clamp(16.0, 30.0);
    return Positioned(
      key: const Key('move_badge'),
      left: (col + 1) * cell - size * 0.8,
      top: row * cell - size * 0.2,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: const [BoxShadow(blurRadius: 4, color: Color(0x66000000))],
          ),
          child: Icon(icon, size: size * 0.66, color: Colors.white),
        ),
      ),
    );
  }
}
