import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'ornaments.dart';

/// Maximale Inhaltsbreite für Detailseiten (Text, Formulare, Brett).
const double kMaxContentWidth = 720;

/// Breitere Inhaltsbreite für Übersichtsseiten mit Kachel-Raster.
const double kWideContentWidth = 980;

/// Hintergrund mit sanftem Goldschimmer, Schachbrett-Ornamenten und
/// zentrierter, begrenzter Inhaltsbreite. Auf breiten Bildschirmen füllen
/// große, sehr blasse Figuren die Seitenränder.
class RoyalScaffold extends StatelessWidget {
  const RoyalScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.maxWidth = kMaxContentWidth,
    this.decor = true,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final double maxWidth;

  /// Ornamente im Hintergrund zeigen.
  final bool decor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -1.1),
            radius: 1.3,
            colors: [AppColors.glow, AppColors.background],
            stops: const [0, 0.65],
          ),
        ),
        child: Stack(
          children: [
            if (decor) Positioned.fill(child: RoyalBackdrop(contentWidth: maxWidth)),
            SafeArea(
              bottom: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dekor hinter dem Inhalt: Schachbrett-Ecken und (bei Platz) große,
/// sehr blasse Figuren-Silhouetten links und rechts.
class RoyalBackdrop extends StatelessWidget {
  const RoyalBackdrop({super.key, required this.contentWidth});

  final double contentWidth;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(builder: (context, c) {
        final side = (c.maxWidth - contentWidth) / 2;
        final wide = side >= 150;
        final alpha = AppColors.isDark ? 0.07 : 0.10;
        Widget piece(String asset, double size) => Opacity(
              opacity: alpha,
              child: Image.asset(asset,
                  width: size,
                  height: size,
                  filterQuality: FilterQuality.medium,
                  color: AppColors.gold,
                  colorBlendMode: BlendMode.srcIn),
            );
        return Stack(children: [
          Positioned(
            top: -40,
            right: -60,
            child: Transform.rotate(
              angle: 0.5,
              child: const SizedBox(width: 260, height: 260, child: ChessboardPattern(opacity: 0.05)),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -80,
            child: Transform.rotate(
              angle: -0.4,
              child: const SizedBox(width: 300, height: 300, child: ChessboardPattern(opacity: 0.04)),
            ),
          ),
          if (wide) ...[
            Positioned(
              left: (side - 320).clamp(-40.0, 90.0),
              bottom: 30,
              child: piece('assets/pieces/wN.png', side.clamp(160.0, 320.0)),
            ),
            Positioned(
              left: (side - 210).clamp(-20.0, 140.0),
              top: 90,
              child: piece('assets/pieces/wB.png', (side * 0.55).clamp(90.0, 170.0)),
            ),
            Positioned(
              right: (side - 320).clamp(-40.0, 90.0),
              top: 60,
              child: piece('assets/pieces/wQ.png', side.clamp(160.0, 320.0)),
            ),
            Positioned(
              right: (side - 220).clamp(-20.0, 140.0),
              bottom: 50,
              child: piece('assets/pieces/wR.png', (side * 0.5).clamp(90.0, 160.0)),
            ),
            Positioned(left: side - 24, top: 0, bottom: 0, child: const _VLine()),
            Positioned(right: side - 24, top: 0, bottom: 0, child: const _VLine()),
          ],
        ]);
      }),
    );
  }
}

class _VLine extends StatelessWidget {
  const _VLine();

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.gold.withValues(alpha: 0),
              AppColors.gold.withValues(alpha: 0.18),
              AppColors.gold.withValues(alpha: 0),
            ],
          ),
        ),
      );
}
