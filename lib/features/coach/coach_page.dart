import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../academy/academy_service.dart';
import '../academy/course_page.dart';
import '../board/game_page.dart';
import '../engine/chess_engine.dart';
import '../home/showcase_widgets.dart';
import '../puzzles/puzzle_page.dart';
import '../puzzles/puzzle_service.dart';
import '../storage/app_data.dart';
import 'chess_dna.dart';
import 'coach_service.dart';
import 'coaches.dart';
import 'coach_elo.dart';
import 'coach_insight.dart';
import 'dna_page.dart';
import 'practice_page.dart';

/// Second Chance öffnen (wird als erledigt markiert).
Future<void> openSecondChance(BuildContext context, SecondChance c) {
  final level = c.record.settings.computerLevel ?? 5;
  return Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => PracticePage(
      start: c.position,
      human: c.record.settings.humanColor,
      level: EngineLevel.all[(level - 1).clamp(0, 8)],
      bestHint: c.best,
      title: tx('Second Chance', 'Second Chance'),
      intro: tx(
        'In deiner Partie gegen Stufe $level hast du hier ${san(c.played)} gespielt '
            'und danach verloren. Spiel die Stellung nochmal – besser!',
        'In your game against level $level you played ${san(c.played)} here and '
            'lost afterwards. Play the position again – better!',
      ),
      onStarted: () => CoachService.instance.markChance(c),
    ),
  ));
}

/// Persönlicher Trainer.
class CoachPage extends StatelessWidget {
  const CoachPage({super.key});

  @override
  Widget build(BuildContext context) {
    final coach = CoachService.instance;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Persönlicher Trainer', 'Personal coach'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge([
          coach,
          AppData.instance,
          PuzzleService.instance,
          AcademyService.instance,
        ]),
        builder: (context, _) {
          final dna = computeDna();
          final plan = coach.dayPlan(dna: dna);
          final done = plan.where((p) => p.done).length;
          final week = coach.weekGoals();
          final chances = coach.secondChances(limit: 5);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              HeroBanner(
                key: const Key('coach_hero'),
                leading: CoachAvatar(coach.persona, size: 64),
                overline: tx('Dein Trainer', 'Your coach'),
                title: coach.persona.label,
                text: coach.persona.greeting(done, plan.length),
                stats: [
                  StatCell(Icons.task_alt, '$done/${plan.length}',
                      tx('Heute erledigt', 'Done today')),
                  StatCell(Icons.psychology_outlined, dna.style.label,
                      tx('Dein Stil', 'Your style')),
                ],
                actions: [
                  for (final p in Persona.values)
                    ChoiceChip(
                      key: Key('persona_${p.name}'),
                      label: Text(p.label),
                      selected: coach.persona == p,
                      onSelected: (_) => coach.setPersona(p),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(tx('Trainer-Stil: ${coach.persona.style}', 'Coach style: ${coach.persona.style}'),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
              const SizedBox(height: 12),
              _CoachProfileCard(persona: coach.persona, beaten: coach.beaten.contains(coach.persona.name)),
              const SizedBox(height: 20),
              SectionHeader(tx('Heute', 'Today')),
              const SizedBox(height: 10),
              for (final item in plan) ...[
                _PlanTile(item: item),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 14),
              LuxuryCard(
                key: const Key('coach_tip'),
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Icon(Icons.record_voice_over_outlined, color: AppColors.gold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(coach.persona.tipFor(dna.topMistake),
                        style: const TextStyle(fontSize: 14.5, height: 1.35)),
                  ),
                ]),
              ),
              if (coach.reports.isNotEmpty) ...[
                const SizedBox(height: 20),
                SectionHeader(tx('Dein Lernverlauf', 'Your progress')),
                const SizedBox(height: 10),
                _ProgressCard(service: coach),
              ],
              const SizedBox(height: 20),
              SectionHeader(tx('Diese Woche', 'This week')),
              const SizedBox(height: 10),
              LuxuryCard(
                key: const Key('week_goals'),
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  for (final g in week) ...[
                    Row(children: [
                      Expanded(child: Text(g.title)),
                      if (g.value >= g.target) ...[
                        Icon(Icons.check_circle, size: 16, color: AppColors.gold),
                        const SizedBox(width: 6),
                      ],
                      Text('${g.value}/${g.target}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: g.progress,
                        minHeight: 6,
                        color: AppColors.gold,
                        backgroundColor: AppColors.track,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ]),
              ),
              const SizedBox(height: 20),
              SectionHeader(tx('Dein Ziel', 'Your goal')),
              const SizedBox(height: 10),
              LuxuryCard(
                key: const Key('coach_goal'),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButton<CoachGoal>(
                      key: const Key('goal_select'),
                      value: coach.goal,
                      isExpanded: true,
                      items: [
                        for (final g in CoachGoal.values)
                          DropdownMenuItem(value: g, child: Text(g.label)),
                      ],
                      onChanged: (g) {
                        if (g != null) coach.setGoal(g);
                      },
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: coach.goal.progress,
                        minHeight: 8,
                        color: AppColors.gold,
                        backgroundColor: AppColors.track,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${(coach.goal.progress * 100).round()} %',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionHeader(tx('Mehr', 'More')),
              const SizedBox(height: 10),
              _LinkTile(
                key: const Key('open_dna'),
                icon: Icons.fingerprint,
                title: 'Chess DNA',
                subtitle: dna.hasData
                    ? tx('Dein Stil: ${dna.style.label}', 'Your style: ${dna.style.label}')
                    : tx('Dein Spielstil – nach ein paar Partien', 'Your playing style – after a few games'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const DnaPage()),
                ),
              ),
              const SizedBox(height: 8),
              _LinkTile(
                key: const Key('open_chances'),
                icon: Icons.replay_circle_filled_outlined,
                title: tx('Second Chance', 'Second Chance'),
                subtitle: chances.isEmpty
                    ? tx('Noch keine verlorenen, analysierten Partien',
                        'No lost, analysed games yet')
                    : tx('${chances.length} kritische Momente zum Nachspielen',
                        '${chances.length} critical moments to replay'),
                onTap: chances.isEmpty
                    ? null
                    : () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => SecondChanceListPage(chances: chances),
                        )),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.item});
  final PlanItem item;

  void _open(BuildContext context) {
    final nav = Navigator.of(context);
    switch (item.kind) {
      case PlanKind.dailyPuzzle:
        nav.push(MaterialPageRoute<void>(
            builder: (_) => const PuzzlePage(mode: PuzzleMode.daily)));
      case PlanKind.puzzles:
        nav.push(MaterialPageRoute<void>(
            builder: (_) => PuzzlePage(
                mode: PuzzleMode.training, filter: item.filter ?? PuzzleFilter.tactics)));
      case PlanKind.lesson:
        openLesson(context, item.lesson!);
      case PlanKind.game:
        nav.push(MaterialPageRoute<void>(
            builder: (_) => GamePage(computerLevel: EngineLevel.all[item.level! - 1])));
      case PlanKind.secondChance:
        openSecondChance(context, item.chance!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      key: Key('plan_${item.kind.name}'),
      padding: const EdgeInsets.all(14),
      onTap: () => _open(context),
      child: Row(children: [
        Icon(item.done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: item.done ? AppColors.gold : AppColors.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    decoration: item.done ? TextDecoration.lineThrough : null,
                  )),
              const SizedBox(height: 2),
              Text(item.subtitle,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: AppColors.textMuted),
      ]),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({super.key, required this.icon, required this.title,
      required this.subtitle, this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => LuxuryCard(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: AppColors.gold, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.display(17, weight: 700)),
                Text(subtitle, style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right, color: AppColors.textMuted),
        ]),
      );
}

/// Liste kritischer Momente aus verlorenen Partien.
class SecondChanceListPage extends StatelessWidget {
  const SecondChanceListPage({super.key, required this.chances});
  final List<SecondChance> chances;

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(title: Text(tx('Second Chance', 'Second Chance'), style: AppText.display(20)), centerTitle: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Text(
            tx('Spiel die entscheidenden Momente deiner verlorenen Partien nochmal – '
                    'diesmal mit besserem Ausgang?',
                'Replay the decisive moments of your lost games – with a better '
                    'outcome this time?'),
            style: const TextStyle(fontSize: 14.5, height: 1.35),
          ),
          const SizedBox(height: 14),
          for (final c in chances) ...[
            LuxuryCard(
              key: Key('chance_${c.id}'),
              padding: const EdgeInsets.all(14),
              onTap: () => openSecondChance(context, c),
              child: Row(children: [
                Icon(Icons.replay, color: AppColors.gold),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tx('Zug ${c.ply ~/ 2 + 1}: du hast ${san(c.played)} gespielt '
                            '(−${c.winDrop.round()} % Gewinnchance)',
                        'Move ${c.ply ~/ 2 + 1}: you played ${san(c.played)} '
                            '(−${c.winDrop.round()} % winning chance)'),
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.textMuted),
              ]),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// Rundes Trainer-Bild: Monogramm auf Goldverlauf.
class _CoachProfileCard extends StatelessWidget {
  const _CoachProfileCard({required this.persona, required this.beaten});
  final Persona persona;
  final bool beaten;

  @override
  Widget build(BuildContext context) {
    final p = persona.profile;
    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 17, color: AppColors.gold),
            const SizedBox(width: 8),
            SizedBox(width: 110, child: Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 13))),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 13.5))),
          ]),
        );
    return LuxuryCard(
      key: const Key('coach_profile'),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CoachAvatar(persona, size: 72),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: AppText.display(20, weight: 700)),
              Text('${tx('Spielt', 'Plays')} ${kCoachElos.first.elo}–${kCoachElos.last.elo} Elo · ${p.specialty.label}',
                  key: const Key('coach_profile_elo'),
                  style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600)),
              Text(tx('Dein Lieblingstrainer', 'Your favourite coach'),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        row(Icons.mood, tx('Charakter', 'Personality'), p.personality),
        row(Icons.sports_esports_outlined, tx('Spielstil', 'Play style'), p.playStyle),
        row(p.specialty.icon, tx('Spezialgebiet', 'Specialty'), p.specialty.label),
        row(Icons.chat_bubble_outline, tx('Spricht', 'Speaks'), p.speech),
        row(beaten ? Icons.emoji_events : Icons.flag_outlined, tx('Herausforderung', 'Challenge'),
            beaten ? tx('Geschafft! Du hast ${p.name} besiegt.', 'Done! You beat ${p.name}.') : p.challenge),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 8, children: [
          FilledButton.icon(
            key: const Key('coach_play'),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => GamePage(
                computerLevel: coachEngineLevel(CoachService.instance.lastElo[p.persona.name] ?? p.elo),
                coach: persona,
                coachElo: CoachService.instance.lastElo[p.persona.name] ?? p.elo,
                rated: false,
              ),
            )),
            icon: const Icon(Icons.play_arrow),
            label: Text(tx('Trainingspartie gegen ${p.name}', 'Training game vs ${p.name}')),
          ),
          OutlinedButton.icon(
            key: const Key('coach_train'),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => PuzzlePage(mode: PuzzleMode.training, filter: p.specialty.puzzleFilter),
            )),
            icon: Icon(p.specialty.icon, size: 18),
            label: Text(tx('Training: ${p.specialty.label}', 'Training: ${p.specialty.label}')),
          ),
        ]),
      ]),
    );
  }
}


/// Genauigkeit der letzten Trainingspartien und häufigste Fehlerarten.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.service});
  final CoachService service;
  @override
  Widget build(BuildContext context) {
    final last = service.reports.reversed.take(10).toList().reversed.toList();
    final now = service.avgAccuracy(n: 5);
    final before = service.reports.length >= 6 ? service.avgAccuracy(n: 5, skipLast: 5) : null;
    final kinds = service.errorKindTotals().take(3).toList();
    String kindLabel(String name) =>
        ErrorKind.values.where((k) => k.name == name).map((k) => k.label).firstOrNull ?? name;
    final games = service.reports.length;
    final blunders = service.reports.fold<int>(0, (a, r) => a + ((r['b'] as num?)?.toInt() ?? 0));
    return LuxuryCard(
      key: const Key('coach_progress'),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          tx('$games Trainingspartien ausgewertet · Ø Genauigkeit (letzte 5): ${now ?? '–'} %',
              '$games training games analysed · avg. accuracy (last 5): ${now ?? '–'}%'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        if (before != null && now != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              now > before
                  ? tx('Du wirst besser: vorher $before %, jetzt $now %.', 'You are improving: before $before%, now $now%.')
                  : now < before
                      ? tx('Zuletzt etwas schwächer (vorher $before %). Kein Problem – bleib dran!',
                          'A bit weaker lately (before $before%). No problem – keep going!')
                      : tx('Gleichbleibend bei $now %.', 'Steady at $now%.'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final r in last)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Tooltip(
                    message: '${r['d']}: ${r['a']} %',
                    child: Container(
                      height: 6 + 42 * (((r['a'] as num?)?.toDouble() ?? 0) / 100),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 8),
        Text(tx('Grobe Fehler insgesamt: $blunders', 'Blunders in total: $blunders'),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
        if (kinds.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(tx('Häufigste Fehlerarten:', 'Most common error types:'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          for (final k in kinds)
            Text('• ${kindLabel(k.key)}: ${k.value}×', style: const TextStyle(fontSize: 13)),
        ],
      ]),
    );
  }
}
