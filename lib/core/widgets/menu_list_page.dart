import 'package:material_ui/material_ui.dart';

import 'feature_tile.dart';
import 'ornaments.dart';
import 'placeholder_page.dart';
import 'royal_scaffold.dart';

/// Ein Menüeintrag in einem Hauptbereich.
class MenuEntry {
  const MenuEntry(this.title, this.icon, {this.subtitle, this.page});

  final String title;
  final IconData icon;
  final String? subtitle;

  /// Seite, die beim Antippen geöffnet wird. Ohne Angabe: Platzhalter.
  final WidgetBuilder? page;
}

/// Einheitliche Menüseite für Spielen, Lernen, Karriere und Profil.
class MenuListPage extends StatelessWidget {
  const MenuListPage({
    super.key,
    required this.overline,
    required this.title,
    required this.subtitle,
    required this.entries,
  });

  final String overline;
  final String title;
  final String subtitle;
  final List<MenuEntry> entries;

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
        children: [
          PageHeader(overline: overline, title: title, subtitle: subtitle),
          const SizedBox(height: 26),
          for (final e in entries) ...[
            FeatureTile(
              title: e.title,
              subtitle: e.subtitle,
              icon: e.icon,
              onTap: () => e.page == null
                  ? openPlaceholder(context, e.title, e.icon)
                  : Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: e.page!)),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
