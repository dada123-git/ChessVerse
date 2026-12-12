import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../home/showcase_widgets.dart';
import 'academy_model.dart';
import 'academy_service.dart';
import 'certificate_page.dart';
import 'lesson_page.dart';

/// Öffnet eine Lektion.
Future<void> openLesson(BuildContext context, Lesson l) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonPage(
          title: l.title,
          steps: l.steps,
          mode: StepMode.lesson,
          lessonId: l.id,
        ),
      ),
    );

/// Kurs: Lektionen und Prüfung.
class CoursePage extends StatelessWidget {
  const CoursePage({super.key, required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) {
    final s = AcademyService.instance;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(course.title, style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final cert = s.certificates[course.id];
          final exam = s.exams[course.id];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Builder(
                builder: (context) {
                  final done = course.lessons
                      .where((l) => s.lessons.containsKey(l.id))
                      .length;
                  final total = course.lessons.length;
                  return HeroBanner(
                    key: const Key('course_hero'),
                    overline: tx('Kurs', 'Course'),
                    title: course.title,
                    text: course.subtitle,
                    stats: [
                      StatCell(
                        Icons.menu_book_outlined,
                        '$done/$total',
                        tx('Lektionen', 'Lessons'),
                      ),
                      StatCell(
                        Icons.fact_check_outlined,
                        exam == null ? '–' : '$exam %',
                        tx('Prüfung', 'Exam'),
                      ),
                      StatCell(
                        Icons.verified_outlined,
                        cert == null ? '–' : '✓',
                        tx('Zertifikat', 'Certificate'),
                      ),
                    ],
                    side: ProgressRing(value: total == 0 ? 0 : done / total),
                    compactSide: true,
                  );
                },
              ),
              const SizedBox(height: 18),
              for (var i = 0; i < course.lessons.length; i++) ...[
                _LessonTile(
                  index: i + 1,
                  lesson: course.lessons[i],
                  best: s.lessons[course.lessons[i].id],
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
              LuxuryCard(
                key: const Key('course_exam'),
                padding: const EdgeInsets.all(16),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LessonPage(
                      title: tx(
                        'Prüfung: ${course.title}',
                        'Exam: ${course.title}',
                      ),
                      steps: course.exam,
                      mode: StepMode.exam,
                      course: course,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.fact_check_outlined,
                      color: AppColors.gold,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx('Abschlussprüfung', 'Final exam'),
                            style: AppText.display(18, weight: 700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            exam == null
                                ? tx(
                                    '${course.exam.length} Aufgaben ohne Tipps · '
                                        'bestanden ab ${course.passPercent} %',
                                    '${course.exam.length} tasks without hints · '
                                        'pass mark ${course.passPercent} %',
                                  )
                                : tx(
                                    'Bestes Ergebnis: $exam %',
                                    'Best result: $exam %',
                                  ),
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: AppColors.textMuted),
                  ],
                ),
              ),
              if (cert != null) ...[
                const SizedBox(height: 10),
                LuxuryCard(
                  key: const Key('course_certificate'),
                  padding: const EdgeInsets.all(16),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CertificatePage(course: course, certificate: cert),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.workspace_premium,
                        color: AppColors.gold,
                        size: 30,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          tx(
                            'Dein Zertifikat ansehen',
                            'View your certificate',
                          ),
                          style: AppText.display(17, weight: 700),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.index,
    required this.lesson,
    required this.best,
  });
  final int index;
  final Lesson lesson;
  final int? best;

  @override
  Widget build(BuildContext context) {
    final done = best != null;
    return LuxuryCard(
      key: Key('lesson_${lesson.id}'),
      padding: const EdgeInsets.all(14),
      onTap: () => openLesson(context, lesson),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: done ? AppColors.gold : AppColors.surfaceHigh,
            child: done
                ? Icon(Icons.check, color: AppColors.onGold, size: 20)
                : Text(
                    '$index',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  done ? '${lesson.summary} · $best %' : lesson.summary,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
