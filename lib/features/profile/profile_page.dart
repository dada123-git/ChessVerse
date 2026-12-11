import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/menu_list_page.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/placeholder_page.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/import_game_page.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import '../storage/rating.dart';
import 'game_history_page.dart';
import 'player_avatar.dart';
import 'stats_page.dart';

/// Profil: Name/Avatar, Spielstärke, Level, Statistik und Menü.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static final entries = [
    const MenuEntry(
      'Chess DNA',
      Icons.fingerprint,
      subtitle: 'Dein persönlicher Spielstil',
    ),
    MenuEntry(
      'Statistiken',
      Icons.bar_chart,
      subtitle: 'Leistung und Entwicklung',
      page: (_) => const StatsPage(),
    ),
    const MenuEntry(
      'Freunde und Clubs',
      Icons.groups_outlined,
      subtitle: 'Deine Schach-Community',
    ),
    MenuEntry(
      'Partieverlauf',
      Icons.history,
      subtitle: 'Alle gespielten Partien',
      page: (_) => const GameHistoryPage(),
    ),
    MenuEntry(
      'Partie analysieren',
      Icons.query_stats,
      subtitle: 'PGN oder FEN einfügen',
      page: (_) => const ImportGamePage(),
    ),
    const MenuEntry(
      'Personalisierung',
      Icons.palette_outlined,
      subtitle: 'Bretter, Figuren, Farben',
    ),
    const MenuEntry(
      'Einstellungen',
      Icons.settings_outlined,
      subtitle: 'Sound, Sprache, Konto',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    return RoyalScaffold(
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          children: [
            const PageHeader(
              overline: 'Dein Profil',
              title: 'Profil',
              subtitle: 'Gespeichert auf diesem Gerät, ohne Konto.',
            ),
            const SizedBox(height: 22),
            _ProfileCard(data: data),
            const SizedBox(height: 14),
            _ModeSummary(data: data),
            const SizedBox(height: 26),
            for (final e in entries) ...[
              FeatureTile(
                key: Key('profile_entry_${e.title}'),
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
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final p = data.profile;
    final (have, need) = levelProgress(data.xp);
    return LuxuryCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      background: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2A2620), Color(0xFF17181C)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlayerAvatar(profile: p, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      key: const Key('profile_name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(26),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Spielstärke ${data.rating} · Level ${data.level} · '
                      'Serie ${data.streakDays()} '
                      '${data.streakDays() == 1 ? 'Tag' : 'Tage'}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('edit_profile'),
                tooltip: 'Profil bearbeiten',
                icon: const Icon(Icons.edit_outlined, color: AppColors.gold),
                onPressed: () => showProfileEditor(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('LEVEL ${data.level}', style: AppText.overline()),
              const Spacer(),
              Text(
                '$have / $need XP',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  color: Colors.black.withValues(alpha: 0.35),
                ),
                FractionallySizedBox(
                  widthFactor: need == 0 ? 0 : have / need,
                  child: Container(
                    height: 8,
                    decoration: const BoxDecoration(
                      gradient: AppColors.goldGradient,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSummary extends StatelessWidget {
  const _ModeSummary({required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final c = data.statsFor(GameMode.computer);
    final l = data.statsFor(GameMode.local);
    return Row(
      children: [
        Expanded(
          child: StatCard(
            key: const Key('stats_computer'),
            title: 'Gegen Computer',
            icon: Icons.smart_toy_outlined,
            lines: [
              ('Siege', c.wins),
              ('Remis', c.draws),
              ('Niederlagen', c.losses),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            key: const Key('stats_local'),
            title: 'Zu zweit',
            icon: Icons.people_outline,
            lines: [
              ('Weiß gewinnt', l.wins),
              ('Remis', l.draws),
              ('Schwarz gewinnt', l.losses),
            ],
          ),
        ),
      ],
    );
  }
}

/// Kleine Karte mit Zahlen (für Profil und Statistik).
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.icon,
    required this.lines,
  });

  final String title;
  final IconData icon;
  final List<(String, int)> lines;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final (label, value) in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text('$value', style: AppText.display(17, weight: 700)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Dialog: Name und Avatar-Farbe ändern.
Future<void> showProfileEditor(BuildContext context) {
  final data = AppData.instance;
  final controller = TextEditingController(text: data.profile.name);
  var color = data.profile.avatarColor;
  return showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setLocal) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        title: Text('Profil bearbeiten', style: AppText.display(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('profile_name_field'),
              controller: controller,
              maxLength: 24,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Dein Name'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Farbe',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < kAvatarColors.length; i++)
                  GestureDetector(
                    key: Key('avatar_color_$i'),
                    onTap: () => setLocal(() => color = i),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(kAvatarColors[i]),
                        border: Border.all(
                          color: i == color
                              ? AppColors.goldLight
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            key: const Key('profile_save'),
            onPressed: () {
              data.updateProfile(name: controller.text, avatarColor: color);
              Navigator.of(context).pop();
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
}
