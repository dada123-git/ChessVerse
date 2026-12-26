/// Datenleiste während der Partie und ausführlicher Coach-Bericht danach.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import 'coach_analyst.dart';
import 'coach_insight.dart';
import 'coach_panel.dart' show toneColor;

/// Kleine Kacheln mit Zahlen zur Stellung (Material, König, Bedroht …).
class CoachStatsRow extends StatefulWidget {
  const CoachStatsRow({super.key, required this.stats});
  final List<StatChip> stats;
  @override
  State<CoachStatsRow> createState() => _CoachStatsRowState();
}

class _CoachStatsRowState extends State<CoachStatsRow> {
  bool _legend = false;
  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('coach_stats'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(spacing: 4, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          for (final c in widget.stats) _Chip(c),
          InkWell(
            key: const Key('coach_stats_legend'),
            onTap: () => setState(() => _legend = !_legend),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(Icons.help_outline, size: 16, color: AppColors.textMuted),
            ),
          ),
        ]),
        if (_legend)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(statsLegend(), style: TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.3)),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.c);
  final StatChip c;
  @override
  Widget build(BuildContext context) {
    final col = toneColor(c.tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: col.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: col.withValues(alpha: 0.45)),
      ),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: '${c.label} ', style: TextStyle(color: AppColors.textMuted)),
          TextSpan(text: c.value, style: TextStyle(fontWeight: FontWeight.w700, color: col)),
        ]),
        style: const TextStyle(fontSize: 11.5),
      ),
    );
  }
}

/// Ausführlicher Bericht nach einer Trainingspartie.
class CoachReportView extends StatelessWidget {
  const CoachReportView({super.key, required this.report, this.previousAccuracy});
  final CoachReport report;
  final int? previousAccuracy;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final a = r.accuracy;
    final accColor = a >= 80 ? toneColor(CoachTone.good) : a >= 60 ? AppColors.gold : toneColor(CoachTone.bad);
    final prev = previousAccuracy;
    final tp = r.turningPoint;
    TextStyle h() => TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.gold);
    return Column(
      key: const Key('coach_report'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tx('Coach-Bericht', 'Coach report'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: AppColors.gold)),
        const SizedBox(height: 4),
        Row(children: [
          Text('$a %', key: const Key('coach_report_accuracy'),
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: accColor)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              [
                tx('Genauigkeit', 'Accuracy'),
                if (prev != null)
                  a > prev
                      ? tx('↑ besser als dein Schnitt ($prev %)', '↑ better than your average ($prev%)')
                      : a < prev
                          ? tx('↓ unter deinem Schnitt ($prev %)', '↓ below your average ($prev%)')
                          : tx('= wie dein Schnitt', '= your average'),
              ].join('\n'),
              style: TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.3),
            ),
          ),
        ]),
        const SizedBox(height: 4),
        Wrap(spacing: 4, runSpacing: 4, children: [
          _Chip(StatChip(tx('Züge', 'Moves'), '${r.moves.length}', CoachTone.info)),
          _Chip(StatChip(tx('Gut', 'Good'), '${r.good}', CoachTone.good)),
          _Chip(StatChip(tx('Ungenau', 'Inaccurate'), '${r.count(MoveQuality.inaccuracy)}', CoachTone.info)),
          _Chip(StatChip(tx('Fehler', 'Mistakes'), '${r.count(MoveQuality.mistake)}', CoachTone.warn)),
          _Chip(StatChip(tx('Grob', 'Blunders'), '${r.count(MoveQuality.blunder)}', CoachTone.bad)),
          _Chip(StatChip(tx('Beste Serie', 'Best streak'), '${r.bestStreak}', CoachTone.good)),
        ]),
        const SizedBox(height: 6),
        Text(tx('Gewinnchance im Verlauf', 'Winning chance over the game'), style: h()),
        SizedBox(height: 54, child: CustomPaint(key: const Key('coach_report_curve'), painter: _CurvePainter(r.curve))),
        const SizedBox(height: 6),
        Text(tx('Nach Abschnitt', 'By phase'), style: h()),
        for (final e in r.phaseAccuracy.entries)
          _PhaseBar(phase: e.key, accuracy: e.value, errors: r.phaseErrors[e.key] ?? 0),
        if (r.kinds.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(tx('Deine Fehlerarten', 'Your error types'), style: h()),
          for (final e in r.kinds)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('• ${e.key.label}: ${e.value}×', style: const TextStyle(fontSize: 12.5)),
            ),
        ],
        if (r.keyMoments.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(tx('Schlüsselmomente', 'Key moments'), style: h()),
          for (final m in r.keyMoments) _Moment(m: m, turning: identical(m, tp)),
        ],
        if (tp != null && !r.keyMoments.contains(tp))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              tx('Wendepunkt: Zug ${(tp.moveNo + 1) ~/ 2} (${tp.played}) – danach kam ich nicht mehr in Gefahr.',
                  'Turning point: move ${(tp.moveNo + 1) ~/ 2} (${tp.played}) – after that I was never in danger again.'),
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
        const SizedBox(height: 6),
        Text(r.verdict(), key: const Key('coach_report_verdict'), style: const TextStyle(fontSize: 13, height: 1.3)),
        const SizedBox(height: 4),
        Text(r.nextGoal(), key: const Key('coach_report_goal'),
            style: TextStyle(fontSize: 13, height: 1.3, fontWeight: FontWeight.w700, color: toneColor(CoachTone.good))),
      ],
    );
  }
}

class _PhaseBar extends StatelessWidget {
  const _PhaseBar({required this.phase, required this.accuracy, required this.errors});
  final GamePhase phase;
  final int accuracy;
  final int errors;
  @override
  Widget build(BuildContext context) {
    final col = accuracy >= 80 ? toneColor(CoachTone.good) : accuracy >= 60 ? AppColors.gold : toneColor(CoachTone.bad);
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(children: [
        SizedBox(width: 86, child: Text(phase.label, style: const TextStyle(fontSize: 12))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: accuracy / 100,
              minHeight: 8,
              color: col,
              backgroundColor: AppColors.textMuted.withValues(alpha: 0.2),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text('$accuracy %${errors > 0 ? ' · ${tx('$errors Fehler', '$errors err.')}' : ''}', style: const TextStyle(fontSize: 11.5)),
      ]),
    );
  }
}

/// Schlüsselmoment: was passiert ist; der bessere Zug erst auf Wunsch.
class _Moment extends StatefulWidget {
  const _Moment({required this.m, required this.turning});
  final MoveLog m;
  final bool turning;
  @override
  State<_Moment> createState() => _MomentState();
}

class _MomentState extends State<_Moment> {
  bool _show = false;
  @override
  Widget build(BuildContext context) {
    final m = widget.m;
    final no = (m.moveNo + 1) ~/ 2;
    final what = m.kind?.label ?? tx('teurer Zug', 'costly move');
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          tx('Zug $no: ${m.played} – $what. Gewinnchance ${m.winBefore} % → ${m.winAfter} %.${widget.turning ? ' Hier ist die Partie gekippt.' : ''}',
              'Move $no: ${m.played} – $what. Winning chance ${m.winBefore}% → ${m.winAfter}%.${widget.turning ? ' This is where the game turned.' : ''}'),
          style: const TextStyle(fontSize: 12.5, height: 1.3),
        ),
        if (m.better != null)
          _show
              ? Text(tx('Besser war: ${m.better}', 'Better was: ${m.better}'),
                  style: TextStyle(fontSize: 12.5, color: toneColor(CoachTone.good), fontWeight: FontWeight.w700))
              : TextButton(
                  key: Key('coach_moment_${m.moveNo}'),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28)),
                  onPressed: () => setState(() => _show = true),
                  child: Text(tx('Besseren Zug zeigen', 'Show better move'), style: const TextStyle(fontSize: 12)),
                ),
      ]),
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter(this.values);
  final List<int> values;
  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    canvas.drawLine(Offset(0, mid), Offset(size.width, mid), Paint()..color = AppColors.textMuted.withValues(alpha: 0.35));
    if (values.length < 2) return;
    final dx = size.width / (values.length - 1);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final y = size.height * (1 - values[i] / 100);
      final p = Offset(i * dx, y);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = AppColors.gold.withValues(alpha: 0.15));
    canvas.drawPath(path, Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    for (var i = 1; i < values.length; i++) {
      final drop = values[i - 1] - values[i];
      if (drop >= 15) {
        canvas.drawCircle(Offset(i * dx, size.height * (1 - values[i] / 100)), math.max(3, size.height / 16),
            Paint()..color = toneColor(CoachTone.bad));
      }
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) => old.values != values;
}
