import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_alert.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../home/showcase_widgets.dart';
import 'arena_page.dart';
import 'chat_page.dart';
import 'clan_admin.dart';
import 'clan_duel_page.dart';
import 'online_alerts.dart';
import 'online_api.dart';
import 'online_game_page.dart';
import 'online_models.dart';
import 'online_page.dart';
import 'online_service.dart';
import 'online_social_page.dart';
import 'friend_tournament_page.dart';
import 'online_profile_widgets.dart';
import 'online_stats_page.dart';
import 'puzzle_ranking_page.dart';

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Startpunkt für alles Online. Ohne Server-Daten: die bisherige Vorschau.
class OnlineHubPage extends StatefulWidget {
  const OnlineHubPage({super.key});

  @override
  State<OnlineHubPage> createState() => _OnlineHubPageState();
}

class _OnlineHubPageState extends State<OnlineHubPage> {
  @override
  void initState() {
    super.initState();
    OnlineService.instance.connect().then((_) => OnlineAlerts.instance.start());
  }

  void _open(Widget page) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => page))
      .then((_) => OnlineAlerts.instance.refresh());

  Future<void> _editProfile(OnlineProfile me) => Navigator.of(context).push(
    MaterialPageRoute<bool>(builder: (_) => EditOnlineProfilePage(me: me)),
  );

  @override
  Widget build(BuildContext context) {
    final s = OnlineService.instance;
    if (!s.configured) return const OnlinePreviewPage();
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final me = s.me;
        return RoyalScaffold(
          maxWidth: kWideContentWidth,
          appBar: AppBar(
            title: Text(tx('Online', 'Online'), style: AppText.display(20)),
            centerTitle: true,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              if (s.state == OnlineState.connecting ||
                  (s.state == OnlineState.idle))
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AppColors.gold),
                      const SizedBox(height: 14),
                      Text(
                        tx(
                          'Verbinde mit dem Server …',
                          'Connecting to the server …',
                        ),
                      ),
                    ],
                  ),
                ),
              if (s.state == OnlineState.error) ...[
                LuxuryCard(
                  key: const Key('online_error'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx('Keine Verbindung', 'No connection'),
                        style: AppText.display(20, weight: 700),
                      ),
                      const SizedBox(height: 6),
                      Text(s.error ?? ''),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                GoldButton(
                  label: tx('Nochmal versuchen', 'Try again'),
                  icon: Icons.refresh,
                  onPressed: s.connect,
                ),
              ],
              if (s.ready && me != null) ...[
                HeroBanner(
                  key: const Key('online_hero'),
                  overline: tx('Du bist online', 'You are online'),
                  title: '${me.name}${me.country == null ? '' : ' ${countryFlag(me.country)}'}',
                  text: [
                    if (me.bio.isNotEmpty) me.bio,
                    tx('Dein Freundescode: ${me.friendCode}', 'Your friend code: ${me.friendCode}'),
                  ].join('\n'),
                  leading: OnlineAvatar(profile: me, size: 58),
                  stats: [
                    StatCell(
                      Icons.trending_up,
                      '${me.rating}',
                      tx('Online-Wertung', 'Online rating'),
                    ),
                    StatCell(
                      Icons.sports_esports_outlined,
                      '${me.gamesPlayed}',
                      tx('Partien', 'Games'),
                    ),
                  ],
                  actions: [
                    GhostButton(
                      key: const Key('online_edit_profile'),
                      label: tx('Profil bearbeiten', 'Edit profile'),
                      icon: Icons.edit_outlined,
                      onPressed: () => _editProfile(me),
                    ),
                    GhostButton(
                      label: tx('Code kopieren', 'Copy code'),
                      icon: Icons.copy,
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: me.friendCode));
                        _snack(
                          context,
                          tx('Freundescode kopiert', 'Friend code copied'),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SectionHeader(tx('Bereiche', 'Sections')),
                const SizedBox(height: 10),
                TileGrid(
                  children: [
                    FeatureTile(
                      key: const Key('online_play'),
                      tall: true,
                      trailing: AlertBadge(AlertKind.games, fallback: Icon(Icons.chevron_right, color: AppColors.gold.withValues(alpha: 0.7))),
                      title: tx('Online spielen', 'Play online'),
                      subtitle: tx(
                        'Herausforderung erstellen oder annehmen, mit Schachuhr',
                        'Create or accept a challenge, with clock',
                      ),
                      icon: Icons.public,
                      onTap: () => _open(const OnlineLobbyPage()),
                    ),
                    FeatureTile(
                      key: const Key('online_friends'),
                      tall: true,
                      trailing: AlertBadge(AlertKind.friends, fallback: Icon(Icons.chevron_right, color: AppColors.gold.withValues(alpha: 0.7))),
                      title: tx('Freunde', 'Friends'),
                      subtitle: tx(
                        'Per Freundescode hinzufügen, chatten, herausfordern',
                        'Add by friend code, chat, challenge',
                      ),
                      icon: Icons.person_add_alt,
                      onTap: () => _open(const FriendsPage()),
                    ),
                    FeatureTile(
                      key: const Key('online_clans'),
                      tall: true,
                      trailing: AlertBadge(AlertKind.duels, fallback: Icon(Icons.chevron_right, color: AppColors.gold.withValues(alpha: 0.7))),
                      title: tx('Clans', 'Clans'),
                      subtitle: tx(
                        'Gründen, beitreten, Clan-Chat',
                        'Found, join, clan chat',
                      ),
                      icon: Icons.shield_outlined,
                      onTap: () => _open(const ClansPage()),
                    ),
                    FeatureTile(
                      key: const Key('online_arena'),
                      tall: true,
                      title: tx('Arena-Turniere', 'Arena tournaments'),
                      subtitle: tx(
                        'Feste Laufzeit, Gegner auf Knopfdruck, Punkte-Serien',
                        'Fixed duration, instant opponents, point streaks',
                      ),
                      icon: Icons.emoji_events_outlined,
                      onTap: () => _open(const ArenaListPage()),
                    ),
                    FeatureTile(
                      key: const Key('online_tournaments'),
                      tall: true,
                      title: tx('Turniere unter Freunden', 'Tournaments with friends'),
                      subtitle: tx(
                        'Jeder gegen jeden, spielen wann ihr wollt',
                        'Round robin, play whenever you like',
                      ),
                      icon: Icons.groups_2_outlined,
                      onTap: () => _open(const FriendTournamentsPage()),
                    ),
                    FeatureTile(
                      key: const Key('online_live'),
                      tall: true,
                      title: tx('Live zuschauen', 'Watch live'),
                      subtitle: tx(
                        'Laufende Partien deiner Freunde ansehen',
                        'Watch your friends’ games in progress',
                      ),
                      icon: Icons.visibility_outlined,
                      onTap: () => _open(const LiveGamesPage()),
                    ),
                    FeatureTile(
                      key: const Key('online_ranking'),
                      tall: true,
                      title: tx('Weltrangliste', 'World ranking'),
                      subtitle: tx(
                        'Alle Spieler nach Online-Wertung',
                        'All players by online rating',
                      ),
                      icon: Icons.leaderboard_outlined,
                      onTap: () => _open(const OnlineRankingPage()),
                    ),
                    FeatureTile(
                      key: const Key('online_stats'),
                      tall: true,
                      title: tx('Meine Statistik', 'My statistics'),
                      subtitle: tx(
                        'Wertungsverlauf, Bilanz nach Farbe und gegen jeden Gegner',
                        'Rating history, record by colour and against each opponent',
                      ),
                      icon: Icons.insights_outlined,
                      onTap: () => _open(const OnlineStatsPage()),
                    ),
                    FeatureTile(
                      key: const Key('online_puzzles'),
                      tall: true,
                      title: tx('Rätsel-Rangliste', 'Puzzle ranking'),
                      subtitle: tx(
                        'Rätsel-Wertung und Zeit-Challenge im Vergleich',
                        'Puzzle rating and time challenge compared',
                      ),
                      icon: Icons.extension_outlined,
                      onTap: () => _open(const PuzzleRankingPage()),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  tx(
                    'Du spielst als Gast. Dein Online-Konto gehört zu diesem Browser. '
                        'Chat gibt es mit Freunden und im Clan.',
                    'You play as a guest. Your online account belongs to this browser. '
                        'Chat is available with friends and in your clan.',
                  ),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Lädt Daten und zeigt Laden/Fehler/Inhalt.
class _Loader<T> extends StatelessWidget {
  const _Loader({required this.future, required this.builder});
  final Future<T> future;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snap) {
      if (snap.hasError) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            snap.error.toString(),
            style: TextStyle(color: AppColors.textMuted),
          ),
        );
      }
      if (!snap.hasData) {
        return Padding(
          padding: const EdgeInsets.all(30),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.gold),
          ),
        );
      }
      return builder(snap.data as T);
    },
  );
}

Widget _playerRow(
  OnlineProfile p, {
  Widget? trailing,
  String? prefix,
  bool highlight = false,
  BuildContext? openFrom,
}) => LuxuryCard(
  key: openFrom == null ? null : Key('player_${p.id}'),
  onTap: openFrom == null
      ? null
      : () => Navigator.of(openFrom).push(
          MaterialPageRoute<void>(builder: (_) => OnlinePlayerPage(player: p)),
        ),
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  background: highlight
      ? LinearGradient(colors: [AppColors.cardWarm, AppColors.surfaceHigh])
      : null,
  child: Row(
    children: [
      if (prefix != null)
        SizedBox(
          width: 36,
          child: Text(
            prefix,
            style: AppText.display(16, weight: 700, color: AppColors.gold),
          ),
        ),
      OnlineAvatar(profile: p, size: 34),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${p.name}${p.country == null ? '' : ' ${countryFlag(p.country)}'}',
              style: const TextStyle(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              tx(
                'Wertung ${p.rating} · ${p.gamesPlayed} Partien',
                'Rating ${p.rating} · ${p.gamesPlayed} games',
              ),
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
      ?trailing,
    ],
  ),
);

// ---------------------------------------------------------------- Rangliste

class OnlineRankingPage extends StatefulWidget {
  const OnlineRankingPage({super.key});

  @override
  State<OnlineRankingPage> createState() => _OnlineRankingPageState();
}

class _OnlineRankingPageState extends State<OnlineRankingPage> {
  late Future<List<OnlineProfile>> _future = OnlineService.instance.api
      .ranking();
  late Future<List<WeeklyEntry>> _week = OnlineService.instance.api.weeklyRanking();

  /// false = Gesamt (Wertung), true = diese Woche (Punkte).
  bool _weekly = false;

  @override
  Widget build(BuildContext context) {
    final meId = OnlineService.instance.me?.id;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Weltrangliste', 'World ranking'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: RefreshIndicator(
        onRefresh: () async {
          final f = OnlineService.instance.api.ranking();
          final w = OnlineService.instance.api.weeklyRanking();
          setState(() {
            _future = f;
            _week = w;
          });
          await (_weekly ? w : f);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            PageHeader(
              overline: tx('Online', 'Online'),
              title: tx('Die Besten', 'The best'),
              subtitle: _weekly
                  ? tx(
                      'Diese Woche (ab Montag): Sieg 2 Punkte, Remis 1.',
                      'This week (since Monday): win 2 points, draw 1.',
                    )
                  : tx(
                      'Top 100 nach Online-Wertung. Start bei 1200.',
                      'Top 100 by online rating. Start at 1200.',
                    ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('ranking_all'),
                  label: Text(tx('Gesamt', 'All time')),
                  selected: !_weekly,
                  onSelected: (_) => setState(() => _weekly = false),
                ),
                ChoiceChip(
                  key: const Key('ranking_week'),
                  label: Text(tx('Diese Woche', 'This week')),
                  selected: _weekly,
                  onSelected: (_) => setState(() => _weekly = true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_weekly)
              _Loader<List<WeeklyEntry>>(
                future: _week,
                builder: (list) => list.isEmpty
                    ? Text(
                        tx(
                          'Diese Woche wurde noch keine gewertete Partie beendet.',
                          'No rated game has finished this week yet.',
                        ),
                        key: const Key('week_empty'),
                        style: TextStyle(color: AppColors.textMuted),
                      )
                    : Column(
                        children: [
                          for (final (i, e) in list.indexed) ...[
                            _playerRow(
                              e.player,
                              prefix: '${i + 1}.',
                              highlight: e.player.id == meId,
                              openFrom: context,
                              trailing: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${e.points}',
                                    key: Key('week_points_${e.player.name}'),
                                    style: AppText.display(18, weight: 700, color: AppColors.gold),
                                  ),
                                  Text(
                                    tx('${e.wins} S · ${e.draws} R · ${e.games} P',
                                        '${e.wins} W · ${e.draws} D · ${e.games} G'),
                                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
              )
            else
              _Loader<List<OnlineProfile>>(
                future: _future,
                builder: (list) => Column(
                  children: [
                    for (final (i, p) in list.indexed) ...[
                      _playerRow(
                        p,
                        prefix: '${i + 1}.',
                        highlight: p.id == meId,
                        openFrom: context,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Freunde

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  final _code = TextEditingController();
  late Future<List<FriendEntry>> _future = _load();
  bool _busy = false;

  OnlineApi get _api => OnlineService.instance.api;
  Future<List<FriendEntry>> _load() => _api.friends();
  void _reload() {
    final f = _load();
    setState(() {
      _future = f;
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f, [String? done]) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await f();
      if (mounted && done != null) _snack(context, done);
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _reload();
      }
    }
  }

  Future<void> _add() => _run(() async {
    final p = await _api.findByFriendCode(_code.text);
    if (p == null) {
      throw OnlineException(
        tx('Kein Spieler mit diesem Code.', 'No player with this code.'),
      );
    }
    await _api.sendFriendRequest(p.id);
    _code.clear();
  }, tx('Anfrage gesendet', 'Request sent'));

  Future<void> _challenge(OnlineProfile p) async {
    try {
      final g = await _api.createGame(
        color: 'random',
        initialMs: 5 * 60000,
        incrementMs: 3000,
        invitedId: p.id,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OnlineLobbyPage(waitingFor: g, waitingName: p.name),
        ),
      );
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = OnlineService.instance.me;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Freunde', 'Friends'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          LuxuryCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx('DEIN FREUNDESCODE', 'YOUR FRIEND CODE'),
                  style: AppText.overline(),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        me?.friendCode ?? '–',
                        key: const Key('my_friend_code'),
                        style: AppText.display(26, weight: 700),
                      ),
                    ),
                    IconButton(
                      tooltip: tx('Kopieren', 'Copy'),
                      icon: Icon(Icons.copy, color: AppColors.gold),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: me?.friendCode ?? ''),
                        );
                        _snack(context, tx('Kopiert', 'Copied'));
                      },
                    ),
                  ],
                ),
                Text(
                  tx(
                    'Schick ihn deinen Freunden. Sie tragen ihn unten bei sich ein.',
                    'Send it to your friends. They enter it below.',
                  ),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('friend_code_field'),
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: tx('Freundescode', 'Friend code'),
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 10),
              Tooltip(
                message: tx('Hinzufügen', 'Add'),
                child: FilledButton(
                  key: const Key('friend_add'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(56, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _busy ? null : _add,
                  child: Icon(Icons.person_add_alt_1,
                      semanticLabel: tx('Hinzufügen', 'Add')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _Loader<List<FriendEntry>>(
            future: _future,
            builder: (list) {
              final incoming = [
                for (final f in list)
                  if (!f.accepted && f.incoming) f,
              ];
              final friends = [
                for (final f in list)
                  if (f.accepted) f,
              ];
              final outgoing = [
                for (final f in list)
                  if (!f.accepted && !f.incoming) f,
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (incoming.isNotEmpty) ...[
                    SectionHeader(tx('Anfragen an dich', 'Requests for you')),
                    const SizedBox(height: 8),
                    for (final f in incoming) ...[
                      _playerRow(
                        f.other,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: Key('friend_accept_${f.other.id}'),
                              tooltip: tx('Annehmen', 'Accept'),
                              icon: Icon(
                                Icons.check_circle_outline,
                                color: AppColors.gold,
                              ),
                              onPressed: () =>
                                  _run(() => _api.acceptFriend(f.id)),
                            ),
                            IconButton(
                              tooltip: tx('Ablehnen', 'Decline'),
                              icon: Icon(
                                Icons.close,
                                color: AppColors.textMuted,
                              ),
                              onPressed: () =>
                                  _run(() => _api.removeFriend(f.id)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 10),
                  ],
                  SectionHeader(tx('Deine Freunde', 'Your friends')),
                  const SizedBox(height: 8),
                  if (friends.isEmpty)
                    Text(
                      tx(
                        'Noch keine Freunde. Tausch Freundescodes aus!',
                        'No friends yet. Exchange friend codes!',
                      ),
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  for (final f in friends) ...[
                    _playerRow(
                      f.other,
                      openFrom: context,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: Key('friend_chat_${f.other.id}'),
                            tooltip: tx('Chat', 'Chat'),
                            icon: Icon(
                              Icons.chat_bubble_outline,
                              color: AppColors.gold,
                            ),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ChatPage(friend: f.other),
                              ),
                            ),
                          ),
                          IconButton(
                            key: Key('friend_challenge_${f.other.id}'),
                            tooltip: tx(
                              'Herausfordern (5+3)',
                              'Challenge (5+3)',
                            ),
                            icon: Icon(
                              Icons.sports_esports_outlined,
                              color: AppColors.gold,
                            ),
                            onPressed: () => _challenge(f.other),
                          ),
                          IconButton(
                            key: Key('friend_remove_${f.id}'),
                            tooltip: tx('Entfernen', 'Remove'),
                            icon: Icon(
                              Icons.person_remove_outlined,
                              color: AppColors.textMuted,
                            ),
                            onPressed: () async {
                              final ok = await confirmRoyal(
                                context,
                                icon: Icons.person_remove_outlined,
                                title: tx('Freund entfernen?', 'Remove friend?'),
                                content: tx(
                                  '${f.other.name} wird aus deiner Freundesliste entfernt. Ihr könnt euch später wieder hinzufügen.',
                                  '${f.other.name} will be removed from your friends. You can add each other again later.',
                                ),
                                yesLabel: tx('Entfernen', 'Remove'),
                                noLabel: tx('Abbrechen', 'Cancel'),
                              );
                              if (ok) await _run(() => _api.removeFriend(f.id));
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (outgoing.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SectionHeader(tx('Gesendet, wartet', 'Sent, waiting')),
                    const SizedBox(height: 8),
                    for (final f in outgoing) ...[
                      _playerRow(
                        f.other,
                        trailing: IconButton(
                          tooltip: tx('Zurückziehen', 'Withdraw'),
                          icon: Icon(Icons.close, color: AppColors.textMuted),
                          onPressed: () => _run(() => _api.removeFriend(f.id)),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Clans

class ClansPage extends StatefulWidget {
  const ClansPage({super.key});

  @override
  State<ClansPage> createState() => _ClansPageState();
}

class _ClansPageState extends State<ClansPage> {
  String _query = '';
  late Future<(OnlineClan?, List<OnlineClan>, List<ClanMemberEntry>)> _future =
      _load();

  OnlineApi get _api => OnlineService.instance.api;

  Future<(OnlineClan?, List<OnlineClan>, List<ClanMemberEntry>)> _load() async {
    final mine = await _api.myClan();
    if (mine != null)
      return (mine, const <OnlineClan>[], await _api.clanMembers(mine.id));
    return (null, await _api.clans(query: _query), const <ClanMemberEntry>[]);
  }

  void _reload() {
    final f = _load();
    setState(() {
      _future = f;
    });
  }

  Future<void> _run(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
    if (mounted) _reload();
  }

  Future<void> _create() async {
    final created = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const CreateClanPage()));
    if (created == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Clans', 'Clans'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          _Loader(
            future: _future,
            builder: (data) {
              final (mine, list, members) = data;
              if (mine != null) {
                final meId = OnlineService.instance.me?.id;
                final myRole = members
                        .where((m) => m.player.id == meId)
                        .firstOrNull
                        ?.role ??
                    'member';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HeroBanner(
                      key: const Key('my_clan'),
                      overline: tx('Dein Clan', 'Your clan'),
                      title: '[${mine.tag}] ${mine.name}',
                      text: mine.motto.isEmpty ? null : '„${mine.motto}“',
                      leading: _ClanCrest(
                        tag: mine.tag,
                        color: Color(mine.color ?? 0xFFD4B477),
                      ),
                      stats: [
                        StatCell(Icons.groups_outlined, '${members.length}',
                            tx('Mitglieder', 'Members')),
                        StatCell(Icons.trending_up,
                            '${members.isEmpty ? 0 : (members.fold<int>(0, (s, m) => s + m.player.rating) / members.length).round()}', tx('Ø Wertung', 'Avg rating')),
                        StatCell(
                            Icons.sports_esports_outlined,
                            '${members.fold<int>(0, (s, m) => s + m.player.gamesPlayed)}',
                            tx('Partien', 'Games')),
                      ],
                      actions: [
                        GoldButton(
                          key: const Key('clan_chat'),
                          label: tx('Clan-Chat', 'Clan chat'),
                          icon: Icons.forum_outlined,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ChatPage(clan: mine),
                            ),
                          ),
                        ),
                        GhostButton(
                          key: const Key('clan_duels'),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ClanDuelsPage(
                                clan: mine,
                                canLead: myRole == 'leader' || myRole == 'officer',
                              ),
                            ),
                          ),
                          icon: Icons.sports_kabaddi,
                          label: tx('Clan-Duelle', 'Clan duels'),
                        ),
                        if (myRole == 'leader')
                          GhostButton(
                            key: const Key('clan_edit'),
                            onPressed: () async {
                              final saved = await Navigator.of(context).push<bool>(
                                MaterialPageRoute(builder: (_) => EditClanPage(clan: mine)),
                              );
                              if (saved == true) _reload();
                            },
                            icon: Icons.edit_outlined,
                            label: tx('Clan bearbeiten', 'Edit clan'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SectionHeader(tx('Mitglieder', 'Members')),
                    const SizedBox(height: 8),
                    for (final m in members) ...[
                      _playerRow(
                        m.player,
                        highlight: m.player.id == meId,
                        trailing: ClanMemberMenu(
                          member: m,
                          myRole: myRole,
                          isMe: m.player.id == meId,
                          onChanged: _reload,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('clan_leave'),
                      onPressed: () async {
                        final ok = await confirmRoyal(
                          context,
                          icon: Icons.logout,
                          title: tx('Clan verlassen?', 'Leave clan?'),
                          content: myRole == 'leader' && members.length <= 1
                              ? tx('Du bist das letzte Mitglied. Der Clan wird dabei aufgelöst.',
                                  'You are the last member. The clan will be dissolved.')
                              : tx('Du kannst später wieder beitreten, wenn der Clan dich aufnimmt.',
                                  'You can join again later.'),
                          yesLabel: tx('Verlassen', 'Leave'),
                          noLabel: tx('Abbrechen', 'Cancel'),
                        );
                        if (ok) await _run(_api.leaveClan);
                      },
                      icon: const Icon(Icons.logout),
                      label: Text(
                        myRole == 'leader'
                            ? (members.length > 1
                                  ? tx(
                                      'Clan verlassen (ein Offizier übernimmt)',
                                      'Leave clan (an officer takes over)',
                                    )
                                  : tx(
                                      'Clan verlassen (Clan wird aufgelöst)',
                                      'Leave clan (clan will be dissolved)',
                                    ))
                            : tx('Clan verlassen', 'Leave clan'),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GoldButton(
                    key: const Key('clan_create'),
                    label: tx('Clan gründen', 'Found a clan'),
                    icon: Icons.shield_outlined,
                    onPressed: _create,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('clan_search'),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      labelText: tx('Clan suchen', 'Search clans'),
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (v) {
                      _query = v;
                      _reload();
                    },
                  ),
                  const SizedBox(height: 12),
                  if (list.isEmpty)
                    Text(
                      tx(
                        'Noch keine Clans gefunden. Gründe den ersten!',
                        'No clans found yet. Found the first one!',
                      ),
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  for (final c in list) ...[
                    LuxuryCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Color(c.color ?? 0xFFD4B477),
                            child: Text(
                              c.tag.substring(0, 1),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '[${c.tag}] ${c.name}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${tx('${c.memberCount} Mitglieder', '${c.memberCount} members')}'
                                  '${c.motto.isEmpty ? '' : ' · ${c.motto}'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (c.open)
                            TextButton(
                              key: Key('clan_join_${c.tag}'),
                              onPressed: () => _run(() => _api.joinClan(c.id)),
                              child: Text(tx('Beitreten', 'Join')),
                            )
                          else
                            Text(
                              tx('geschlossen', 'closed'),
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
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
    );
  }
}

/// Clan gründen (übernimmt den lokalen Entwurf, falls vorhanden).
class CreateClanPage extends StatefulWidget {
  const CreateClanPage({super.key});

  @override
  State<CreateClanPage> createState() => _CreateClanPageState();
}

class _CreateClanPageState extends State<CreateClanPage> {
  late final _d = ClanDraftService.instance.draft;
  late final _name = TextEditingController(text: _d?.name ?? '');
  late final _tag = TextEditingController(text: _d?.tag ?? '');
  late final _motto = TextEditingController(text: _d?.motto ?? '');
  late int _color = _d?.colorValue ?? 0xFFD4B477;
  late bool _open = _d?.open ?? true;
  String? _error;
  bool _busy = false;

  static const _colors = [
    0xFFD4B477,
    0xFF8E2C2C,
    0xFF2C5F8E,
    0xFF2F7A4C,
    0xFF6B4C9A,
    0xFF5A5A5A,
  ];

  @override
  void dispose() {
    _name.dispose();
    _tag.dispose();
    _motto.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final tag = _tag.text.trim().toUpperCase();
    final err = Clan.validate(_name.text, tag);
    if (err != null) return setState(() => _error = err);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await OnlineService.instance.api.createClan(
        name: _name.text,
        tag: tag,
        motto: _motto.text.trim(),
        color: _color,
        open: _open,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Clan gründen', 'Found a clan'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          TextField(
            key: const Key('clan_name'),
            controller: _name,
            maxLength: 30,
            decoration: InputDecoration(
              labelText: tx('Name', 'Name'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('clan_tag'),
            controller: _tag,
            maxLength: 5,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: tx('Kürzel (2–5 Zeichen)', 'Tag (2–5 characters)'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _motto,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: tx('Motto', 'Motto'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: [
              for (final c in _colors)
                GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(c),
                    child: c == _color
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            value: _open,
            onChanged: (v) => setState(() => _open = v),
            title: Text(tx('Offen für alle', 'Open to everyone')),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              key: const Key('clan_error'),
              style: const TextStyle(color: Color(0xFFE07A6A)),
            ),
          ],
          const SizedBox(height: 14),
          GoldButton(
            key: const Key('clan_save'),
            label: _busy
                ? tx('Speichere …', 'Saving …')
                : tx('Clan gründen', 'Found clan'),
            icon: Icons.shield,
            onPressed: _busy ? () {} : _save,
          ),
        ],
      ),
    );
  }
}

/// Clan-Wappen: Schild in Clanfarbe mit dem ersten Buchstaben des Kürzels.
class _ClanCrest extends StatelessWidget {
  const _ClanCrest({required this.tag, required this.color});
  final String tag;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.shield, size: 64, color: AppColors.gold),
          Icon(Icons.shield, size: 56, color: color),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              tag.isEmpty ? '?' : tag.substring(0, 1),
              style: AppText.display(22, weight: 700, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
