import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../coach/coach_service.dart';
import '../coach/coach_voice.dart';
import '../coach/coaches.dart';
import '../coach/coach_analyst.dart';
import '../coach/coach_insight.dart';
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
import '../premium/mirror.dart';
import 'chess_board.dart';
import 'chess_clock.dart';
import 'chess_position.dart';
import 'game_show.dart';
import '../achievements/royal_achievement_widgets.dart';
import '../rating/rating_widgets.dart';
import 'board_layout.dart';
import '../../core/widgets/royal_alert.dart';
import '../../core/l10n/strings.dart';
import '../../core/widgets/left_to_right.dart';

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
    this.pieceFlip = false,
    this.allowUndo = true,
    this.rated = true,
    this.coach,
    this.coachElo,
    this.mirror,
  });

  /// Spiegelgegner: Der Computer spielt deine eigenen Eröffnungen.
  final MirrorAge? mirror;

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
      pieceFlip: s.pieceFlip,
      allowUndo: s.allowUndo,
      rated: s.rated,
      coach: Persona.values.where((p) => p.name == s.coach).firstOrNull,
      coachElo: s.coachElo,
      mirror: MirrorAge.values.where((m) => m.name == s.mirror).firstOrNull,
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
  /// Das ganze Brett dreht sich um 180° zur Seite am Zug.
  final bool tableMode;

  /// Figuren drehen: Brett bleibt fest, alle Figuren
  /// stehen auf dem Kopf, wenn die obere Seite am Zug ist.
  final bool pieceFlip;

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
  late bool _autoRotate =
      widget.autoRotate && !widget.tableMode && !widget.pieceFlip;
  late bool _tableMode = widget.tableMode;
  late bool _pieceFlip = widget.pieceFlip && !widget.tableMode;

  /// Figuren drehen: Gerade stehen alle Figuren auf dem Kopf, weil die
  /// obere Seite am Zug ist (Brett bleibt, wie es ist).
  bool get _piecesTurned => !_vsComputer && _pieceFlip && _tableTarget;

  /// Tischmodus: Das ganze Brett ist gerade um 180° gedreht, weil die
  /// Person auf der gegenüberliegenden Seite am Zug ist.
  bool _tableTurned = false;

  /// Tischmodus: Soll das Brett für die Seite am Zug gedreht sein?
  bool get _tableTarget =>
      _position.sideToMove == (_flipped ? PieceColor.white : PieceColor.black);

  /// Tischmodus aktiv (nur lokal zu zweit).
  bool get _tableOn => !_vsComputer && _tableMode;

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
    if (!_tableOn) _tableTurned = false;
    if (_tableOn) {
      // Tischmodus: ganzes Brett um 180° zur Person am Zug drehen.
      final t = _tableTarget;
      if (t == _tableTurned) {
        _turning = false;
      } else if (animated) {
        _turning = true;
      } else {
        _turning = false;
        _tableTurned = t;
      }
      return;
    }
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
      if (_tableOn) {
        _tableTurned = _tableTarget;
      } else if (!_vsComputer && _autoRotate) {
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_introChecked) return;
    _introChecked = true;
    _intro = _game.moves.isEmpty && GameShow.enabled(context);
  }

  bool _introChecked = false;

  /// Tor zum Spielanfang liegt gerade über dem Brett.
  bool _intro = false;

  /// Laufende Figuren in Zeitnot nur kurz gleiten lassen.
  bool get _hurry =>
      (_clock?.isLow(PieceColor.white) ?? false) ||
      (_clock?.isLow(PieceColor.black) ?? false);

  /// Feld des Königs, der am Ende umkippt (nicht beim Räuberschach).
  int? get _fallenKing {
    final winner = _game.outcome?.winner;
    return winner == null || widget.antichess
        ? null
        : _position.kingSquare(winner.opposite);
  }

  /// Liegt der gekippte König auf dem Bildschirm in der unteren Hälfte?
  bool get _fallenKingLow {
    final k = _fallenKing;
    return k != null && (rankOf(k) < 4) != (_flipped != _tableTurned);
  }

  /// Sanfte Drehung: so lange den Zug zeigen, bis die Figur angekommen ist.
  int get _turnHoldMs {
    final m = _game.lastMove?.move;
    final piece = m == null ? null : _position.pieceAt(m.to)?.type;
    if (m == null || !ChessBoard.walks(context, piece)) return 350;
    return max(350,
        ChessBoard.travelTime(context, m, piece: piece, hurry: _hurry)
                .inMilliseconds +
            50);
  }

  @override
  void initState() {
    super.initState();
    if (widget.coach != null) CoachGameLog.reset();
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
    pieceFlip: !_vsComputer && _pieceFlip,
    allowUndo: _vsComputer || widget.allowUndo,
    rated: !(_vsComputer && _usedUndo),
    coach: widget.coach?.name,
    coachElo: widget.coachElo,
    variant: widget.antichess ? 'antichess' : null,
    mirror: widget.mirror?.name,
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
          : widget.mirror != null
          ? tx('Spiegelgegner', 'Mirror opponent')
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
      if (_coachTraining) {
        final r = CoachGameLog.report();
        if (r != null) {
          // Zurückgenommen und neu beendet: alten Bericht ersetzen.
          CoachService.instance.recordReport(r.toSummary(DateTime.now()),
              replaceLast: _coachReport != null);
          _coachReport = r;
        }
      }
    }
    final humanSide = _vsComputer || widget.event != null;
    SoundService.instance.play(outcome.winner == null
        ? GameSound.draw
        : !humanSide
            ? GameSound.win
            : outcome.winner == widget.humanColor
                ? GameSound.win
                : GameSound.loss);
    final gameId = _gameId;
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
    // In der Pause zurückgenommen oder neu angefangen: Ergebnis gilt nicht mehr.
    if (!mounted || _gameId != gameId || !identical(_game.outcome?.reason, outcome.reason)) return;
    _showGameOver(outcome, record);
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
      setState(() {
        _selected = null;
        _awaitCorrection = false;
      });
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
    _moveSound?.cancel();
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
      // Während der Auswahl kann die Zeit abgelaufen sein.
      if (!mounted) return;
      if (promotion == null || !_canInteract) {
        _dragged = false;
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

  /// Besseren Zug erst auf Wunsch zeigen (selbst nachdenken).
  bool _showBetter = false;

  /// Bericht nach einer Trainingspartie.
  CoachReport? _coachReport;
  List<StatChip>? _stats;
  String? _statsFen;

  List<StatChip>? get _coachStats {
    if (!_coachTraining) return null;
    final fen = _position.toFen();
    if (_statsFen != fen) {
      _statsFen = fen;
      _stats = positionStats(_position, widget.humanColor);
    }
    return _stats;
  }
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
    CoachGameLog.add(MoveLog(
      moveNo: moveNo,
      played: moveWords(before, played),
      quality: fb.quality ?? MoveQuality.good,
      winBefore: best == null ? (fb.evalAfter == null ? 50 : winChance(fb.evalAfter!)) : winChance(best.score),
      winAfter: fb.evalAfter == null ? 50 : winChance(fb.evalAfter!),
      phase: phaseOf(before),
      kind: fb.kind,
      better: best != null && best.move != played ? moveWords(before, best.move) : null,
      fen: before.toFen(),
    ));
    setState(() {
      _coachChecking = false;
      _feedback = fb;
      _showBetter = false;
      _badgeSquare = played.to;
      // „Wenig Hilfe“: nie anhalten, der Coach spielt einfach weiter.
      _awaitCorrection = fb.offerCorrection && _game.outcome == null &&
          !CoachService.instance.fewHints;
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
      if (clock != null) {
        if (_game.moves.isEmpty) {
          clock.stop();
        } else {
          clock.start(_position.sideToMove);
        }
      }
    });
    _persist();
    _prepareCoach();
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
    final adv = adviceFor(pos, best, last,
        studentElo: _studentElo, fewHints: CoachService.instance.fewHints);
    setState(() => _advice = adv);
    final text = [
      if (note != null) '${tx('Mein Zug:', 'My move:')} $note',
      if (adv != null) '${tx('Jetzt du:', 'Your turn:')} $adv',
    ].join(' ');
    if (text.isNotEmpty) CoachVoice.instance.say(text, widget.coach!, queue: true);
  }


  /// Zug-Klang, der auf die laufende Figur wartet.
  Timer? _moveSound;

  /// Letzter Zug wurde gezogen (Drag & Drop): Die Figur läuft dann nicht.
  bool _dragged = false;

  void _afterMove() {
    _moveSound?.cancel();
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
      final capture = last.captured != null || last.isEnPassant;
      final check = _position.isInCheck(_position.sideToMove);
      void play() => SoundService.instance
          .playForMove(capture: capture, check: check, gameOver: false);
      // Läuft die Figur, klackt es erst, wenn sie ankommt.
      final piece = _position.pieceAt(last.to)?.type;
      if (!_dragged && !_hurry && ChessBoard.walks(context, piece)) {
        _moveSound = Timer(
            ChessBoard.travelTime(context, last, piece: piece), play);
      } else {
        play();
      }
    }
    _dragged = false;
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
    // Spiegelgegner: erst schauen, was du hier selbst gespielt hast.
    final mirror = await _mirror;
    if (cancelled()) return;
    final mirrorMove = mirror?.pick(_position);
    // Spielanfang: erst zieht das Tor auf (vor dem ersten Zug läuft keine
    // Uhr). Ohne Uhr: die eigene Figur zu Ende laufen lassen.
    if (_game.moves.isEmpty) {
      await WidgetsBinding.instance.endOfFrame;
      if (cancelled()) return;
    }
    final own = _game.lastMove?.move;
    final ownPiece = own == null ? null : _position.pieceAt(own.to)?.type;
    final showMs = _intro
        ? GameShow.intro.inMilliseconds + 100
        : clock == null && own != null && ChessBoard.walks(context, ownPiece)
            ? ChessBoard.travelTime(context, own, piece: ownPiece).inMilliseconds + 100
            : 0;
    final results = await Future.wait([
      if (mirrorMove != null)
        Future.value(EngineResult(mirrorMove, 0, 0, 0))
      else _engine.findMove(
        _position,
        widget.computerLevel!,
        history: _game.positions,
        thinkTime: widget.thinkTime,
        maxTimeMs: budget,
      ),
      // Kurze Mindest-Bedenkzeit, damit der Zug nicht „aus dem Nichts“ kommt.
      Future<void>.delayed(Duration(milliseconds: max(minDelay, showMs))),
    ]);
    if (cancelled()) return;
    final result = results.first as EngineResult?;
    // Engine ohne Antwort: lieber irgendeinen erlaubten Zug als Stillstand.
    final legal = _position.legalMoves;
    final move = result?.move ??
        (legal.isEmpty ? null : legal[Random().nextInt(legal.length)]);
    setState(() {
      _thinking = false;
      if (move != null) {
        _game.play(move.from, move.to, promotion: move.promotion);
      }
    });
    if (move == null) return;
    _afterMove();
  }

  /// Spiegelgegner, einmal je Partie aus dem Verlauf gelernt.
  late final Future<MirrorProfile>? _mirror =
      widget.mirror == null ? null : MirrorProfile.build(age: widget.mirror!);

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

  /// Name einer Seite für Spielanfang und Siegerehrung.
  String _introName(PieceColor c) => !_vsComputer
      ? (c == PieceColor.white ? _whiteName : _blackName) ?? c.label
      : c == widget.humanColor
      ? _data.profile.displayName
      : widget.event?.opponent ?? widget.coach?.label ?? tx('Computer', 'Computer');

  /// Siegerehrung für das Ergebnis-Fenster.
  Widget _ceremony(GameOutcome outcome) {
    final winner = outcome.winner;
    final lost = _vsComputer && winner != null && winner != widget.humanColor;
    return VictoryCeremony(
      key: const Key('victory_ceremony'),
      kind: winner == null
          ? CeremonyKind.draw
          : lost
          ? CeremonyKind.loss
          : CeremonyKind.win,
      color: lost ? widget.humanColor : winner ?? PieceColor.white,
      name: winner == null ? null : _introName(winner),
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
        header: _ceremony(outcome),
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
    _skipEndPause();
    // Nach Partieende oder Pause läuft die Spielzeit jetzt weiter.
    _playWatch.start();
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
      _awaitCorrection = false;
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
          // Scrollbar: Handy quer oder große Schrift.
          child: SingleChildScrollView(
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
                      if (v) {
                        _tableMode = false;
                        _pieceFlip = false;
                      }
                      _applyAutoRotate();
                    });
                    SettingsService.instance.update((x) => x.copyWith(
                        localAutoRotate: v,
                        localTableMode: v ? false : null,
                        localPieceFlip: v ? false : null));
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
                      'Handy liegt zwischen euch: Nach jedem Zug dreht sich das ganze Brett zu dem, der dran ist.',
                      'Phone lies between you: after each move the whole board turns to whoever is to move.')),
                  value: _tableMode,
                  activeThumbColor: AppColors.onGold,
                  activeTrackColor: AppColors.gold,
                  onChanged: (v) {
                    setSheet(() {});
                    setState(() {
                      _tableMode = v;
                      if (v) {
                        _autoRotate = false;
                        _pieceFlip = false;
                      }
                      _applyAutoRotate();
                    });
                    SettingsService.instance.update((x) => x.copyWith(
                        localTableMode: v,
                        localAutoRotate: v ? false : null,
                        localPieceFlip: v ? false : null));
                    _persist();
                  },
                ),
              if (!_vsComputer)
                SwitchListTile(
                  key: const Key('piece_flip_toggle'),
                  secondary: Icon(Icons.flip, color: AppColors.gold),
                  title: Text(tx('Figuren drehen (Brett bleibt)', 'Flip pieces (board stays)')),
                  subtitle: Text(tx(
                      'Handy liegt zwischen euch: Alle Figuren drehen sich zu dem, der dran ist.',
                      'Phone lies between you: all pieces turn to whoever is to move.')),
                  value: _pieceFlip,
                  activeThumbColor: AppColors.onGold,
                  activeTrackColor: AppColors.gold,
                  onChanged: (v) {
                    setSheet(() {});
                    setState(() {
                      _pieceFlip = v;
                      if (v) {
                        _autoRotate = false;
                        _tableMode = false;
                      }
                      _applyAutoRotate();
                    });
                    SettingsService.instance.update((x) => x.copyWith(
                        localPieceFlip: v,
                        localAutoRotate: v ? false : null,
                        localTableMode: v ? false : null));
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
      ),
    );
  }

  void _newGame() {
    // Bewusst neu angefangen: die alte, unbeendete Partie verwerfen.
    if (_game.outcome == null) _data.clearCurrent(id: _gameId);
    _skipEndPause();
    _moveSound?.cancel();
    setState(() {
      _cancelComputer();
      _setupGame();
      _selected = null;
      _intro = GameShow.enabled(context);
      // Coach: nichts aus der alten Partie stehen lassen.
      _coachHint = null;
      _hint = null;
      _feedback = null;
      _showBetter = false;
      _badgeSquare = null;
      _awaitCorrection = false;
      _coachChecking = false;
      _advice = null;
      _ownMoveNote = null;
      _ownMoveCount = 0;
    });
    if (_computerToMove) _startComputer();
    if (widget.coach != null) {
      CoachGameLog.reset();
      _coachReport = null;
      CoachVoice.instance.skip();
      _prepareCoach();
      _coachSay(CoachMoment.start);
      if (_coachTraining && !_computerToMove) _giveAdvice(null, null);
    }
  }

  /// Pause nach Partieende abbrechen (zurückgenommen oder neue Partie).
  void _skipEndPause() {
    final p = _endPause;
    if (p != null && !p.isCompleted) p.complete();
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
          (widget.coach == null ? widget.mirror?.label : widget.coach!.label),
      isComputer: _vsComputer && color != widget.humanColor,
      isHuman: _vsComputer && color == widget.humanColor,
      level: level,
      levelText: widget.coach != null && widget.coachElo != null
          ? '${widget.coachElo} Elo · ${coachEloFor(widget.coachElo!).label}'
          : widget.mirror != null
          ? tx('spielt wie du', 'plays like you')
          : null,
      active: outcome == null && _position.sideToMove == color,
      thinking: _thinking && _position.sideToMove == color,
      clockMs: _clock?.timeLeft(color),
      clockRunning: _clock?.running == color && !_paused,
      clockLow: _clock?.isLow(color) ?? false,
    );

    // Tischmodus: Die obere Leiste (Name/Uhr) steht für die Person
    // gegenüber richtig herum.
    final topStrip = _tableOn
        ? RotatedBox(
            key: const Key('table_top_strip'),
            quarterTurns: 2,
            child: strip(topColor))
        : strip(topColor);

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
              : widget.mirror != null
              ? tx('Spiegelgegner', 'Mirror opponent')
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
                  // Laufen die Figuren, wartet das Drehen, bis sie da sind.
                  opacity: _turning ? 0 : 1,
                  duration: Duration(milliseconds: _turning ? _turnHoldMs + 250 : 250),
                  curve: _turning
                      ? Interval(_turnHoldMs / (_turnHoldMs + 250), 1, curve: Curves.easeIn)
                      : Curves.easeOut,
                  onEnd: _finishTurn,
                  child: ChessBoard(
                  key: const Key('chess_board'),
                  position: _position,
                  selected: _selected,
                  lastMove: _game.lastMove?.move,
                  moveCount: _game.moves.length,
                  hurry: _hurry,
                  fallenKing: _fallenKing,
                  flipped: _flipped != _tableTurned,
                  turnAll: _tableTurned || _piecesTurned,
                  turnLabels: _tableTurned,
                  interactive: _canInteract,
                  hint: _coachHint,
                  marks: {
                    if (_hint == null && _feedback?.dangerSquare != null && _feedback!.showArrows)
                      _feedback!.dangerSquare!: const Color(0x88E06B5F),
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
                      if (_feedback!.better != null && _showBetter)
                        BoardArrow(_feedback!.better!.from, _feedback!.better!.to, const Color(0xFF6FBF73)),
                      if (_feedback!.threat != null)
                        BoardArrow(_feedback!.threat!.from, _feedback!.threat!.to, const Color(0xFFE06B5F)),
                    ],
                  ],
                  onSquareTap: _onSquareTap,
                  onDragStart: _onDragStart,
                  onDrop: (from, to) {
                    _dragged = true;
                    _tryMove(from, to);
                  },
                ),
                ),
                if (_badgeSquare != null && !_turning && _feedback?.quality != null)
                  _MoveBadge(
                    square: _badgeSquare!,
                    flipped: _flipped != _tableTurned,
                    boardSize: boardSize,
                    quality: _feedback!.quality!,
                  ),
                if (_intro)
                  Positioned.fill(
                    child: GameIntro(
                      key: ValueKey('game_intro_$_gameId'),
                      top: _introName(topColor),
                      bottom: _introName(bottomColor),
                      topColor: topColor,
                      onDone: () {
                        if (_intro) setState(() => _intro = false);
                      },
                    ),
                  ),
                if (_endPause != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    // Nicht über den kippenden König legen.
                    top: _fallenKingLow ? 8 : null,
                    bottom: _fallenKingLow ? null : 8,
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
                  showBetter: _showBetter,
                  stats: _coachStats,
                  report: _game.outcome != null ? _coachReport : null,
                  previousAccuracy: CoachService.instance.avgAccuracy(skipLast: 1),
                  onShowBetter: () => setState(() => _showBetter = true),
                  onTakeBack: _coachTraining && _game.canUndo && !_thinking ? _undo : null,
                  fewHints: CoachService.instance.fewHints,
                  onFewHints: (v) async {
                    await CoachService.instance.setFewHints(v);
                    if (mounted) setState(() {});
                  },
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
                if (_tableOn) {
                  // Tischmodus: nur die 180°-Drehung umschalten.
                  _tableTurned = !_tableTurned;
                } else {
                  _flipped = !_flipped;
                }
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
                topStrip: topStrip,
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
                topStrip: topStrip,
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
        ? (opponentName ?? tx('Computer', 'Computer'))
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
    return LeftToRight(child: AnimatedContainer(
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
    ));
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
    this.header,
  });

  /// Bild oben (statt der Krone), z. B. die Siegerehrung.
  final Widget? header;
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
      // Scrollbar, damit auf kleinen Handys nichts abgeschnitten wird.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            header ?? const CrownMark(size: 26),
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
