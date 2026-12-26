import 'package:material_ui/material_ui.dart';

import '../legal/legal_page.dart';
import '../../core/widgets/brand_mark.dart';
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
import '../settings/language_button.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import '../../core/l10n/strings.dart';
import '../rating/rating_book.dart';
import '../puzzles/puzzle_page.dart';
import '../puzzles/puzzle_service.dart';
import '../academy/academy_page.dart';
import '../academy/academy_service.dart';
import '../coach/dna_page.dart';
import '../library/library_page.dart';
import '../career/career_page.dart';
import '../competition/competition_page.dart';
import '../achievements/achievements_page.dart';
import '../feedback/feedback_page.dart';
import 'progression_card.dart';
import 'showcase_widgets.dart';
import '../rivals/rivals_widgets.dart';
import '../treasury/treasury_widgets.dart';

/// Startseite: Hero mit Begrüßung und Kennzahlen, „Jetzt spielen“, Schnellzugriffe.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onPlayNow, this.onOpenProfile});

  final VoidCallback onPlayNow;

  /// Antippen des Avatars oben rechts.
  final VoidCallback? onOpenProfile;

  static List<(String, String, IconData, WidgetBuilder?)> get _shortcuts => [
    (tx('Schachakademie', 'Chess academy'),
        tx('Lernpfad fortsetzen', 'Continue your learning path'),
        Icons.school_outlined, (_) => const AcademyPage()),
    (tx('Tagesrätsel', 'Daily puzzle'), _dailySubtitle(),
        Icons.extension_outlined,
        (_) => const PuzzlePage(mode: PuzzleMode.daily)),
    (tx('Wettkampfzentrum', 'Competition centre'),
        tx('Turniere und Ligen', 'Tournaments and leagues'),
        Icons.emoji_events_outlined, (_) => const CompetitionPage()),
    (tx('Karriere', 'Career'), tx('Dein Weg zum Großmeister', 'Your path to grandmaster'),
        Icons.workspace_premium_outlined, (_) => const CareerPage(pushed: true)),
    ('Chess DNA', tx('Dein Spielstil', 'Your playing style'), Icons.fingerprint,
        (_) => const DnaPage()),
    (tx('Schachbibliothek', 'Chess library'),
        tx('Eröffnungen und Klassiker', 'Openings and classics'),
        Icons.menu_book_outlined, (_) => const LibraryPage()),
    (tx('Schatzkammer', 'Treasury'), tx('Deine Glanzzüge als Bildkarten', 'Your finest moves as picture cards'),
        Icons.diamond_outlined, (_) => const TreasuryPage()),
    (tx('Königsbriefe', 'Royal letters'), tx('Revanche gegen deine Bezwinger', 'Rematches against those who beat you'),
        Icons.mark_email_unread_outlined, (_) => const RoyalLettersPage()),
  ];

  static String _dailySubtitle() {
    final s = PuzzleService.instance;
    final done = s.dailyResult();
    if (done != null) {
      return done
          ? tx('Heute gelöst ✓', 'Solved today ✓')
          : tx('Heute versucht – morgen ein neues', 'Tried today – new one tomorrow');
    }
    final p = s.daily();
    return p == null
        ? tx('Bald verfügbar', 'Coming soon')
        : tx('Heute: ${p.theme.label}', 'Today: ${p.theme.label}');
  }

  static String _greeting(DateTime now) {
    final h = now.hour;
    if (h < 11) return tx('Guten Morgen', 'Good morning');
    if (h < 18) return tx('Guten Tag', 'Good afternoon');
    return tx('Guten Abend', 'Good evening');
  }

  @override
  Widget build(BuildContext context) {
    final data = AppData.instance;
    return RoyalScaffold(
      maxWidth: kWideContentWidth,
      child: ListenableBuilder(
        listenable: Listenable.merge([data, PuzzleService.instance]),
        builder: (context, _) => LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 860;
            final saved = data.currentGame;
            final main = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Hero(
                  greeting: _greeting(DateTime.now()),
                  name: data.profile.displayName,
                  // Elo gibt es nur online (seit 0.86 keine Computer-Elo).
                  elo: switch (data.ratings.headlineOnline()) {
                    null => null,
                    final c => (c, data.ratings[c].rating),
                  },
                  level: data.level,
                  streak: data.streakDays(),
                  newcomer: data.history.isEmpty,
                ),
                const SizedBox(height: 18),
                if (saved != null) ...[
                  _ResumeCard(saved: saved),
                  const SizedBox(height: 12),
                ],
                const RoyalLetterCard(),
                GoldButton(
                  key: const Key('play_now_button'),
                  label: tx('Jetzt spielen', 'Play now'),
                  icon: Icons.play_arrow_rounded,
                  onPressed: onPlayNow,
                ),
                if (data.history.isEmpty) ...[
                  const SizedBox(height: 14),
                  _FirstSteps(onPlayNow: onPlayNow),
                ],
              ],
            );
            final today = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                RoyalProgressionCard(),
                SizedBox(height: 12),
                DailyPuzzleCard(),
                SizedBox(height: 12),
                DailyGoalsCard(),
                SizedBox(height: 12),
                FeedbackCard(),
              ],
            );
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                _TopBar(profile: data.profile, onTap: onOpenProfile),
                const SizedBox(height: 22),
                if (wide)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 11, child: main),
                    const SizedBox(width: 18),
                    Expanded(flex: 9, child: today),
                  ])
                else ...[
                  main,
                  const SizedBox(height: 22),
                  SectionHeader(tx('Heute', 'Today')),
                  const SizedBox(height: 12),
                  today,
                ],
                const SizedBox(height: 30),
                SectionHeader(tx('Entdecken', 'Discover')),
                const SizedBox(height: 14),
                TileGrid(
                  minTileWidth: 290,
                  children: [
                    for (final (title, sub, icon, page) in _shortcuts)
                      FeatureTile(
                        title: title,
                        subtitle: sub,
                        icon: icon,
                        onTap: () => page == null
                            ? openPlaceholder(context, title, icon)
                            : Navigator.of(context).push(
                                MaterialPageRoute<void>(builder: page)),
                      ),
                  ],
                ),
                const SizedBox(height: 30),
                SectionHeader(tx('Für dich', 'For you')),
                const SizedBox(height: 14),
                TileGrid(
                  minTileWidth: 380,
                  children: const [RecentGamesCard(), TipOfTheDayCard()],
                ),
                const SizedBox(height: 30),
                Center(
                  child: Text(
                    '${AppInfo.name} · ${AppInfo.version}',
                    style: AppText.overline(color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    tx(AppInfo.copyright, AppInfo.copyrightEn),
                    key: const Key('home_copyright'),
                    textAlign: TextAlign.center,
                    style: AppText.overline(color: AppColors.textMuted),
                  ),
                ),
                const LegalLinks(),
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
                Text(
                  tx('Partie fortsetzen', 'Continue game'),
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  '${opponentLabel(s)} · ${tx('Zug', 'Move')} ${fullMoves(saved.moves.length + 1)}'
                  ' · ${settingsDetails(s)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.play_arrow_rounded, color: AppColors.gold),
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
        const BrandMark(size: 36),
        const SizedBox(width: 12),
        const Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: BrandWordmark(key: Key('home_wordmark'), size: 19),
          ),
        ),
        const SizedBox(width: 12),
        const LanguageButton(key: Key('home_language'), short: true),
        const SizedBox(width: 10),
        Tooltip(
          message: tx('Profil', 'Profile'),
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
    required this.elo,
    required this.level,
    required this.streak,
    this.newcomer = false,
  });

  /// Noch keine Partie gespielt: „Willkommen bei ChessRegent“ statt „zurück“.
  final bool newcomer;
  final String greeting;
  final String name;

  /// Bedenkzeit und Elo, null = noch keine Online-Partie.
  final (RatingCategory, int)? elo;
  final int level;
  final int streak;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      padding: EdgeInsets.zero,
      radius: 24,
      background: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.cardWarm, AppColors.surfaceLow],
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
                    newcomer
                        ? tx('Willkommen bei ChessRegent!', 'Welcome to ChessRegent!')
                        : name == 'Spieler'
                        ? tx('Willkommen zurück!', 'Welcome back!')
                        : tx('Willkommen zurück, $name!', 'Welcome back, $name!'),
                    key: const Key('home_welcome'),
                    style: AppText.display(34),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    newcomer
                        ? tx(
                            'Spiel deine erste Partie – oder lerne zuerst die Regeln in der Schachakademie.',
                            'Play your first game – or learn the rules in the chess academy first.',
                          )
                        : tx('Bereit für deine nächste Partie?', 'Ready for your next game?'),
                    style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.track,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.18),
                      ),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          _Stat(
                            elo == null ? '–' : '${elo!.$2}',
                            elo == null
                                ? tx('Online-Elo', 'Online Elo')
                                : tx('${elo!.$1.label}-Elo', '${elo!.$1.label} Elo'),
                            Icons.trending_up,
                          ),
                          const _StatDivider(),
                          _Stat('$level', tx('Level', 'Level'), Icons.star_outline),
                          const _StatDivider(),
                          _Stat(
                            streak == 1
                                ? tx('1 Tag', '1 day')
                                : tx('$streak Tage', '$streak days'),
                            tx('Serie', 'Streak'),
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
      child: Padding(
       padding: const EdgeInsets.symmetric(horizontal: 6),
       child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: AppColors.gold),
                const SizedBox(width: 6),
                Text(value, style: AppText.display(20, weight: 700)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              style: AppText.overline(color: AppColors.textMuted)
                  .copyWith(fontSize: 10, letterSpacing: AppText.tracking(1.6)),
            ),
          ),
        ],
       ),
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

/// Drei erste Schritte für neue Spieler (verschwindet nach der ersten Partie).
class _FirstSteps extends StatelessWidget {
  const _FirstSteps({required this.onPlayNow});

  final VoidCallback? onPlayNow;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([AcademyService.instance, PuzzleService.instance]),
      builder: (context, _) {
        final steps = [
          (
            Icons.school_outlined,
            tx('Regeln lernen', 'Learn the rules'),
            tx('Schachakademie: Figuren, Züge, Schach und Matt', 'Chess academy: pieces, moves, check and mate'),
            AcademyService.instance.lessons.isNotEmpty,
            () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AcademyPage())),
          ),
          (
            Icons.smart_toy_outlined,
            tx('Erste Partie spielen', 'Play your first game'),
            tx('Gegen den Computer – fang mit Stufe 1 an', 'Against the computer – start with level 1'),
            false,
            onPlayNow ?? () {},
          ),
          (
            Icons.extension_outlined,
            tx('Tagesrätsel lösen', 'Solve the daily puzzle'),
            tx('Jeden Tag ein neues, mit Tipp', 'A new one every day, with hints'),
            PuzzleService.instance.dailyResult() != null,
            () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PuzzlePage(mode: PuzzleMode.daily))),
          ),
        ];
        return LuxuryCard(
          key: const Key('first_steps'),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx('ERSTE SCHRITTE', 'FIRST STEPS'), style: AppText.overline()),
              const SizedBox(height: 8),
              for (var i = 0; i < steps.length; i++)
                InkWell(
                  key: Key('first_step_$i'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: steps[i].$5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: steps[i].$4 ? AppColors.goldGradient : null,
                            border: steps[i].$4
                                ? null
                                : Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
                          ),
                          alignment: Alignment.center,
                          child: steps[i].$4
                              ? Icon(Icons.check, size: 18, color: AppColors.onGold)
                              : Text('${i + 1}',
                                  style: AppText.display(15, weight: 700, color: AppColors.gold)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(steps[i].$2,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    decoration: steps[i].$4 ? TextDecoration.lineThrough : null,
                                  )),
                              Text(steps[i].$3,
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        Icon(steps[i].$1, size: 20, color: AppColors.gold.withValues(alpha: 0.8)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
