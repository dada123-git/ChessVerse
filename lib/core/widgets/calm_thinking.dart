/// Ruhige „denkt nach“-Anzeige: drei Punkte, die nur ca. 3x pro Sekunde
/// wechseln. Ein normaler Lade-Kreis zeichnet 60x pro Sekunde die ganze
/// Seite neu – auf schwächeren Rechnern und im Browser ruckelt dann alles.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class CalmThinking extends StatefulWidget {
  const CalmThinking({super.key, this.size = 16, this.color});

  final double size;
  final Color? color;

  @override
  State<CalmThinking> createState() => _CalmThinkingState();
}

class _CalmThinkingState extends State<CalmThinking> {
  int _step = 0;
  late final Timer _timer = Timer.periodic(
    const Duration(milliseconds: 350),
    (_) => setState(() => _step = (_step + 1) % 3),
  );

  @override
  void initState() {
    super.initState();
    _timer; // starten
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color ?? AppColors.gold;
    final d = widget.size / 4;
    return RepaintBoundary(
      child: SizedBox(
        key: const Key('calm_thinking'),
        width: widget.size * 1.4,
        height: widget.size,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: d,
                height: d,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.withValues(alpha: i == _step ? 1 : 0.3),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
