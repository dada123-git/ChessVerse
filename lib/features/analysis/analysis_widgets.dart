import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'game_analysis.dart';

/// Farbe je Zug-Einstufung.
Color moveClassColor(MoveClass c) => switch (c) {
  MoveClass.brilliant => const Color(0xFF4FC3C9),
  MoveClass.great => const Color(0xFF6E9BE0),
  MoveClass.best => AppColors.gold,
  MoveClass.excellent => const Color(0xFF7FC47F),
  MoveClass.good => const Color(0xFF8BC48A),
  MoveClass.book => const Color(0xFFB59A72),
  MoveClass.miss => const Color(0xFFD9708F),
  MoveClass.inaccuracy => const Color(0xFFE6C35C),
  MoveClass.mistake => const Color(0xFFE8954A),
  MoveClass.blunder => const Color(0xFFE05A4F),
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
  });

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
        void pick(double dx) {
          if (evals.length < 2) return;
          final i = (dx / c.maxWidth * (evals.length - 1)).round();
          onSelect(i.clamp(0, evals.length - 1));
        }

        return GestureDetector(
          key: const Key('eval_graph'),
          onTapDown: (d) => pick(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => pick(d.localPosition.dx),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CustomPaint(
              size: Size(c.maxWidth, height),
              painter: _EvalPainter(evals, moves, selectedPly),
            ),
          ),
        );
      },
    );
  }
}

class _EvalPainter extends CustomPainter {
  _EvalPainter(this.evals, this.moves, this.selected);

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

    // Fehler markieren
    for (final m in moves) {
      if (!m.moveClass.isError) continue;
      final i = m.ply + 1;
      if (i >= n) continue;
      canvas.drawCircle(
        Offset(x(i), y(i)),
        3.5,
        Paint()..color = moveClassColor(m.moveClass),
      );
    }

    // Gewählter Zug
    final sx = x(selected.clamp(0, n - 1));
    canvas.drawLine(
      Offset(sx, 0),
      Offset(sx, size.height),
      Paint()
        ..color = AppColors.gold
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_EvalPainter old) =>
      old.evals != evals || old.selected != selected || old.moves != moves;
}

/// Einfaches Liniendiagramm (z. B. Spielstärke über die Zeit).
class LineChart extends StatelessWidget {
  const LineChart({super.key, required this.values, this.height = 140});

  final List<int> values;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: CustomPaint(
      size: Size(double.infinity, height),
      painter: _LinePainter(values),
    ),
  );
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
