import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../puzzles/puzzle_page.dart';
import 'placement.dart';
import '../rating/rating_widgets.dart' show kGainColor;
import '../puzzles/puzzle_service.dart';
import '../home/showcase_widgets.dart';
import 'academy_content.dart';
import 'academy_model.dart';
import 'academy_service.dart';
import 'certificate_page.dart';
import 'course_page.dart';
import 'lesson_page.dart';

/// Schachakademie: Einstufung, Lernpfade, Wiederholung, Zertifikate.
class AcademyPage extends StatelessWidget {
  const AcademyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AcademyService.instance;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Schachakademie', 'Chess academy'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge([s, PuzzleService.instance]),
        builder: (context, _) {
          final paths = learningPaths;
          final weak = s.weakTopics();
          final review = s.reviewLessons();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Builder(builder: (context) {
                final total = paths.fold<int>(
                    0, (n, p) => n + p.courses.fold<int>(0, (m, c) => m + c.lessons.length));
                final done = s.lessons.length;
                final courses = paths.fold<int>(0, (n, p) => n + p.courses.length);
                return HeroBanner(
                  key: const Key('academy_hero'),
                  overline: tx('Lernen', 'Learn'),
                  title: tx('Schachakademie', 'Chess academy'),
                  text: tx('Vom ersten Zug bis zum Endspiel – Schritt für Schritt.',
                      'From the first move to the endgame – step by step.'),
                  stats: [
                    StatCell(Icons.menu_book_outlined, '$done/$total', tx('Lektionen', 'Lessons')),
                    StatCell(Icons.school_outlined, '$courses', tx('Kurse', 'Courses')),
                    StatCell(Icons.verified_outlined, '${s.certificates.length}',
                        tx('Zertifikate', 'Certificates')),
                  ],
                  side: ProgressRing(value: total == 0 ? 0 : done / total),
                  compactSide: true,
                );
              }),
              const SizedBox(height: 18),
              _PlacementCard(score: s.placementScore, path: s.placementPath),
              if (weak.isNotEmpty) ...[
                const SizedBox(height: 22),
                SectionHeader(tx('Wiederholen', 'Review')),
                const SizedBox(height: 10),
                LuxuryCard(
                  key: const Key('review_card'),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx('Hier hast du noch Schwächen: ${weak.map((t) => t.label).join(', ')}.',
                            'You still have weaknesses here: ${weak.map((t) => t.label).join(', ')}.'),
                        style: const TextStyle(fontSize: 14.5, height: 1.35),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final l in review)
                            OutlinedButton(
                              key: Key('review_${l.id}'),
                              onPressed: () => openLesson(context, l),
                              child: Text(l.title),
                            ),
                          if (weak.contains(Topic.tactics) || weak.contains(Topic.mate))
                            OutlinedButton.icon(
                              key: const Key('review_puzzles'),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => PuzzlePage(
                                    mode: PuzzleMode.training,
                                    filter: weak.contains(Topic.mate) &&
                                            !weak.contains(Topic.tactics)
                                        ? PuzzleFilter.mate1
                                        : PuzzleFilter.tactics,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.extension_outlined, size: 18),
                              label: Text(tx('Passende Rätsel', 'Matching puzzles')),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              for (final p in paths) ...[
                const SizedBox(height: 22),
                Row(children: [
                  Expanded(child: SectionHeader(p.title)),
                  if (s.placementPath == p.id)
                    Container(
                      key: Key('recommended_${p.id}'),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(tx('Empfohlen', 'Recommended'),
                          style: TextStyle(color: AppColors.onGold, fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ),
                ]),
                const SizedBox(height: 4),
                Text(p.description,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 10),
                for (final c in p.courses) ...[
                  _CourseTile(course: c, progress: s.progress(c),
                      certified: s.certificates.containsKey(c.id)),
                  const SizedBox(height: 10),
                ],
              ],
              if (s.certificates.isNotEmpty) ...[
                const SizedBox(height: 22),
                SectionHeader(tx('Deine Zertifikate', 'Your certificates')),
                const SizedBox(height: 10),
                for (final cert in s.certificates.values)
                  if (courseById(cert.courseId) case final course?)
                    ListTile(
                      key: Key('cert_${cert.courseId}'),
                      leading: Icon(Icons.workspace_premium, color: AppColors.gold),
                      title: Text(course.title),
                      subtitle: Text('${cert.percent} %'),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => CertificatePage(course: course, certificate: cert),
                      )),
                    ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _PlacementCard extends StatelessWidget {
  const _PlacementCard({required this.score, required this.path});
  final int? score;
  final String? path;

  @override
  Widget build(BuildContext context) {
    final service = AcademyService.instance;
    final done = score != null;
    final pathTitle = learningPaths.where((p) => p.id == path).firstOrNull?.title;
    final elo = service.placementElo;
    final total = service.placementTotal ?? 8;
    return LuxuryCard(
      key: const Key('placement_card'),
      padding: const EdgeInsets.all(16),
      onTap: () {
        final steps = placementSteps(PuzzleService.instance.puzzles);
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => LessonPage(
            title: done
                ? tx('Einstufungstest (Übung)', 'Placement test (practice)')
                : tx('Einstufungstest', 'Placement test'),
            steps: [for (final s in steps) s.step],
            stepRatings: [for (final s in steps) s.rating],
            mode: StepMode.placement,
          ),
        ));
      },
      child: Row(children: [
        Icon(done ? Icons.check_circle : Icons.explore_outlined,
            key: done ? const Key('placement_done') : null,
            color: done ? kGainColor : AppColors.gold, size: 32),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx('Einstufungstest', 'Placement test'),
                  style: AppText.display(18, weight: 700)),
              const SizedBox(height: 2),
              Text(
                done
                    ? [
                        tx('Status: Abgeschlossen', 'Status: Completed'),
                        if (elo != null)
                          tx('Geschätzte Spielstärke: etwa $elo Elo',
                              'Estimated strength: about $elo Elo')
                        else
                          tx('Ergebnis: $score/$total', 'Result: $score/$total'),
                        tx('Empfohlen: $pathTitle', 'Recommended: $pathTitle'),
                        tx('Wiederholen ist nur Übung und ändert nichts.',
                            'Repeating is practice only and changes nothing.'),
                      ].join('\n')
                    : tx('2 kurze Fragen und 10 Aufgaben am Brett, immer etwas schwerer. '
                            'Nur einmal – das Ergebnis wird gespeichert.',
                        '2 short questions and 10 tasks on the board, getting harder. '
                            'Only once – the result is saved.'),
                key: const Key('placement_status'),
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: AppColors.textMuted),
      ]),
    );
  }
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.course, required this.progress, required this.certified});
  final Course course;
  final double progress;
  final bool certified;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      key: Key('course_${course.id}'),
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => CoursePage(course: course)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(course.title, style: AppText.display(18, weight: 700)),
            ),
            if (certified) Icon(Icons.workspace_premium, color: AppColors.gold),
          ]),
          const SizedBox(height: 2),
          Text(
            '${course.subtitle} · ${course.lessons.length} ${tx('Lektionen', 'lessons')}',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: AppColors.gold,
              backgroundColor: AppColors.track,
            ),
          ),
        ],
      ),
    );
  }
}
