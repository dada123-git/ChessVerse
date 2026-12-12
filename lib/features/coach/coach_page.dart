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
      title: 'Second Chance',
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
                leading: _CoachPortrait(coach.persona),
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
                title: 'Second Chance',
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
      appBar: AppBar(title: Text('Second Chance', style: AppText.display(20)), centerTitle: true),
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
class _CoachPortrait extends StatelessWidget {
  const _CoachPortrait(this.persona);

  final Persona persona;

  @override
  Widget build(BuildContext context) => Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.goldGradient,
          boxShadow: [BoxShadow(color: AppColors.softShadow(), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        alignment: Alignment.center,
        child: Text(
          persona.label.split(' ').last.substring(0, 1),
          style: AppText.display(28, weight: 700, color: AppColors.onGold),
        ),
      );
}
