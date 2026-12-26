import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/home/showcase_widgets.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../rating/rating_book.dart';
import '../rating/royal_rank.dart';
import '../storage/app_data.dart';
import '../storage/key_value_store.dart';
import 'online_api.dart';
import 'online_profile_widgets.dart';
import 'online_service.dart';
import 'online_social_page.dart';
import 'puzzle_score_sync.dart';

/// Merkt sich die eigenen Plätze, um „▲ 3 seit deinem letzten Besuch“ zu zeigen.
/// Verglichen wird mit dem letzten Besuch an einem anderen Tag.
class RankMemory {
  RankMemory(this._store);

  static const key = 'chessverse.ranks.v1';
  static RankMemory? _instance;
  static RankMemory get instance => _instance ??= RankMemory(DeviceStore());
  static set instance(RankMemory v) => _instance = v;

  final KeyValueStore _store;

  /// Platz merken. Gibt die Veränderung zurück (+3 = drei Plätze besser),
  /// null beim ersten Besuch.
  Future<int?> visit(String id, int place, {DateTime? now}) async {
    try {
      final t = now ?? DateTime.now();
      final today = '${t.year}-${t.month}-${t.day}';
      final raw = await _store.read(key);
      final all = raw == null ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
      final old = all[id] as Map<String, dynamic>?;
      final before = (old == null
          ? null
          : old['day'] == today ? old['before'] : old['place']) as int?;
      all[id] = {'day': today, 'place': place, 'before': before};
      await _store.write(key, jsonEncode(all));
      return before == null ? null : before - place;
    } catch (_) {
      return null; // Nur ein Extra: Die Rangliste geht auch ohne.
    }
  }
}

enum _Tab { elo, points, puzzles, clans }

const _silver = Color(0xFFC3C9D1);
const _bronze = Color(0xFFC98A5B);

Color _medal(int place) => switch (place) {
  1 => AppColors.gold,
  2 => _silver,
  _ => _bronze,
};

/// Restzeit bis zum nächsten Montag bzw. Monatsanfang (UTC).
String leaderTimeLeft(LeaderBoard board, DateTime now) {
  final n = now.toUtc();
  final end = board == LeaderBoard.month
      ? DateTime.utc(n.year, n.month + 1)
      : weekStart(n).add(const Duration(days: 7));
  final left = end.difference(n);
  final d = left.inDays, h = left.inHours % 24;
  if (d > 0) return tx('noch $d ${d == 1 ? 'Tag' : 'Tage'} $h Std.', '$d ${d == 1 ? 'day' : 'days'} $h h left');
  if (h > 0) return tx('noch $h Std.', '$h h left');
  return tx('noch ${left.inMinutes} Min.', '${left.inMinutes} min left');
}

/// Was die Seite für eine Auswahl lädt.
class _BoardData {
  const _BoardData(this.entries, this.lastWeek, this.change);
  final List<LeaderEntry> entries;

  /// Die drei Besten der letzten Woche (nur bei „Diese Woche“).
  final List<LeaderEntry> lastWeek;

  /// Eigene Plätze gewonnen (+) oder verloren (-) seit dem letzten Besuch.
  final int? change;
}

/// Alle Ranglisten: Elo, Punkte, Rätsel und Clans.
class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key, this.start = LeaderBoard.blitz});

  /// Welche Rangliste zuerst offen ist.
  final LeaderBoard start;

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  late LeaderBoard _board = widget.start;
  bool _clans = false;
  LeaderScope _scope = LeaderScope.world;

  /// Schon geladene Listen, damit Umschalten sofort geht.
  final _boards = <(LeaderBoard, LeaderScope), Future<_BoardData>>{};
  Future<List<ClanRankEntry>>? _clanList;

  OnlineApi get _api => OnlineService.instance.api;

  _Tab get _tab => _clans
      ? _Tab.clans
      : _board.isElo
      ? _Tab.elo
      : _board.isPuzzle
      ? _Tab.puzzles
      : _Tab.points;

  Future<_BoardData> _load(LeaderBoard board, LeaderScope scope) async {
    if (board.isPuzzle) await syncPuzzleScore();
    final (list, last) = await (
      _api.leaderboard(board, scope: scope),
      board == LeaderBoard.week
          ? _api.leaderboard(LeaderBoard.lastWeek, scope: scope, top: 3)
          : Future.value(const <LeaderEntry>[]),
    ).wait;
    final id = _api.userId;
    final mine = list.where((e) => e.player.id == id).firstOrNull;
    // Bei Punkten beginnt jede Woche neu, da sagt ein Vergleich nichts.
    final change = mine == null || board.isPoints
        ? null
        : await RankMemory.instance.visit('$id|${board.name}|${scope.name}', mine.place);
    return _BoardData(list, [for (final e in last) if (e.place <= 3 && e.value > 0) e], change);
  }

  Future<_BoardData> get _data {
    final key = (_board, _scope);
    return _boards[key] ??= _load(_board, _scope);
  }

  Future<void> _refresh() async {
    setState(() {
      _boards.clear();
      _clanList = null;
    });
    try {
      await (_clans ? _clanList ??= _api.clanLeaderboard() : _data);
    } catch (_) {
      // Den Fehler zeigt die Seite selbst.
    }
  }

  void _pick(LeaderBoard b) => setState(() {
    _clans = false;
    _board = b;
  });

  void _pickTab(_Tab t) {
    if (t == _tab) return;
    switch (t) {
      case _Tab.elo:
        _pick(LeaderBoard.blitz);
      case _Tab.points:
        _pick(LeaderBoard.week);
      case _Tab.puzzles:
        _pick(LeaderBoard.puzzle);
      case _Tab.clans:
        setState(() => _clans = true);
    }
  }

  void _openPlayer(OnlineProfile p) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => OnlinePlayerPage(player: p)),
  );

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Ranglisten', 'Leaderboards'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: RefreshIndicator(
        color: AppColors.gold,
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            _tabs(),
            const SizedBox(height: 12),
            if (!_clans) ...[_boardChips(), const SizedBox(height: 8), _scopeChips(), const SizedBox(height: 12)],
            Text(
              _hint(),
              key: const Key('lb_hint'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            if (_clans)
              _loader(_clanList ??= _api.clanLeaderboard(), _clanBoard)
            else
              _loader(_data, _playerBoard),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------- Auswahl

  Widget _tabs() => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.track,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.divider),
    ),
    child: Row(
      children: [
        for (final (t, icon, label) in [
          (_Tab.elo, Icons.trending_up, tx('Elo', 'Elo')),
          (_Tab.points, Icons.emoji_events_outlined, tx('Punkte', 'Points')),
          (_Tab.puzzles, Icons.extension_outlined, tx('Rätsel', 'Puzzles')),
          (_Tab.clans, Icons.shield_outlined, tx('Clans', 'Clans')),
        ])
          Expanded(
            child: Semantics(
              button: true,
              selected: t == _tab,
              child: GestureDetector(
                key: Key('lb_tab_${t.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _pickTab(t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    gradient: t == _tab ? AppColors.goldGradient : null,
                  ),
                  child: Column(
                    children: [
                      Icon(icon, size: 20, color: t == _tab ? AppColors.onGold : AppColors.gold),
                      const SizedBox(height: 2),
                      FittedBox(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: t == _tab ? AppColors.onGold : AppColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  String _boardName(LeaderBoard b) => switch (b) {
    LeaderBoard.bullet => tx('Bullet', 'Bullet'),
    LeaderBoard.blitz => tx('Blitz', 'Blitz'),
    LeaderBoard.rapid => tx('Rapid', 'Rapid'),
    LeaderBoard.week => tx('Diese Woche', 'This week'),
    LeaderBoard.lastWeek => tx('Letzte Woche', 'Last week'),
    LeaderBoard.month => tx('Dieser Monat', 'This month'),
    LeaderBoard.puzzle => tx('Rätsel-Wertung', 'Puzzle rating'),
    LeaderBoard.rush => tx('Zeit-Challenge', 'Time challenge'),
  };

  Widget _boardChips() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final b in switch (_tab) {
        // Bullet nur, wenn man es selbst schon gespielt hat (Arena, Clan-Duell).
        _Tab.elo => [
          if (_board == LeaderBoard.bullet ||
              AppData.instance.ratings[RatingCategory.bullet].games > 0)
            LeaderBoard.bullet,
          LeaderBoard.blitz,
          LeaderBoard.rapid,
        ],
        _Tab.puzzles => const [LeaderBoard.puzzle, LeaderBoard.rush],
        _ => const [LeaderBoard.week, LeaderBoard.month],
      })
        ChoiceChip(
          key: Key('lb_board_${b.name}'),
          label: Text(_boardName(b)),
          selected: b == _board,
          onSelected: (_) => _pick(b),
        ),
    ],
  );

  Widget _scopeChips() {
    final flag = countryFlag(OnlineService.instance.me?.country);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (s, label) in [
          (LeaderScope.world, tx('Welt', 'World')),
          (LeaderScope.country, '${tx('Land', 'Country')}${flag.isEmpty ? '' : ' $flag'}'),
          (LeaderScope.friends, tx('Freunde', 'Friends')),
          (LeaderScope.clan, tx('Clan', 'Clan')),
        ])
          ChoiceChip(
            key: Key('lb_scope_${s.name}'),
            label: Text(label),
            selected: s == _scope,
            onSelected: (_) => setState(() => _scope = s),
          ),
      ],
    );
  }

  String _hint() {
    final now = DateTime.now();
    if (_clans) {
      return tx('Punkte aller Mitglieder in dieser Woche, ${leaderTimeLeft(LeaderBoard.week, now)}',
          'Points of all members this week, ${leaderTimeLeft(LeaderBoard.week, now)}');
    }
    return switch (_board) {
      LeaderBoard.bullet => tx('Online-Elo in Partien unter 3 Minuten.', 'Online rating in games under 3 minutes.'),
      LeaderBoard.blitz => tx('Online-Elo in Partien von 3 bis unter 10 Minuten.',
          'Online rating in games from 3 to under 10 minutes.'),
      LeaderBoard.rapid => tx('Online-Elo in Partien ab 10 Minuten und im Fernschach.',
          'Online rating in games of 10 minutes or more and daily chess.'),
      LeaderBoard.puzzle => tx('Deine Wertung aus dem Taktiktraining (Start bei 1000).',
          'Your rating from tactics training (start at 1000).'),
      LeaderBoard.rush => tx('Bester Lauf: so viele Rätsel wie möglich gegen die Uhr.',
          'Best run: as many puzzles as possible against the clock.'),
      _ => tx('Sieg 2 Punkte, Remis 1, ${leaderTimeLeft(_board, now)}',
          'Win 2 points, draw 1, ${leaderTimeLeft(_board, now)}'),
    };
  }

  // ------------------------------------------------------------- Laden

  Widget _loader<T>(Future<T> future, Widget Function(T data) builder) => FutureBuilder<T>(
    key: ValueKey(future),
    future: future,
    builder: (context, snap) {
      if (snap.hasError) {
        return Column(
          key: const Key('lb_error'),
          children: [
            const SizedBox(height: 20),
            Icon(Icons.cloud_off_outlined, color: AppColors.gold, size: 36),
            const SizedBox(height: 10),
            Text(
              tx('Die Rangliste ist gerade nicht erreichbar.', 'The leaderboard is not available right now.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 14),
            GhostButton(
              key: const Key('lb_retry'),
              icon: Icons.refresh,
              label: tx('Nochmal versuchen', 'Try again'),
              onPressed: _refresh,
            ),
          ],
        );
      }
      if (!snap.hasData) {
        return Padding(
          padding: const EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
        );
      }
      return builder(snap.data as T);
    },
  );

  // ------------------------------------------------------------- Spieler

  Widget _playerBoard(_BoardData data) {
    final list = data.entries;
    final meId = _api.userId;
    final mine = list.where((e) => e.player.id == meId).firstOrNull;
    final podium = list.length >= 3;
    final rest = podium ? list.sublist(3) : list;
    var last = podium ? 3 : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _myCard(mine, data.change),
        const SizedBox(height: 16),
        if (podium) ...[
          _Podium(
            entries: list.sublist(0, 3),
            meId: meId,
            onTap: _openPlayer,
          ),
          const SizedBox(height: 14),
        ],
        for (final e in rest) ...[
          if (e.place > last + 1)
            Padding(
              key: const Key('lb_gap'),
              padding: const EdgeInsets.only(bottom: 8),
              child: Icon(Icons.more_vert, color: AppColors.textMuted),
            ),
          _row(e, me: e.player.id == meId),
          SizedBox(height: (last = e.place) > 0 ? 8 : 0),
        ],
        if (data.lastWeek.isNotEmpty) ...[
          const SizedBox(height: 10),
          SectionHeader(tx('Die Besten der letzten Woche', 'Best of last week')),
          const SizedBox(height: 8),
          _lastWeek(data.lastWeek),
        ],
        if (list.any((e) => e.provisional))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              tx('Ein ? heißt: Die Elo ist noch vorläufig (weniger als 10 Partien oder lange nicht gespielt).',
                  'A ? means the rating is still provisional (fewer than 10 games or inactive for a while).'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
      ],
    );
  }

  /// Oben: der eigene Platz oder was dafür noch fehlt.
  Widget _myCard(LeaderEntry? e, int? change) {
    if (e == null) {
      final me = OnlineService.instance.me;
      final noCountry = _scope == LeaderScope.country && me?.country == null;
      return LuxuryCard(
        key: const Key('lb_unranked'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tx('DEIN PLATZ', 'YOUR PLACE'), style: AppText.overline()),
            const SizedBox(height: 6),
            Text(
              noCountry
                  ? tx('Trag in deinem Online-Profil dein Land ein, dann siehst du hier deine Landesrangliste.',
                      'Add your country to your online profile to see your national leaderboard here.')
                  : _scope == LeaderScope.clan
                  ? tx('Hier stehst du, sobald du in einem Clan bist und ein Ergebnis hast.',
                      'You will appear here once you are in a clan and have a result.')
                  : _board.isPuzzle
                  ? tx('Löse ein paar Rätsel, dann stehst du hier mit drin.',
                      'Solve a few puzzles to appear here.')
                  : tx('Spiel eine gewertete Online-Partie, dann stehst du hier mit drin.',
                      'Play a rated online game to appear here.'),
              style: TextStyle(color: AppColors.textMuted),
            ),
            if (noCountry && me != null) ...[
              const SizedBox(height: 12),
              GhostButton(
                key: const Key('lb_set_country'),
                icon: Icons.flag_outlined,
                label: tx('Land eintragen', 'Add country'),
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<bool>(builder: (_) => EditOnlineProfilePage(me: me)),
                  );
                  if (mounted) await _refresh();
                },
              ),
            ],
          ],
        ),
      );
    }
    final better = e.total <= 1 ? null : ((e.total - e.place) * 100 / (e.total - 1)).floor();
    return LuxuryCard(
      key: const Key('lb_me'),
      background: LinearGradient(colors: [AppColors.cardWarm, AppColors.surfaceHigh]),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx('DEIN PLATZ', 'YOUR PLACE'), style: AppText.overline()),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text('${e.place}.',
                        key: const Key('lb_me_place'),
                        style: AppText.display(34, weight: 700, color: AppColors.gold)),
                    const SizedBox(width: 10),
                    if (change != null && change != 0) _Change(change),
                  ],
                ),
                Text(
                  better == null || better == 0
                      ? tx('von ${e.total}', 'of ${e.total}')
                      : e.place == 1
                      ? tx('von ${e.total} · ganz oben', 'of ${e.total} · at the very top')
                      : tx('von ${e.total} · besser als $better %', 'of ${e.total} · better than $better%'),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
          if (_board.isElo && !e.provisional) ...[
            RankBadge(rank: RoyalRank.forElo(e.value), size: 34),
            const SizedBox(width: 12),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${e.value}${e.provisional ? '?' : ''}', style: AppText.display(26, weight: 700)),
              Text(_unit(), style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  String _unit() => switch (_board) {
    LeaderBoard.puzzle => tx('Wertung', 'Rating'),
    LeaderBoard.rush => tx('Rätsel am Stück', 'puzzles in a run'),
    _ => _board.isElo ? 'Elo' : tx('Punkte', 'points'),
  };

  String _detail(LeaderEntry e) => _board.isPuzzle
      ? tx('${e.games} gelöst', '${e.games} solved')
      : _board.isElo
      ? tx(e.games == 1 ? '1 Partie' : '${e.games} Partien', e.games == 1 ? '1 game' : '${e.games} games')
      : tx('${e.wins} S · ${e.draws} R · ${e.losses} N', '${e.wins} W · ${e.draws} D · ${e.losses} L');

  Widget _row(LeaderEntry e, {required bool me}) => LuxuryCard(
    key: Key('lb_row_${e.player.name}'),
    onTap: () => _openPlayer(e.player),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    background: me ? LinearGradient(colors: [AppColors.cardWarm, AppColors.surfaceHigh]) : null,
    child: Row(
      children: [
        SizedBox(
          width: 40,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text('${e.place}.',
                style: AppText.display(16, weight: 700,
                    color: e.place <= 3 ? _medal(e.place) : AppColors.gold)),
          ),
        ),
        OnlineAvatar(profile: e.player, size: 34),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _name(e.player, me),
              Text(_detail(e), style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${e.value}${e.provisional ? '?' : ''}',
          key: Key('lb_value_${e.player.name}'),
          style: AppText.display(18, weight: 700, color: AppColors.gold),
        ),
      ],
    ),
  );

  Widget _name(OnlineProfile p, bool me) => Text(
    '${p.name}${p.country == null ? '' : ' ${countryFlag(p.country)}'}${me ? tx(' (du)', ' (you)') : ''}',
    style: const TextStyle(fontWeight: FontWeight.w700),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );

  Widget _lastWeek(List<LeaderEntry> list) => LuxuryCard(
    key: const Key('lb_last_week'),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    child: Column(
      children: [
        for (final e in list)
          InkWell(
            onTap: () => _openPlayer(e.player),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Icon(Icons.workspace_premium, color: _medal(e.place), size: 22),
                  const SizedBox(width: 10),
                  Expanded(child: _name(e.player, e.player.id == _api.userId)),
                  Text(tx(e.value == 1 ? '1 Punkt' : '${e.value} Punkte', e.value == 1 ? '1 point' : '${e.value} points'),
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  // ------------------------------------------------------------- Clans

  Widget _clanBoard(List<ClanRankEntry> list) {
    if (list.isEmpty) {
      return Text(
        tx('Noch gibt es keine Clans. Gründe unter „Clans“ den ersten!',
            'There are no clans yet. Create the first one under “Clans”!'),
        key: const Key('lb_no_clans'),
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in list) ...[
          LuxuryCard(
            key: Key('lb_clan_${c.clan.tag}'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            background: c.mine
                ? LinearGradient(colors: [AppColors.cardWarm, AppColors.surfaceHigh])
                : null,
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Text('${c.place}.',
                      style: AppText.display(16, weight: 700,
                          color: c.place <= 3 ? _medal(c.place) : AppColors.gold)),
                ),
                Icon(Icons.shield, color: Color(c.clan.color ?? 0xFFD4B477), size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '[${c.clan.tag}] ${c.clan.name}${c.mine ? tx(' (dein Clan)', ' (your clan)') : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        tx('${c.members} ${c.members == 1 ? 'Mitglied' : 'Mitglieder'}',
                            '${c.members} ${c.members == 1 ? 'member' : 'members'}'),
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text('${c.points}',
                    key: Key('lb_clan_points_${c.clan.tag}'),
                    style: AppText.display(18, weight: 700, color: AppColors.gold)),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// Plätze gewonnen oder verloren seit dem letzten Besuch.
class _Change extends StatelessWidget {
  const _Change(this.by);
  final int by;

  @override
  Widget build(BuildContext context) {
    final up = by > 0;
    final color = up ? const Color(0xFF7FB77E) : const Color(0xFFE07A6A);
    return Tooltip(
      message: tx('Seit deinem letzten Besuch', 'Since your last visit'),
      child: Row(
        key: const Key('lb_change'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(up ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: color),
          Text('${by.abs()}', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Siegertreppchen für die ersten drei Plätze.
class _Podium extends StatelessWidget {
  const _Podium({required this.entries, required this.meId, required this.onTap});

  final List<LeaderEntry> entries;
  final String? meId;
  final void Function(OnlineProfile) onTap;

  @override
  Widget build(BuildContext context) => Row(
    key: const Key('lb_podium'),
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      _step(entries[1], 62, 50),
      const SizedBox(width: 8),
      _step(entries[0], 88, 64),
      const SizedBox(width: 8),
      _step(entries[2], 46, 50),
    ],
  );

  Widget _step(LeaderEntry e, double height, double avatar) {
    final color = _medal(e.place);
    final me = e.player.id == meId;
    return Expanded(
      child: GestureDetector(
        key: Key('lb_row_${e.player.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(e.player),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (e.place == 1) const CrownMark(size: 26),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: OnlineAvatar(profile: e.player, size: avatar),
            ),
            const SizedBox(height: 6),
            Text(
              '${e.player.name}${e.player.country == null ? '' : ' ${countryFlag(e.player.country)}'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: me ? AppColors.gold : AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: height,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                border: Border(top: BorderSide(color: color, width: 3)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color.withValues(alpha: 0.34), color.withValues(alpha: 0.04)],
                ),
              ),
              child: FittedBox(
                child: Text(
                  '${e.value}${e.provisional ? '?' : ''}',
                  key: Key('lb_value_${e.player.name}'),
                  style: AppText.display(e.place == 1 ? 24 : 19, weight: 700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
