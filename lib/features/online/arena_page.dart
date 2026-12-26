import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/time_chips.dart';
import '../rating/rating_book.dart';
import 'online_api.dart';
import 'online_game_page.dart';
import 'online_service.dart';
import 'player_ratings.dart';

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

String _span(Duration d) {
  if (d.isNegative) return '0:00';
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

String _clockTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Kurzer Status einer Arena („läuft noch 12:30“, „beginnt in 1:20“ …).
String arenaPhase(OnlineArena a, DateTime now) {
  if (a.isDuel && a.duelStatus == 'declined') {
    return tx('Herausforderung abgelehnt', 'Challenge declined');
  }
  if (a.isDuel && !a.accepted) {
    return a.pending(now)
        ? tx('Wartet auf Annahme', 'Waiting for acceptance')
        : tx('Herausforderung abgelaufen', 'Challenge expired');
  }
  if (a.upcoming(now)) {
    return tx(
      'Beginnt in ${_span(a.startsAt.difference(now))}',
      'Starts in ${_span(a.startsAt.difference(now))}',
    );
  }
  if (a.running(now)) {
    return tx(
      'Läuft noch ${_span(a.endsAt.difference(now))}',
      '${_span(a.endsAt.difference(now))} left',
    );
  }
  return tx('Beendet um ${_clockTime(a.endsAt)}', 'Ended at ${_clockTime(a.endsAt)}');
}

// ---------------------------------------------------------------- Liste

/// Alle Arenen: laufende, kommende und gerade beendete.
class ArenaListPage extends StatefulWidget {
  const ArenaListPage({super.key});

  @override
  State<ArenaListPage> createState() => _ArenaListPageState();
}

class _ArenaListPageState extends State<ArenaListPage> {
  List<OnlineArena>? _list;
  Object? _error;
  Timer? _tick;

  OnlineApi get _api => OnlineService.instance.api;

  @override
  void initState() {
    super.initState();
    _load();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {});
      if (t.tick % 15 == 0) _load();
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final l = await _api.arenas();
      if (mounted) {
        setState(() {
          _list = l;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _open(OnlineArena a) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ArenaPage(arena: a)),
    );
    _load();
  }

  Future<void> _create() async {
    final a = await Navigator.of(context).push<OnlineArena>(
      MaterialPageRoute(builder: (_) => const CreateArenaPage()),
    );
    await _load();
    if (a != null && mounted) _open(a);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final list = _list;
    // Clan-Duelle stehen beim Clan, nicht in der allgemeinen Liste.
    final all = [for (final a in list ?? <OnlineArena>[]) if (!a.isDuel) a];
    final live = [for (final a in all) if (!a.over(now)) a];
    final done = [for (final a in all) if (a.over(now)) a];
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Arena-Turniere', 'Arena tournaments'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            PageHeader(
              overline: tx('Online', 'Online'),
              title: tx('Arena', 'Arena'),
              subtitle: tx(
                'Feste Laufzeit, nach jeder Partie sofort der nächste Gegner. '
                    'Sieg 2 Punkte, Remis 1 – nach zwei Siegen in Folge doppelt.',
                'Fixed duration, a new opponent right after each game. '
                    'Win 2 points, draw 1 – doubled after two wins in a row.',
              ),
            ),
            const SizedBox(height: 12),
            GoldButton(
              key: const Key('arena_create'),
              label: tx('Arena erstellen', 'Create arena'),
              icon: Icons.add,
              onPressed: _create,
            ),
            const SizedBox(height: 16),
            if (_error != null && list == null)
              Text(_error.toString(), style: TextStyle(color: AppColors.textMuted))
            else if (list == null)
              Center(child: CircularProgressIndicator(color: AppColors.gold))
            else ...[
              SectionHeader(tx('Laufend und geplant', 'Running and upcoming')),
              const SizedBox(height: 8),
              if (live.isEmpty)
                Text(
                  tx(
                    'Gerade keine Arena. Erstelle eine und lade Freunde ein!',
                    'No arena right now. Create one and invite friends!',
                  ),
                  style: TextStyle(color: AppColors.textMuted),
                ),
              for (final a in live) ...[_ArenaTile(a, now: now, onTap: () => _open(a)), const SizedBox(height: 8)],
              if (done.isNotEmpty) ...[
                const SizedBox(height: 12),
                SectionHeader(tx('Gerade beendet', 'Just finished')),
                const SizedBox(height: 8),
                for (final a in done) ...[_ArenaTile(a, now: now, onTap: () => _open(a)), const SizedBox(height: 8)],
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ArenaTile extends StatelessWidget {
  const _ArenaTile(this.arena, {required this.now, required this.onTap});
  final OnlineArena arena;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final running = arena.running(now);
    return LuxuryCard(
      key: Key('arena_${arena.id}'),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(
            running ? Icons.local_fire_department : Icons.emoji_events_outlined,
            color: AppColors.gold,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  arena.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${arena.timeLabel} · ${arena.minutes} min · '
                  '${tx('${arena.players} dabei', '${arena.players} joined')} · '
                  '${arenaPhase(arena, now)}',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppColors.gold),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Erstellen

class CreateArenaPage extends StatefulWidget {
  const CreateArenaPage({super.key});

  @override
  State<CreateArenaPage> createState() => _CreateArenaPageState();
}

class _CreateArenaPageState extends State<CreateArenaPage> {
  final _name = TextEditingController();
  var _tc = 0;
  var _minutes = 20;
  var _startIn = 2;
  var _busy = false;
  String? _error;

  static const _tcs = [(1, 0), (3, 0), (3, 2), (5, 0), (5, 3), (10, 0)];
  static const _durations = [10, 20, 30, 45, 60];
  static const _starts = [0, 2, 5, 10, 30];

  @override
  void initState() {
    super.initState();
    final me = OnlineService.instance.me?.name ?? '';
    _name.text = me.isEmpty ? 'Arena' : tx('Arena von $me', '$me’s arena');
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
      final a = await OnlineService.instance.api.createArena(
        name: _name.text,
        initialMs: m * 60000,
        incrementMs: s * 1000,
        minutes: _minutes,
        startInMinutes: _startIn,
      );
      if (mounted) Navigator.of(context).pop(a);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.toString();
        });
      }
    }
  }

  Widget _chips<T>(String key, List<T> values, T selected, String Function(T) label, void Function(T) pick) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, v) in values.indexed)
            ChoiceChip(
              key: Key('${key}_$i'),
              label: Text(label(v)),
              selected: v == selected,
              onSelected: (_) => setState(() => pick(v)),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Arena erstellen', 'Create arena'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          TextField(
            key: const Key('arena_name'),
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: tx('Name', 'Name'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          SectionHeader(tx('Bedenkzeit', 'Time control')),
          const SizedBox(height: 8),
          TimeChips(
            keyPrefix: 'arena_tc',
            times: _tcs,
            selected: _tc,
            onSelected: (i) => setState(() => _tc = i),
          ),
          const SizedBox(height: 14),
          SectionHeader(tx('Dauer', 'Duration')),
          const SizedBox(height: 8),
          _chips('arena_min', _durations, _minutes, (m) => '$m min', (m) => _minutes = m),
          const SizedBox(height: 14),
          SectionHeader(tx('Beginn', 'Start')),
          const SizedBox(height: 8),
          _chips('arena_start', _starts, _startIn,
              (m) => m == 0 ? tx('sofort', 'now') : tx('in $m min', 'in $m min'),
              (m) => _startIn = m),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, key: const Key('arena_error'), style: const TextStyle(color: Color(0xFFE07A6A))),
          ],
          const SizedBox(height: 18),
          GoldButton(
            key: const Key('arena_save'),
            label: _busy ? tx('Erstelle …', 'Creating …') : tx('Arena erstellen', 'Create arena'),
            icon: Icons.emoji_events,
            onPressed: _busy ? () {} : _save,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Arena

/// Eine Arena: Uhr, Tabelle, Mitspielen. Nach jeder Partie geht es
/// automatisch weiter, bis man auf „Pause“ tippt.
class ArenaPage extends StatefulWidget {
  const ArenaPage({super.key, required this.arena, this.pollInterval});
  final OnlineArena arena;
  final Duration? pollInterval;

  @override
  State<ArenaPage> createState() => _ArenaPageState();
}

class _ArenaPageState extends State<ArenaPage> {
  late OnlineArena _arena = widget.arena;
  List<ArenaStanding>? _table;
  bool _searching = false;
  bool _inGame = false;
  Timer? _tick;
  Timer? _poll;

  OnlineApi get _api => OnlineService.instance.api;
  String? get _me => _api.userId;
  bool get _joined => _table?.any((s) => s.player.id == _me) ?? false;

  /// Clan-Duell: Kürzel der beiden Clans (id -> Tag).
  final Map<String, String> _tags = {};

  /// Clan-Duell: noch nicht spielbar (offen, abgelehnt, abgelaufen).
  bool get _duelBlocked => _arena.isDuel && !_arena.accepted;

  Future<void> _loadTags() async {
    if (!_arena.isDuel) return;
    try {
      for (final c in await _api.clans()) {
        if (c.id == _arena.clanA || c.id == _arena.clanB) _tags[c.id] = c.tag;
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    _load();
    _loadTags();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_searching && !_arena.running(DateTime.now()) && !_arena.upcoming(DateTime.now())) {
        _stop();
      }
    });
    _poll = Timer.periodic(widget.pollInterval ?? const Duration(seconds: 3), (_) => _pollOnce());
  }

  @override
  void dispose() {
    _tick?.cancel();
    _poll?.cancel();
    if (_searching) _api.leaveArena(_arena.id).catchError((_) {});
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final t = await _api.arenaStandings(_arena.id);
      final fresh = (await _api.arenas()).where((a) => a.id == _arena.id).firstOrNull;
      if (!mounted) return;
      setState(() {
        _table = t;
        if (fresh != null) _arena = fresh;
      });
    } catch (_) {
      if (mounted) setState(() => _table ??= const []);
    }
  }

  Future<void> _pollOnce() async {
    if (!mounted || _inGame) return;
    if (_searching) await _pair();
    if (mounted && !_inGame) await _load();
  }

  Future<void> _join() async {
    try {
      await _api.joinArena(_arena.id);
      await _load();
      if (mounted) _start();
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  void _start() {
    setState(() => _searching = true);
    _pair();
  }

  void _stop() {
    setState(() => _searching = false);
    _api.leaveArena(_arena.id).catchError((_) {});
  }

  Future<void> _pair() async {
    if (_inGame || !_searching) return;
    try {
      final g = await _api.arenaPair(_arena.id);
      if (g == null || !mounted || _inGame) return;
      _inGame = true;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => OnlineGamePage(initial: g)),
      );
      _inGame = false;
      await _load();
      // Weiter geht's, solange die Arena läuft und nicht pausiert wurde.
      if (mounted && _searching && _arena.running(DateTime.now())) _pair();
    } catch (e) {
      _inGame = false;
      if (mounted) {
        setState(() => _searching = false);
        _snack(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final a = _arena;
    final table = _table;
    final over = a.over(now);
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(a.name, style: AppText.display(20), overflow: TextOverflow.ellipsis),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          LuxuryCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  arenaPhase(a, now),
                  key: const Key('arena_phase'),
                  textAlign: TextAlign.center,
                  style: AppText.display(22, color: AppColors.gold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${a.timeLabel} · ${a.minutes} min · ${_clockTime(a.startsAt)}–${_clockTime(a.endsAt)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          if (a.isDuel && table != null) ...[
            const SizedBox(height: 10),
            _DuelScore(
              tagA: _tags[a.clanA] ?? '…',
              tagB: _tags[a.clanB] ?? '…',
              scoreA: duelScore(table, a.clanA!),
              scoreB: duelScore(table, a.clanB!),
              over: over && a.accepted,
            ),
          ],
          const SizedBox(height: 14),
          if (_duelBlocked)
            Text(
              tx(
                'Gespielt wird, sobald der andere Clan annimmt.',
                'Play starts once the other clan accepts.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted),
            )
          else if (!over && table != null && !_joined)
            GoldButton(
              key: const Key('arena_join'),
              label: tx('Mitspielen', 'Join'),
              icon: Icons.login,
              onPressed: _join,
            )
          else if (!over && _joined && !_searching)
            GoldButton(
              key: const Key('arena_play'),
              label: a.upcoming(now)
                  ? tx('Bereit – automatisch starten', 'Ready – start automatically')
                  : tx('Weiterspielen', 'Keep playing'),
              icon: Icons.play_arrow,
              onPressed: _start,
            )
          else if (!over && _searching)
            LuxuryCard(
              key: const Key('arena_searching'),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          a.upcoming(now)
                              ? tx('Bereit. Es geht los, sobald die Arena beginnt.',
                                  'Ready. Starts as soon as the arena begins.')
                              : tx('Suche Gegner …', 'Looking for an opponent …'),
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      key: const Key('arena_pause'),
                      onPressed: _stop,
                      icon: const Icon(Icons.pause),
                      label: Text(tx('Pause', 'Pause')),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          SectionHeader(over ? tx('Endstand', 'Final standings') : tx('Tabelle', 'Standings')),
          const SizedBox(height: 8),
          if (table == null)
            Center(child: CircularProgressIndicator(color: AppColors.gold))
          else if (table.isEmpty)
            Text(tx('Noch niemand dabei.', 'Nobody has joined yet.'),
                style: TextStyle(color: AppColors.textMuted))
          else
            for (final (i, s) in table.indexed) ...[
              _StandingRow(
                rank: i + 1,
                category: RatingCategory.forTime(a.initialMs ~/ 1000, a.incrementMs ~/ 1000),
                s: s,
                me: s.player.id == _me,
                podium: over && i < 3,
                tag: a.isDuel ? _tags[s.clanId] : null,
              ),
              const SizedBox(height: 6),
            ],
        ],
      ),
    );
  }
}

/// Clan-Punkte im Duell: Summe der Arena-Punkte der Mitglieder.
int duelScore(List<ArenaStanding> table, String clanId) =>
    table.where((s) => s.clanId == clanId).fold(0, (sum, s) => sum + s.score);

class _DuelScore extends StatelessWidget {
  const _DuelScore({
    required this.tagA,
    required this.tagB,
    required this.scoreA,
    required this.scoreB,
    required this.over,
  });
  final String tagA, tagB;
  final int scoreA, scoreB;
  final bool over;

  @override
  Widget build(BuildContext context) {
    Widget side(String tag, int score, bool lead) => Expanded(
      child: Column(
        children: [
          Text(tag, style: AppText.overline(), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(
            '$score',
            style: AppText.display(30, weight: 700, color: lead ? AppColors.gold : AppColors.text),
          ),
        ],
      ),
    );
    final winner = scoreA == scoreB ? null : (scoreA > scoreB ? tagA : tagB);
    return LuxuryCard(
      key: const Key('duel_score'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              side(tagA, scoreA, scoreA > scoreB),
              Text(':', style: AppText.display(26, color: AppColors.textMuted)),
              side(tagB, scoreB, scoreB > scoreA),
            ],
          ),
          if (over) ...[
            const SizedBox(height: 6),
            Text(
              winner == null
                  ? tx('Unentschieden', 'Tie')
                  : tx('$winner gewinnt das Duell', '$winner wins the duel'),
              style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({
    required this.rank,
    required this.category,
    required this.s,
    required this.me,
    required this.podium,
    this.tag,
  });
  final int rank;

  /// Bedenkzeit der Arena: nur diese Wertung wird gezeigt.
  final RatingCategory category;
  final ArenaStanding s;
  final bool me;
  final bool podium;

  /// Clan-Kürzel im Duell.
  final String? tag;

  @override
  Widget build(BuildContext context) => LuxuryCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    background: me ? LinearGradient(colors: [AppColors.cardWarm, AppColors.surfaceHigh]) : null,
    child: Row(
      children: [
        SizedBox(
          width: 34,
          child: podium
              ? Icon(Icons.emoji_events, color: AppColors.gold, size: 20)
              : Text('$rank.', style: AppText.display(16, weight: 700, color: AppColors.gold)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${tag == null ? '' : '[$tag] '}${s.player.name}${me ? tx(' · du', ' · you') : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              PlayerRatingText(
                playerId: s.player.id,
                only: category,
                after: tx(
                  ' · ${s.games} Partien · ${s.wins} Siege',
                  ' · ${s.games} games · ${s.wins} wins',
                ),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
        if (s.onFire) ...[
          const Icon(Icons.local_fire_department, color: Color(0xFFE07A6A), size: 18),
          const SizedBox(width: 4),
        ],
        Text('${s.score}', style: AppText.display(20, weight: 700, color: AppColors.gold)),
      ],
    ),
  );
}
