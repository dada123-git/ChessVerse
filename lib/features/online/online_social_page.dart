import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/game_analysis_page.dart';
import '../board/chess_position.dart';
import '../rating/rating_widgets.dart' show gamesText;
import '../storage/models.dart';
import 'online_api.dart';
import 'online_game_page.dart';
import 'online_profile_widgets.dart';
import 'online_service.dart';
import 'player_ratings.dart';

String _date(DateTime? t) {
  if (t == null) return '';
  final l = t.toLocal();
  return '${l.day}.${l.month}.${l.year}';
}

Future<Map<String, OnlineProfile>> _names(OnlineApi api, Iterable<OnlineGame> games) async {
  final ids = {for (final g in games) ...[?g.whiteId, ?g.blackId]};
  if (ids.isEmpty) return {};
  return {for (final p in await api.profilesByIds(ids)) p.id: p};
}

// ---------------------------------------------------------------- Zuschauen

/// Verlassene Partie: Die Uhr des Spielers am Zug ist seit über zwei Minuten
/// abgelaufen, aber niemand hat den Zeitsieg geholt. Solche Partien zeigt die
/// Live-Liste nicht an (sonst stünden sie dort für immer).
bool isAbandonedGame(OnlineGame g, DateTime now) {
  final last = g.lastMoveAt;
  if (last == null) return false;
  final left = g.whiteToMove ? g.whiteMs : g.blackMs;
  return now.difference(last).inMilliseconds > left + 120000;
}

/// Laufende Partien von Freunden.
class LiveGamesPage extends StatefulWidget {
  const LiveGamesPage({super.key});

  @override
  State<LiveGamesPage> createState() => _LiveGamesPageState();
}

class _LiveGamesPageState extends State<LiveGamesPage> {
  late Future<(List<OnlineGame>, Map<String, OnlineProfile>)> _future = _load();

  Future<(List<OnlineGame>, Map<String, OnlineProfile>)> _load() async {
    final api = OnlineService.instance.api;
    final now = DateTime.now();
    final games = [
      for (final g in await api.friendGames())
        if (!isAbandonedGame(g, now)) g,
    ];
    return (games, await _names(api, games));
  }

  void _reload() {
    final f = _load();
    setState(() { _future = f; });
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Live zuschauen', 'Watch live'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: RefreshIndicator(
        onRefresh: () async {
          _reload();
          await _future;
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            PageHeader(
              overline: tx('Online', 'Online'),
              title: tx('Freunde live', 'Friends live'),
              subtitle: tx(
                'Laufende Partien deiner Freunde. Zum Aktualisieren nach unten ziehen.',
                'Your friends’ games in progress. Pull down to refresh.',
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder(
              future: _future,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Text(snap.error.toString(), style: TextStyle(color: AppColors.textMuted));
                }
                if (!snap.hasData) {
                  return Center(child: CircularProgressIndicator(color: AppColors.gold));
                }
                final (games, names) = snap.data!;
                if (games.isEmpty) {
                  return Text(
                    tx('Gerade spielt keiner deiner Freunde.', 'None of your friends is playing right now.'),
                    key: const Key('live_empty'),
                    style: TextStyle(color: AppColors.textMuted),
                  );
                }
                return Column(
                  children: [
                    for (final g in games) ...[
                      LuxuryCard(
                        key: Key('live_${g.id}'),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => OnlineGamePage(initial: g)),
                          );
                          _reload();
                        },
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            _AvatarPair(names[g.whiteId], names[g.blackId]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${names[g.whiteId]?.name ?? '?'} – ${names[g.blackId]?.name ?? '?'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    tx(
                                      '${g.timeLabel} · ${g.moves.length} Halbzüge${g.arenaId != null ? ' · Arena' : ''}',
                                      '${g.timeLabel} · ${g.moves.length} plies${g.arenaId != null ? ' · arena' : ''}',
                                    ),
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

// ---------------------------------------------------------------- Spielerprofil

/// Online-Profil eines Spielers mit seinen letzten Partien.
class OnlinePlayerPage extends StatefulWidget {
  const OnlinePlayerPage({super.key, required this.player});
  final OnlineProfile player;

  @override
  State<OnlinePlayerPage> createState() => _OnlinePlayerPageState();
}

class _OnlinePlayerPageState extends State<OnlinePlayerPage> {
  late final Future<(List<OnlineGame>, Map<String, OnlineProfile>)> _future = () async {
    final api = OnlineService.instance.api;
    final games = await api.playerGames(widget.player.id);
    final names = await _names(api, games);
    // Kopfzeile mit frischen Werten (Wertung/Partienzahl können sich geändert haben).
    final fresh = names[widget.player.id] ??
        (await api.profilesByIds([widget.player.id])).firstOrNull;
    if (fresh != null && mounted) setState(() => _fresh = fresh);
    return (games, names);
  }();
  OnlineProfile? _fresh;

  void _analyse(OnlineGame g, Map<String, OnlineProfile> names) {
    final white = names[g.whiteId]?.name ?? tx('Weiß', 'White');
    final black = names[g.blackId]?.name ?? tx('Schwarz', 'Black');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameAnalysisPage(
          id: 'online-${g.id}',
          game: replayGame(ChessPosition.initialFen, g.moves),
          white: white,
          black: black,
          subtitle: '${g.result ?? ''} · ${_date(g.createdAt)}',
          flipped: g.blackId == widget.player.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _fresh ?? widget.player;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(p.name, style: AppText.display(20), overflow: TextOverflow.ellipsis),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          LuxuryCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                OnlineAvatar(profile: p, size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${p.name}${p.country == null ? '' : ' ${countryFlag(p.country)}'}',
                          style: AppText.display(22), maxLines: 1, overflow: TextOverflow.ellipsis),
                      PlayerRatingText(
                        key: const Key('player_ratings'),
                        playerId: p.id,
                        after: ' · ${gamesText(p.gamesPlayed)}',
                        maxLines: 2,
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                      if (p.bio.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(p.bio, key: const Key('player_bio'), style: const TextStyle(fontStyle: FontStyle.italic)),
                      ],
                      if (openingById(p.favoriteOpening) case final o?) ...[
                        const SizedBox(height: 4),
                        Text(
                          tx('Lieblingseröffnung: ${o.name}', 'Favourite opening: ${o.name}'),
                          key: const Key('player_opening'),
                          style: TextStyle(color: AppColors.gold, fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(tx('Letzte Partien', 'Recent games')),
          const SizedBox(height: 8),
          FutureBuilder(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) {
                return Text(snap.error.toString(), style: TextStyle(color: AppColors.textMuted));
              }
              if (!snap.hasData) {
                return Center(child: CircularProgressIndicator(color: AppColors.gold));
              }
              final (games, names) = snap.data!;
              if (games.isEmpty) {
                return Text(tx('Noch keine beendeten Partien.', 'No finished games yet.'),
                    style: TextStyle(color: AppColors.textMuted));
              }
              // Eigene Bilanz gegen diesen Spieler (aus seinen letzten Partien).
              final myId = OnlineService.instance.ready ? OnlineService.instance.api.userId : null;
              var w = 0, d = 0, l = 0;
              if (myId != null && myId != widget.player.id) {
                for (final g in games) {
                  if (g.opponentOf(widget.player.id) != myId) continue;
                  switch (g.scoreFor(myId)) {
                    case 1:
                      w++;
                    case 0.5:
                      d++;
                    case 0:
                      l++;
                  }
                }
              }
              return Column(
                children: [
                  if (w + d + l > 0) ...[
                    LuxuryCard(
                      key: const Key('player_vs_me'),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Icon(Icons.compare_arrows, color: AppColors.gold),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(tx('Deine Bilanz gegen ${p.name}', 'Your record vs ${p.name}'),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          Text(tx('$w S · $d R · $l N', '$w W · $d D · $l L'),
                              style: AppText.display(14, weight: 700)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  for (final g in games) ...[
                    _gameRow(g, names),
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

  Widget _gameRow(OnlineGame g, Map<String, OnlineProfile> names) {
    final white = g.whiteId == widget.player.id;
    final opp = names[white ? g.blackId : g.whiteId]?.name ?? '?';
    final score = g.result == '1/2-1/2'
        ? 0.5
        : ((g.result == '1-0') == white ? 1.0 : 0.0);
    final (label, color) = switch (score) {
      1.0 => (tx('Sieg', 'Win'), const Color(0xFF7FB77E)),
      0.5 => (tx('Remis', 'Draw'), AppColors.textMuted),
      _ => (tx('Niederlage', 'Loss'), const Color(0xFFE07A6A)),
    };
    return LuxuryCard(
      key: Key('player_game_${g.id}'),
      onTap: g.moves.isEmpty ? null : () => _analyse(g, names),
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
                Text(tx('gegen $opp', 'vs $opp'),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  '${g.timeLabel} · ${_date(g.createdAt)}${g.arenaId != null ? ' · Arena' : ''}',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
              if (g.ratingChangeFor(widget.player.id) case final c?)
                Text(ltr(c > 0 ? '+$c' : '$c'),
                    key: Key('player_change_${g.id}'),
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
          if (g.moves.isNotEmpty) Icon(Icons.chevron_right, color: AppColors.gold),
        ],
      ),
    );
  }
}

/// Zwei überlappende Spielerbilder (Weiß vorne links, Schwarz dahinter).
class _AvatarPair extends StatelessWidget {
  const _AvatarPair(this.white, this.black);

  final OnlineProfile? white;
  final OnlineProfile? black;

  @override
  Widget build(BuildContext context) {
    Widget one(OnlineProfile? p) => p == null
        ? Icon(Icons.visibility_outlined, color: AppColors.gold)
        : DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface, width: 2),
            ),
            child: OnlineAvatar(profile: p, size: 28),
          );
    return SizedBox(
      width: 50,
      height: 32,
      child: Stack(
        children: [
          Positioned(left: 18, top: 0, child: one(black)),
          Positioned(left: 0, top: 0, child: one(white)),
        ],
      ),
    );
  }
}
