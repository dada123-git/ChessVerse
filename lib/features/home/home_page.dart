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
import '../board/game_page.dart';
import '../profile/game_labels.dart';
import '../profile/player_avatar.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';

/// Startseite: Hero mit Begrüßung und Kennzahlen, „Jetzt spielen“, Schnellzugriffe.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onPlayNow, this.onOpenProfile});

  final VoidCallback onPlayNow;

  /// Antippen des Avatars oben rechts.
  final VoidCallback? onOpenProfile;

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
    final data = AppData.instance;
    return RoyalScaffold(
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) => LayoutBuilder(
          builder: (context, c) {
            final twoCols = c.maxWidth >= 520;
            final saved = data.currentGame;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                _TopBar(profile: data.profile, onTap: onOpenProfile),
                const SizedBox(height: 22),
                _Hero(
                  greeting: _greeting(DateTime.now()),
                  name: data.profile.name,
                  rating: data.rating,
                  level: data.level,
                  streak: data.streakDays(),
                ),
                const SizedBox(height: 18),
                if (saved != null) ...[
                  _ResumeCard(saved: saved),
                  const SizedBox(height: 12),
                ],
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
                  child: Text(
                    '${AppInfo.name} · ${AppInfo.version}',
                    style: AppText.overline(color: AppColors.textMuted),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// „Partie fortsetzen“: unterbrochene Partie wieder aufnehmen.
class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.saved});

  final SavedGame saved;

  @override
  Widget build(BuildContext context) {
    final s = saved.settings;
    return LuxuryCard(
      key: const Key('resume_game'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => GamePage.resume(saved))),
      child: Row(
        children: [
          const GoldIconBadge(Icons.restore),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Partie fortsetzen',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  '${opponentLabel(s)} · Zug ${fullMoves(saved.moves.length + 1)}'
                  ' · ${settingsDetails(s)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.play_arrow_rounded, color: AppColors.gold),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.profile, this.onTap});

  final PlayerProfile profile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CrownMark(size: 30),
        const SizedBox(width: 12),
        Text(
          AppInfo.name,
          style: AppText.display(24, weight: 700, color: AppColors.gold),
        ),
        const Spacer(),
        Tooltip(
          message: 'Profil',
          child: InkWell(
            key: const Key('home_avatar'),
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: PlayerAvatar(profile: profile, size: 40),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.greeting,
    required this.name,
    required this.rating,
    required this.level,
    required this.streak,
  });

  final String greeting;
  final String name;
  final int rating;
  final int level;
  final int streak;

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
                  Text(
                    name == 'Spieler'
                        ? 'Willkommen zurück!'
                        : 'Willkommen zurück, $name!',
                    key: const Key('home_welcome'),
                    style: AppText.display(34),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Bereit für deine nächste Partie?',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.18),
                      ),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          _Stat('$rating', 'Spielstärke', Icons.trending_up),
                          const _StatDivider(),
                          _Stat('$level', 'Level', Icons.star_outline),
                          const _StatDivider(),
                          _Stat(
                            '$streak ${streak == 1 ? 'Tag' : 'Tage'}',
                            'Serie',
                            Icons.local_fire_department_outlined,
                          ),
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
          Text(
            label.toUpperCase(),
            style: AppText.overline(color: AppColors.textMuted)
                .copyWith(fontSize: 10, letterSpacing: 1.6),
          ),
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
        rowChildren.add(
          Expanded(
            child: idx < children.length ? children[idx] : const SizedBox(),
          ),
        );
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
      rows.add(Row(children: rowChildren));
    }
    return Column(children: rows);
  }
}
