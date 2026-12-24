import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'baked_paint.dart';

/// Gezeichnete Krone im Goldverlauf (keine Bilddatei nötig).
class CrownMark extends StatelessWidget {
  const CrownMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.8,
      child: CustomPaint(painter: _CrownPainter()),
    );
  }
}

class _CrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final path = Path()
      ..moveTo(w * 0.06, h * 0.30)
      ..lineTo(w * 0.28, h * 0.58)
      ..lineTo(w * 0.50, h * 0.12)
      ..lineTo(w * 0.72, h * 0.58)
      ..lineTo(w * 0.94, h * 0.30)
      ..lineTo(w * 0.84, h * 0.80)
      ..lineTo(w * 0.16, h * 0.80)
      ..close();
    final paint = Paint()
      ..shader = AppColors.goldGradient.createShader(Offset.zero & s);
    canvas.drawPath(path, paint);
    canvas.drawRRect(
      RRect.fromLTRBR(w * 0.16, h * 0.86, w * 0.84, h, Radius.circular(h * 0.04)),
      paint,
    );
    for (final x in [0.06, 0.50, 0.94]) {
      canvas.drawCircle(
          Offset(w * x, x == 0.5 ? h * 0.10 : h * 0.28), w * 0.065, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Dezentes, ausgeblendetes Schachbrettmuster als Hintergrund-Motiv.
class ChessboardPattern extends StatelessWidget {
  const ChessboardPattern({super.key, this.squares = 8, this.opacity = 0.10});

  final int squares;
  final double opacity;

  @override
  Widget build(BuildContext context) => BakedPaint(
        cacheKey: ('board', squares, opacity, AppColors.palette.name),
        paint: (canvas, size) => paintBoard(canvas, size, squares, opacity),
      );

  /// Muster samt weichem Ausblenden zum Rand (einmalig fürs fertige Bild).
  static void paintBoard(Canvas canvas, Size size, int squares, double opacity) {
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());
    canvas.clipRect(rect);
    _BoardPainter(squares, opacity).paint(canvas, size);
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = const RadialGradient(
          center: Alignment(0.6, -0.2),
          radius: 0.9,
          colors: [Colors.white, Colors.transparent],
        ).createShader(rect),
    );
    canvas.restore();
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.n, this.opacity);

  final int n;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.height / n;
    final cols = (size.width / cell).ceil();
    final light = Paint()
      ..color = AppColors.lightSquare.withValues(alpha: opacity);
    final dark = Paint()..color = AppColors.darkSquare.withValues(alpha: opacity * 1.6);
    canvas.save();
    // Leicht gedreht für mehr Tiefe
    canvas.translate(size.width * 0.55, 0);
    canvas.rotate(-math.pi / 14);
    for (var r = -2; r < n + 2; r++) {
      for (var c = 0; c < cols; c++) {
        canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell, cell),
            (r + c).isEven ? light : dark);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BoardPainter old) =>
      old.n != n || old.opacity != opacity;
}

/// Abschnittsüberschrift mit feiner Goldlinie.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Lange Titel auf kleinen Handys umbrechen statt überlaufen.
        ConstrainedBox(
          constraints: BoxConstraints(
              maxWidth: (MediaQuery.sizeOf(context).width - 90).clamp(120, 600)),
          child: Text(title.toUpperCase(), style: AppText.overline()),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                AppColors.gold.withValues(alpha: 0.5),
                AppColors.gold.withValues(alpha: 0),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Seitenkopf: kleine Überzeile, Serif-Titel, Untertitel.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.overline,
    required this.title,
    this.subtitle,
  });

  final String overline;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(overline.toUpperCase(), style: AppText.overline()),
        const SizedBox(height: 8),
        Text(title, style: AppText.display(34)),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle!,
              style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
        ],
      ],
    );
  }
}

/// Runder Icon-Rahmen mit Goldring.
class GoldIconBadge extends StatelessWidget {
  const GoldIconBadge(this.icon, {super.key, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [
          AppColors.gold.withValues(alpha: 0.18),
          AppColors.gold.withValues(alpha: 0.04),
        ]),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
      ),
      child: Icon(icon, color: AppColors.gold, size: size * 0.48),
    );
  }
}
