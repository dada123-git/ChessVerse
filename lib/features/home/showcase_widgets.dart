import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../analysis/analysis_widgets.dart';
import '../analysis/game_analysis.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../library/library_content.dart';
import '../library/library_page.dart';
import '../profile/game_labels.dart';
import '../profile/game_review_page.dart';
import '../puzzles/puzzle_page.dart';
import '../puzzles/puzzle_service.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import '../../core/widgets/left_to_right.dart';

/// Kleines, nicht bedienbares Brett (Vorschau).
class MiniBoard extends StatelessWidget {
  const MiniBoard({super.key, required this.position, this.size = 150, this.flipped = false});

  final ChessPosition position;
  final double size;
  final bool flipped;

  @override
  Widget build(BuildContext context) {
    return LeftToRight(child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
        boxShadow: [BoxShadow(color: AppColors.softShadow(0.4), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: SizedBox(
          width: size,
          height: size,
          child: ChessBoard(
            position: position,
            selected: null,
            lastMove: null,
            flipped: flipped,
            interactive: false,
            shadow: false,
            onSquareTap: (_) {},
            onDragStart: (_) {},
            onDrop: (_, _) {},
          ),
        ),
      ),
    ));
  }
}

/// Große Kopf-Karte mit Schachbrett-Ornament, Text, Knöpfen und optionaler
/// Grafik rechts (z. B. ein Mini-Brett).
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    super.key,
    required this.overline,
    required this.title,
    this.text,
    this.stats = const [],
    this.actions = const [],
    this.side,
    this.leading,
    this.compactSide = false,
  });

  /// Auf schmalen Bildschirmen [side] verkleinert neben den Titel setzen
  /// (statt groß darunter).
  final bool compactSide;

  /// Kleines Bild links neben Überschrift und Titel (z. B. Spieler-Symbol).
  final Widget? leading;

  final String overline;
  final String title;
  final String? text;
  final List<StatCell> stats;
  final List<Widget> actions;
  final Widget? side;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      padding: EdgeInsets.zero,
      background: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.surfaceHigh, AppColors.surface, AppColors.cardWarm],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(children: [
          const PositionedDirectional(
            end: -30,
            top: -30,
            child: SizedBox(width: 220, height: 220, child: ChessboardPattern(opacity: 0.07)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth >= 430;
              final showSide = side != null && wide;
              final besideTitle = side != null && !wide && compactSide;
              final body = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (leading == null && besideTitle)
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(overline.toUpperCase(), style: AppText.overline()),
                              const SizedBox(height: 6),
                              FitWordsText(title, style: AppText.display(24)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 76,
                          height: 76,
                          child: FittedBox(child: side!),
                        ),
                      ],
                    )
                  else if (leading == null) ...[
                    Text(overline.toUpperCase(), style: AppText.overline()),
                    const SizedBox(height: 6),
                    FitWordsText(title, style: AppText.display(26)),
                  ] else
                    Row(
                      children: [
                        leading!,
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(overline.toUpperCase(), style: AppText.overline()),
                              const SizedBox(height: 4),
                              FitWordsText(title, style: AppText.display(26), maxLines: 2),
                            ],
                          ),
                        ),
                      ],
                    ),
                  if (text != null) ...[
                    const SizedBox(height: 6),
                    Text(text!, style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                  ],
                  if (stats.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    if (!wide && stats.length <= 3)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final st in stats)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: st,
                              ),
                            ),
                        ],
                      )
                    else
                      Wrap(spacing: 22, runSpacing: 10, children: stats),
                  ],
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Wrap(spacing: 10, runSpacing: 10, children: actions),
                  ],
                ],
              );
              if (!showSide) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  body,
                  if (side != null && !besideTitle) ...[const SizedBox(height: 16), Center(child: side!)],
                ]);
              }
              return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(child: body),
                const SizedBox(width: 18),
                side!,
              ]);
            }),
          ),
        ]),
      ),
    );
  }
}

/// Kennzahl mit Icon (für Banner).
class StatCell extends StatelessWidget {
  const StatCell(this.icon, this.value, this.label, {super.key});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: AppColors.gold),
        const SizedBox(width: 6),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(value, style: AppText.display(20, weight: 700)),
          ),
        ),
      ]),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(label.toUpperCase(), style: AppText.overline(color: AppColors.textMuted)),
      ),
    ]);
  }
}

/// Kleiner Knopf mit Goldrand.
class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: AppColors.gold),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.55)),
          foregroundColor: AppColors.text,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
}

/// Tagesrätsel mit kleinem Brett.
class DailyPuzzleCard extends StatelessWidget {
  const DailyPuzzleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = PuzzleService.instance;
    final p = s.daily();
    if (p == null) return const SizedBox.shrink();
    final pos = ChessPosition.fromFen(p.fen);
    final done = s.dailyResult();
    final toMove = pos.sideToMove == PieceColor.white ? tx('Weiß am Zug', 'White to move') : tx('Schwarz am Zug', 'Black to move');
    return LuxuryCard(
      key: const Key('daily_puzzle_card'),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const PuzzlePage(mode: PuzzleMode.daily))),
      child: Row(children: [
        MiniBoard(position: pos, size: 118, flipped: pos.sideToMove == PieceColor.black),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tx('TAGESRÄTSEL', 'DAILY PUZZLE'), style: AppText.overline()),
            const SizedBox(height: 4),
            Text(p.theme.label, style: AppText.display(19, weight: 700)),
            Text('$toMove · ${tx('Wertung', 'rating')} ${p.rating}',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            const SizedBox(height: 8),
            Text(
              done == null
                  ? tx('Findest du den besten Zug? →', 'Can you find the best move? →')
                  : done
                      ? tx('Heute gelöst ✓  Serie: ${s.dailyStreak()}', 'Solved today ✓  Streak: ${s.dailyStreak()}')
                      : tx('Morgen gibt es ein neues.', 'A new one tomorrow.'),
              style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// Ein Schachbegriff pro Tag aus der Bibliothek.
class TipOfTheDayCard extends StatelessWidget {
  const TipOfTheDayCard({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final d = now ?? DateTime.now();
    final day = DateTime(d.year, d.month, d.day).difference(DateTime(2026)).inDays;
    final t = glossary[day.abs() % glossary.length];
    return LuxuryCard(
      key: const Key('tip_of_day'),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GlossaryPage())),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const GoldIconBadge(Icons.lightbulb_outline),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tx('BEGRIFF DES TAGES', 'TERM OF THE DAY'), style: AppText.overline()),
            const SizedBox(height: 4),
            Text(t.term, style: AppText.display(18, weight: 700)),
            const SizedBox(height: 4),
            Text(t.text, maxLines: 3, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          ]),
        ),
      ]),
    );
  }
}

/// Die letzten Partien als kleine Liste.
class RecentGamesCard extends StatelessWidget {
  const RecentGamesCard({super.key, this.limit = 3});

  final int limit;

  @override
  Widget build(BuildContext context) {
    final games = AppData.instance.history.take(limit).toList();
    return LuxuryCard(
      key: const Key('recent_games'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tx('LETZTE PARTIEN', 'RECENT GAMES'), style: AppText.overline()),
        const SizedBox(height: 8),
        if (games.isEmpty)
          Text(tx('Noch keine Partie. Tipp auf „Jetzt spielen“!', 'No games yet. Tap “Play now”!'),
              style: TextStyle(color: AppColors.textMuted)),
        for (final r in games)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => GameReviewPage(record: r))),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                _ResultDot(r),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(opponentLabel(r.settings), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                Text(dateLabel(r.endedAt), style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _ResultDot extends StatelessWidget {
  const _ResultDot(this.r);
  final GameRecord r;

  @override
  Widget build(BuildContext context) {
    final s = r.playerScore;
    final (label, color) = switch (s) {
      1.0 => (tx('S', 'W'), moveClassColor(MoveClass.good)),
      0.0 => (tx('N', 'L'), moveClassColor(MoveClass.blunder)),
      0.5 => (tx('R', 'D'), AppColors.textMuted),
      _ => ('·', AppColors.textMuted),
    };
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.18),
          border: Border.all(color: color.withValues(alpha: 0.7))),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}

/// Goldener Fortschrittsring mit Prozentzahl.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 120,
        height: 120,
        child: Stack(alignment: Alignment.center, children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 9,
              color: AppColors.gold,
              backgroundColor: AppColors.track,
            ),
          ),
          Text('${(value * 100).round()} %', style: AppText.display(22, weight: 700)),
        ]),
      );
}

/// Text, der lange Einzelwörter nicht mitten im Wort trennt: Passt das
/// längste Wort nicht in die Breite, wird die Schrift so weit verkleinert,
/// dass es passt (wichtig bei großer Schrift und schmalen Handys).
class FitWordsText extends StatelessWidget {
  const FitWordsText(this.text, {super.key, required this.style, this.maxLines});

  final String text;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(builder: (context, c) {
      var st = style;
      if (c.maxWidth.isFinite && c.maxWidth > 0) {
        var widest = 0.0;
        for (final w in text.split(RegExp(r'\s+'))) {
          if (w.isEmpty) continue;
          final tp = TextPainter(
            text: TextSpan(text: w, style: style),
            textDirection: TextDirection.ltr,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          if (tp.width > widest) widest = tp.width;
        }
        if (widest > c.maxWidth && style.fontSize != null) {
          st = style.copyWith(fontSize: style.fontSize! * c.maxWidth / widest * 0.98);
        }
      }
      return Text(
        text,
        style: st,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );
    });
  }
}
