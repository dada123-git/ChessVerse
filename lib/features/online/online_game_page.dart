import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_alert.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/board_layout.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../board/game_show.dart';
import '../board/move_strip.dart';
import '../rating/rating_widgets.dart' show signed;
import '../settings/app_settings.dart';
import '../settings/settings_service.dart';
import 'online_alerts.dart';
import 'online_history.dart';
import 'online_profile_widgets.dart';
import 'bot_brain.dart';
import 'challenge_sheet.dart';
import 'chat_filter.dart';
import 'chat_page.dart';
import '../engine/engine_runner.dart';
import 'online_api.dart';
import 'online_service.dart';
import 'player_ratings.dart';

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Partie aus UCI-Zügen nachbauen (unbekannte Züge werden übersprungen).
ChessGame gameFromUci(List<String> moves) {
  final g = ChessGame();
  for (final uci in moves) {
    final m = g.position.legalMoves.where((m) => m.uci == uci).firstOrNull;
    if (m == null) break;
    g.play(m.from, m.to, promotion: m.promotion);
  }
  return g;
}

String _clock(int ms) {
  final s = (ms.clamp(0, 1 << 31) / 1000).ceil();
  // Fernschach: Tage und Stunden bzw. Stunden und Minuten.
  if (s >= 86400) {
    final d = s ~/ 86400, h = (s % 86400) ~/ 3600;
    return tx('$d T $h Std', '${d}d ${h}h');
  }
  if (s >= 3600 * 2) {
    final h = s ~/ 3600, m = (s % 3600) ~/ 60;
    return tx('$h Std $m Min', '${h}h ${m}m');
  }
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------- Lobby

/// Herausforderungen erstellen und annehmen, laufende Partien fortsetzen.
class OnlineLobbyPage extends StatefulWidget {
  const OnlineLobbyPage({
    super.key,
    this.waitingFor,
    this.waitingName,
    this.pollInterval,
  });

  /// Gerade erstellte Einladung an einen Freund.
  final OnlineGame? waitingFor;
  final String? waitingName;
  final Duration? pollInterval;

  @override
  State<OnlineLobbyPage> createState() => _OnlineLobbyPageState();
}

class _OnlineLobbyPageState extends State<OnlineLobbyPage> {
  int _tc = 1;
  String _color = 'random';
  OnlineGame? _waiting;
  List<OnlineGame> _open = const [];
  List<OnlineGame> _mine = const [];
  final Map<String, OnlineProfile> _names = {};
  Timer? _poll;
  bool _busy = false;
  bool _loaded = false;
  bool _left = false;

  /// Eine Partie liegt gerade über der Lobby: nicht weiter nachfragen,
  /// sonst öffnet sich eine zweite Partie darüber.
  bool _inGame = false;

  /// Weitere eigene Fernschach-Herausforderungen, die noch offen sind.
  List<OnlineGame> _sentDaily = const [];
  bool _refreshing = false;

  OnlineApi get _api => OnlineService.instance.api;
  String get _me => OnlineService.instance.api.userId ?? '';

  @override
  void initState() {
    super.initState();
    _waiting = widget.waitingFor;
    _refresh();
    _poll = Timer.periodic(
      widget.pollInterval ?? const Duration(seconds: 3),
      (_) => _refresh(),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_inGame || _refreshing || _left) return;
    _refreshing = true;
    try {
      // Kein Mensch gefunden? Nach der Wartezeit springt ggf. ein anderer
      // Spieler ein (Server entscheidet, siehe 023).
      final w0 = _waiting;
      if (w0 != null && w0.createdBy == _me && !w0.isDaily) {
        try {
          final f = await _api.botFill(w0.id);
          if (f.status == OnlineGameStatus.active) {
            if (!mounted || _left || _inGame || _waiting?.id != w0.id) return;
            _waiting = null;
            _openGame(f);
            return;
          }
        } catch (_) {}
      }
      final mine = await _api.myGames();
      final open = await _api.openGames();
      final ids = <String>{
        for (final g in [...mine, ...open]) ...[
          g.createdBy,
          ?g.whiteId,
          ?g.blackId,
          ?g.invitedId,
        ],
      }..removeWhere(_names.containsKey);
      if (ids.isNotEmpty) {
        for (final p in await _api.profilesByIds(ids)) {
          _names[p.id] = p;
        }
      }
      if (!mounted || _left || _inGame) return;
      // Meine Herausforderung wurde angenommen -> direkt zur Partie.
      final w = _waiting;
      if (w != null) {
        final now = mine.where((g) => g.id == w.id).firstOrNull;
        if (now != null && now.status == OnlineGameStatus.active) {
          _waiting = null;
          _openGame(now);
        } else if (now == null) {
          _waiting = null; // abgebrochen oder abgelaufen
        }
      }
      setState(() {
        _mine = mine.where((g) => g.status == OnlineGameStatus.active).toList();
        // Normale Herausforderungen älter als 10 Minuten sind wohl verwaist
        // (Fernschach-Herausforderungen bleiben 3 Tage sichtbar).
        final now = DateTime.now().toUtc();
        _open = [
          for (final g in open)
            if (g.createdAt == null ||
                now.difference(g.createdAt!.toUtc()) <
                    (g.isDaily
                        ? const Duration(days: 3)
                        : const Duration(minutes: 10)))
              g,
        ];
        final sent = mine
            .where((g) => g.status == OnlineGameStatus.waiting)
            .toList();
        // Schnelle Partie zuerst: Nur auf sie wartet man hier wirklich.
        _waiting ??=
            sent.where((g) => !g.isDaily).firstOrNull ?? sent.firstOrNull;
        _sentDaily = [
          for (final g in sent)
            if (g.isDaily &&
                g.id != _waiting?.id &&
                (g.createdAt == null ||
                    now.difference(g.createdAt!.toUtc()) <
                        const Duration(days: 3)))
              g,
        ];
        _loaded = true;
      });
    } catch (e) {
      if (mounted) setState(() => _loaded = true);
    } finally {
      _refreshing = false;
    }
  }

  void _openGame(OnlineGame g) {
    if (_inGame) return;
    _inGame = true;
    // Wartet noch eine eigene (schnelle) Herausforderung? Zurückziehen, sonst
    // nimmt sie jemand an, während man hier schon spielt.
    final w = _waiting;
    if (w != null && w.id != g.id && !w.isDaily && !g.isDaily) {
      _waiting = null;
      _api.cancelGame(w.id).then((_) {}, onError: (_) {});
    }
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(builder: (_) => OnlineGamePage(initial: g)),
        )
        .then((_) {
          _inGame = false;
          if (mounted) _refresh();
        });
  }

  Future<void> _create() async {
    if (_busy) return;
    setState(() => _busy = true);
    final (ms, inc) = onlineControls[_tc];
    try {
      final g = await _api.createGame(
        color: _color,
        initialMs: ms,
        incrementMs: inc,
      );
      if (mounted) setState(() => _waiting = g);
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Schnellsuche: Gegner mit ähnlicher Wertung und gleicher Bedenkzeit.
  Future<void> _quick() async {
    if (_busy) return;
    setState(() => _busy = true);
    final (ms, inc) = onlineControls[_tc];
    try {
      final g = await _api.quickMatch(initialMs: ms, incrementMs: inc);
      if (!mounted) return;
      if (g.status == OnlineGameStatus.active) {
        _openGame(g);
      } else {
        setState(() => _waiting = g);
      }
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(OnlineGame w) async {
    setState(() {
      if (_waiting?.id == w.id) _waiting = null;
      _sentDaily = [
        for (final g in _sentDaily)
          if (g.id != w.id) g,
      ];
    });
    try {
      await _api.cancelGame(w.id);
    } catch (_) {}
    _refresh();
  }

  Future<void> _join(OnlineGame g) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final joined = await _api.joinGame(g.id);
      if (mounted) _openGame(joined);
    } catch (e) {
      if (mounted) _snack(context, e.toString());
      _refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _name(String? id) => id == null ? '?' : (_names[id]?.name ?? '…');

  String _invitedName(OnlineGame g) => g.id == widget.waitingFor?.id
      ? (widget.waitingName ?? _name(g.invitedId))
      : _name(g.invitedId);

  /// Eigene Herausforderung, die noch niemand angenommen hat.
  Widget _waitingCard(OnlineGame waiting, {required Key key, bool first = false}) =>
              LuxuryCard(
                key: key,
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (waiting.isDaily)
                          Icon(Icons.mail_outline, color: AppColors.gold)
                        else
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                waiting.invitedId != null
                                    ? tx(
                                        'Warte auf ${_invitedName(waiting)} …',
                                        'Waiting for ${_invitedName(waiting)} …',
                                      )
                                    : tx(
                                        'Warte auf einen Gegner …',
                                        'Waiting for an opponent …',
                                      ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${waiting.timeLabel} · ${waiting.whiteId == _me ? tx('du spielst Weiß', 'you play White') : tx('du spielst Schwarz', 'you play Black')}',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (waiting.isDaily)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          tx(
                            'Fernschach: Du musst nicht warten. Die Herausforderung bleibt 3 Tage offen, '
                                'die Partie erscheint dann oben unter „Deine laufenden Partien“.',
                            'Daily chess: no need to wait. The challenge stays open for 3 days; '
                                'the game then appears under “Your running games”.',
                          ),
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        key: Key(first ? 'lobby_cancel' : 'lobby_cancel_${waiting.id}'),
                        onPressed: () => _cancel(waiting),
                        child: Text(tx('Zurückziehen', 'Withdraw')),
                      ),
                    ),
                  ],
                ),
              );

  @override
  Widget build(BuildContext context) {
    final waiting = _waiting;
    return PopScope(
      onPopInvokedWithResult: (_, _) => _left = true,
      child: RoyalScaffold(
        appBar: AppBar(
          title: Text(
            tx('Online spielen', 'Play online'),
            style: AppText.display(20),
          ),
          centerTitle: true,
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            if (_mine.isNotEmpty) ...[
              SectionHeader(
                tx('Deine laufenden Partien', 'Your running games'),
              ),
              const SizedBox(height: 8),
              for (final g in _mine) ...[
                LuxuryCard(
                  key: Key('resume_${g.id}'),
                  onTap: () => _openGame(g),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      if (_names[g.opponentOf(_me)] case final op?)
                        OnlineAvatar(profile: op, size: 30)
                      else
                        Icon(Icons.play_circle_outline, color: AppColors.gold),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          tx(
                            'Gegen ${_name(g.opponentOf(_me))} · ${g.timeLabel}',
                            'Against ${_name(g.opponentOf(_me))} · ${g.timeLabel}',
                          ),
                        ),
                      ),
                      Text(
                        (g.whiteToMove == (g.whiteId == _me))
                            ? tx('Du bist am Zug', 'Your move')
                            : tx('Weiter', 'Resume'),
                        style: TextStyle(
                          color: AppColors.gold,
                          fontWeight: (g.whiteToMove == (g.whiteId == _me))
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 12),
            ],
            if (waiting != null) ...[
              _waitingCard(waiting, key: const Key('lobby_waiting'), first: true),
              const SizedBox(height: 12),
            ],
            for (final g in _sentDaily) ...[
              _waitingCard(g, key: Key('lobby_sent_${g.id}')),
              const SizedBox(height: 12),
            ],
            // Auf Fernschach wartet man nicht: Weiter spielen ist möglich.
            if (waiting == null || waiting.isDaily)
              LuxuryCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx('NEUE HERAUSFORDERUNG', 'NEW CHALLENGE'),
                      style: AppText.overline(),
                    ),
                    const SizedBox(height: 10),
                    OnlineTimePicker(
                      keyPrefix: 'lobby',
                      selected: _tc,
                      onSelected: (i) => setState(() => _tc = i),
                    ),
                    const SizedBox(height: 10),
                    ColorPick(
                      selected: _color,
                      onSelected: (c) => setState(() => _color = c),
                    ),
                    const SizedBox(height: 14),
                    GoldButton(
                      key: const Key('lobby_quick'),
                      label: tx('Gegner suchen', 'Find opponent'),
                      icon: Icons.bolt,
                      onPressed: _quick,
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: TextButton.icon(
                        key: const Key('lobby_create'),
                        onPressed: _create,
                        icon: const Icon(Icons.add),
                        label: Text(
                          tx(
                            'Eigene Herausforderung (mit Farbe)',
                            'Own challenge (with colour)',
                          ),
                        ),
                      ),
                    ),
                    Text(
                      tx(
                        '„Gegner suchen“ nimmt die passendste offene Herausforderung '
                            '(ähnliche Wertung, gleiche Bedenkzeit). Gibt es keine, wartest du selbst.',
                        '“Find opponent” takes the best open challenge (similar rating, '
                            'same time control). If there is none, you wait yourself.',
                      ),
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            SectionHeader(tx('Offene Herausforderungen', 'Open challenges')),
            const SizedBox(height: 8),
            if (!_loaded)
              Center(child: CircularProgressIndicator(color: AppColors.gold))
            else if (_open.isEmpty)
              Text(
                tx(
                  'Gerade wartet niemand. Erstell selbst eine Herausforderung oder lade einen Freund ein.',
                  'Nobody is waiting right now. Create a challenge or invite a friend.',
                ),
                style: TextStyle(color: AppColors.textMuted),
              ),
            for (final g in _open) ...[
              LuxuryCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      g.invitedId != null ? Icons.mail_outline : Icons.public,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.invitedId != null
                                ? tx(
                                    'Einladung von ${_name(g.createdBy)}',
                                    'Invitation from ${_name(g.createdBy)}',
                                  )
                                : _name(g.createdBy),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          PlayerRatingText(
                            playerId: g.createdBy,
                            only: g.category,
                            before: '${g.timeLabel} · ',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      key: Key('lobby_join_${g.id}'),
                      onPressed: () => _join(g),
                      child: Text(tx('Annehmen', 'Accept')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Partie

class OnlineGamePage extends StatefulWidget {
  const OnlineGamePage({super.key, required this.initial, this.pollInterval});

  final OnlineGame initial;
  final Duration? pollInterval;

  @override
  State<OnlineGamePage> createState() => _OnlineGamePageState();
}

class _OnlineGamePageState extends State<OnlineGamePage> {
  late OnlineGame _g = widget.initial;
  late ChessGame _game = gameFromUci(_g.moves);
  late DateTime _syncedAt = _moveTime(widget.initial);
  int? _selected;

  /// Um so viel geht die Uhr dieses Geräts gegenüber dem Server vor
  /// (gelernt aus der Antwort auf eigene Züge).
  static Duration _skew = Duration.zero;

  /// Seit wann die Uhr des Spielers am Zug läuft (Zeit dieses Geräts).
  /// Rechnet ab dem letzten Zug laut Server, damit nach Wiederöffnen oder
  /// Aufwachen des Handys nicht zu viel Zeit angezeigt wird.
  static DateTime _moveTime(OnlineGame g) {
    final now = DateTime.now();
    final last = g.lastMoveAt;
    if (last == null) return now;
    final t = last.toLocal().add(_skew);
    return t.isAfter(now) ? now : t;
  }

  /// Vormerken: gewählte eigene Figur und vorgemerkter Zug (von, nach).
  int? _preSel;
  (int, int)? _premove;

  /// Gespielt, aber noch nicht gesendet (Zug bestätigen).
  ({String uci, int ply, String? result, String? reason, String san})? _pending;
  bool _sending = false;
  bool _announced = false;

  /// Partie lief noch, als die Seite geöffnet wurde (nur dann Auftritte).
  late final bool _sawLive = _active;

  /// Tor zum Spielanfang liegt gerade über dem Brett.
  bool _intro = false;
  bool _introChecked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_introChecked) return;
    _introChecked = true;
    _intro = _sawLive &&
        !_spectator &&
        !_g.isDaily &&
        _g.moves.length < 2 &&
        GameShow.enabled(context);
  }

  /// Unter 30 s auf einer Uhr: laufende Figuren gleiten nur noch kurz.
  bool get _hurry => !_g.isDaily && (_left(true) < 30000 || _left(false) < 30000);

  /// Feld des Königs, der am Ende umkippt.
  int? get _fallenKing => switch (_g.status == OnlineGameStatus.finished
          ? _g.result
          : null) {
        '1-0' => _game.position.kingSquare(PieceColor.black),
        '0-1' => _game.position.kingSquare(PieceColor.white),
        _ => null,
      };

  String _introName(bool white) =>
      _players[white ? _g.whiteId : _g.blackId]?.name ??
      (white ? PieceColor.white : PieceColor.black).label;

  /// Bild im Ergebnis-Fenster: Siegerehrung, bei Abbruch nur die Krone.
  Widget _resultIcon() {
    if (_g.status != OnlineGameStatus.finished) return const CrownMark(size: 26);
    final draw = _g.result == '1/2-1/2';
    final won = (_g.result == '1-0') == _iAmWhite;
    return VictoryCeremony(
      key: const Key('victory_ceremony'),
      kind: draw
          ? CeremonyKind.draw
          : won
          ? CeremonyKind.win
          : CeremonyKind.loss,
      color: _iAmWhite ? PieceColor.white : PieceColor.black,
      name: _introName(_iAmWhite),
      animate: _sawLive,
    );
  }
  DateTime? _lastClaim;
  StreamSubscription<OnlineGame>? _sub;
  Timer? _ticker;
  Timer? _poll;
  final Map<String, OnlineProfile> _players = {};

  /// Kurznachrichten: letzte bekannte ID (-1 = noch nicht geladen),
  /// Sprechblasen je Spieler (Text, sichtbar bis), Gegner stumm geschaltet.
  int _emoteAfter = -1;
  final Map<String, (String, DateTime)> _bubbles = {};
  bool _muted = false;
  Timer? _bubbleTimer;

  /// Gegner, wenn er ein bestätigter Freund ist: Dann gibt es hier auch
  /// den freien Chat (derselbe wie in der Freundesliste).
  OnlineProfile? _friend;
  StreamSubscription<OnlineMessage>? _chatSub;
  bool _chatOpen = false;
  bool _chatUnread = false;

  /// Nach 4 s neu zeichnen, damit die Sprechblase verschwindet.
  void _showBubble(String id, String text) {
    _bubbles[id] = (text, DateTime.now().add(const Duration(seconds: 4)));
    _bubbleTimer?.cancel();
    _bubbleTimer = Timer(const Duration(milliseconds: 4100), () {
      if (mounted) setState(() {});
    });
  }

  OnlineApi get _api => OnlineService.instance.api;
  String get _me => _api.userId ?? '';
  bool get _iAmWhite => _g.whiteId == _me;
  bool get _active => _g.status == OnlineGameStatus.active;
  bool get _myTurn =>
      !_spectator && _active && (_g.whiteToMove == _iAmWhite) && !_sending;

  /// Zuschauer (Freund schaut zu): nur ansehen, nichts senden.
  bool get _spectator => _g.isWhite(_me) == null;

  /// Gegner am Zug und Vormerken erlaubt (nicht im Fernschach).
  bool get _canPremove =>
      !_spectator &&
      _active &&
      !_g.isDaily &&
      _g.whiteToMove != _iAmWhite &&
      SettingsService.instance.value.premoves;

  bool get _needsConfirm =>
      switch (SettingsService.instance.value.confirmMoves) {
        ConfirmMoves.never => false,
        ConfirmMoves.daily => _g.isDaily,
        ConfirmMoves.always => true,
      };

  /// Zeit am Brett, seit die Seite offen ist (für die Spielzeit-Statistik).
  final _playWatch = Stopwatch()..start();

  /// Gegner ist ein Bot (023): seine Züge rechnet diese App.
  BotBrain? _brain;
  EngineRunner? _engine;
  int _botPly = -1;
  int _botScore = 0;
  bool _botDrawBusy = false;
  bool _botGreeted = false;
  bool _botSaidBye = false;

  @override
  void initState() {
    super.initState();
    _sub = _api.watchGame(_g.id).listen(_update, onError: (_) {});
    _poll = Timer.periodic(widget.pollInterval ?? const Duration(seconds: 2), (
      _,
    ) {
      _fetch();
      _fetchEmotes();
    });
    _fetchEmotes();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    _loadPlayers();
    _loadFriend();
    _loadBot();
    if (!_active)
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAnnounce());
  }

  @override
  void dispose() {
    _sub?.cancel();
    _ticker?.cancel();
    _poll?.cancel();
    _bubbleTimer?.cancel();
    _chatSub?.cancel();
    _engine?.dispose();
    _engine = null;
    OnlineAlerts.instance.refresh();
    super.dispose();
  }

  Future<void> _loadPlayers() async {
    try {
      for (final p in await _api.profilesByIds([?_g.whiteId, ?_g.blackId])) {
        _players[p.id] = p;
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _loadFriend() async {
    final opp = _opponentId;
    if (_spectator || opp == null) return;
    try {
      final f = (await _api.friends())
          .where((f) => f.accepted && f.other.id == opp)
          .firstOrNull;
      if (f == null || !mounted) return;
      setState(() => _friend = f.other);
      _chatSub = _api.watchMessages().listen(_onChat, onError: (_) {});
    } catch (_) {}
  }

  /// Neue Nachricht des Freundes: kurz als Sprechblase, Punkt am Chat-Knopf.
  void _onChat(OnlineMessage m) {
    if (!mounted || _muted || _chatOpen) return;
    if (m.fromId != _friend?.id || !m.isWithFriend(_me, m.fromId)) return;
    setState(() {
      _chatUnread = true;
      if (SettingsService.instance.value.freeChat) {
        _showBubble(m.fromId, filterChat(m.text));
      }
    });
  }

  Future<void> _openChat() async {
    final f = _friend;
    if (f == null || _chatOpen) return;
    setState(() {
      _chatOpen = true;
      _chatUnread = false;
    });
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        // Eingabefeld über der Tastatur halten.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SizedBox(
          key: const Key('game_chat_sheet'),
          height: MediaQuery.sizeOf(context).height *
              (MediaQuery.viewInsetsOf(context).bottom > 0 ? 0.42 : 0.6),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        f.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.display(18),
                      ),
                    ),
                    IconButton(
                      key: const Key('game_chat_close'),
                      tooltip: tx('Schließen', 'Close'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(child: ChatView(friend: f)),
            ],
          ),
        ),
      ),
    );
    _chatOpen = false;
    if (mounted) setState(() {});
  }

  /// Knopf für den freien Chat; nur wenn der Gegner ein Freund ist.
  Widget _chatButton() => OutlinedButton.icon(
    key: const Key('online_chat'),
    onPressed: _openChat,
    icon: Badge(
      isLabelVisible: _chatUnread,
      child: const Icon(Icons.forum_outlined),
    ),
    label: Text(tx('Chat', 'Chat')),
  );

  /// Neue Kurznachrichten holen. Beim ersten Mal nur merken, nicht zeigen
  /// (alte Nachrichten sollen nicht erneut aufpoppen).
  Future<void> _fetchEmotes() async {
    try {
      final list = await _api.gameEmotes(
        _g.id,
        afterId: _emoteAfter < 0 ? 0 : _emoteAfter,
      );
      if (!mounted || list.isEmpty) {
        if (_emoteAfter < 0) _emoteAfter = 0;
        return;
      }
      final first = _emoteAfter < 0;
      _emoteAfter = list.map((e) => e.id).reduce((a, b) => a > b ? a : b);
      if (first) return;
      setState(() {
        for (final e in list) {
          if (e.playerId == _me || (_muted && !_spectator)) continue;
          _showBubble(e.playerId, e.text);
        }
      });
    } catch (_) {}
  }

  bool get _canEmote =>
      !_spectator && (_active || _g.status == OnlineGameStatus.finished);

  Future<void> _openEmotes() async {
    final code = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tx('KURZNACHRICHT', 'QUICK MESSAGE'),
                  style: AppText.overline(),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < emoteCount; i++)
                      ActionChip(
                        key: Key('emote_$i'),
                        label: Text(emoteText(i)),
                        onPressed: () => Navigator.of(context).pop(i),
                      ),
                  ],
                ),
                SwitchListTile(
                  key: const Key('emote_mute'),
                  contentPadding: EdgeInsets.zero,
                  value: _muted,
                  onChanged: (v) {
                    setState(() => _muted = v);
                    setSheet(() {});
                  },
                  title: Text(
                    tx(
                      'Nachrichten des Gegners ausblenden',
                      'Hide opponent’s messages',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (code == null || !mounted) return;
    setState(() => _showBubble(_me, emoteText(code)));
    try {
      final e = await _api.sendEmote(_g.id, code);
      if (e.id > _emoteAfter) _emoteAfter = e.id;
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  Widget? _bubble(String? id) {
    final b = id == null ? null : _bubbles[id];
    if (b == null || DateTime.now().isAfter(b.$2)) return null;
    return Container(
      key: Key('emote_bubble_${id == _me ? 'me' : 'opp'}'),
      margin: const EdgeInsets.only(right: 8),
      // Eine Zeile, sonst wächst die Leiste und das Brett springt.
      constraints: const BoxConstraints(maxWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Text(
        b.$1,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }

  Future<void> _fetch() async {
    if (!_active || _sending) return;
    try {
      _update(await _api.game(_g.id));
    } catch (_) {}
  }

  /// Neuer Stand vom Server (Echtzeit, Abfrage oder Antwort auf einen Zug).
  void _update(OnlineGame g) {
    if (!mounted || g.id != _g.id) return;
    final changed =
        g.moves.length != _g.moves.length ||
        g.status != _g.status ||
        g.whiteMs != _g.whiteMs ||
        g.blackMs != _g.blackMs ||
        g.drawOffer != _g.drawOffer;
    // Ältere Stände ignorieren (auch „läuft noch“ nach dem Ende).
    if (g.moves.length < _g.moves.length) return;
    if (g.status == OnlineGameStatus.active &&
        (_g.status == OnlineGameStatus.finished ||
            _g.status == OnlineGameStatus.aborted)) {
      return;
    }
    if (!changed) return;
    // Nur ein Remis-Angebot: die Uhr läuft einfach weiter.
    final clockChanged = g.moves.length != _g.moves.length ||
        g.status != _g.status ||
        g.whiteMs != _g.whiteMs ||
        g.blackMs != _g.blackMs;
    setState(() {
      _g = g;
      _game = gameFromUci(g.moves);
      if (clockChanged) _syncedAt = _moveTime(g);
      _selected = null;
      _pending = null;
      if (!_active) {
        _premove = null;
        _preSel = null;
      }
    });
    _maybeAnnounce();
    _playPremove();
    _botAct();
  }

  // ---------------------------------------------- Bot-Gegner (023)

  Future<void> _loadBot() async {
    if (_spectator) return;
    try {
      final info = await _api.botInfo(_g.id);
      if (info == null || !mounted) return;
      _brain = BotBrain(info);
      _engine = EngineRunner();
      // Schon lange vorbei? Dann nicht mehr grüßen/verabschieden.
      _botGreeted = _g.moves.length >= 2 || !_active;
      _botSaidBye = !_active;
      _botAct();
    } catch (_) {}
  }

  bool get _botWhite => !_iAmWhite;

  /// Bot reagiert auf den aktuellen Stand: grüßen, ziehen, Remis, Abschied.
  void _botAct() {
    final brain = _brain;
    if (brain == null || !mounted || _spectator) return;
    if (!_active) {
      if (!_botSaidBye && _g.status == OnlineGameStatus.finished) {
        _botSaidBye = true;
        final draw = _g.result == '1/2-1/2';
        final botWon = draw ? null : (_g.result == '1-0') == _botWhite;
        final code = brain.farewell(botWon);
        if (code != null) {
          Future.delayed(Duration(milliseconds: 1200 + brain.reactionMs()), () {
            _api.botEmote(_g.id, code).then((_) => _fetchEmotes(), onError: (_) {});
          });
        }
      }
      return;
    }
    if (!_botGreeted) {
      _botGreeted = true;
      final code = brain.greeting();
      if (code != null) {
        Future.delayed(Duration(milliseconds: 800 + brain.reactionMs()), () {
          if (mounted && _active) {
            _api.botEmote(_g.id, code).then((_) => _fetchEmotes(), onError: (_) {});
          }
        });
      }
    }
    if (_g.drawOffer == _me && !_botDrawBusy) _botAnswerDraw(brain);
    if (_g.whiteToMove == _botWhite && _botPly != _g.moves.length) {
      _botThink(brain);
    }
  }

  Future<void> _botAnswerDraw(BotBrain brain) async {
    _botDrawBusy = true;
    await Future<void>.delayed(Duration(milliseconds: brain.reactionMs()));
    try {
      if (mounted && _active && _g.drawOffer == _me) {
        final accept = brain.acceptDraw(_botScore, ply: _g.moves.length);
        _update(await _api.botAnswerDraw(_g.id, accept: accept));
      }
    } catch (_) {
    } finally {
      _botDrawBusy = false;
    }
  }

  Future<void> _botThink(BotBrain brain) async {
    final ply = _g.moves.length;
    _botPly = ply;
    final game = gameFromUci(_g.moves);
    final pos = game.position;
    if (pos.legalMoves.isEmpty) return;
    final clock = _left(_botWhite);
    final thinkMs = brain.thinkTimeMs(
      position: pos,
      ply: ply,
      clockMs: clock,
      incrementMs: _g.incrementMs,
      lastMove: game.lastMove?.move,
    );
    final watch = Stopwatch()..start();
    String? uci;
    final book = brain.bookMove(_g.moves);
    if (book != null && pos.legalMoves.any((m) => m.uci == book)) {
      uci = book;
    } else {
      final level = brain.levelFor(ply: ply, thinkMs: thinkMs, clockMs: clock);
      try {
        final r = await _engine?.findMove(
          pos,
          level,
          history: game.positions,
          maxTimeMs: level.timeMs,
        );
        if (r != null) {
          uci = r.move.uci;
          _botScore = r.score;
          if (ply >= 16 && brain.shouldResign(r.score, ply: ply)) {
            await Future<void>.delayed(Duration(milliseconds: brain.reactionMs()));
            if (mounted && _active && _g.moves.length == ply) {
              try {
                _update(await _api.botResign(_g.id));
              } catch (_) {
                _botRetry();
              }
            }
            return;
          }
        }
      } catch (_) {}
      uci ??= pos.legalMoves[Random().nextInt(pos.legalMoves.length)].uci;
    }
    final rest = thinkMs - watch.elapsedMilliseconds;
    if (rest > 0) await Future<void>.delayed(Duration(milliseconds: rest));
    if (!mounted || !_active || _g.moves.length != ply) return;
    final after = gameFromUci([..._g.moves, uci]);
    final out = after.outcome;
    try {
      final g = await _api.botMove(
        _g.id,
        uci,
        ply + 1,
        thinkMs: thinkMs,
        endResult: out == null
            ? null
            : (out.winner == null ? '1/2-1/2' : (out.winner == PieceColor.white ? '1-0' : '0-1')),
        endReason: _serverReason(out?.reason),
      );
      _update(g);
    } catch (_) {
      _botRetry();
    }
  }

  /// Bot später erneut versuchen lassen (z. B. kurz keine Verbindung).
  void _botRetry() {
    _botPly = -1;
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _fetch().then((_) => _botAct());
    });
  }

  /// Der Server kennt nur „repetition“ und „fiftyMoves“, nicht die
  /// automatischen Formen (fünffach, 75 Züge).
  static String? _serverReason(GameEndReason? r) => switch (r) {
    null => null,
    GameEndReason.fivefold => GameEndReason.repetition.name,
    GameEndReason.seventyFiveMoves => GameEndReason.fiftyMoves.name,
    _ => r.name,
  };

  /// Vorgemerkten Zug spielen, sobald man am Zug ist (wenn er erlaubt ist).
  void _playPremove() {
    final pm = _premove;
    if (pm == null || !_myTurn) return;
    setState(() {
      _premove = null;
      _preSel = null;
    });
    if (_game.position.isLegal(pm.$1, pm.$2)) {
      _tryMove(pm.$1, pm.$2, premove: true);
    } else {
      _snack(
        context,
        tx('Vorgemerkter Zug geht nicht mehr.', 'Premove is no longer legal.'),
      );
    }
  }

  void _onPremoveTap(int sq) {
    final mine = _iAmWhite ? PieceColor.white : PieceColor.black;
    final piece = _game.position.pieceAt(sq);
    setState(() {
      if (_premove != null) {
        _premove = null;
        _preSel = piece?.color == mine ? sq : null;
      } else if (_preSel == null || sq == _preSel) {
        _preSel = piece?.color == mine && sq != _preSel ? sq : null;
      } else if (piece?.color == mine) {
        _preSel = sq;
      } else {
        _premove = (_preSel!, sq);
        _preSel = null;
      }
    });
  }

  int _left(bool white) {
    final base = white ? _g.whiteMs : _g.blackMs;
    if (!_active || _g.whiteToMove != white) return base;
    // Fernschach: ab dem letzten Zug laut Server rechnen (die Seite kann
    // Stunden später geöffnet werden). Auch vor dem ersten Zug läuft die Frist.
    if (_g.isDaily) {
      final since = _g.lastMoveAt ?? _syncedAt;
      return base -
          DateTime.now().toUtc().difference(since.toUtc()).inMilliseconds;
    }
    if (_g.moves.length < 2) return base;
    return base - DateTime.now().difference(_syncedAt).inMilliseconds;
  }

  String _shownClocks = '';

  void _tick() {
    if (!mounted || !_active) return;
    // Nur neu zeichnen, wenn sich die Anzeige ändert (spart Akku am Handy).
    final shown = '${_clock(_left(true))}|${_clock(_left(false))}|$_hurry';
    if (shown != _shownClocks) setState(() => _shownClocks = shown);
    // Gegner hat keine Zeit mehr (oder fängt nicht an) -> beim Server melden.
    if (_spectator) return;
    final oppToMove = _g.whiteToMove != _iAmWhite;
    if (!oppToMove) {
      // Gegen einen Bot meldet „der Bot“, wenn meine Zeit um ist.
      if (_brain == null || _g.isDaily) return;
      final mineOver = _g.moves.length < 2
          ? DateTime.now().difference(_syncedAt) > const Duration(seconds: 61)
          : _left(_iAmWhite) <= 0;
      final l = _lastClaim;
      if (mineOver &&
          !_sending &&
          (l == null || DateTime.now().difference(l) > const Duration(seconds: 3))) {
        _lastClaim = DateTime.now();
        _api.botClaimTimeout(_g.id).then(_update, onError: (_) {});
      }
      return;
    }
    final overdue = _g.isDaily
        ? _left(!_iAmWhite) <= -1000
        : _g.moves.length < 2
        ? DateTime.now().difference(_syncedAt) > const Duration(seconds: 61)
        : _left(!_iAmWhite) <= 0;
    final last = _lastClaim;
    if (overdue &&
        (last == null ||
            DateTime.now().difference(last) > const Duration(seconds: 3))) {
      _lastClaim = DateTime.now();
      _api.claimTimeout(_g.id).then(_update, onError: (_) {});
    }
  }

  void _onSquareTap(int sq) {
    if (_pending != null) return;
    if (!_myTurn) {
      if (_canPremove) _onPremoveTap(sq);
      return;
    }
    final pos = _game.position;
    if (_selected != null && pos.isLegal(_selected!, sq)) {
      _tryMove(_selected!, sq);
      return;
    }
    final piece = pos.pieceAt(sq);
    setState(() {
      _selected =
          piece != null && piece.color == pos.sideToMove && _selected != sq
          ? sq
          : null;
    });
  }

  Future<void> _tryMove(int from, int to, {bool premove = false}) async {
    if (!_myTurn || _pending != null) return;
    final pos = _game.position;
    if (!pos.isLegal(from, to)) return setState(() => _selected = null);
    PieceType? promotion;
    if (pos.isPromotion(from, to)) {
      promotion = premove || SettingsService.instance.value.autoQueen
          ? PieceType.queen
          : await _askPromotion(pos.sideToMove);
      if (!mounted) return;
      if (promotion == null || !_myTurn) return setState(() => _selected = null);
    }
    final played = _game.play(from, to, promotion: promotion);
    if (played == null) return;
    final outcome = _game.outcome;
    String? result;
    if (outcome != null) {
      result = outcome.winner == null
          ? '1/2-1/2'
          : (outcome.winner == PieceColor.white ? '1-0' : '0-1');
    }
    final pending = (
      uci: played.move.uci,
      ply: _g.moves.length + 1,
      result: result,
      reason: _serverReason(outcome?.reason),
      san: san(played.notation),
    );
    if (!premove && _needsConfirm) {
      setState(() {
        _selected = null;
        _pending = pending;
      });
      return;
    }
    await _send(pending);
  }

  /// Bestätigter Zug: senden.
  Future<void> _confirmPending() async {
    final p = _pending;
    if (p == null) return;
    setState(() => _pending = null);
    await _send(p);
  }

  /// Zug zurücknehmen, bevor er gesendet wurde.
  void _cancelPending() => setState(() {
    _pending = null;
    _game = gameFromUci(_g.moves);
  });

  Future<void> _send(
    ({String uci, int ply, String? result, String? reason, String san}) p,
  ) async {
    setState(() {
      _selected = null;
      _sending = true;
    });
    try {
      final g = await _api.playMove(
        _g.id,
        p.uci,
        p.ply,
        endResult: p.result,
        endReason: p.reason,
      );
      _sending = false;
      final at = g.lastMoveAt;
      if (at != null && g.moves.length == p.ply) {
        _skew = DateTime.now().difference(at.toLocal());
      }
      _update(g);
      // Kam die Antwort des Gegners schon während des Sendens?
      if (mounted) {
        _playPremove();
        _botAct();
      }
    } catch (e) {
      _sending = false;
      if (!mounted) return;
      _snack(context, e.toString());
      // Zug zurücknehmen, sonst hängt das Brett (z. B. kein Internet).
      setState(() => _game = gameFromUci(_g.moves));
      try {
        final g = await _api.game(_g.id);
        if (mounted) {
          setState(() {
            _g = g;
            _game = gameFromUci(g.moves);
            _syncedAt = _moveTime(g);
          });
          _maybeAnnounce();
          _botAct();
        }
      } catch (_) {}
    }
  }

  Future<PieceType?> _askPromotion(PieceColor color) => showDialog<PieceType>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(tx('Bauernumwandlung', 'Pawn promotion')),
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
                child: InkWell(
                  key: Key('online_promote_${t.name}'),
                  onTap: () => Navigator.of(context).pop(t),
                  child: Container(
                    color: AppColors.lightSquare,
                    width: 56,
                    height: 56,
                    child: PieceView(Piece(t, color), size: 56),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Future<void> _resign() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tx('Wirklich aufgeben?', 'Really resign?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tx('Nein', 'No')),
          ),
          TextButton(
            key: const Key('online_resign_yes'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tx('Ja, aufgeben', 'Yes, resign')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      _update(await _api.resign(_g.id));
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  Future<void> _offerDraw() async {
    try {
      _update(await _api.offerDraw(_g.id));
      if (mounted) {
        _snack(context, tx('Remis angeboten.', 'Draw offered.'));
      }
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  Future<void> _answerDraw(bool accept) async {
    try {
      _update(await _api.answerDraw(_g.id, accept: accept));
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  String? get _opponentId => _g.opponentOf(_me);
  String get _opponentName =>
      _players[_opponentId]?.name ?? tx('Gegner', 'Opponent');

  bool _rematchBusy = false;

  /// Revanche: neue Herausforderung an denselben Gegner, Farben getauscht.
  Future<void> _rematch() async {
    final opp = _opponentId;
    if (opp == null || _rematchBusy) return;
    _rematchBusy = true;
    try {
      final g = await _api.createGame(
        color: _iAmWhite ? 'black' : 'white',
        initialMs: _g.initialMs,
        incrementMs: _g.incrementMs,
        invitedId: opp,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              OnlineLobbyPage(waitingFor: g, waitingName: _opponentName),
        ),
      );
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    } finally {
      _rematchBusy = false;
    }
  }

  /// Beendete Online-Partie in den eigenen Verlauf (für Analyse und Statistik).
  Future<void> _saveToHistory() async {
    try {
      await saveOnlineGame(_g, myId: _me, opponentName: _opponentName,
          playMs: _g.isDaily ? null : _playWatch.elapsedMilliseconds);
      await syncOnlineRatings();
    } catch (_) {}
  }

  /// Ergebnis-Karte nach Partieende: Symbol, Ergebnis, Wertungsänderung.
  Widget _endCard(String status) {
    final won =
        (_g.result == '1-0' && _iAmWhite) || (_g.result == '0-1' && !_iAmWhite);
    final draw = _g.result == '1/2-1/2';
    final change = _g.ratingChangeFor(_me);
    const green = Color(0xFF6FBF73);
    const red = Color(0xFFE07A6A);
    return LuxuryCard(
      key: const Key('online_end_card'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        children: [
          MedalIcon(
            won
                ? Icons.emoji_events
                : draw
                ? Icons.handshake_outlined
                : Icons.flag_outlined,
            highlight: won,
            size: 52,
          ),
          const SizedBox(height: 10),
          Text(
            status,
            key: const Key('online_status'),
            textAlign: TextAlign.center,
            style: AppText.display(18, color: AppColors.gold),
          ),
          if (change != null) ...[
            const SizedBox(height: 10),
            Container(
              key: const Key('online_rating_change'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: (change >= 0 ? green : red).withValues(alpha: 0.14),
                border: Border.all(
                  color: (change >= 0 ? green : red).withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                tx(
                  '${_g.category.label}-Elo ${_g.ratingAfterFor(_me) ?? ''} '
                      '(${change >= 0 ? '▲' : '▼'} ${change.abs()})',
                  '${_g.category.label} Elo ${_g.ratingAfterFor(_me) ?? ''} '
                      '(${change >= 0 ? '▲' : '▼'} ${change.abs()})',
                ),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _resultText() {
    if (_g.status == OnlineGameStatus.aborted) {
      return tx('Partie abgebrochen', 'Game aborted');
    }
    final won =
        (_g.result == '1-0' && _iAmWhite) || (_g.result == '0-1' && !_iAmWhite);
    final draw = _g.result == '1/2-1/2';
    final reason = switch (_g.reason) {
      'resign' => tx('Aufgabe', 'resignation'),
      'agreement' => tx('Einigung', 'agreement'),
      'timeout' => tx('Zeit abgelaufen', 'time out'),
      'checkmate' => tx('Schachmatt', 'checkmate'),
      'stalemate' => tx('Patt', 'stalemate'),
      'repetition' => tx('Stellungswiederholung', 'repetition'),
      'fiftyMoves' => tx('50-Züge-Regel', '50-move rule'),
      'insufficientMaterial' => tx(
        'ungenügendes Material',
        'insufficient material',
      ),
      final r => GameEndReason.values
              .where((e) => e.name == r)
              .firstOrNull
              ?.label ??
          r ??
          '',
    };
    if (_spectator) {
      final who = draw
          ? tx('Remis', 'Draw')
          : (_g.result == '1-0'
                ? tx('Weiß gewinnt', 'White wins')
                : tx('Schwarz gewinnt', 'Black wins'));
      return '${_g.result ?? ''} · $who · $reason';
    }
    final head = draw
        ? tx('Remis', 'Draw')
        : (won ? tx('Gewonnen!', 'You won!') : tx('Verloren', 'You lost'));
    return '$head · $reason';
  }

  Future<void> _maybeAnnounce() async {
    if (_announced || _active || !mounted) return;
    if (_g.status != OnlineGameStatus.finished &&
        _g.status != OnlineGameStatus.aborted)
      return;
    _announced = true;
    if (_spectator) return;
    // Erst letzten Zug und kippenden König zeigen, dann das Ergebnis.
    final last = _game.lastMove?.move;
    final showLast = _sawLive && last != null && GameShow.enabled(context)
        ? Future<void>.delayed(ChessBoard.travelTime(context, last,
                piece: _game.position.pieceAt(last.to)?.type) +
            const Duration(milliseconds: 1000))
        : null;
    await _saveToHistory();
    await OnlineService.instance.refreshMe();
    PlayerRatings.instance.forget([?_g.whiteId, ?_g.blackId]);
    // Die Partie-Meldung kann vor der Wertung ankommen: einmal nachladen.
    if (_g.status == OnlineGameStatus.finished && _g.ratingAfterFor(_me) == null) {
      try {
        final fresh = await _api.game(_g.id);
        if (mounted) setState(() => _g = fresh);
      } catch (_) {}
    }
    await showLast;
    if (!mounted) return;
    final after = _g.ratingAfterFor(_me);
    final diff = _g.ratingChangeFor(_me) ?? 0;
    final cat = _g.category.label;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('online_result'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        scrollable: true,
        icon: _resultIcon(),
        title: Text(
          _resultText(),
          textAlign: TextAlign.center,
          style: AppText.display(22),
        ),
        actionsAlignment: MainAxisAlignment.center,
        content: Text(
          textAlign: TextAlign.center,
          after == null
              ? tx(
                  'Diese Partie zählt nicht für die Elo.',
                  'This game does not count towards your Elo.',
                )
              : tx('$cat-Elo $after', '$cat Elo $after') +
                    (diff == 0 ? '' : ' (${signed(diff)})'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _playerBar(bool white) {
    final id = white ? _g.whiteId : _g.blackId;
    final p = id == null ? null : _players[id];
    final toMove = _active && _g.whiteToMove == white;
    final left = _left(white);
    return LuxuryCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            height: 36,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (p != null)
                  OnlineAvatar(profile: p, size: 34)
                else
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: AppColors.surfaceHigh,
                  ),
                PositionedDirectional(
                  end: -2,
                  bottom: -2,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: white
                          ? const Color(0xFFFBF7EE)
                          : const Color(0xFF1B1A1F),
                      border: Border.all(color: AppColors.gold, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${p?.name ?? '…'}${id == _me ? tx(' · du', ' · you') : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (p != null)
                  PlayerRatingText(
                    key: Key(white ? 'online_elo_white' : 'online_elo_black'),
                    playerId: p.id,
                    only: _g.category,
                    before: p.country == null ? '' : '${countryFlag(p.country!)} ',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
              ],
            ),
          ),
          ?_bubble(id),
          Container(
            key: Key(white ? 'online_clock_white' : 'online_clock_black'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: toMove ? AppColors.gold : AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _clock(left),
              style: AppText.display(
                18,
                weight: 700,
                color: toMove
                    ? AppColors.onGold
                    : (left < (_g.isDaily ? 3600000 : 20000)
                          ? const Color(0xFFE07A6A)
                          : AppColors.text),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final flipped = !_spectator && !_iAmWhite;
    final last = _game.lastMove?.move;
    final status = _active && _spectator
        ? (_g.whiteToMove
              ? tx('Weiß ist am Zug', 'White to move')
              : tx('Schwarz ist am Zug', 'Black to move'))
        : _active
        ? (_g.moves.length < 2 && _g.whiteToMove != _iAmWhite
              ? tx(
                  'Warte auf den ersten Zug des Gegners …',
                  'Waiting for the opponent’s first move …',
                )
              : (_myTurn || (_sending)
                    ? tx('Du bist am Zug', 'Your move')
                    : tx('Gegner denkt nach …', 'Opponent is thinking …')))
        : _resultText();
    return RoyalScaffold(
      decor: false,
      maxWidth: kWideContentWidth,
      appBar: AppBar(
        title: Text(
          _spectator
              ? tx('Zuschauen ${_g.timeLabel}', 'Watching ${_g.timeLabel}')
              : _g.isDaily
              ? tx(
                  'Fernpartie · ${_g.timeLabel}',
                  'Daily game · ${_g.timeLabel}',
                )
              : tx(
                  'Online-Partie ${_g.timeLabel}',
                  'Online game ${_g.timeLabel}',
                ),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 900;
          final size = wide
              ? (c.maxHeight - 156).clamp(320.0, 600.0).toDouble()
              : narrowBoardSize(c, reserve: 170);
          final board = Center(
            child: SizedBox(
              width: size,
              child: Stack(children: [ChessBoard(
                key: const Key('online_board'),
                position: _game.position,
                selected: _myTurn ? _selected : _preSel,
                lastMove: last,
                flipped: flipped,
                interactive: _pending == null && (_myTurn || _canPremove),
                moveCount: _game.moves.length,
                hurry: _hurry || _premove != null,
                fallenKing: _fallenKing,
                premove: [
                  if (_premove case final p?) ...[p.$1, p.$2],
                ],
                onSquareTap: _onSquareTap,
                onDragStart: (sq) {
                  if (_myTurn && _pending == null)
                    setState(() => _selected = sq);
                },
                onDrop: (from, to) => _tryMove(from, to),
              ),
                if (_intro)
                  Positioned.fill(
                    child: GameIntro(
                      key: const Key('online_intro'),
                      top: _introName(flipped),
                      bottom: _introName(!flipped),
                      topColor: flipped ? PieceColor.white : PieceColor.black,
                      onDone: () {
                        if (_intro) setState(() => _intro = false);
                      },
                    ),
                  ),
              ]),
            ),
          );
          final moveStrip = MoveStrip(
            key: const Key('online_moves'),
            moves: _game.moves,
            emptyText: tx('Noch keine Züge', 'No moves yet'),
          );
          final controls = <Widget>[
            if (_pending case final p?) ...[
              const SizedBox(height: 10),
              LuxuryCard(
                key: const Key('online_pending'),
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tx('Zug ${p.san} senden?', 'Send move ${p.san}?'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      key: const Key('online_cancel_move'),
                      onPressed: _cancelPending,
                      child: Text(tx('Zurück', 'Undo')),
                    ),
                    const SizedBox(width: 4),
                    FilledButton(
                      key: const Key('online_confirm_move'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.onGold,
                      ),
                      onPressed: _confirmPending,
                      child: Text(tx('Senden', 'Send')),
                    ),
                  ],
                ),
              ),
            ],
            if (_premove != null && _pending == null) ...[
              const SizedBox(height: 6),
              Text(
                tx(
                  'Zug vorgemerkt – antippen zum Löschen',
                  'Premove set – tap to clear',
                ),
                key: const Key('online_premove_hint'),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
            ],
            const SizedBox(height: 12),
            if (_g.status == OnlineGameStatus.finished && !_spectator)
              _endCard(status)
            else
              Text(
                status,
                key: const Key('online_status'),
                textAlign: TextAlign.center,
                style: AppText.display(
                  18,
                  color: _active ? AppColors.text : AppColors.gold,
                ),
              ),
            if (_g.isDaily && _active && !_spectator)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  tx(
                    'Fernpartie: Jeder Zug hat ${_g.timeLabel.replaceAll('/Zug', '')} Zeit. '
                        'Du kannst die Seite schließen – deine Partien findest du unter „Online spielen“.',
                    'Daily game: every move has ${_g.timeLabel.replaceAll('/move', '')}. '
                        'You can close this page – find your games under “Play online”.',
                  ),
                  key: const Key('online_daily_hint'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                ),
              ),
            const SizedBox(height: 12),
            if (!_spectator &&
                _active &&
                _g.drawOffer != null &&
                _g.drawOffer != _me)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LuxuryCard(
                  key: const Key('online_draw_offer'),
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: Column(
                    children: [
                      Text(
                        tx(
                          '$_opponentName bietet Remis an.',
                          '$_opponentName offers a draw.',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        children: [
                          TextButton(
                            key: const Key('online_draw_accept'),
                            onPressed: () => _answerDraw(true),
                            child: Text(tx('Annehmen', 'Accept')),
                          ),
                          TextButton(
                            key: const Key('online_draw_decline'),
                            onPressed: () => _answerDraw(false),
                            child: Text(tx('Ablehnen', 'Decline')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            if (_spectator)
              Center(
                child: TextButton.icon(
                  key: const Key('online_back'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(tx('Zurück', 'Back')),
                ),
              )
            else if (_active)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const Key('online_draw'),
                    onPressed: _g.drawOffer == null && _g.moves.length >= 2
                        ? _offerDraw
                        : null,
                    icon: const Icon(Icons.handshake_outlined),
                    label: Text(
                      _g.drawOffer == _me
                          ? tx('Remis angeboten', 'Draw offered')
                          : tx('Remis anbieten', 'Offer draw'),
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const Key('online_resign'),
                    onPressed: _resign,
                    icon: const Icon(Icons.flag_outlined),
                    label: Text(tx('Aufgeben', 'Resign')),
                  ),
                  if (_friend != null) _chatButton(),
                  IconButton(
                    key: const Key('online_emote'),
                    tooltip: tx('Kurznachricht', 'Quick message'),
                    onPressed: _openEmotes,
                    icon: Icon(
                      Icons.emoji_emotions_outlined,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              )
            else ...[
              if (_g.status == OnlineGameStatus.finished &&
                  _opponentId != null &&
                  _g.arenaId == null)
                GoldButton(
                  key: const Key('online_rematch'),
                  label: tx('Revanche', 'Rematch'),
                  icon: Icons.replay,
                  onPressed: _rematch,
                ),
              if (_friend != null) ...[
                const SizedBox(height: 8),
                Center(child: _chatButton()),
              ],
              if (_canEmote)
                Center(
                  child: TextButton.icon(
                    key: const Key('online_emote'),
                    onPressed: _openEmotes,
                    icon: const Icon(Icons.emoji_emotions_outlined),
                    label: Text(tx('Kurznachricht', 'Quick message')),
                  ),
                ),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  key: const Key('online_back'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(
                    _g.arenaId != null
                        ? tx('Zurück zur Arena', 'Back to the arena')
                        : tx('Zurück zur Lobby', 'Back to the lobby'),
                  ),
                ),
              ),
            ],
          ];
          if (!wide) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
              children: [
                _playerBar(flipped),
                const SizedBox(height: 8),
                board,
                const SizedBox(height: 8),
                _playerBar(!flipped),
                const SizedBox(height: 10),
                Center(
                  child: SizedBox(width: size, child: moveStrip),
                ),
                ...controls,
              ],
            );
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: size,
                  // Scrollbar: Handy quer oder große Schrift.
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _playerBar(flipped),
                        const SizedBox(height: 8),
                        board,
                        const SizedBox(height: 8),
                        _playerBar(!flipped),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: ListView(
                    children: [
                      MoveTable(
                        key: const Key('online_move_table'),
                        moves: _game.moves,
                        height: (size * 0.5).clamp(160.0, 320.0).toDouble(),
                      ),
                      ...controls,
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
