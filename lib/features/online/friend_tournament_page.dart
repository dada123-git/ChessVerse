import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/widgets/royal_alert.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'online_api.dart';
import 'online_game_page.dart';
import 'online_profile_widgets.dart';
import 'online_service.dart';

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

String tournamentStatusLabel(TournamentStatus s) => switch (s) {
  TournamentStatus.open => tx('Anmeldung offen', 'Open for entries'),
  TournamentStatus.running => tx('Läuft', 'Running'),
  TournamentStatus.finished => tx('Beendet', 'Finished'),
  TournamentStatus.cancelled => tx('Abgesagt', 'Cancelled'),
};

// ---------------------------------------------------------------- Liste

/// Turniere unter Freunden: eigene, mitgespielte und offene von Freunden.
class FriendTournamentsPage extends StatefulWidget {
  const FriendTournamentsPage({super.key});

  @override
  State<FriendTournamentsPage> createState() => _FriendTournamentsPageState();
}

class _FriendTournamentsPageState extends State<FriendTournamentsPage> {
  late Future<List<OnlineTournament>> _future = OnlineService.instance.api.friendTournaments();

  void _reload() {
    final f = OnlineService.instance.api.friendTournaments();
    setState(() {
      _future = f;
    });
  }

  Future<void> _open(OnlineTournament t) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FriendTournamentPage(tournament: t)),
    );
    if (mounted) _reload();
  }

  Future<void> _create() async {
    final t = await Navigator.of(context).push<OnlineTournament>(
      MaterialPageRoute(builder: (_) => const CreateFriendTournamentPage()),
    );
    if (!mounted) return;
    _reload();
    if (t != null) await _open(t);
  }

  @override
  Widget build(BuildContext context) {
    final me = OnlineService.instance.api.userId;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Turniere unter Freunden', 'Tournaments with friends'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: RefreshIndicator(
        color: AppColors.gold,
        onRefresh: () async => _reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            PageHeader(
              overline: tx('Online', 'Online'),
              title: tx('Jeder gegen jeden', 'Round robin'),
              subtitle: tx(
                'Lege ein Turnier an, deine Freunde treten bei. Jede Paarung spielt ihr, '
                    'wann ihr beide Zeit habt. Sieg 2 Punkte, Remis 1.',
                'Create a tournament and your friends join. Play each pairing whenever '
                    'you both have time. Win 2 points, draw 1.',
              ),
            ),
            const SizedBox(height: 14),
            GoldButton(
              key: const Key('ft_create'),
              label: tx('Turnier anlegen', 'Create tournament'),
              icon: Icons.add,
              onPressed: _create,
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<OnlineTournament>>(
              future: _future,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Text(snap.error.toString(), style: TextStyle(color: AppColors.textMuted));
                }
                if (!snap.hasData || snap.connectionState != ConnectionState.done) {
                  return Padding(
                    padding: const EdgeInsets.all(30),
                    child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
                  );
                }
                final list = snap.data!;
                if (list.isEmpty) {
                  return Text(
                    tx('Noch keine Turniere. Lege eins an oder warte, bis ein Freund eins anlegt.',
                        'No tournaments yet. Create one or wait for a friend to create one.'),
                    key: const Key('ft_empty'),
                    style: TextStyle(color: AppColors.textMuted),
                  );
                }
                return Column(
                  children: [
                    for (final t in list) ...[
                      LuxuryCard(
                        key: Key('ft_${t.id}'),
                        onTap: () => _open(t),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Icon(
                              t.status == TournamentStatus.running
                                  ? Icons.play_circle_outline
                                  : (t.status == TournamentStatus.open
                                        ? Icons.how_to_reg_outlined
                                        : Icons.emoji_events_outlined),
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text(
                                    '${t.timeLabel} · ${tournamentStatusLabel(t.status)}'
                                    '${t.createdBy == me ? tx(' · von dir', ' · yours') : ''}',
                                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.gold),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Anlegen

class CreateFriendTournamentPage extends StatefulWidget {
  const CreateFriendTournamentPage({super.key});

  @override
  State<CreateFriendTournamentPage> createState() => _CreateFriendTournamentPageState();
}

class _CreateFriendTournamentPageState extends State<CreateFriendTournamentPage> {
  final _name = TextEditingController();
  var _tc = 2;
  var _max = 6;
  var _busy = false;
  String? _error;

  static const _tcs = [(3, 0), (3, 2), (5, 3), (10, 0), (15, 10), (30, 0)];

  @override
  void initState() {
    super.initState();
    final me = OnlineService.instance.me?.name ?? '';
    _name.text = me.isEmpty ? tx('Freundesturnier', 'Friends tournament') : tx('Turnier von $me', '$me’s tournament');
    if (_name.text.length > 40) _name.text = _name.text.substring(0, 40);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final (m, s) = _tcs[_tc];
      final t = await OnlineService.instance.api.createTournament(
        name: _name.text,
        initialMs: m * 60000,
        incrementMs: s * 1000,
        maxPlayers: _max,
      );
      if (mounted) Navigator.of(context).pop(t);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Turnier anlegen', 'Create tournament'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          TextField(
            key: const Key('ft_name'),
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(labelText: tx('Name', 'Name'), border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          SectionHeader(tx('Bedenkzeit', 'Time control')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, (m, s)) in _tcs.indexed)
                ChoiceChip(
                  key: Key('ft_tc_$i'),
                  label: Text('$m+$s'),
                  selected: i == _tc,
                  onSelected: (_) => setState(() => _tc = i),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SectionHeader(tx('Plätze', 'Places')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var n = OnlineTournament.minPlayers; n <= OnlineTournament.maxPlayersLimit; n++)
                ChoiceChip(
                  key: Key('ft_max_$n'),
                  label: Text('$n'),
                  selected: n == _max,
                  onSelected: (_) => setState(() => _max = n),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tx('Bei $_max Spielern gibt es ${_max * (_max - 1) ~/ 2} Partien, jeder spielt ${_max - 1}.',
                'With $_max players there are ${_max * (_max - 1) ~/ 2} games, everyone plays ${_max - 1}.'),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, key: const Key('ft_error'), style: const TextStyle(color: Color(0xFFE07A6A))),
          ],
          const SizedBox(height: 18),
          GoldButton(
            key: const Key('ft_save'),
            label: _busy ? tx('Lege an …', 'Creating …') : tx('Turnier anlegen', 'Create tournament'),
            icon: Icons.emoji_events,
            onPressed: _busy ? () {} : _save,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Turnier

class FriendTournamentPage extends StatefulWidget {
  const FriendTournamentPage({super.key, required this.tournament, this.pollInterval});
  final OnlineTournament tournament;
  final Duration? pollInterval;

  @override
  State<FriendTournamentPage> createState() => _FriendTournamentPageState();
}

class _FriendTournamentPageState extends State<FriendTournamentPage> {
  late OnlineTournament _t = widget.tournament;
  List<TournamentStanding>? _table;
  List<TournamentPairing> _pairings = const [];
  Map<String, OnlineGame> _games = const {};
  Timer? _poll;
  bool _busy = false;
  bool _inGame = false;

  OnlineApi get _api => OnlineService.instance.api;
  String? get _me => _api.userId;
  bool get _owner => _t.createdBy == _me;
  bool get _joined => _table?.any((s) => s.player.id == _me) ?? false;

  @override
  void initState() {
    super.initState();
    _load();
    _poll = Timer.periodic(widget.pollInterval ?? const Duration(seconds: 4), (_) {
      if (!_inGame) _load();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final t = await _api.tournament(_t.id);
      final table = await _api.tournamentStandings(_t.id);
      final pairings = await _api.tournamentPairings(_t.id);
      final games = <String, OnlineGame>{};
      for (final p in pairings) {
        if (p.gameId != null && p.result == null && p.involves(_me)) {
          final g = await _api.game(p.gameId!);
          games[g.id] = g;
        }
      }
      if (!mounted) return;
      setState(() {
        if (t != null) _t = t;
        _table = table;
        _pairings = pairings;
        _games = games;
      });
    } catch (_) {}
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
    if (mounted) setState(() => _busy = false);
    await _load();
  }

  Future<void> _play(TournamentPairing p) async {
    if (_busy) return;
    setState(() => _busy = true);
    OnlineGame? g;
    try {
      g = await _api.tournamentPlay(p.id);
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (g == null) return;
    if (g.status == OnlineGameStatus.waiting) {
      _snack(context, tx('Einladung geschickt. Die Partie beginnt, wenn dein Gegner annimmt.',
          'Invitation sent. The game starts when your opponent accepts.'));
      await _load();
      return;
    }
    _inGame = true;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OnlineGamePage(initial: g!)));
    _inGame = false;
    await _load();
  }

  Future<void> _forfeit(TournamentPairing p) async {
    final names = _names;
    final winner = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(tx('Kampflos werten', 'Decide without playing')),
        children: [
          for (final (id, label) in [
            (p.whiteId, tx('${names[p.whiteId]} gewinnt', '${names[p.whiteId]} wins')),
            (p.blackId, tx('${names[p.blackId]} gewinnt', '${names[p.blackId]} wins')),
            ('draw', tx('Remis', 'Draw')),
          ])
            SimpleDialogOption(
              key: Key('ft_forfeit_${id == 'draw' ? 'draw' : (id == p.whiteId ? 'white' : 'black')}'),
              onPressed: () => Navigator.of(context).pop(id),
              child: Text(label),
            ),
        ],
      ),
    );
    if (winner == null) return;
    await _run(() => _api.tournamentForfeit(p.id, winnerId: winner == 'draw' ? null : winner));
  }

  Map<String, String> get _names => {for (final s in _table ?? const <TournamentStanding>[]) s.player.id: s.player.name};

  String _resultFor(TournamentPairing p) {
    final r = p.result;
    if (r == null) return '';
    final txt = r == '1/2-1/2' ? '½–½' : (r == '1-0' ? '1–0' : '0–1');
    return p.forfeit ? '$txt ${tx('(kampflos)', '(forfeit)')}' : txt;
  }

  @override
  Widget build(BuildContext context) {
    final table = _table;
    final names = _names;
    final mine = [for (final p in _pairings) if (p.involves(_me) && !p.done) p];
    final total = _pairings.length;
    final done = _pairings.where((p) => p.done).length;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(_t.name, style: AppText.display(20), maxLines: 1, overflow: TextOverflow.ellipsis),
        centerTitle: true,
      ),
      child: table == null
          ? Center(child: CircularProgressIndicator(color: AppColors.gold))
          : RefreshIndicator(
              color: AppColors.gold,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  LuxuryCard(
                    key: const Key('ft_head'),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            MedalIcon(
                              _t.status == TournamentStatus.finished
                                  ? Icons.emoji_events
                                  : Icons.emoji_events_outlined,
                              highlight: _t.status == TournamentStatus.finished,
                              size: 44,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(tournamentStatusLabel(_t.status),
                                  key: const Key('ft_status'),
                                  style: AppText.display(20, color: AppColors.gold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _t.status == TournamentStatus.open
                              ? tx('${table.length} von ${_t.maxPlayers} Plätzen · ${_t.timeLabel}',
                                  '${table.length} of ${_t.maxPlayers} places · ${_t.timeLabel}')
                              : tx('$done von $total Partien gespielt · ${_t.timeLabel}',
                                  '$done of $total games played · ${_t.timeLabel}'),
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                        if (_t.status == TournamentStatus.running && total > 0) ...[
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: done / total,
                            color: AppColors.gold,
                            backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                          ),
                        ],
                        if (_t.status == TournamentStatus.finished && table.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            tx('🏆 Sieger: ${table.first.player.name}', '🏆 Winner: ${table.first.player.name}'),
                            key: const Key('ft_winner'),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (_t.status == TournamentStatus.open && !_joined)
                              FilledButton.icon(
                                key: const Key('ft_join'),
                                style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.gold, foregroundColor: AppColors.onGold),
                                onPressed: () => _run(() => _api.joinTournament(_t.id)),
                                icon: const Icon(Icons.how_to_reg),
                                label: Text(tx('Mitspielen', 'Join')),
                              ),
                            if (_t.status == TournamentStatus.open && _joined && !_owner)
                              OutlinedButton(
                                key: const Key('ft_leave'),
                                onPressed: () => _run(() => _api.leaveTournament(_t.id)),
                                child: Text(tx('Abmelden', 'Leave')),
                              ),
                            if (_t.status == TournamentStatus.open && _owner)
                              FilledButton.icon(
                                key: const Key('ft_start'),
                                style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.gold, foregroundColor: AppColors.onGold),
                                onPressed: table.length < OnlineTournament.minPlayers
                                    ? null
                                    : () => _run(() => _api.startTournament(_t.id)),
                                icon: const Icon(Icons.play_arrow),
                                label: Text(tx('Starten', 'Start')),
                              ),
                            if (_owner &&
                                (_t.status == TournamentStatus.open || _t.status == TournamentStatus.running))
                              TextButton(
                                key: const Key('ft_cancel'),
                                onPressed: () async {
                                  final ok = await confirmRoyal(
                                    context,
                                    icon: Icons.event_busy,
                                    title: tx('Turnier absagen?', 'Cancel tournament?'),
                                    content: tx(
                                      'Das Turnier „${_t.name}“ wird für alle beendet. Das lässt sich nicht rückgängig machen.',
                                      'The tournament “${_t.name}” ends for everyone. This cannot be undone.',
                                    ),
                                    yesLabel: tx('Absagen', 'Cancel it'),
                                    noLabel: tx('Zurück', 'Back'),
                                    yesKey: const Key('ft_cancel_ok'),
                                  );
                                  if (ok) await _run(() => _api.cancelTournament(_t.id));
                                },
                                child: Text(tx('Absagen', 'Cancel')),
                              ),
                          ],
                        ),
                        if (_t.status == TournamentStatus.open && _owner && table.length < OnlineTournament.minPlayers)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              tx('Starten geht ab 3 Spielern. Deine Freunde finden das Turnier im Online-Bereich unter „Turniere unter Freunden“.',
                                  'You can start with 3 players. Your friends find the tournament under “Tournaments with friends”.'),
                              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_t.status == TournamentStatus.running && mine.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    SectionHeader(tx('Deine Partien', 'Your games')),
                    const SizedBox(height: 8),
                    for (final p in mine) ...[_myPairing(p, names), const SizedBox(height: 8)],
                  ],
                  const SizedBox(height: 18),
                  SectionHeader(tx('Tabelle', 'Standings')),
                  const SizedBox(height: 8),
                  for (final (i, s) in table.indexed) ...[
                    LuxuryCard(
                      key: Key('ft_row_${s.player.name}'),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      background: s.player.id == _me
                          ? LinearGradient(colors: [AppColors.cardWarm, AppColors.surfaceHigh])
                          : null,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: Text('${i + 1}.', style: AppText.display(16, weight: 700, color: AppColors.gold)),
                          ),
                          OnlineAvatar(profile: s.player, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(s.player.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${s.score}', key: Key('ft_score_${s.player.name}'),
                                  style: AppText.display(18, weight: 700, color: AppColors.gold)),
                              Text(tx('${s.games} P · ${s.wins} S', '${s.games} G · ${s.wins} W'),
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (_pairings.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    SectionHeader(tx('Alle Paarungen', 'All pairings')),
                    const SizedBox(height: 8),
                    for (final p in _pairings)
                      SizedBox(
                        key: Key('ft_pair_${p.id}'),
                        height: 36,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text('R${p.round}', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            ),
                            Expanded(
                              child: Text('${names[p.whiteId] ?? '?'} – ${names[p.blackId] ?? '?'}',
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            Text(
                              p.done ? _resultFor(p) : (p.gameId != null ? tx('läuft', 'on') : '–'),
                              style: TextStyle(
                                color: p.done ? AppColors.gold : AppColors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (_owner && _t.status == TournamentStatus.running && !p.done)
                              IconButton(
                                key: Key('ft_forfeit_${p.id}'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                tooltip: tx('Kampflos werten', 'Decide without playing'),
                                icon: Icon(Icons.gavel, size: 18, color: AppColors.textMuted),
                                onPressed: () => _forfeit(p),
                              ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _myPairing(TournamentPairing p, Map<String, String> names) {
    final white = p.whiteId == _me;
    final opp = names[white ? p.blackId : p.whiteId] ?? '?';
    final g = p.gameId == null ? null : _games[p.gameId];
    final (label, hint) = g == null
        ? (tx('Spielen', 'Play'), tx('Noch nicht begonnen', 'Not started yet'))
        : g.status == OnlineGameStatus.active
        ? (tx('Weiter', 'Continue'), tx('Partie läuft', 'Game in progress'))
        : g.createdBy == _me
        ? (tx('Öffnen', 'Open'), tx('Warte auf $opp', 'Waiting for $opp'))
        : (tx('Annehmen', 'Accept'), tx('$opp wartet auf dich', '$opp is waiting for you'));
    return LuxuryCard(
      key: Key('ft_my_${p.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: white ? const Color(0xFFFBF7EE) : const Color(0xFF1B1A1F),
              border: Border.all(color: AppColors.gold, width: 1.2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx('Runde ${p.round} gegen $opp', 'Round ${p.round} vs $opp'),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(hint, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          FilledButton(
            key: Key('ft_play_${p.id}'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.onGold),
            onPressed: _busy ? null : () => _play(p),
            child: Text(label),
          ),
        ],
      ),
    );
  }
}
