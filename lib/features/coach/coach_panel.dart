/// Lernbereich neben (PC) bzw. unter (Handy) dem Brett: Porträt,
/// aktueller Kommentar mit farbigen Stichpunkten, Erklärung des
/// Trainerzugs, Hinweis-Knopf und „Zug korrigieren“.
library;

import 'dart:math' as math;

import '../../core/widgets/calm_thinking.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../settings/settings_service.dart';
import 'coach_analyst.dart';
import 'coach_elo.dart';
import 'coach_insight.dart';
import 'coach_report_view.dart';
import 'coach_service.dart';
import 'coach_voice.dart';
import 'coaches.dart';
import '../../core/widgets/left_to_right.dart';

Color toneColor(CoachTone t) => switch (t) {
      CoachTone.good => const Color(0xFF6FBF73),
      CoachTone.info => AppColors.gold,
      CoachTone.warn => const Color(0xFFE8A04A),
      CoachTone.bad => const Color(0xFFE06B5F),
    };

IconData _toneIcon(CoachTone t) => switch (t) {
      CoachTone.good => Icons.check_circle_outline,
      CoachTone.info => Icons.lightbulb_outline,
      CoachTone.warn => Icons.warning_amber_rounded,
      CoachTone.bad => Icons.error_outline,
    };

class CoachPanel extends StatefulWidget {
  const CoachPanel({
    super.key,
    required this.persona,
    required this.elo,
    required this.training,
    required this.greeting,
    required this.feedback,
    required this.ownMove,
    this.advice,
    this.showBetter = false,
    this.stats,
    this.report,
    this.previousAccuracy,
    this.onShowBetter,
    this.onTakeBack,
    this.fewHints = false,
    this.onFewHints,
    required this.hint,
    required this.checking,
    required this.awaitCorrection,
    required this.focus,
    required this.compact,
    required this.maxHeight,
    required this.onHint,
    required this.onCorrect,
    required this.onCorrectWithHint,
    required this.onContinue,
  });

  final Persona persona;
  final int? elo;
  final bool training;
  final String? greeting;
  final CoachFeedback? feedback;
  final String? ownMove;
  final String? advice;
  final CoachHint? hint;
  final bool checking;
  final bool awaitCorrection;
  final Weakness? focus;
  final bool compact;
  final double maxHeight;
  final VoidCallback? onHint;
  final VoidCallback onCorrect;
  final VoidCallback onCorrectWithHint;
  final VoidCallback onContinue;
  final bool showBetter;
  final List<StatChip>? stats;
  final CoachReport? report;
  final int? previousAccuracy;
  final VoidCallback? onShowBetter;
  final VoidCallback? onTakeBack;
  final bool fewHints;
  final ValueChanged<bool>? onFewHints;

  @override
  State<CoachPanel> createState() => _CoachPanelState();
}

class _CoachPanelState extends State<CoachPanel> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final fb = widget.feedback;
    final p = widget.persona;
    final points = fb?.points ?? const <CoachPoint>[];
    final shown = widget.compact && !_open ? points.take(2).toList() : points;
    final elo = widget.elo ?? p.profile.elo;
    return Container(
      key: const Key('coach_panel'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            CoachAvatar(p, size: 40),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                Text(
                  '${coachEloFor(elo).label} · $elo Elo · '
                  '${widget.training ? tx('Trainingspartie', 'Training game') : tx('Gewertet', 'Rated')}',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                ),
              ]),
            ),
            _VoiceButtons(persona: p),
          ]),
          const SizedBox(height: 6),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.report != null) ...[
                    CoachReportView(report: widget.report!, previousAccuracy: widget.previousAccuracy),
                    const SizedBox(height: 6),
                  ] else if (widget.stats != null && widget.stats!.isNotEmpty) ...[
                    CoachStatsRow(stats: widget.stats!),
                    const SizedBox(height: 4),
                  ],
                  if (widget.checking)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        const CalmThinking(size: 14),
                        const SizedBox(width: 8),
                        Text(tx('Ich schaue mir deinen Zug an …', 'Let me look at your move …'),
                            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                      ]),
                    )
                  else if (fb != null) ...[
                    _Headline(text: fb.headline, color: toneColor(fb.tone)),
                    if (fb.evalAfter != null) _EvalBar(cp: fb.evalAfter!, coach: p.label.split(' ').last),
                    for (final pt in shown) _PointRow(point: pt),
                    if (widget.compact && points.length > 2)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          key: const Key('coach_more'),
                          onPressed: () => setState(() => _open = !_open),
                          child: Text(_open ? tx('Weniger', 'Less') : tx('Mehr Erklärung', 'More explanation')),
                        ),
                      ),
                  ] else if (widget.greeting != null)
                    Text(widget.greeting!, key: const Key('coach_text'),
                        style: const TextStyle(fontSize: 13.5, height: 1.3)),
                  if (widget.awaitCorrection) ...[
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      FilledButton.icon(
                        key: const Key('coach_correct'),
                        onPressed: widget.onCorrect,
                        icon: const Icon(Icons.undo, size: 18),
                        label: Text(tx('Zug korrigieren', 'Correct move')),
                      ),
                      OutlinedButton.icon(
                        key: const Key('coach_correct_hint'),
                        onPressed: widget.onCorrectWithHint,
                        icon: const Icon(Icons.lightbulb_outline, size: 18),
                        label: Text(tx('Hinweis', 'Hint')),
                      ),
                      TextButton(
                        key: const Key('coach_continue'),
                        onPressed: widget.onContinue,
                        child: Text(tx('Überspringen', 'Skip')),
                      ),
                    ]),
                  ],
                  if (widget.hint != null) ...[
                    const SizedBox(height: 6),
                    _PointRow(
                      point: CoachPoint(CoachTone.info,
                          tx('Hinweis ${widget.hint!.stage}/4', 'Hint ${widget.hint!.stage}/4'), widget.hint!.text),
                    ),
                  ],
                  if (widget.ownMove != null && !widget.checking) ...[
                    const SizedBox(height: 4),
                    _PointRow(
                      point: CoachPoint(CoachTone.info, tx('Mein Zug', 'My move'), widget.ownMove!),
                      muted: true,
                    ),
                  ],
                  if (fb != null && !widget.checking && fb.hiddenBetter != null) ...[
                    const SizedBox(height: 4),
                    if (widget.showBetter)
                      _PointRow(key: const Key('coach_better'), point: fb.hiddenBetter!)
                    else
                      Wrap(spacing: 6, runSpacing: 4, children: [
                        OutlinedButton.icon(
                          key: const Key('coach_show_better'),
                          onPressed: widget.onShowBetter,
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          label: Text(tx('Besseren Zug zeigen', 'Show better move')),
                        ),
                        if (!widget.awaitCorrection && widget.onTakeBack != null)
                          TextButton.icon(
                            key: const Key('coach_take_back'),
                            onPressed: widget.onTakeBack,
                            icon: const Icon(Icons.undo, size: 18),
                            label: Text(tx('Selbst nochmal versuchen', 'Try again myself')),
                          ),
                      ]),
                  ],
                  if (widget.advice != null && !widget.checking && !widget.awaitCorrection) ...[
                    const SizedBox(height: 4),
                    _PointRow(
                      key: const Key('coach_advice'),
                      point: CoachPoint(CoachTone.info, tx('Jetzt du', 'Your turn'), widget.advice!),
                    ),
                  ],
                  if (widget.focus != null && widget.training && !widget.compact)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        tx('Dein Lernfokus: ${widget.focus!.label}', 'Your focus: ${widget.focus!.label}'),
                        key: const Key('coach_focus'),
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11.5, fontStyle: FontStyle.italic),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (widget.training && widget.onFewHints != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(children: [
                Expanded(
                  child: Text(
                    widget.fewHints
                        ? tx('Wenig Hilfe: Ich bewerte nur, du denkst selbst.', 'Few hints: I only rate, you think yourself.')
                        : tx('Viel Hilfe: Tipps vor wichtigen Zügen.', 'More help: tips before important moves.'),
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  ),
                ),
                Switch(
                  key: const Key('coach_few_hints'),
                  value: widget.fewHints,
                  onChanged: widget.onFewHints,
                ),
              ]),
            ),
          if (widget.training && !widget.awaitCorrection)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton.icon(
                key: const Key('coach_hint_panel'),
                onPressed: widget.onHint,
                icon: const Icon(Icons.lightbulb_outline, size: 18),
                label: Text(_hintLabel(widget.hint?.stage ?? 0)),
              ),
            ),
        ],
      ),
    );
  }

  String _hintLabel(int stage) => switch (stage) {
        0 => tx('Hinweis: kleiner Tipp', 'Hint: small tip'),
        1 => tx('Deutlicherer Hinweis', 'Clearer hint'),
        2 => tx('Konkreter Zugvorschlag', 'Concrete move'),
        3 => tx('Lösung zeigen', 'Show solution'),
        _ => tx('Lösung angezeigt', 'Solution shown'),
      };
}

class _Headline extends StatelessWidget {
  const _Headline({required this.text, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        key: const Key('coach_text'),
        padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(border: Border(left: BorderSide(color: color, width: 3))),
        child: Text(text, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: color)),
      );
}

class _PointRow extends StatelessWidget {
  const _PointRow({super.key, required this.point, this.muted = false});
  final CoachPoint point;
  final bool muted;
  @override
  Widget build(BuildContext context) {
    final c = toneColor(point.tone);
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(_toneIcon(point.tone), size: 16, color: muted ? AppColors.textMuted : c),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: '${point.label}: ', style: TextStyle(fontWeight: FontWeight.w700, color: muted ? AppColors.textMuted : c)),
              TextSpan(text: point.text),
            ]),
            style: TextStyle(fontSize: 13, height: 1.3, color: muted ? AppColors.textMuted : null),
          ),
        ),
      ]),
    );
  }
}

/// Stimme an/aus, Überspringen, Lautstärke.
class _VoiceButtons extends StatelessWidget {
  const _VoiceButtons({required this.persona});
  final Persona persona;
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsService.instance,
      builder: (context, _) {
        final s = SettingsService.instance.value;
        final on = s.coachVoice;
        return Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            key: const Key('coach_voice_toggle'),
            tooltip: on ? tx('Stimme aus', 'Voice off') : tx('Stimme an', 'Voice on'),
            icon: Icon(on ? Icons.volume_up_outlined : Icons.volume_off_outlined, size: 20),
            color: AppColors.gold,
            onPressed: () {
              if (on) CoachVoice.instance.skip();
              SettingsService.instance.update((x) => x.copyWith(coachVoice: !on));
            },
          ),
          if (on)
            PopupMenuButton<double>(
              key: const Key('coach_volume'),
              tooltip: tx('Lautstärke', 'Volume'),
              icon: Icon(Icons.tune, size: 18, color: AppColors.textMuted),
              initialValue: s.coachVolume,
              onSelected: (v) => SettingsService.instance.update((x) => x.copyWith(coachVolume: v)),
              itemBuilder: (_) => [
                for (final v in const [0.3, 0.6, 0.8, 1.0])
                  PopupMenuItem(value: v, child: Text('${tx('Lautstärke', 'Volume')} ${(v * 100).round()} %')),
              ],
            ),
          if (on)
            IconButton(
              key: const Key('coach_skip'),
              tooltip: tx('Überspringen', 'Skip'),
              icon: const Icon(Icons.skip_next_outlined, size: 20),
              color: AppColors.textMuted,
              onPressed: CoachVoice.instance.skip,
            ),
        ]);
      },
    );
  }
}


/// Stellungsbalken: links du, rechts der Coach. Mitte = ausgeglichen.
class _EvalBar extends StatelessWidget {
  const _EvalBar({required this.cp, required this.coach});
  final int cp;
  final String coach;
  @override
  Widget build(BuildContext context) {
    final c = cp.clamp(-1500, 1500);
    final share = 1 / (1 + math.exp(-c / 250));
    return LeftToRight(child: Padding(
      key: const Key('coach_eval_bar'),
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Row(children: [
        Text(tx('Du', 'You'), style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(width: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(children: [
                Expanded(flex: (share * 1000).round().clamp(1, 999), child: Container(color: const Color(0xFFF5F0E6))),
                Expanded(flex: ((1 - share) * 1000).round().clamp(1, 999), child: Container(color: const Color(0xFF3A3A40))),
              ]),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(coach, style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
      ]),
    ));
  }
}
