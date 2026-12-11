import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../storage/app_data.dart';
import '../tournament/tournament_core.dart';
import '../tournament/tournament_view.dart';
import 'career_content.dart';
import 'career_service.dart';

/// Karrieremodus (offline): vom Amateur zum virtuellen CV-Großmeister.
class CareerPage extends StatelessWidget {
  const CareerPage({super.key, this.pushed = false});

  /// Von der Startseite geöffnet (mit Zurück-Pfeil).
  final bool pushed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CareerService.instance,
      builder: (context, _) {
        final c = CareerService.instance;
        return RoyalScaffold(
          appBar: pushed ? AppBar(title: Text(tx('Karriere', 'Career'))) : null,
          child: c.started ? _CareerHub(c) : const _CareerIntro(),
        );
      },
    );
  }
}

class _CareerIntro extends StatelessWidget {
  const _CareerIntro();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      children: [
        PageHeader(
          overline: 'Career World',
          title: tx('Karriere', 'Career'),
          subtitle: tx(
            'Dein Weg vom Amateur zum virtuellen Großmeister.',
            'Your path from amateur to virtual grandmaster.',
          ),
        ),
        const SizedBox(height: 20),
        LuxuryCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in [
                tx(
                  '🎯 Erstelle deinen Spieler und starte als Amateur.',
                  '🎯 Create your player and start as an amateur.',
                ),
                tx(
                  '🏆 Spiele Turniere vom Verein bis zum Weltfinale, gegen 40 Computerspieler mit Namen und Charakter.',
                  '🏆 Play tournaments from club level to the world final, against 40 computer players with names and character.',
                ),
                tx(
                  '🌍 Steige in der virtuellen Weltrangliste auf, finde Rivalen und Sponsoren.',
                  '🌍 Climb the virtual world ranking, meet rivals and sponsors.',
                ),
                tx(
                  '📅 Plane deine Wochen: Training, Erholung, Interviews.',
                  '📅 Plan your weeks: training, rest, interviews.',
                ),
                tx(
                  'ℹ️ Alles offline. Titel und Taler sind virtuell (CV-Titel, keine FIDE-Titel, kein echtes Geld).',
                  'ℹ️ Fully offline. Titles and coins are virtual (CV titles, not FIDE titles, no real money).',
                ),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(line),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GoldButton(
          key: const Key('career_start'),
          label: tx('Karriere starten', 'Start career'),
          icon: Icons.play_arrow,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const CareerCreatePage()),
          ),
        ),
        const SizedBox(height: 22),
        SectionHeader(tx('Dein Weg nach oben', 'Your way to the top')),
        const SizedBox(height: 12),
        const _TitlePath(),
        const SizedBox(height: 22),
        SectionHeader(
          tx('Sie warten schon auf dich', 'They are waiting for you'),
        ),
        const SizedBox(height: 12),
        TileGrid(
          minTileWidth: 200,
          children: [
            for (final n in [npcPlayers[1], npcPlayers[19], npcPlayers.last])
              _NpcCard(n),
          ],
        ),
      ],
    );
  }
}

class _TitlePath extends StatelessWidget {
  const _TitlePath();

  @override
  Widget build(BuildContext context) {
    final steps = [
      for (final t in careerTitles)
        (t.label, t.minPeak == 0 ? tx('Start', 'Start') : '${t.minPeak}'),
      (worldChampionTitle, tx('Weltfinale', 'World final')),
    ];
    return LuxuryCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Wrap(
        spacing: 6,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GoldIconBadge(
                  i == steps.length - 1
                      ? Icons.emoji_events
                      : (i == 0
                            ? Icons.person_outline
                            : Icons.military_tech_outlined),
                  size: 40,
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 92,
                  child: Text(
                    steps[i].$1,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  steps[i].$2,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                ),
              ],
            ),
            if (i < steps.length - 1)
              Icon(
                Icons.arrow_forward_ios,
                size: 12,
                color: AppColors.gold.withValues(alpha: 0.6),
              ),
          ],
        ],
      ),
    );
  }
}

class _NpcCard extends StatelessWidget {
  const _NpcCard(this.n);
  final NpcPlayer n;

  @override
  Widget build(BuildContext context) => LuxuryCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.gold.withValues(alpha: 0.2),
              child: Text(
                n.name.substring(0, 1),
                style: AppText.display(16, weight: 700),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                n.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${n.country} · ${n.rating} · ${n.personality.label}',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          '„${n.personality.quote}“',
          style: const TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic),
        ),
      ],
    ),
  );
}

/// Spieler erstellen.
class CareerCreatePage extends StatefulWidget {
  const CareerCreatePage({super.key});

  @override
  State<CareerCreatePage> createState() => _CareerCreatePageState();
}

class _CareerCreatePageState extends State<CareerCreatePage> {
  late final _name = TextEditingController(text: AppData.instance.profile.name);
  String _country = 'DE';
  CareerStyle _style = CareerStyle.allrounder;

  static const _countries = [
    'DE',
    'AT',
    'CH',
    'NL',
    'FR',
    'IT',
    'ES',
    'PL',
    'TR',
    'GB',
    'US',
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Neuer Spieler', 'New player'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          TextField(
            key: const Key('career_name'),
            controller: _name,
            decoration: InputDecoration(
              labelText: tx('Spielername', 'Player name'),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(tx('Land', 'Country')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final c in _countries)
                ChoiceChip(
                  label: Text(c),
                  selected: _country == c,
                  onSelected: (_) => setState(() => _country = c),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SectionHeader(tx('Spielstil', 'Playing style')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final s in CareerStyle.values)
                ChoiceChip(
                  key: Key('style_${s.name}'),
                  label: Text(s.label),
                  selected: _style == s,
                  onSelected: (_) => setState(() => _style = s),
                ),
            ],
          ),
          const SizedBox(height: 24),
          GoldButton(
            key: const Key('career_create'),
            label: tx('Los geht’s', 'Let’s go'),
            icon: Icons.check,
            onPressed: () async {
              await CareerService.instance.create(
                name: _name.text,
                country: _country,
                style: _style,
              );
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

String coins(int n) => tx('$n Taler', '$n coins');

class _CareerHub extends StatelessWidget {
  const _CareerHub(this.c);

  final CareerService c;

  Widget _stat(String label, String value, {Key? key}) => Expanded(
    child: Column(
      children: [
        Text(value, key: key, style: AppText.display(18, weight: 700)),
        Text(
          label,
          style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
        ),
      ],
    ),
  );

  Widget _bar(String label, int v) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(label, style: const TextStyle(fontSize: 12.5)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: v / 100,
              minHeight: 7,
              color: AppColors.gold,
              backgroundColor: AppColors.track,
            ),
          ),
        ),
        SizedBox(width: 36, child: Text('$v', textAlign: TextAlign.right)),
      ],
    ),
  );

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final next = c.nextTitle;
    final t = c.active;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      children: [
        PageHeader(
          overline: tx(
            'Saison ${c.season} · Woche ${c.week}/${CareerService.weeksPerSeason}',
            'Season ${c.season} · week ${c.week}/${CareerService.weeksPerSeason}',
          ),
          title: c.name,
          subtitle: '${c.titleLabel} · ${c.country} · ${c.style.label}',
        ),
        const SizedBox(height: 16),
        LuxuryCard(
          key: const Key('career_status'),
          child: Column(
            children: [
              Row(
                children: [
                  _stat(
                    tx('Wertung', 'Rating'),
                    '${c.rating}',
                    key: const Key('career_rating'),
                  ),
                  _stat(tx('Weltrang', 'World rank'), '${c.worldRank}'),
                  _stat(
                    tx('Taler', 'Coins'),
                    '${c.money}',
                    key: const Key('career_money'),
                  ),
                  _stat(tx('Ruhm', 'Fame'), '${c.fame}'),
                ],
              ),
              const SizedBox(height: 8),
              _bar(tx('Energie', 'Energy'), c.energy),
              _bar('Form', c.form),
              if (next != null) ...[
                const SizedBox(height: 10),
                Text(
                  tx(
                    'Nächster Titel: ${next.label} ab Wertung ${next.minPeak}',
                    'Next title: ${next.label} at rating ${next.minPeak}',
                  ),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (t != null) ...[
          SectionHeader(tx('Laufendes Turnier', 'Current tournament')),
          const SizedBox(height: 8),
          FeatureTile(
            key: const Key('career_active'),
            title: t.name,
            subtitle: tx(
              'Runde ${t.currentRound}/${t.totalRounds} · Platz ${t.myPlace}',
              'Round ${t.currentRound}/${t.totalRounds} · place ${t.myPlace}',
            ),
            icon: Icons.flag,
            onTap: () => _open(context, const CareerTournamentPage()),
          ),
        ] else ...[
          SectionHeader(
            tx('Turniere dieser Saison', 'Tournaments this season'),
          ),
          const SizedBox(height: 8),
          for (final e in careerCalendar) ...[
            _EventTile(c, e),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 10),
          SectionHeader(
            tx('Oder: Woche anders nutzen', 'Or: use the week differently'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in WeekAction.values)
                Tooltip(
                  message: a.effect,
                  child: ActionChip(
                    key: Key('week_${a.name}'),
                    avatar: Icon(
                      _actionIcon(a),
                      size: 18,
                      color: AppColors.gold,
                    ),
                    label: Text(a.label),
                    onPressed: () async {
                      final msg = await c.doWeekAction(a);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(msg ?? '${a.label}: ${a.effect}'),
                          ),
                        );
                      }
                    },
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        if (c.news.isNotEmpty) ...[
          SectionHeader(tx('Schlagzeilen', 'Headlines')),
          const SizedBox(height: 8),
          for (final n in c.news.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '📰 ${n.text}',
                style: const TextStyle(fontSize: 13.5),
              ),
            ),
          const SizedBox(height: 10),
        ],
        TileGrid(
          children: [
            for (final (title, sub, icon, page) in [
              (
                tx('Weltrangliste', 'World ranking'),
                tx('Virtuell, 41 Spieler', 'Virtual, 41 players'),
                Icons.public,
                const RankingPage() as Widget,
              ),
              (
                tx('Rivalen', 'Rivals'),
                tx('Deine härtesten Gegner', 'Your toughest opponents'),
                Icons.sports_kabaddi_outlined,
                const RivalsPage(),
              ),
              (
                tx('Sponsoren', 'Sponsors'),
                tx(
                  'Virtuelle Partner und Prämien',
                  'Virtual partners and rewards',
                ),
                Icons.handshake_outlined,
                const SponsorsPage(),
              ),
              (
                tx('Karrierebilanz', 'Career record'),
                tx(
                  'Turniere, Siege, Preisgeld, Nachrichten',
                  'Tournaments, wins, prize money, news',
                ),
                Icons.leaderboard_outlined,
                const CareerRecordPage(),
              ),
            ])
              FeatureTile(
                title: title,
                subtitle: sub,
                icon: icon,
                onTap: () => _open(context, page),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          key: const Key('career_reset'),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(tx('Karriere neu beginnen?', 'Restart career?')),
                content: Text(
                  tx(
                    'Dein Karrierestand wird gelöscht. Deine normalen Partien bleiben.',
                    'Your career progress will be deleted. Your normal games stay.',
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(tx('Abbrechen', 'Cancel')),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(tx('Neu beginnen', 'Restart')),
                  ),
                ],
              ),
            );
            if (ok == true) await c.reset();
          },
          child: Text(
            tx('Karriere neu beginnen', 'Restart career'),
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

IconData _actionIcon(WeekAction a) => switch (a) {
  WeekAction.training => Icons.fitness_center,
  WeekAction.rest => Icons.bedtime_outlined,
  WeekAction.media => Icons.mic_none,
  WeekAction.coach => Icons.school_outlined,
  WeekAction.simul => Icons.groups_outlined,
};

class _EventTile extends StatelessWidget {
  const _EventTile(this.c, this.e);

  final CareerService c;
  final CareerEvent e;

  @override
  Widget build(BuildContext context) {
    final blocker = c.entryBlocker(e);
    final played = c.results
        .where((r) => r.season == c.season && r.eventId == e.id)
        .firstOrNull;
    final games = e.format == TournamentFormat.arena
        ? tx('${e.rounds} Partien', '${e.rounds} games')
        : tx('${e.rounds} Runden', '${e.rounds} rounds');
    return LuxuryCard(
      key: Key('event_${e.id}'),
      onTap: blocker != null
          ? null
          : () async {
              await c.enter(e);
              if (context.mounted) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CareerTournamentPage(),
                  ),
                );
              }
            },
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(
            blocker == null ? Icons.emoji_events_outlined : Icons.lock_outline,
            color: blocker == null ? AppColors.gold : AppColors.textMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${e.tier.label} · ${e.format.label} · $games · ${tx('Startgeld', 'Entry')} '
                  '${e.entryFee} · ${tx('1. Preis', '1st prize')} ${e.prizes.first}',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                if (played != null)
                  Text(
                    tx(
                      'Gespielt: Platz ${played.place}',
                      'Played: place ${played.place}',
                    ),
                    style: TextStyle(color: AppColors.gold, fontSize: 12),
                  )
                else if (blocker != null)
                  Text(
                    blocker,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Laufendes Karriere-Turnier.
class CareerTournamentPage extends StatelessWidget {
  const CareerTournamentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CareerService.instance,
      builder: (context, _) {
        final c = CareerService.instance;
        final t = c.active;
        final last = c.results.isEmpty ? null : c.results.last;
        return RoyalScaffold(
          appBar: AppBar(
            title: Text(
              t?.name ?? tx('Turnier', 'Tournament'),
              style: AppText.display(20),
            ),
            centerTitle: true,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: t == null
                ? [
                    PageHeader(
                      overline: tx('Turnier beendet', 'Tournament finished'),
                      title: last == null
                          ? '–'
                          : tx(
                              'Platz ${last.place} von ${last.field}',
                              'Place ${last.place} of ${last.field}',
                            ),
                      subtitle: last == null
                          ? ''
                          : tx(
                              '${formatPoints(last.points)} Punkte · ${coins(last.prize)}',
                              '${formatPoints(last.points)} points · ${coins(last.prize)}',
                            ),
                    ),
                    const SizedBox(height: 16),
                    for (final n in c.news.take(4))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('📰 ${n.text}'),
                      ),
                    const SizedBox(height: 16),
                    GoldButton(
                      key: const Key('tournament_done'),
                      label: tx('Zurück zur Karriere', 'Back to career'),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ]
                : [
                    Text(
                      '${t.format.label}: ${t.format.description}',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (c.nextOpponent case final o?) ...[
                      LuxuryCard(
                        key: const Key('next_opponent'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.format == TournamentFormat.arena
                                  ? tx(
                                      'Partie ${t.arenaGames + 1} von ${t.totalRounds}',
                                      'Game ${t.arenaGames + 1} of ${t.totalRounds}',
                                    )
                                  : tx(
                                      'Runde ${t.currentRound} von ${t.totalRounds}',
                                      'Round ${t.currentRound} of ${t.totalRounds}',
                                    ),
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${o.name} (${c.npcRating(o.id)}) · ${o.country}',
                              style: AppText.display(18, weight: 700),
                            ),
                            Text(
                              '${o.personality.label}: „${o.personality.quote}“',
                              style: const TextStyle(fontSize: 13),
                            ),
                            if (o.id == c.rivalId)
                              Text(
                                tx('⚔️ Dein Rivale!', '⚔️ Your rival!'),
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            const SizedBox(height: 4),
                            Text(
                              '${tx('Du spielst', 'You play')} ${t.myColor?.label ?? ''} · '
                              '${tx('Computer-Stufe', 'Computer level')} ${levelForRating(c.npcRating(o.id))}',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GoldButton(
                              key: const Key('play_round'),
                              label: tx('Partie spielen', 'Play the game'),
                              icon: Icons.play_arrow,
                              onPressed: () => playTournamentGame(
                                context,
                                tournament: t,
                                title: t.name,
                                onResult: c.recordGame,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    StandingsTable(tournament: t),
                    const SizedBox(height: 12),
                    MyGamesList(tournament: t),
                    const SizedBox(height: 16),
                    TextButton(
                      key: const Key('withdraw'),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(tx('Turnier aufgeben?', 'Withdraw?')),
                            content: Text(
                              tx(
                                'Die restlichen Partien zählen als verloren.',
                                'The remaining games count as lost.',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(
                                  tx('Weiterspielen', 'Keep playing'),
                                ),
                              ),
                              TextButton(
                                key: const Key('withdraw_ok'),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(tx('Aufgeben', 'Withdraw')),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) await c.withdraw();
                      },
                      child: Text(
                        tx('Turnier aufgeben', 'Withdraw from tournament'),
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ],
          ),
        );
      },
    );
  }
}

class RankingPage extends StatelessWidget {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = CareerService.instance;
    final list = c.ranking();
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Weltrangliste', 'World ranking'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        itemCount: list.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                tx(
                  'Virtuelle ChessVerse-Weltrangliste (Karriere-Wertung). Keine echte FIDE-Liste.',
                  'Virtual ChessVerse world ranking (career rating). Not a real FIDE list.',
                ),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
            );
          }
          final e = list[i - 1];
          final style = TextStyle(
            fontWeight: e.isMe ? FontWeight.w800 : FontWeight.w500,
            color: e.isMe ? AppColors.gold : AppColors.text,
          );
          return Padding(
            key: e.isMe ? const Key('rank_me') : null,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(width: 34, child: Text('$i', style: style)),
                Expanded(child: Text('${e.name} · ${e.country}', style: style)),
                Text('${e.rating}', style: style),
              ],
            ),
          );
        },
      ),
    );
  }
}

class RivalsPage extends StatelessWidget {
  const RivalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = CareerService.instance;
    final rival = c.rivalId == null ? null : npcById(c.rivalId!);
    final list = c.toughestOpponents;
    String rec(List<int> h) => tx(
      '${h[0]} S · ${h[1]} R · ${h[2]} N',
      '${h[0]} W · ${h[1]} D · ${h[2]} L',
    );
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Rivalen', 'Rivals'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          if (rival != null)
            LuxuryCard(
              key: const Key('rival_card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx('Dein Rivale', 'Your rival'),
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  Text(
                    '${rival.name} · ${rival.country}',
                    style: AppText.display(20, weight: 700),
                  ),
                  Text(
                    '${tx('Wertung', 'Rating')} ${c.npcRating(rival.id)} · ${rival.personality.label}',
                  ),
                  Text('„${rival.personality.quote}“'),
                  const SizedBox(height: 6),
                  Text(rec(c.headToHead[rival.id] ?? const [0, 0, 0])),
                ],
              ),
            ),
          const SizedBox(height: 16),
          SectionHeader(tx('Direkter Vergleich', 'Head to head')),
          const SizedBox(height: 8),
          if (list.isEmpty)
            Text(
              tx('Noch keine Turnierpartien.', 'No tournament games yet.'),
              style: TextStyle(color: AppColors.textMuted),
            ),
          for (final e in list)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('${e.key.name} (${c.npcRating(e.key.id)})'),
                  ),
                  Text(rec(e.value)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class SponsorsPage extends StatelessWidget {
  const SponsorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CareerService.instance,
      builder: (context, _) {
        final c = CareerService.instance;
        return RoyalScaffold(
          appBar: AppBar(
            title: Text(
              tx('Sponsoren', 'Sponsors'),
              style: AppText.display(20),
            ),
            centerTitle: true,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Text(
                tx(
                  'Erfundene Sponsoren, virtuelle Taler. Höchstens ${CareerService.maxSponsors} gleichzeitig. '
                      'Sie zahlen pro Turnier und extra bei einem Sieg.',
                  'Fictional sponsors, virtual coins. At most ${CareerService.maxSponsors} at once. '
                      'They pay per tournament and extra for a win.',
                ),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              for (final s in sponsors) ...[
                LuxuryCard(
                  key: Key('sponsor_${s.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              s.pitch,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                            Text(
                              tx(
                                '${coins(s.perEvent)} je Turnier, +${s.winBonus} bei Sieg · ab Ruhm ${s.minFame}',
                                '${coins(s.perEvent)} per event, +${s.winBonus} for a win · from fame ${s.minFame}',
                              ),
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (c.activeSponsors.contains(s.id))
                        TextButton(
                          onPressed: () => c.dropSponsor(s),
                          child: Text(tx('Beenden', 'End')),
                        )
                      else
                        TextButton(
                          key: Key('sign_${s.id}'),
                          onPressed:
                              c.fame >= s.minFame &&
                                  c.activeSponsors.length <
                                      CareerService.maxSponsors
                              ? () async {
                                  final msg = await c.signSponsor(s);
                                  if (msg != null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(msg)),
                                    );
                                  }
                                }
                              : null,
                          child: Text(tx('Unterschreiben', 'Sign')),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}

class CareerRecordPage extends StatelessWidget {
  const CareerRecordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = CareerService.instance;
    final r = c.record;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Karrierebilanz', 'Career record'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          LuxuryCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.titleLabel, style: AppText.display(20, weight: 700)),
                Text(
                  tx(
                    'Beste Wertung: ${c.peakRating}',
                    'Peak rating: ${c.peakRating}',
                  ),
                ),
                Text(
                  tx(
                    'Turniere: ${c.tournamentsPlayed} · Siege: ${c.tournamentWins}',
                    'Tournaments: ${c.tournamentsPlayed} · wins: ${c.tournamentWins}',
                  ),
                  key: const Key('record_summary'),
                ),
                Text(
                  tx(
                    'Partien: ${r[0]} Siege, ${r[1]} Remis, ${r[2]} Niederlagen',
                    'Games: ${r[0]} wins, ${r[1]} draws, ${r[2]} losses',
                  ),
                ),
                Text(
                  tx(
                    'Preisgeld gesamt: ${coins(c.totalPrize)}',
                    'Total prize money: ${coins(c.totalPrize)}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (c.results.isNotEmpty) ...[
            SectionHeader(tx('Turniere', 'Tournaments')),
            const SizedBox(height: 8),
            for (final res in c.results.reversed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  'S${res.season} · ${eventById(res.eventId)?.name ?? res.eventId}: '
                  '${tx('Platz', 'place')} ${res.place}/${res.field}, ${formatPoints(res.points)} ${tx('Pkt.', 'pts')}'
                  '${res.prize > 0 ? ', ${coins(res.prize)}' : ''}',
                ),
              ),
            const SizedBox(height: 16),
          ],
          SectionHeader(tx('Alle Nachrichten', 'All news')),
          const SizedBox(height: 8),
          for (final n in c.news)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'S${n.season} W${n.week} · ${n.text}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            tx(
              'Alle Titel sind virtuelle ChessVerse-Titel (CV) und keine offiziellen Titel des Weltschachbunds FIDE.',
              'All titles are virtual ChessVerse (CV) titles, not official titles of the world chess federation FIDE.',
            ),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
