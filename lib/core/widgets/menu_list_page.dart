import 'package:material_ui/material_ui.dart';

import 'feature_tile.dart';
import 'ornaments.dart';
import 'placeholder_page.dart';
import 'royal_scaffold.dart';

/// Ein Menüeintrag in einem Hauptbereich.
class MenuEntry {
  const MenuEntry(this.title, this.icon, {this.subtitle, this.page, this.trailing});

  final String title;

  /// Statt des Pfeils (z. B. Hinweis-Zahl).
  final Widget? trailing;
  final IconData icon;
  final String? subtitle;

  /// Seite, die beim Antippen geöffnet wird. Ohne Angabe: Platzhalter.
  final WidgetBuilder? page;
}

/// Einheitliche Menüseite für Spielen, Lernen, Karriere und Profil:
/// Kopf, optionales Banner ([hero]) mit echten Daten, Kachel-Raster,
/// optional weitere Inhalte darunter ([footer]).
class MenuListPage extends StatelessWidget {
  const MenuListPage({
    super.key,
    required this.overline,
    required this.title,
    required this.subtitle,
    required this.entries,
    this.hero,
    this.footer = const [],
    this.sectionTitle,
  });

  final String overline;
  final String title;
  final String subtitle;
  final List<MenuEntry> entries;
  final Widget? hero;
  final List<Widget> footer;
  final String? sectionTitle;

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
        children: [
          PageHeader(overline: overline, title: title, subtitle: subtitle),
          if (hero != null) ...[
            const SizedBox(height: 22),
            hero!,
          ],
          const SizedBox(height: 26),
          if (sectionTitle != null) ...[
            SectionHeader(sectionTitle!),
            const SizedBox(height: 12),
          ],
          TileGrid(
            children: [
              for (final e in entries)
                FeatureTile(
                  title: e.title,
                  subtitle: e.subtitle,
                  icon: e.icon,
                  tall: true,
                  trailing: e.trailing,
                  onTap: () => e.page == null
                      ? openPlaceholder(context, e.title, e.icon)
                      : Navigator.of(context).push(MaterialPageRoute<void>(builder: e.page!)),
                ),
            ],
          ),
          for (final w in footer) ...[
            const SizedBox(height: 22),
            w,
          ],
        ],
      ),
    );
  }
}
