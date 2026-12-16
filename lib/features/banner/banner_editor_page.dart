import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../achievements/royal_achievements.dart';
import '../rating/royal_rank.dart';
import '../storage/app_data.dart';
import 'banner_model.dart';
import 'royal_banner.dart';

/// Banner-Editor: freigeschaltete Teile kombinieren. Speichert sofort.
class BannerEditorPage extends StatefulWidget {
  const BannerEditorPage({super.key});

  @override
  State<BannerEditorPage> createState() => _BannerEditorPageState();
}

class _BannerEditorPageState extends State<BannerEditorPage> {
  late BannerConfig _c = AppData.instance.banner;

  void _set(BannerConfig c) {
    setState(() {
      _c = c;
    });
    AppData.instance.saveBanner(c);
  }

  @override
  Widget build(BuildContext context) {
    final d = AppData.instance;
    final p = d.bannerProgress;
    final shown = _c.resolve(p, d.unlocked.keys.toSet());
    final unlockedAch = [
      for (final a in kRoyalAchievements)
        if (d.unlocked.containsKey(a.id)) a,
    ];
    return RoyalScaffold(
      appBar: AppBar(title: Text(tx('Banner bearbeiten', 'Edit banner')), centerTitle: true),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: MyRoyalBanner(key: const Key('banner_preview'), config: _c),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                SectionHeader(tx('Kollektion', 'Collection')),
                const SizedBox(height: 10),
                LayoutBuilder(builder: (context, box) {
                  final per = box.maxWidth < 520 ? 2 : 5;
                  final w = (box.maxWidth - 8 * (per - 1)) / per;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in BannerStyle.values)
                        SizedBox(
                          width: w,
                          child: _StyleTile(
                            style: s,
                            unlocked: s.unlocked(p),
                            selected: shown.style == s,
                            onTap: () => _set(_c.copyWith(style: s)),
                          ),
                        ),
                    ],
                  );
                }),
                const SizedBox(height: 22),
                SectionHeader(tx('Rahmen (Rang)', 'Frame (rank)')),
                const SizedBox(height: 6),
                _Hint(tx('Rahmen kommen von deinem höchsten je erreichten Rang und bleiben für immer.',
                    'Frames come from your highest rank ever reached and stay forever.')),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      key: const Key('frame_auto'),
                      label: Text(tx('Automatisch', 'Automatic')),
                      selected: _c.frame == null,
                      onSelected: (_) => _set(_c.copyWith(frame: () => null)),
                    ),
                    for (final r in RoyalRank.values)
                      _FrameChip(
                        rank: r,
                        unlocked: frameUnlocked(r, p),
                        selected: _c.frame == r,
                        onTap: () => _set(_c.copyWith(frame: () => r)),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                SectionHeader(tx('Edition', 'Edition')),
                const SizedBox(height: 6),
                _Hint(tx('Mehr Erfolge = edlere Ecken: 5 Rare, 10 Epic, 15 Legendary, 20 Mythic.',
                    'More achievements = finer corners: 5 Rare, 10 Epic, 15 Legendary, 20 Mythic.')),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in Rarity.values)
                      _LockChip(
                        key: Key('edition_${e.name}'),
                        label: editionName(e).replaceAll(' Edition', ''),
                        color: e.color,
                        unlocked: e.index <= p.edition.index,
                        lockText: tx('ab ${editionThreshold(e)} Erfolgen',
                            'from ${editionThreshold(e)} achievements'),
                        selected: shown.edition == e,
                        onTap: () => _set(_c.copyWith(edition: () => e)),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                SectionHeader(tx('Schachmotiv', 'Chess motif')),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in BannerMotif.values)
                      _LockChip(
                        key: Key('motif_${m.name}'),
                        label: m.label,
                        unlocked: m.unlocked(p),
                        lockText: m.condition,
                        selected: shown.motif == m,
                        onTap: () => _set(_c.copyWith(motif: m)),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                SectionHeader(tx('Wappen', 'Crest')),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in BannerCrest.values)
                      _LockChip(
                        key: Key('crest_${c.name}'),
                        label: c.label,
                        unlocked: c.unlocked(p),
                        lockText: c.condition,
                        selected: shown.crest == c,
                        onTap: () => _set(_c.copyWith(crest: c)),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                SectionHeader(tx('Erfolge zeigen (bis zu 3)', 'Show achievements (up to 3)')),
                const SizedBox(height: 10),
                if (unlockedAch.isEmpty)
                  _Hint(tx('Noch keine Erfolge. Spiel eine Partie, dann kannst du hier welche zeigen.',
                      'No achievements yet. Play a game to show some here.'))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in unlockedAch)
                        FilterChip(
                          key: Key('bach_${a.id}'),
                          avatar: Icon(a.icon, size: 16, color: a.rarity.color),
                          label: Text(a.name),
                          selected: _c.achievements.contains(a.id),
                          onSelected: (on) {
                            final list = [..._c.achievements];
                            if (on) {
                              if (list.length >= BannerConfig.maxAchievements) list.removeAt(0);
                              list.add(a.id);
                            } else {
                              list.remove(a.id);
                            }
                            _set(_c.copyWith(achievements: list));
                          },
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(color: AppColors.textMuted, fontSize: 12.5));
}

class _StyleTile extends StatelessWidget {
  const _StyleTile({
    required this.style,
    required this.unlocked,
    required this.selected,
    required this.onTap,
  });

  final BannerStyle style;
  final bool unlocked;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = BannerLook.of(style);
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: Key('style_${style.name}'),
        borderRadius: BorderRadius.circular(12),
        onTap: unlocked ? onTap : null,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.gold : AppColors.gold.withValues(alpha: 0.16),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Opacity(
                opacity: unlocked ? 1 : 0.4,
                child: Container(
                  height: 40,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: look.accent.withValues(alpha: 0.8)),
                  ),
                  child: CustomPaint(
                    painter: BannerBackgroundPainter(style, look),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      style.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: unlocked ? AppColors.text : AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (!unlocked)
                    Icon(Icons.lock_outline, size: 14, color: AppColors.textMuted)
                  else if (selected)
                    Icon(Icons.check_circle, size: 15, color: AppColors.gold),
                ],
              ),
              if (!unlocked)
                Text(
                  style.condition,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FrameChip extends StatelessWidget {
  const _FrameChip({
    required this.rank,
    required this.unlocked,
    required this.selected,
    required this.onTap,
  });

  final RoyalRank rank;
  final bool unlocked;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: unlocked
          ? '${rank.title} · ${rank.reward}'
          : tx('${rank.title} erreichen', 'Reach ${rank.title}'),
      child: InkWell(
        key: Key('frame_${rank.name}'),
        borderRadius: BorderRadius.circular(10),
        onTap: unlocked ? onTap : null,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.gold : AppColors.gold.withValues(alpha: 0.14),
              width: selected ? 2 : 1,
            ),
          ),
          child: RankBadge(rank: rank, size: 28, locked: !unlocked),
        ),
      ),
    );
  }
}

class _LockChip extends StatelessWidget {
  const _LockChip({
    super.key,
    required this.label,
    required this.unlocked,
    required this.lockText,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool unlocked;
  final String lockText;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: unlocked ? label : lockText,
      child: ChoiceChip(
        avatar: unlocked
            ? (color == null ? null : Icon(Icons.circle, size: 12, color: color))
            : Icon(Icons.lock_outline, size: 14, color: AppColors.textMuted),
        label: Text(unlocked ? label : '$label · $lockText'),
        selected: selected,
        onSelected: unlocked ? (_) => onTap() : null,
      ),
    );
  }
}
