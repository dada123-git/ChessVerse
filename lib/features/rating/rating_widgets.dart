import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import 'glicko.dart';
import 'rating_book.dart';
import 'royal_rank.dart';

const kGainColor = Color(0xFF6FBF73);
const kLossColor = Color(0xFFE07A6A);

/// Symbol je Kategorie.
IconData categoryIcon(RatingCategory c) => switch (c) {
  RatingCategory.bullet => Icons.bolt,
  RatingCategory.blitz => Icons.local_fire_department_outlined,
  RatingCategory.rapid => Icons.timer_outlined,
  RatingCategory.computer => Icons.smart_toy_outlined,
};

/// „+12“ / „−8“ / „±0“.
String signed(int v) =>
    ltr(v > 0 ? '+$v' : (v < 0 ? '−${-v}' : '±0'));

/// Kategorien mit Elo, die angezeigt werden. Gegen den Computer gibt es
/// keine Elo mehr (alte Werte bleiben intern gespeichert).
const kEloCategories = [RatingCategory.bullet, RatingCategory.blitz, RatingCategory.rapid];

/// Blitz und Rapid immer. Bullet nur, wenn man es schon gespielt hat: In der
/// normalen Online-Suche gibt es kein Bullet, nur in Arenen und Clan-Duellen.
List<RatingCategory> visibleEloCategories(RatingBook book) => [
  for (final c in kEloCategories)
    if (c != RatingCategory.bullet || book[c].games > 0) c,
];

/// Grüne/rote Pille: „Blitz-Elo 1200 → 1236 (+36)“.

class EloChangePill extends StatelessWidget {
  const EloChangePill({super.key, required this.entry});

  final RatingEntry entry;

  @override
  Widget build(BuildContext context) {
    final up = entry.change >= 0;
    final c = up ? kGainColor : kLossColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: c.withValues(alpha: 0.14),
        border: Border.all(color: c.withValues(alpha: 0.5)),
      ),
      child: Text(
        '${entry.category.label}-Elo ${ltr('${entry.before} → ${entry.after}')}'
        ' (${signed(entry.change)})${entry.provisional ? tx(' · vorläufig', ' · provisional') : ''}',
        style: TextStyle(
          color: AppColors.text,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// „1 Partie“ / „3 Partien“.
String gamesText(int n) => n == 1
    ? tx('1 Partie', '1 game')
    : tx('$n Partien', '$n games');

/// Elo als Zahl. Vorläufig wird NICHT mit „?“ markiert, sondern daneben in
/// Worten erklärt ([provisionalText]). Ohne gespielte Partie „–“ statt des
/// Startwerts 1200.
String eloText(CategoryRating r) => r.games == 0 ? '–' : '${r.rating}';

/// Erklärung einer vorläufigen Wertung (leer, wenn bestätigt).
String provisionalText(CategoryRating r) {
  if (!r.provisional()) return '';
  final left = kProvisionalGames - r.games;
  return left > 0
      ? tx('Vorläufige Wertung – deine Spielstärke wird noch ermittelt (noch $left ${left == 1 ? 'Partie' : 'Partien'}).',
          'Provisional rating – your strength is still being measured ($left more ${left == 1 ? 'game' : 'games'}).')
      : tx('Vorläufige Wertung – nach längerer Pause noch unsicher. Ein paar Partien, dann steht sie wieder fest.',
          'Provisional rating – uncertain after a break. A few games and it is settled again.');
}

/// Kompakte Karte einer Kategorie: Symbol, Name, Elo, Partien, Rekord.
class RatingTile extends StatelessWidget {
  const RatingTile({
    super.key,
    required this.category,
    required this.rating,
    this.onTap,
  });

  final RatingCategory category;
  final CategoryRating rating;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final provisional = rating.provisional();
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(categoryIcon(category), size: 18, color: AppColors.gold),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      category.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  RankBadge(
                    key: Key('rank_badge_${category.name}'),
                    rank: rankOf(rating),
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  eloText(rating),
                  key: Key('elo_${category.name}'),
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Text(
                rating.games == 0
                    ? tx('Noch keine Wertung', 'No rating yet')
                    : provisional
                    ? tx('Vorläufig · ${gamesText(rating.games)}', 'Provisional · ${gamesText(rating.games)}')
                    : gamesText(rating.games),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
              ),
              if (rating.games > 0)
                Text(
                rating.peak == null
                    ? tx('Rekord: –', 'Best: –')
                    : tx('Rekord: ${rating.peak}', 'Best: ${rating.peak}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.gold, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eine Kachel je Bedenkzeit nebeneinander.
class RatingTiles extends StatelessWidget {
  const RatingTiles({super.key, required this.book, this.onTap});

  final RatingBook book;
  final void Function(RatingCategory c)? onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cats = visibleEloCategories(book);
        final perRow = c.maxWidth < 520 ? 2 : cats.length;
        final w = (c.maxWidth - 8 * (perRow - 1)) / perRow;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final cat in cats)
              SizedBox(
                width: w,
                child: RatingTile(
                  category: cat,
                  rating: book[cat],
                  onTap: onTap == null ? null : () => onTap!(cat),
                ),
              ),
          ],
        );
      },
    );
  }
}
