/// ChessRegent-Zeichen „Kronen-Turm“ (gleiche Formen wie tool/make_icons.py).
library;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

const _black = Color(0xFF101114);
const _gold = Color(0xFFD4B477);
const _ivory = Color(0xFFF5F0E6);

List<Offset> _octagon(double inset) {
  final a = 4 + inset;
  final b = 96 - inset;
  const c = 12.0;
  return [
    Offset(a + c, a), Offset(b - c, a), Offset(b, a + c), Offset(b, b - c),
    Offset(b - c, b), Offset(a + c, b), Offset(a, b - c), Offset(a, a + c),
  ];
}

const _crown = [Offset(31, 37), Offset(31, 23), Offset(39.5, 30), Offset(50, 17), Offset(60.5, 30), Offset(69, 23), Offset(69, 37)];
const _band = [Offset(29, 39), Offset(71, 39), Offset(71, 44), Offset(29, 44)];
const _body = [Offset(35, 46), Offset(65, 46), Offset(61.5, 70), Offset(38.5, 70)];
const _step1 = [Offset(33, 72.5), Offset(67, 72.5), Offset(67, 77), Offset(33, 77)];
const _step2 = [Offset(28, 79.5), Offset(72, 79.5), Offset(72, 84), Offset(28, 84)];
const _gem = [Offset(50, 51), Offset(55.5, 58), Offset(50, 65), Offset(44.5, 58)];
const _tip = [Offset(50, 9.5), Offset(53, 13.5), Offset(50, 17.5), Offset(47, 13.5)];

/// Das Zeichen im achteckigen Rahmen. Farben sind fest (Markenfarben).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 32, this.framed = true});

  final double size;

  /// false = nur der Kronen-Turm ohne Rahmen.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'ChessRegent',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _BrandPainter(framed)),
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  _BrandPainter(this.framed);

  final bool framed;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 100;
    final detail = size.width >= 64;
    Path poly(List<Offset> pts) => Path()..addPolygon([for (final p in pts) p * k], true);
    if (framed) {
      final o = poly(_octagon(0));
      canvas.drawPath(o, Paint()..color = _black);
      canvas.drawPath(
        o,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (detail ? 2.0 : 3.0) * k
          ..color = _gold,
      );
      if (detail) {
        canvas.drawPath(
          poly(_octagon(4)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8 * k
            ..color = _gold,
        );
        final ray = Paint()
          ..strokeWidth = 0.7 * k
          ..color = _gold.withValues(alpha: 0.43);
        for (final dx in [-30.0, -20.0, -10.0, 10.0, 20.0, 30.0]) {
          canvas.drawLine(Offset(50 + dx * 0.55, 28) * k, Offset(50 + dx, 12) * k, ray);
        }
      }
    } else {
      canvas.translate(-6 * k * 1.12, -6 * k * 1.12);
      canvas.scale(1.12);
    }
    final gold = Paint()..color = _gold;
    for (final s in [_crown, _band, _body, _step1, _step2]) {
      canvas.drawPath(poly(s), gold);
    }
    canvas.drawPath(poly(_gem), Paint()..color = framed ? _black : AppColors.background);
    if (size.width >= 24) canvas.drawPath(poly(_tip), Paint()..color = _ivory);
  }

  @override
  bool shouldRepaint(_BrandPainter old) => old.framed != framed;
}

/// Schriftzug CHESSREGENT (Art Déco: Versalien, weit gesperrt).
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      'CHESSREGENT',
      maxLines: 1,
      style: AppText.display(size, weight: 700, color: color ?? AppColors.gold)
          .copyWith(letterSpacing: size * 0.22),
    );
  }
}
