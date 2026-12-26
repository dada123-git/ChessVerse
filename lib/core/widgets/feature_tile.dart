import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'luxury_card.dart';
import 'ornaments.dart';

/// Kachel: Icon im Goldring, Titel, Untertitel, Pfeil. Dazu ein großes,
/// blasses Wasserzeichen-Icon rechts, damit die Kachel nicht leer wirkt.
class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.tall = false,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  /// Statt des Pfeils (z. B. eine kleine Zahl).
  final Widget? trailing;

  /// Höhere Kachel mit zweizeiligem Untertitel (für Raster).
  final bool tall;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -14,
              bottom: -18,
              child: Icon(icon,
                  size: tall ? 96 : 76, color: AppColors.gold.withValues(alpha: 0.07)),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: tall ? 18 : 14),
              child: Row(
                children: [
                  GoldIconBadge(icon, size: tall ? 50 : 44),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 3),
                          Text(subtitle!,
                              maxLines: tall ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                        ],
                      ],
                    ),
                  ),
                  trailing ?? Icon(Icons.chevron_right, color: AppColors.gold.withValues(alpha: 0.7)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Raster aus Kacheln: 1 Spalte auf dem Handy, 2–3 auf breiten Bildschirmen.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children, this.minTileWidth = 300, this.gap = 12});

  final List<Widget> children;
  final double minTileWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = (c.maxWidth / minTileWidth).floor().clamp(1, 3);
      if (cols == 1) {
        return Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ]);
      }
      final rows = <Widget>[];
      for (var i = 0; i < children.length; i += cols) {
        if (i > 0) rows.add(SizedBox(height: gap));
        rows.add(IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var j = 0; j < cols; j++) ...[
              if (j > 0) SizedBox(width: gap),
              Expanded(child: i + j < children.length ? children[i + j] : const SizedBox()),
            ],
          ]),
        ));
      }
      return Column(children: rows);
    });
  }
}
