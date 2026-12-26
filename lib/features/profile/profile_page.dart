import 'package:material_ui/material_ui.dart';
import '../feedback/feedback_page.dart';
import '../rating/rating_book.dart';
import '../rating/rating_widgets.dart';
import '../rating/ranks_page.dart';
import '../rating/royal_rank.dart';
import '../banner/banner_editor_page.dart';
import '../banner/royal_banner.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/menu_list_page.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/placeholder_page.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../../core/l10n/strings.dart';
import '../analysis/import_game_page.dart';
import '../settings/personalization_page.dart';
import '../settings/settings_page.dart';
import '../premium/premium_page.dart';
import '../storage/app_data.dart';
import '../online/online_service.dart';
import '../storage/models.dart';
import '../storage/rating.dart';
import 'game_history_page.dart';
import 'stats_page.dart';
import '../coach/dna_page.dart';
import '../achievements/achievements_page.dart';
import '../online/online_hub_page.dart';
import '../home/showcase_widgets.dart';
import '../account/account_card.dart';

/// Profil: Name/Avatar, Spielstärke, Level, Statistik und Menü.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  /// Menüeinträge (Texte in der gewählten Sprache).
  static List<MenuEntry> get entries => [
    MenuEntry(
      tr.chessDna,
      Icons.fingerprint,
      subtitle: tr.chessDnaSub,
      page: (_) => const DnaPage(),
    ),
    MenuEntry(
      tx('Erfolge', 'Achievements'),
      Icons.military_tech_outlined,
      subtitle: tx('Abzeichen und Tagesziele', 'Badges and daily goals'),
      page: (_) => const AchievementsPage(),
    ),
    MenuEntry(
      tx('Ränge', 'Ranks'),
      Icons.workspace_premium_outlined,
      subtitle: tx('Royal Copper bis ChessRegent Legend', 'Royal Copper to ChessRegent Legend'),
      page: (_) => const RanksPage(),
    ),
    MenuEntry(
      'Premium',
      Icons.workspace_premium,
      subtitle: tx('Spiegelgegner, Statistik Plus, Rückblick und mehr', 'Mirror opponent, Stats Plus, recap and more'),
      page: (_) => const PremiumPage(),
    ),
    MenuEntry(
      tr.statistics,
      Icons.bar_chart,
      subtitle: tr.statisticsSub,
      page: (_) => const StatsPage(),
    ),
    MenuEntry(
      tr.friends,
      Icons.groups_outlined,
      subtitle: tr.friendsSub,
      page: (_) => const OnlineHubPage(),
    ),
    MenuEntry(
      tr.history,
      Icons.history,
      subtitle: tr.historySub,
      page: (_) => const GameHistoryPage(),
    ),
    MenuEntry(
      tr.analyseGame,
      Icons.query_stats,
      subtitle: tr.analyseGameSub,
      page: (_) => const ImportGamePage(),
    ),
    MenuEntry(
      tr.personalization,
      Icons.palette_outlined,
      subtitle: tr.personalizationSub,
      page: (_) => const PersonalizationPage(),
    ),
    MenuEntry(
      tx('Rückmeldung geben', 'Give feedback'),
      Icons.rate_review_outlined,
      subtitle: tx('Fehler oder Ideen direkt melden', 'Report bugs or ideas'),
      page: (_) => const FeedbackPage(),
    ),
    MenuEntry(
      tr.settings,
      Icons.settings_outlined,
      subtitle: tr.settingsSub,
      page: (_) => const SettingsPage(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      child: ListenableBuilder(
        listenable: data,
        builder: (context, _) => LayoutBuilder(
          builder: (context, c) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            children: [
              PageHeader(
                overline: tr.profileOverline,
                title: tr.profileTitle,
                subtitle: tr.profileSubtitle,
              ),
              const SizedBox(height: 22),
              const _BannerBlock(),
              const SizedBox(height: 14),
              const AccountCard(),
              if (OnlineService.instance.configured) const SizedBox(height: 14),
              if (c.maxWidth >= 860)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _ProfileCard(data: data),
                          const SizedBox(height: 14),
                          _ModeSummary(data: data),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(child: RecentGamesCard(limit: 6)),
                  ],
                )
              else ...[
                _ProfileCard(data: data),
                const SizedBox(height: 14),
                _ModeSummary(data: data),
                const SizedBox(height: 26),
                const RecentGamesCard(),
              ],
              const SizedBox(height: 22),
              TileGrid(
                children: [
                  for (final e in entries)
                    FeatureTile(
                      key: Key('profile_entry_${e.title}'),
                      title: e.title,
                      subtitle: e.subtitle,
                      icon: e.icon,
                      onTap: () => e.page == null
                          ? openPlaceholder(context, e.title, e.icon)
                          : Navigator.of(
                              context,
                            ).push(MaterialPageRoute<void>(builder: e.page!)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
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
    final (have, need) = levelProgress(data.xp);
    return LuxuryCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      background: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.cardWarm, AppColors.surfaceLow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RankChip(data: data),
                    const SizedBox(height: 6),
                    _EloSummary(data: data),
                    const SizedBox(height: 4),
                    Text(
                      tx(
                          'Level ${data.level} · Serie ${data.streakDays()} '
                              '${data.streakDays() == 1 ? 'Tag' : 'Tage'}',
                          'Level ${data.level} · Streak ${data.streakDays()} '
                              '${data.streakDays() == 1 ? 'day' : 'days'}'),
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('edit_profile'),
                tooltip: tx('Profil bearbeiten', 'Edit profile'),
                icon: Icon(Icons.edit_outlined, color: AppColors.gold),
                onPressed: () => showProfileEditor(context),
              ),
            ],
          ),
          const SizedBox(height: 14),
          RatingTiles(
            key: const Key('profile_ratings'),
            book: data.ratings,
            onTap: (c) => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => StatsPage(initialCategory: c),
            )),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(tx('LEVEL ${data.level}', 'LEVEL ${data.level}'), style: AppText.overline()),
              const Spacer(),
              Text(
                '$have / $need XP',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 8, color: AppColors.track),
                FractionallySizedBox(
                  widthFactor: need == 0 ? 0 : have / need,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(gradient: AppColors.goldGradient),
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
    final o = data.statsFor(GameMode.online);
    return LuxuryCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tx('BILANZ', 'RECORD'), style: AppText.overline()),
          const SizedBox(height: 12),
          BalanceRow(
            key: const Key('stats_computer'),
            title: tx('Computer', 'Computer'),
            icon: Icons.smart_toy_outlined,
            wins: c.wins,
            draws: c.draws,
            losses: c.losses,
          ),
          BalanceRow(
            key: const Key('stats_local'),
            title: tx('Zu zweit', 'Two players'),
            icon: Icons.people_outline,
            wins: l.wins,
            draws: l.draws,
            losses: l.losses,
            labels: (
              tx('Weiß', 'White'),
              tx('Remis', 'Draw'),
              tx('Schwarz', 'Black'),
            ),
            neutral: true,
          ),
          if (o.games > 0)
            BalanceRow(
              key: const Key('stats_online'),
              title: tx('Online', 'Online'),
              icon: Icons.public,
              wins: o.wins,
              draws: o.draws,
              losses: o.losses,
            ),
        ],
      ),
    );
  }
}

/// Eine Zeile „Siege · Remis · Niederlagen“ mit Anteils-Balken.
class BalanceRow extends StatelessWidget {
  const BalanceRow({
    super.key,
    required this.title,
    required this.icon,
    required this.wins,
    required this.draws,
    required this.losses,
    this.labels,
    this.neutral = false,
  });

  final String title;
  final IconData icon;
  final int wins, draws, losses;
  final (String, String, String)? labels;

  /// Zu zweit: Weiß/Schwarz statt Sieg/Niederlage (keine Rot-Grün-Wertung).
  final bool neutral;

  static const winColor = Color(0xFF6FBF73);
  static const lossColor = Color(0xFFE07A6A);

  @override
  Widget build(BuildContext context) {
    final (lw, ld, ll) =
        labels ??
        (tx('Siege', 'Wins'), tx('Remis', 'Draws'), tx('Niederl.', 'Losses'));
    final total = wins + draws + losses;
    final cw = neutral ? AppColors.goldLight : winColor;
    final cd = AppColors.textMuted;
    final cl = neutral ? AppColors.goldDeep : lossColor;
    Widget num(String label, int v, Color color) => SizedBox(
      width: 52,
      child: Column(
        children: [
          Text('$v', style: AppText.display(17, weight: 700)),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 11),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.gold),
              const SizedBox(width: 10),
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
              num(lw, wins, cw),
              num(ld, draws, cd),
              num(ll, losses, cl),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 5,
              width: double.infinity,
              child: total == 0
                  ? ColoredBox(color: AppColors.track)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (wins > 0)
                          Expanded(
                            flex: wins,
                            child: ColoredBox(color: cw),
                          ),
                        if (draws > 0)
                          Expanded(
                            flex: draws,
                            child: ColoredBox(color: cd.withValues(alpha: 0.6)),
                          ),
                        if (losses > 0)
                          Expanded(
                            flex: losses,
                            child: ColoredBox(color: cl),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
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
                      style: TextStyle(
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
        title: Text(
          tx('Profil bearbeiten', 'Edit profile'),
          style: AppText.display(24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('profile_name_field'),
              controller: controller,
              maxLength: 24,
              autofocus: true,
              decoration: InputDecoration(
                labelText: tx('Dein Name', 'Your name'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tx('Farbe', 'Colour'),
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
            child: Text(tx('Abbrechen', 'Cancel')),
          ),
          TextButton(
            key: const Key('profile_save'),
            onPressed: () async {
              Navigator.of(context).pop();
              await data.updateProfile(name: controller.text, avatarColor: color);
              // Ein Name für die ganze App: online gleich mitändern.
              final n = data.profile.name;
              final online = OnlineService.instance;
              if (online.ready && n != 'Spieler' && online.me?.name != n) {
                try {
                  await online.rename(n.length > 24 ? n.substring(0, 24) : n);
                } catch (_) {}
              }
            },
            child: Text(tx('Speichern', 'Save')),
          ),
        ],
      ),
    ),
  );
}

/// Öffentlicher Rang im Profilkopf, öffnet die Rangübersicht.
class _RankChip extends StatelessWidget {
  const _RankChip({required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final pub = publicRank(data.ratings);
    final rank = pub?.$2;
    return InkWell(
      key: const Key('profile_rank'),
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const RanksPage()),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RankBadge(rank: rank, size: 20),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                rank?.title ?? tx('Noch kein Online-Rang', 'No online rank yet'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: rank?.color ?? AppColors.gold,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Royal Banner oben im Profil, Tipp öffnet den Editor.
class _BannerBlock extends StatelessWidget {
  const _BannerBlock();

  void _open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const BannerEditorPage()),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        GestureDetector(
          key: const Key('profile_banner'),
          onTap: () => _open(context),
          child: const MyRoyalBanner(nameKey: Key('profile_name')),
        ),
        TextButton.icon(
          key: const Key('edit_banner'),
          onPressed: () => _open(context),
          icon: Icon(Icons.brush_outlined, size: 16, color: AppColors.gold),
          label: Text(
            tx('Banner bearbeiten', 'Edit banner'),
            style: TextStyle(color: AppColors.gold, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

/// Klare Elo-Zeilen: Online-Elo (falls bestätigt) und Computer-Elo mit
/// Status in Worten statt „?“.
class _EloSummary extends StatelessWidget {
  const _EloSummary({required this.data});

  final AppData data;

  @override
  Widget build(BuildContext context) {
    final book = data.ratings;
    final played = [for (final c in RatingCategory.online) if (book[c].games > 0) c];
    TextStyle line([Color? col]) =>
        TextStyle(color: col ?? AppColors.text, fontSize: 13.5, fontWeight: FontWeight.w600);
    // Gegen den Computer gibt es keine Elo mehr – nur Online-Wertungen.
    return Column(
      key: const Key('profile_elo_summary'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in played)
          Text(
            tx('${c.label}-Elo ${book[c].rating}', '${c.label} Elo ${book[c].rating}') +
                (book[c].provisional() ? tx(' · vorläufig', ' · provisional') : ''),
            key: Key('profile_elo_${c.name}'),
            style: line(),
          ),
        if (played.isEmpty)
          Text(tx('Noch keine Online-Elo', 'No online Elo yet'),
              key: const Key('profile_no_online_elo'), style: line()),
        Text(
          tx('Elo gibt es nur in Online-Partien. Computer und Coaches sind zum Üben.',
              'Elo comes only from online games. Computer and coaches are for practice.'),
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}
