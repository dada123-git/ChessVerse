import 'package:material_ui/material_ui.dart';

import '../../core/widgets/royal_alert.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../achievements/achievements_page.dart';
import '../career/career_page.dart';
import '../online/online_hub_page.dart';
import '../online/online_page.dart';
import '../online/online_service.dart';
import '../profile/game_labels.dart';
import '../storage/app_data.dart';
import '../tournament/tournament_core.dart';
import '../tournament/tournament_view.dart';
import '../home/showcase_widgets.dart';
import 'competition_service.dart';

/// Wettkampfzentrum: Turniere, Bestenliste, Erfolge, Tagesziele, Online-Vorschau.
class CompetitionPage extends StatelessWidget {
  const CompetitionPage({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CompetitionService.instance,
      builder: (context, _) {
        final s = CompetitionService.instance;
        return RoyalScaffold(
          appBar: AppBar(
            title: Text(
              tx('Wettkampfzentrum', 'Competition centre'),
              style: AppText.display(20),
            ),
            centerTitle: true,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              PageHeader(
                overline: tx('Offline-Turniere', 'Offline tournaments'),
                title: tx('Wettkampf', 'Compete'),
                subtitle: tx(
                  'Turniere gegen Computerspieler mit Namen, lokale Bestenliste und Erfolge.',
                  'Tournaments against named computer players, local leaderboard and achievements.',
                ),
              ),
              const SizedBox(height: 16),
              _CompetitionHero(
                service: s,
                onNew: () => _open(context, const TournamentSetupPage()),
                onContinue: () =>
                    _open(context, const CompetitionTournamentPage()),
              ),
              const SizedBox(height: 12),
              TileGrid(
                minTileWidth: 210,
                children: [
                  FeatureTile(
                    key: const Key('comp_leaderboard'),
                    title: tx('Bestenliste', 'Leaderboard'),
                    subtitle: tx(
                      'Deine besten Turniere (lokal)',
                      'Your best tournaments (local)',
                    ),
                    icon: Icons.leaderboard_outlined,
                    onTap: () => _open(context, const LeaderboardPage()),
                  ),
                  FeatureTile(
                    key: const Key('comp_achievements'),
                    title: tx('Erfolge', 'Achievements'),
                    subtitle: tx(
                      'Abzeichen für Partien, Rätsel, Lernen und Turniere',
                      'Badges for games, puzzles, learning and tournaments',
                    ),
                    icon: Icons.military_tech_outlined,
                    onTap: () => _open(context, const AchievementsPage()),
                  ),
                  FeatureTile(
                    title: tx('Karriere', 'Career'),
                    subtitle: tx(
                      'Saisons, Weltrangliste, Rivalen',
                      'Seasons, world ranking, rivals',
                    ),
                    icon: Icons.workspace_premium_outlined,
                    onTap: () => _open(context, const CareerPage(pushed: true)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const DailyGoalsCard(),
              const SizedBox(height: 18),
              SectionHeader(tx('Online', 'Online')),
              const SizedBox(height: 8),
              LuxuryCard(
                key: const Key('comp_online'),
                onTap: () => _open(context, const OnlineHubPage()),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(Icons.public, color: AppColors.gold),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tx(
                          'Echte Gegner, Clans, Freunde, Chat, globale Rangliste',
                          'Real opponents, clans, friends, chat, global ranking',
                        ),
                      ),
                    ),
                    if (!OnlineService.instance.configured)
                      const SoonBadge()
                    else
                      Icon(Icons.chevron_right, color: AppColors.gold),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Kopf des Wettkampfzentrums: eigene Turnierbilanz und Start-Knopf.
class _CompetitionHero extends StatelessWidget {
  const _CompetitionHero({
    required this.service,
    required this.onNew,
    required this.onContinue,
  });

  final CompetitionService service;
  final VoidCallback onNew;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = service.active;
    final results = service.results;
    final wins = results.where((r) => r.place == 1).length;
    final best = results.isEmpty
        ? '–'
        : '${results.map((r) => r.place).reduce((a, b) => a < b ? a : b)}.';
    final String title;
    final String text;
    if (t != null) {
      title = t.name;
      text = tx(
        'Läuft · Platz ${t.myPlace} von ${t.entrants.length}',
        'Running · place ${t.myPlace} of ${t.entrants.length}',
      );
    } else if (results.isEmpty) {
      title = tx('Dein erstes Turnier', 'Your first tournament');
      text = tx(
        'Schweizer System, Rundenturnier oder Arena – gegen Computerspieler mit Namen.',
        'Swiss, round robin or arena – against named computer players.',
      );
    } else {
      title = tx(
        '${results.length} Turniere gespielt',
        '${results.length} tournaments played',
      );
      text = tx(
        'Schweizer System, Rundenturnier oder Arena',
        'Swiss, round robin or arena',
      );
    }
    return HeroBanner(
      overline: t != null
          ? tx('Aktuelles Turnier', 'Current tournament')
          : tx('Deine Turniere', 'Your tournaments'),
      title: title,
      text: text,
      stats: [
        StatCell(
          Icons.flag_outlined,
          '${results.length}',
          tx('Turniere', 'Events'),
        ),
        StatCell(
          Icons.emoji_events_outlined,
          '$wins',
          tx('Turniersiege', 'Wins'),
        ),
        StatCell(
          Icons.military_tech_outlined,
          best,
          tx('Bester Platz', 'Best place'),
        ),
      ],
      actions: [
        if (t != null)
          GoldButton(
            key: const Key('comp_active'),
            label: tx('Weiterspielen', 'Continue'),
            icon: Icons.play_arrow,
            onPressed: onContinue,
          )
        else
          GoldButton(
            key: const Key('comp_new'),
            label: tx('Turnier starten', 'Start a tournament'),
            icon: Icons.add,
            onPressed: onNew,
          ),
      ],
      side: const GoldIconBadge(Icons.emoji_events, size: 92),
      compactSide: true,
    );
  }
}

class TournamentSetupPage extends StatefulWidget {
  const TournamentSetupPage({super.key});

  @override
  State<TournamentSetupPage> createState() => _TournamentSetupPageState();
}

class _TournamentSetupPageState extends State<TournamentSetupPage> {
  TournamentFormat _format = TournamentFormat.swiss;
  int _players = 8;
  int _rounds = 4;
  FieldStrength _strength = FieldStrength.equal;

  @override
  Widget build(BuildContext context) {
    final rr = _format == TournamentFormat.roundRobin;
    final playerOptions = rr ? const [4, 6] : const [6, 8, 12];
    if (!playerOptions.contains(_players)) _players = playerOptions.last;
    final roundOptions = _format == TournamentFormat.arena
        ? const [3, 5, 8]
        : const [3, 4, 5];
    if (!roundOptions.contains(_rounds)) _rounds = roundOptions[1];
    Widget chips<T>(
      List<T> values,
      T selected,
      String Function(T) label,
      void Function(T) pick,
      String keyPrefix,
    ) => Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final v in values)
          ChoiceChip(
            key: Key('${keyPrefix}_$v'),
            label: Text(label(v)),
            selected: v == selected,
            onSelected: (_) => setState(() => pick(v)),
          ),
      ],
    );
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Neues Turnier', 'New tournament'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          SectionHeader(tx('Format', 'Format')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final f in TournamentFormat.values)
                ChoiceChip(
                  key: Key('format_${f.name}'),
                  label: Text(f.label),
                  selected: _format == f,
                  onSelected: (_) => setState(() => _format = f),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _format.description,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          SectionHeader(tx('Teilnehmer (mit dir)', 'Players (incl. you)')),
          const SizedBox(height: 8),
          chips<int>(
            playerOptions,
            _players,
            (v) => '$v',
            (v) => _players = v,
            'players',
          ),
          if (!rr) ...[
            const SizedBox(height: 16),
            SectionHeader(
              _format == TournamentFormat.arena
                  ? tx('Deine Partien', 'Your games')
                  : tx('Runden', 'Rounds'),
            ),
            const SizedBox(height: 8),
            chips<int>(
              roundOptions,
              _rounds,
              (v) => '$v',
              (v) => _rounds = v,
              'rounds',
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              tx(
                'Runden: ${_players - 1} (jeder gegen jeden)',
                'Rounds: ${_players - 1} (everyone plays everyone)',
              ),
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 16),
          SectionHeader(tx('Gegner', 'Opponents')),
          const SizedBox(height: 8),
          chips<FieldStrength>(
            FieldStrength.values,
            _strength,
            (v) => v.label,
            (v) => _strength = v,
            'strength',
          ),
          const SizedBox(height: 6),
          Text(
            tx(
              'Deine Spielstärke (geschätzt): ${AppData.instance.rating}',
              'Your playing strength (estimated): ${AppData.instance.rating}',
            ),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 24),
          GoldButton(
            key: const Key('comp_start'),
            label: tx('Turnier starten', 'Start tournament'),
            icon: Icons.play_arrow,
            onPressed: () async {
              await CompetitionService.instance.start(
                format: _format,
                players: _players,
                rounds: _rounds,
                strength: _strength,
              );
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const CompetitionTournamentPage(),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class CompetitionTournamentPage extends StatelessWidget {
  const CompetitionTournamentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CompetitionService.instance,
      builder: (context, _) {
        final s = CompetitionService.instance;
        final t = s.active;
        final last = s.results.isEmpty ? null : s.results.first;
        return RoyalScaffold(
          appBar: AppBar(
            title: Text(
              t?.name ?? tx('Turnier', 'Tournament'),
              style: AppText.display(20),
            ),
            centerTitle: true,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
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
                              '${formatPoints(last.points)} Punkte',
                              '${formatPoints(last.points)} points',
                            ),
                    ),
                    const SizedBox(height: 16),
                    GoldButton(
                      key: const Key('comp_done'),
                      label: tx('Zurück', 'Back'),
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
                    if (t.myPairing != null) ...[
                      LuxuryCard(
                        key: const Key('comp_next'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.format == TournamentFormat.arena
                                  ? tx(
                                      'Partie ${t.arenaGames + 1} von ${t.totalRounds} · Serie ${t.streakOf(Entrant.meId)}',
                                      'Game ${t.arenaGames + 1} of ${t.totalRounds} · streak ${t.streakOf(Entrant.meId)}',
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
                            Builder(
                              builder: (_) {
                                final o = t.entrant(
                                  t.myPairing!.opponentOf(Entrant.meId)!,
                                )!;
                                return Text(
                                  '${o.name} (${o.rating}) · ${tx('Stufe', 'level')} ${levelForRating(o.rating)} · '
                                  '${t.myColor?.label ?? ''}',
                                  style: AppText.display(17, weight: 700),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            GoldButton(
                              key: const Key('comp_play'),
                              label: tx('Partie spielen', 'Play the game'),
                              icon: Icons.play_arrow,
                              onPressed: () => playTournamentGame(
                                context,
                                tournament: t,
                                title: t.name,
                                onResult: s.recordGame,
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
                    const SizedBox(height: 12),
                    TextButton(
                      key: const Key('comp_withdraw'),
                      onPressed: () async {
                        final ok = await confirmRoyal(
                          context,
                          icon: Icons.flag_outlined,
                          title: tx('Turnier beenden?', 'End tournament?'),
                          content: tx(
                            'Alle noch offenen Partien zählen als verloren.',
                            'All remaining games count as lost.',
                          ),
                          yesLabel: tx('Beenden', 'End'),
                          noLabel: tx('Weiterspielen', 'Keep playing'),
                          yesKey: const Key('comp_withdraw_ok'),
                        );
                        if (ok) await s.withdraw();
                      },
                      child: Text(
                        tx(
                          'Turnier beenden (Rest verloren)',
                          'End tournament (rest lost)',
                        ),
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

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final list = CompetitionService.instance.leaderboard();
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Bestenliste', 'Leaderboard'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Text(
            tx(
              'Lokal auf diesem Gerät. Die weltweite Rangliste kommt mit den Online-Funktionen.',
              'Local on this device. The worldwide ranking comes with the online features.',
            ),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Text(
              tx('Noch keine Turniere gespielt.', 'No tournaments played yet.'),
              key: const Key('lb_empty'),
              style: TextStyle(color: AppColors.textMuted),
            ),
          for (var i = 0; i < list.length; i++)
            Padding(
              key: Key('lb_$i'),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(width: 30, child: Text('${i + 1}.')),
                  Expanded(
                    child: Text(
                      '${list[i].name} · ${list[i].format.label} · ${dateLabel(list[i].date)}',
                    ),
                  ),
                  Text(
                    tx(
                      'Platz ${list[i].place}/${list[i].field}',
                      'Place ${list[i].place}/${list[i].field}',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
