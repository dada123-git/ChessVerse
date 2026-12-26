import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/analysis_widgets.dart';
import '../profile/profile_page.dart' show BalanceRow, StatCard;
import '../rating/rating_book.dart';
import '../rating/rating_widgets.dart' show gamesText;
import 'online_api.dart';
import 'online_service.dart';
import 'online_social_page.dart';
import 'player_ratings.dart';

/// Bilanz: Siege, Remis, Niederlagen.
class OnlineScore {
  int wins = 0;
  int draws = 0;
  int losses = 0;
  int get games => wins + draws + losses;

  /// Punkte in Prozent (Sieg 1, Remis ½), 0 ohne Partien.
  int get percent => games == 0 ? 0 : ((wins + draws / 2) * 100 / games).round();

  void add(double score) {
    if (score == 1) {
      wins++;
    } else if (score == 0.5) {
      draws++;
    } else {
      losses++;
    }
  }

  String get short => tx('$wins S · $draws R · $losses N', '$wins W · $draws D · $losses L');
}

/// Bedenkzeit-Gruppe wie üblich: geschätzte Dauer = Grundzeit + 40 × Zuschlag.
enum OnlineSpeed {
  bullet('Bullet', 'Bullet'),
  blitz('Blitz', 'Blitz'),
  rapid('Rapid', 'Rapid'),
  daily('Fernschach', 'Daily');

  const OnlineSpeed(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);

  static OnlineSpeed of(OnlineGame g) {
    if (g.isDaily) return daily;
    final s = g.initialMs ~/ 1000 + 40 * (g.incrementMs ~/ 1000);
    if (s < 180) return bullet;
    if (s < 600) return blitz; // wie RatingCategory.forTime
    return rapid;
  }
}

/// Alles, was die Statistik-Seite zeigt – aus den beendeten Partien berechnet.
class OnlineStats {
  OnlineStats._();

  final total = OnlineScore();
  final asWhite = OnlineScore();
  final asBlack = OnlineScore();
  final bySpeed = <OnlineSpeed, OnlineScore>{};

  /// Gegner-ID -> Bilanz, nach Zahl der Partien sortiert.
  final vs = <String, OnlineScore>{};

  /// Je Bedenkzeit: Wertung nach jeder gewerteten Partie, älteste zuerst.
  final ratings = <RatingCategory, List<int>>{};

  /// Längste Siegesserie und aktuelle Serie (Siege in Folge bis heute).
  int bestStreak = 0;
  int currentStreak = 0;

  /// Stärkster besiegter Gegner (Wertung vor der Partie), null = keiner bekannt.
  int? bestWinRating;
  String? bestWinId;

  List<String> get opponents =>
      vs.keys.toList()..sort((a, b) {
        final d = vs[b]!.games.compareTo(vs[a]!.games);
        return d != 0 ? d : vs[b]!.percent.compareTo(vs[a]!.percent);
      });

  /// [games] in beliebiger Reihenfolge; gezählt werden nur beendete Partien von [me].
  static OnlineStats compute(Iterable<OnlineGame> games, String me) {
    final st = OnlineStats._();
    final list = [
      for (final g in games)
        if (g.status == OnlineGameStatus.finished && g.scoreFor(me) != null) g,
    ]..sort((a, b) => (a.endedAt ?? a.createdAt ?? DateTime(0))
        .compareTo(b.endedAt ?? b.createdAt ?? DateTime(0)));
    var run = 0;
    for (final g in list) {
      final s = g.scoreFor(me)!;
      st.total.add(s);
      (g.isWhite(me)! ? st.asWhite : st.asBlack).add(s);
      st.bySpeed.putIfAbsent(OnlineSpeed.of(g), OnlineScore.new).add(s);
      final opp = g.opponentOf(me);
      if (opp != null) st.vs.putIfAbsent(opp, OnlineScore.new).add(s);
      final r = g.ratingAfterFor(me);
      if (r != null) st.ratings.putIfAbsent(g.category, () => []).add(r);
      run = s == 1 ? run + 1 : 0;
      if (run > st.bestStreak) st.bestStreak = run;
      if (s == 1 && opp != null) {
        final after = g.ratingAfterFor(opp);
        final change = g.ratingChangeFor(opp);
        if (after != null && change != null) {
          final before = after - change;
          if (st.bestWinRating == null || before > st.bestWinRating!) {
            st.bestWinRating = before;
            st.bestWinId = opp;
          }
        }
      }
    }
    st.currentStreak = run;
    return st;
  }
}

/// Meine Online-Statistik: Wertungsverlauf, Bilanz nach Farbe/Bedenkzeit, gegen einzelne Gegner.
class OnlineStatsPage extends StatefulWidget {
  const OnlineStatsPage({super.key});

  /// So viele Partien werden höchstens geladen.
  static const gameLimit = 200;

  @override
  State<OnlineStatsPage> createState() => _OnlineStatsPageState();
}

class _OnlineStatsPageState extends State<OnlineStatsPage> {
  late Future<(OnlineProfile, OnlineStats, Map<String, OnlineProfile>)> _future = _load();

  Future<(OnlineProfile, OnlineStats, Map<String, OnlineProfile>)> _load() async {
    final api = OnlineService.instance.api;
    final me = await api.myProfile();
    final games = await api.playerGames(me.id, limit: OnlineStatsPage.gameLimit);
    final st = OnlineStats.compute(games, me.id);
    final ids = st.vs.keys.toSet();
    final names = ids.isEmpty ? <String, OnlineProfile>{} : {for (final p in await api.profilesByIds(ids)) p.id: p};
    return (me, st, names);
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(title: Text(tx('Online-Statistik', 'Online statistics')), centerTitle: true),
      child: FutureBuilder(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(snap.error.toString(), textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted)),
                    const SizedBox(height: 12),
                    TextButton(
                      key: const Key('ostats_retry'),
                      onPressed: () { final f = _load(); setState(() { _future = f; }); },
                      child: Text(tx('Nochmal versuchen', 'Try again')),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snap.hasData) return Center(child: CircularProgressIndicator(color: AppColors.gold));
          final (me, st, names) = snap.data!;
          return RefreshIndicator(
            color: AppColors.gold,
            onRefresh: () async {
              final f = _load();
              setState(() { _future = f; });
              await f;
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                PageHeader(
                  overline: tx('Online', 'Online'),
                  title: me.name,
                  subtitle: [
                    for (final c in RatingCategory.online)
                      if (st.ratings[c] case final r?)
                        tx('${c.label}-Elo ${r.last}', '${c.label} Elo ${r.last}'),
                    gamesText(me.gamesPlayed),
                  ].join(' · '),
                ),
                const SizedBox(height: 18),
                if (st.total.games == 0)
                  LuxuryCard(
                    key: const Key('ostats_empty'),
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      tx('Noch keine beendeten Online-Partien. Spiel eine Partie, dann füllt sich diese Seite.',
                          'No finished online games yet. Play a game and this page fills up.'),
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                else ...[
                  _summary(st),
                  const SizedBox(height: 24),
                  SectionHeader(tx('Wertungsverlauf', 'Rating history')),
                  const SizedBox(height: 12),
                  if (!st.ratings.values.any((r) => r.length >= 2))
                    Text(
                      tx('Der Verlauf erscheint ab zwei gewerteten Partien.',
                          'The history appears after two rated games.'),
                      style: TextStyle(color: AppColors.textMuted),
                    )
                  else
                    for (final MapEntry(key: cat, value: ratings) in st.ratings.entries)
                      if (ratings.length >= 2) ...[
                    LuxuryCard(
                      key: Key('ostats_chart_${cat.name}'),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(tx('${cat.label}-Elo', '${cat.label} Elo'),
                              style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          LineChart(values: ratings),
                          const SizedBox(height: 8),
                          Text(
                            tx(
                              'Tiefster Wert ${_min(ratings)} · höchster Wert ${_max(ratings)} · '
                                  '${ratings.length} Partien',
                              'Lowest ${_min(ratings)} · highest ${_max(ratings)} · '
                                  '${ratings.length} games',
                            ),
                            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 24),
                  SectionHeader(tx('Nach Farbe', 'By colour')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _scoreCard(tx('Mit Weiß', 'As White'), Icons.circle_outlined, st.asWhite, 'ostats_white')),
                      const SizedBox(width: 12),
                      Expanded(child: _scoreCard(tx('Mit Schwarz', 'As Black'), Icons.circle, st.asBlack, 'ostats_black')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(tx('Nach Bedenkzeit', 'By time control')),
                  const SizedBox(height: 12),
                  for (final sp in OnlineSpeed.values)
                    if (st.bySpeed[sp] != null) ...[
                      _row(Key('ostats_speed_${sp.name}'), sp.label, st.bySpeed[sp]!),
                      const SizedBox(height: 8),
                    ],
                  const SizedBox(height: 16),
                  SectionHeader(tx('Gegen einzelne Gegner', 'Against each opponent')),
                  const SizedBox(height: 12),
                  for (final id in st.opponents.take(30)) ...[
                    _row(
                      Key('ostats_vs_${names[id]?.name ?? id}'),
                      names[id]?.name ?? '?',
                      st.vs[id]!,
                      ratingsOf: names[id] == null ? null : id,
                      onTap: names[id] == null
                          ? null
                          : () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => OnlinePlayerPage(player: names[id]!))),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (st.total.games >= OnlineStatsPage.gameLimit)
                    Text(
                      tx('Gezählt sind deine letzten ${OnlineStatsPage.gameLimit} Partien.',
                          'Counting your last ${OnlineStatsPage.gameLimit} games.'),
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  static int _min(List<int> v) => v.reduce((a, b) => a < b ? a : b);
  static int _max(List<int> v) => v.reduce((a, b) => a > b ? a : b);

  Widget _summary(OnlineStats st) => LuxuryCard(
    key: const Key('ostats_summary'),
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _big('${st.total.games}', tx('Partien', 'Games')),
            _big('${st.total.percent} %', tx('Punkte', 'Score')),
            _big('${st.bestStreak}', tx('Beste Serie', 'Best streak')),
          ],
        ),
        const SizedBox(height: 12),
        BalanceRow(
          title: tx('Bilanz', 'Record'),
          icon: Icons.public,
          wins: st.total.wins,
          draws: st.total.draws,
          losses: st.total.losses,
        ),
        const SizedBox(height: 4),
        Text(st.total.short,
            key: const Key('ostats_total'),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        if (st.currentStreak >= 2)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              tx('🔥 ${st.currentStreak} Siege in Folge', '🔥 ${st.currentStreak} wins in a row'),
              style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600),
            ),
          ),
        if (st.bestWinRating != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              tx('Stärkster besiegter Gegner: Wertung ${st.bestWinRating}',
                  'Strongest opponent beaten: rating ${st.bestWinRating}'),
              key: const Key('ostats_best_win'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
      ],
    ),
  );

  Widget _big(String value, String label) => Expanded(
    child: Column(
      children: [
        Text(value, style: AppText.display(24, color: AppColors.gold)),
        Text(label, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
    ),
  );

  Widget _scoreCard(String title, IconData icon, OnlineScore s, String key) => StatCard(
    key: Key(key),
    title: title,
    icon: icon,
    lines: [
      (tx('Partien', 'Games'), s.games),
      (tx('Siege', 'Wins'), s.wins),
      (tx('Remis', 'Draws'), s.draws),
      (tx('Niederlagen', 'Losses'), s.losses),
      (tx('Punkte in %', 'Score in %'), s.percent),
    ],
  );

  Widget _row(Key key, String title, OnlineScore s, {String? ratingsOf, VoidCallback? onTap}) => LuxuryCard(
    key: key,
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              if (ratingsOf == null)
                Text(gamesText(s.games),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12))
              else
                PlayerRatingText(
                  playerId: ratingsOf,
                  after: ' · ${gamesText(s.games)}',
                  maxLines: 2,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(s.short, style: AppText.display(14, weight: 700)),
            Text('${s.percent} %', style: TextStyle(color: AppColors.gold, fontSize: 12)),
          ],
        ),
        if (onTap != null) Icon(Icons.chevron_right, color: AppColors.gold),
      ],
    ),
  );
}
