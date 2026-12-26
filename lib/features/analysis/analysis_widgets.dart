import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';
import 'game_analysis.dart';
import '../../core/widgets/left_to_right.dart';

/// Farbe je Zug-Einstufung.
/// Eigene „Royal Luxury“-Farben (Edelsteine und Metalle).
Color moveClassColor(MoveClass c) => switch (c) {
  MoveClass.brilliant => const Color(0xFFB88AE8), // Amethyst
  MoveClass.great => const Color(0xFFE2A982), // Roségold
  MoveClass.best => AppColors.gold,
  MoveClass.excellent => const Color(0xFF6FBF9A), // Jade
  MoveClass.good => const Color(0xFF9DB88A), // Salbei
  MoveClass.book => const Color(0xFFC8B48C), // Pergament
  MoveClass.miss => const Color(0xFF9A8FB8), // Schiefer-Violett
  MoveClass.inaccuracy => const Color(0xFFE3C064), // Bernstein
  MoveClass.mistake => const Color(0xFFD9874A), // Kupfer
  MoveClass.blunder => const Color(0xFFC9433F), // Rubin
};

/// Bewertungsgraph: Fläche = Gewinnchance von Weiß (oben 100 %, unten 0 %).
/// Antippen oder Ziehen wählt einen Halbzug.
class EvalGraph extends StatelessWidget {
  const EvalGraph({
    super.key,
    required this.evals,
    required this.moves,
    required this.selectedPly,
    required this.onSelect,
    this.height = 120,
    this.focus,
    this.legend = true,
  });

  /// Seite des Spielers: dessen Fehler gefüllt, die des Gegners als Ring.
  final PieceColor? focus;

  /// Legende unter dem Graphen.
  final bool legend;

  final List<PositionEval> evals;
  final List<MoveAnalysis> moves;

  /// Gewählte Stellung (0 = Start, n = nach n Halbzügen).
  final int selectedPly;
  final ValueChanged<int> onSelect;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final n = evals.length;
        double xOf(int i) => n < 2 ? c.maxWidth / 2 : i * c.maxWidth / (n - 1);

        /// Nächster Datenpunkt; markierte Fehler „ziehen“ den Klick an,
        /// damit man sie auch bei langen Partien genau trifft.
        int nearest(Offset pos, {bool snap = true}) {
          var i = (pos.dx / c.maxWidth * (n - 1)).round().clamp(0, n - 1);
          if (snap) {
            double best = 14;
            for (final m in moves) {
              if (!m.moveClass.isError) continue;
              final k = m.ply + 1;
              if (k >= n) continue;
              final d = (xOf(k) - pos.dx).abs();
              if (d < best) {
                best = d;
                i = k;
              }
            }
          }
          return i;
        }

        final graph = MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            key: const Key('eval_graph'),
            onTapDown: (d) {
              if (n >= 2) onSelect(nearest(d.localPosition));
            },
            onHorizontalDragUpdate: (d) {
              if (n >= 2) onSelect(nearest(d.localPosition, snap: false));
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CustomPaint(
                size: Size(c.maxWidth, height),
                painter: _EvalPainter(evals, moves, selectedPly, focus),
              ),
            ),
          ),
        );
        if (!legend) return graph;
        Widget dot(MoveClass mc, double r) => Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: r * 2,
                height: r * 2,
                decoration: BoxDecoration(shape: BoxShape.circle, color: moveClassColor(mc)),
              ),
              const SizedBox(width: 4),
              Text(mc.label, style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            graph,
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                dot(MoveClass.inaccuracy, 3.5),
                dot(MoveClass.mistake, 4.5),
                dot(MoveClass.blunder, 5.5),
                if (focus != null)
                  Text(tx('Gefüllt = deine Fehler, Ring = Gegner',
                          'Filled = your mistakes, ring = opponent'),
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                Text(tx('Tippe auf einen Punkt, um zur Stellung zu springen.',
                        'Tap a point to jump to that position.'),
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _EvalPainter extends CustomPainter {
  _EvalPainter(this.evals, this.moves, this.selected, this.focus);

  final PieceColor? focus;

  final List<PositionEval> evals;
  final List<MoveAnalysis> moves;
  final int selected;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1B1A1F),
    );
    if (evals.isEmpty) return;
    final n = evals.length;
    double x(int i) => n == 1 ? size.width / 2 : i * size.width / (n - 1);
    double y(int i) =>
        size.height * (1 - winPercent(evals[i].scoreWhite) / 100);

    final area = Path()..moveTo(0, size.height);
    for (var i = 0; i < n; i++) {
      area.lineTo(x(i), y(i));
    }
    area
      ..lineTo(x(n - 1), size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = const Color(0xFFEDE3CC));

    // Mittellinie (ausgeglichen)
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      Paint()
        ..color = AppColors.gold.withValues(alpha: 0.6)
        ..strokeWidth = 1,
    );

    final line = Path()..moveTo(x(0), y(0));
    for (var i = 1; i < n; i++) {
      line.lineTo(x(i), y(i));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.goldDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Datenpunkte (bei nicht zu langen Partien sichtbar)
    if (n <= 160) {
      final p = Paint()..color = AppColors.goldDeep.withValues(alpha: 0.55);
      for (var i = 0; i < n; i++) {
        canvas.drawCircle(Offset(x(i), y(i)), 1.6, p);
      }
    }

    // Gewählter Zug
    final si = selected.clamp(0, n - 1);
    final sx = x(si);
    canvas.drawLine(
      Offset(sx, 0),
      Offset(sx, size.height),
      Paint()
        ..color = AppColors.gold
        ..strokeWidth = 2,
    );

    // Fehler markieren: je schwerer, desto größer. Mit Spielerseite:
    // eigene Fehler gefüllt, Fehler des Gegners als Ring.
    for (final m in moves) {
      if (!m.moveClass.isError) continue;
      final i = m.ply + 1;
      if (i >= n) continue;
      final r = switch (m.moveClass) {
        MoveClass.inaccuracy => 3.5,
        MoveClass.mistake => 4.5,
        _ => 5.5,
      };
      final c = moveClassColor(m.moveClass);
      final o = Offset(x(i), y(i));
      canvas.drawCircle(o, r + 1.2, Paint()..color = const Color(0xFF1B1A1F));
      if (focus != null && m.mover != focus) {
        canvas.drawCircle(
            o,
            r - 0.6,
            Paint()
              ..color = c
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2);
      } else {
        canvas.drawCircle(o, r, Paint()..color = c);
      }
    }

    // Gewählter Punkt
    canvas.drawCircle(
        Offset(sx, y(si)),
        5,
        Paint()
          ..color = AppColors.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_EvalPainter old) =>
      old.evals != evals ||
      old.selected != selected ||
      old.moves != moves ||
      old.focus != focus;
}

/// Einfaches Liniendiagramm (z. B. Spielstärke über die Zeit).
class LineChart extends StatelessWidget {
  const LineChart({super.key, required this.values, this.height = 140});

  final List<int> values;
  final double height;

  @override
  Widget build(BuildContext context) => LeftToRight(child: ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: CustomPaint(
      size: Size(double.infinity, height),
      painter: _LinePainter(values),
    ),
  ));
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values) : palette = AppColors.palette;
  final List<int> values;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = palette.isDark ? const Color(0xFF1B1A1F) : palette.surfaceLow,
    );
    if (values.isEmpty) return;
    var lo = values.reduce((a, b) => a < b ? a : b);
    var hi = values.reduce((a, b) => a > b ? a : b);
    if (hi - lo < 40) {
      final mid = (hi + lo) / 2;
      lo = (mid - 20).floor();
      hi = (mid + 20).ceil();
    }
    const padY = 18.0;
    const padX = 40.0;
    final w = size.width - padX - 8;
    final h = size.height - 2 * padY;
    double x(int i) =>
        padX + (values.length == 1 ? w / 2 : i * w / (values.length - 1));
    double y(int v) => padY + h * (1 - (v - lo) / (hi - lo));

    final text = TextPainter(textDirection: TextDirection.ltr);
    for (final v in [lo, hi]) {
      text.text = TextSpan(
        text: '$v',
        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
      );
      text.layout();
      text.paint(canvas, Offset(4, y(v) - text.height / 2));
      canvas.drawLine(
        Offset(padX, y(v)),
        Offset(size.width - 8, y(v)),
        Paint()..color = AppColors.divider,
      );
    }

    final fill = Path()..moveTo(x(0), size.height);
    final line = Path();
    for (var i = 0; i < values.length; i++) {
      final p = Offset(x(i), y(values[i]));
      fill.lineTo(p.dx, p.dy);
      i == 0 ? line.moveTo(p.dx, p.dy) : line.lineTo(p.dx, p.dy);
    }
    fill
      ..lineTo(x(values.length - 1), size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.gold.withValues(alpha: 0.35),
            AppColors.gold.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      Offset(x(values.length - 1), y(values.last)),
      4,
      Paint()..color = AppColors.goldLight,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.values != values || old.palette != palette;
}
