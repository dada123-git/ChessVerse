import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../storage/app_data.dart';
import 'academy_model.dart';
import 'academy_service.dart';

/// App-Zertifikat für einen bestandenen Kurs.
class CertificatePage extends StatelessWidget {
  const CertificatePage({super.key, required this.course, required this.certificate});
  final Course course;
  final Certificate certificate;

  @override
  Widget build(BuildContext context) {
    final d = certificate.date;
    final date = isEnglish
        ? '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'
        : '${d.day}.${d.month}.${d.year}';
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Zertifikat', 'Certificate'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            key: const Key('certificate'),
            padding: const EdgeInsets.fromLTRB(22, 30, 22, 26),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold, width: 2),
              boxShadow: [BoxShadow(color: AppColors.glow, blurRadius: 24)],
            ),
            child: Column(
              children: [
                Icon(Icons.workspace_premium, size: 56, color: AppColors.gold),
                const SizedBox(height: 10),
                Text('CHESSREGENT ACADEMY',
                    style: AppText.overline(color: AppColors.gold)),
                const SizedBox(height: 14),
                Text(tx('Zertifikat', 'Certificate'),
                    style: AppText.display(32, weight: 700)),
                const SizedBox(height: 18),
                Text(tx('Hiermit wird bestätigt, dass', 'This certifies that'),
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 6),
                Text(AppData.instance.profile.displayName,
                    key: const Key('certificate_name'),
                    textAlign: TextAlign.center,
                    style: AppText.display(26, color: AppColors.gold)),
                const SizedBox(height: 6),
                Text(tx('den Kurs', 'has completed the course'),
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 6),
                Text(course.title,
                    key: const Key('certificate_course'),
                    textAlign: TextAlign.center,
                    style: AppText.display(22, weight: 700)),
                const SizedBox(height: 6),
                Text(
                  tx('mit ${certificate.percent} % bestanden hat.',
                      'with ${certificate.percent} %.'),
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 18),
                Text(date, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 22),
                Text(
                  tx('ChessRegent-App-Zertifikat. Kein offizieller Schachtitel und '
                          'keine Bewertung eines Schachverbands.',
                      'ChessRegent app certificate. Not an official chess title and '
                          'not a rating from any chess federation.'),
                  key: const Key('certificate_note'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
