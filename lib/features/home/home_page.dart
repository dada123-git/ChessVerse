import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/placeholder_page.dart';
import '../../core/widgets/royal_scaffold.dart';

/// Startseite: Hero mit Begrüßung und Kennzahlen, „Jetzt spielen“, Schnellzugriffe.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onPlayNow});

  final VoidCallback onPlayNow;

  static const _shortcuts = <(String, String, IconData)>[
    ('Schachakademie', 'Lernpfad fortsetzen', Icons.school_outlined),
    ('Tagesrätsel', 'Heute: Matt in 2', Icons.extension_outlined),
    ('Wettkampfzentrum', 'Turniere und Ligen', Icons.emoji_events_outlined),
    ('Karriere', 'Dein Weg zum Großmeister', Icons.workspace_premium_outlined),
    ('Chess DNA', 'Dein Spielstil', Icons.fingerprint),
    ('Schachbibliothek', 'Eröffnungen und Klassiker', Icons.menu_book_outlined),
  ];

  static String _greeting(DateTime now) {
    final h = now.hour;
    if (h < 11) return 'Guten Morgen';
    if (h < 18) return 'Guten Tag';
    return 'Guten Abend';
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      child: LayoutBuilder(builder: (context, c) {
        final twoCols = c.maxWidth >= 520;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            const _TopBar(),
            const SizedBox(height: 22),
            _Hero(greeting: _greeting(DateTime.now())),
            const SizedBox(height: 18),
            GoldButton(
              key: const Key('play_now_button'),
              label: 'Jetzt spielen',
              icon: Icons.play_arrow_rounded,
              onPressed: onPlayNow,
            ),
            const SizedBox(height: 30),
            const SectionHeader('Entdecken'),
            const SizedBox(height: 14),
            _TileGrid(
              columns: twoCols ? 2 : 1,
              children: [
                for (final (title, sub, icon) in _shortcuts)
                  FeatureTile(
                    title: title,
                    subtitle: sub,
                    icon: icon,
                    onTap: () => openPlaceholder(context, title, icon),
                  ),
              ],
            ),
            const SizedBox(height: 30),
            Center(
              child: Text('${AppInfo.name} · ${AppInfo.version}',
                  style: AppText.overline(color: AppColors.textMuted)),
            ),
          ],
        );
      }),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CrownMark(size: 30),
        const SizedBox(width: 12),
        Text(AppInfo.name,
            style: AppText.display(24, weight: 700, color: AppColors.gold)),
        const Spacer(),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface,
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
          ),
          child: const Icon(Icons.person_outline,
              color: AppColors.gold, size: 22),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      padding: EdgeInsets.zero,
      radius: 24,
      background: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2A2620), Color(0xFF17181C)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          children: [
            const Positioned.fill(child: ChessboardPattern(opacity: 0.09)),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting.toUpperCase(), style: AppText.overline()),
                  const SizedBox(height: 10),
                  Text('Willkommen zurück!', style: AppText.display(34)),
                  const SizedBox(height: 8),
                  const Text('Bereit für deine nächste Partie?',
                      style:
                          TextStyle(color: AppColors.textMuted, fontSize: 15)),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.18)),
                    ),
                    child: const IntrinsicHeight(
                      child: Row(
                        children: [
                          _Stat('1200', 'Spielstärke', Icons.trending_up),
                          _StatDivider(),
                          _Stat('1', 'Level', Icons.star_outline),
                          _StatDivider(),
                          _Stat('0 Tage', 'Serie',
                              Icons.local_fire_department_outlined),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.icon);

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.gold),
              const SizedBox(width: 6),
              Text(value, style: AppText.display(20, weight: 700)),
            ],
          ),
          const SizedBox(height: 4),
          Text(label.toUpperCase(),
              style: AppText.overline(color: AppColors.textMuted)
                  .copyWith(fontSize: 10, letterSpacing: 1.6)),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.gold.withValues(alpha: 0),
            AppColors.gold.withValues(alpha: 0.5),
            AppColors.gold.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

/// Einfaches Raster ohne feste Kachelhöhe (Kacheln so hoch wie ihr Inhalt).
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const gap = 12.0;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < columns; j++) {
        if (j > 0) rowChildren.add(const SizedBox(width: gap));
        final idx = i + j;
        rowChildren.add(Expanded(
            child: idx < children.length ? children[idx] : const SizedBox()));
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
      rows.add(Row(children: rowChildren));
    }
    return Column(children: rows);
  }
}
