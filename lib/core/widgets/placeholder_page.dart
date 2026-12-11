import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'luxury_card.dart';
import 'ornaments.dart';
import 'royal_scaffold.dart';
import '../l10n/strings.dart';

/// Platzhalter für Bereiche, die noch programmiert werden.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.icon,
    this.description,
  });

  final String title;
  final IconData icon;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Column(
          children: [
            LuxuryCard(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
              child: Column(
                children: [
                  GoldIconBadge(icon, size: 76),
                  const SizedBox(height: 22),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: AppText.display(28)),
                  const SizedBox(height: 12),
                  Text(
                    description ??
                        tx('In Entwicklung – kommt in einer späteren Version.',
                            'In development – coming in a later version.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 15, height: 1.4),
                  ),
                  const SizedBox(height: 24),
                  const CrownMark(size: 26),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Öffnet eine Platzhalterseite.
void openPlaceholder(BuildContext context, String title, IconData icon) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PlaceholderPage(title: title, icon: icon),
    ),
  );
}
