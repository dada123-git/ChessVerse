import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/game_show.dart' show reducedMotionNote;
import '../sound/walk_sounds.dart';
import 'app_settings.dart';
import 'motion_preview.dart';
import 'settings_service.dart';
import 'settings_widgets.dart';

/// Name eines Bewegungsstils.
String motionLabel(PieceMotion m) => switch (m) {
      PieceMotion.glide => tx('Gleiten', 'Glide'),
      PieceMotion.sneak => tx('Schleichen', 'Sneak'),
      PieceMotion.walk => tx('Laufen', 'Walk'),
      PieceMotion.hop => tx('Hüpfen', 'Hop'),
    };

/// Zeile in den Einstellungen, öffnet [PieceMotionPage].
class PieceMotionTile extends StatelessWidget {
  const PieceMotionTile({super.key});

  @override
  Widget build(BuildContext context) => ListTile(
        key: const Key('open_piece_motion'),
        contentPadding: EdgeInsets.zero,
        title: Text(tx('Figuren-Bewegung', 'Piece movement'),
            style: TextStyle(
                color: AppColors.text,
                fontSize: 15.5,
                fontWeight: FontWeight.w600)),
        subtitle: Text(
            '${motionLabel(SettingsService.instance.value.pieceMotion)} · '
            '${tx('Stil, Tempo, Klang', 'style, pace, sound')}',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
        trailing: Icon(Icons.chevron_right, color: AppColors.gold),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const PieceMotionPage())),
      );
}

/// Eigene Seite: Vorschau-Brett oben, darunter alle Regler.
class PieceMotionPage extends StatefulWidget {
  const PieceMotionPage({super.key});

  @override
  State<PieceMotionPage> createState() => _PieceMotionPageState();
}

class _PieceMotionPageState extends State<PieceMotionPage> {
  final _demo = ValueNotifier(0);

  @override
  void dispose() {
    _demo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = SettingsService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => RoyalScaffold(
        appBar: AppBar(),
        child: LayoutBuilder(
          builder: (context, box) => Column(children: [
            // Vorschau bleibt oben stehen, damit man jede Wahl sofort sieht.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
              child: SizedBox(
                width: (box.maxHeight * 0.4).clamp(120.0, 340.0),
                child: MotionPreview(settings: service.value, demo: _demo),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
                children: [
                  if (!service.value.animations)
                    SwitchRow(
                      key: const Key('motion_animations'),
                      title: tr.animations,
                      subtitle: tx('Gerade aus. Ohne sie bewegt sich nichts.',
                          'Currently off. Nothing moves without them.'),
                      value: false,
                      onChanged: (v) =>
                          service.update((x) => x.copyWith(animations: v)),
                    ),
                  _PieceMotionSection(onDemo: () => _demo.value++),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Alle Regler: Stil, Schwung, Tempo, Klang.
class _PieceMotionSection extends StatelessWidget {
  const _PieceMotionSection({required this.onDemo});

  /// Vorschau-Brett vorführen lassen.
  final VoidCallback onDemo;

  @override
  Widget build(BuildContext context) {
    final service = SettingsService.instance;
    final s = service.value;
    void set(AppSettings Function(AppSettings) f) => service.update(f);
    final on = s.animations;
    final walks = on && s.pieceMotion != PieceMotion.glide;
    final note = reducedMotionNote(context);
    return SettingsSection(
      title: tx('Figuren-Bewegung', 'Piece movement'),
      icon: Icons.directions_walk,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('motion_demo'),
            style: TextButton.styleFrom(foregroundColor: AppColors.gold),
            onPressed: on ? onDemo : null,
            icon: const Icon(Icons.play_circle_outline),
            label: Text(tx('Vorführen', 'Show me')),
          ),
        ),
        ChoiceRow<PieceMotion>(
          title: tx('Stil', 'Style'),
          keyPrefix: 'motion',
          enabled: on,
          values: PieceMotion.values,
          selected: s.pieceMotion,
          label: motionLabel,
          onSelected: (v) => set((x) => x.copyWith(pieceMotion: v)),
        ),
        if (note != null && walks)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(note,
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          ),
        if (walks) ...[
          ChoiceRow<bool>(
            title: tx('Wer läuft?', 'Who walks?'),
            keyPrefix: 'knight_only',
            values: const [false, true],
            selected: s.walkKnightOnly,
            label: (v) => v
                ? tx('Nur das Pferd', 'Only the knight')
                : tx('Alle Figuren', 'All pieces'),
            onSelected: (v) => set((x) => x.copyWith(walkKnightOnly: v)),
          ),
          ChoiceRow<WalkSwing>(
            title: tx('Schwung', 'Swing'),
            keyPrefix: 'swing',
            values: WalkSwing.values,
            selected: s.walkSwing,
            label: (v) => switch (v) {
              WalkSwing.soft => tx('Dezent', 'Subtle'),
              WalkSwing.normal => tx('Normal', 'Normal'),
              WalkSwing.strong => tx('Kräftig', 'Strong'),
            },
            onSelected: (v) => set((x) => x.copyWith(walkSwing: v)),
          ),
          _SliderRow(
            key: const Key('set_walk_tempo'),
            title: tx('Lauf-Tempo', 'Walking pace'),
            value: s.walkTempo,
            min: 0.5,
            max: 2,
            divisions: 6,
            onChanged: (v) => set((x) => x.copyWith(walkTempo: v)),
          ),
          SwitchRow(
            key: const Key('set_walk_shadow'),
            title: tx('Schatten', 'Shadow'),
            value: s.walkShadow,
            onChanged: (v) => set((x) => x.copyWith(walkShadow: v)),
          ),
          SwitchRow(
            key: const Key('set_knight_turns'),
            title: tx('Pferd schaut in Laufrichtung', 'Knight faces its direction'),
            value: s.knightTurns,
            onChanged: (v) => set((x) => x.copyWith(knightTurns: v)),
          ),
          if (s.pieceMotion != PieceMotion.sneak)
            SwitchRow(
              key: const Key('set_knight_jumps'),
              title: tx('Pferd springt über Figuren', 'Knight jumps over pieces'),
              value: s.knightJumps,
              onChanged: (v) => set((x) => x.copyWith(knightJumps: v)),
            ),
          ChoiceRow<WalkSound>(
            title: s.sound
                ? tx('Lauf-Klang', 'Walking sound')
                : tx('Lauf-Klang (Ton ist gerade aus)',
                    'Walking sound (sound is off)'),
            keyPrefix: 'walk_sound',
            enabled: s.sound,
            values: WalkSound.values,
            selected: s.walkSound,
            label: WalkSounds.label,
            onSelected: (v) => set((x) => x.copyWith(walkSound: v)),
          ),
          if (s.sound && s.walkSound != WalkSound.off)
            _SliderRow(
              key: const Key('set_walk_volume'),
              title: tx('Lautstärke der Schritte', 'Step volume'),
              value: s.walkVolume,
              min: 0,
              max: 1,
              divisions: 10,
              onChanged: (v) => set((x) => x.copyWith(walkVolume: v)),
            ),
        ],
      ],
    );
  }
}

/// Regler mit Titel und Prozent-Anzeige. Gespeichert wird beim Loslassen.
class _SliderRow extends StatefulWidget {
  const _SliderRow({
    super.key,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  State<_SliderRow> createState() => _SliderRowState();
}

class _SliderRowState extends State<_SliderRow> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final v = _dragging ?? widget.value;
    final percent = '${(v * 100).round()} %';
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 10, 6, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.title,
            style: TextStyle(
                color: AppColors.text,
                fontSize: 15.5,
                fontWeight: FontWeight.w600)),
        Row(children: [
          Expanded(
            child: Slider(
              value: v,
              min: widget.min,
              max: widget.max,
              divisions: widget.divisions,
              label: percent,
              semanticFormatterCallback: (v) =>
                  '${widget.title} ${(v * 100).round()} %',
              activeColor: AppColors.gold,
              inactiveColor: AppColors.gold.withValues(alpha: 0.2),
              onChanged: (v) => setState(() => _dragging = v),
              onChangeEnd: (v) {
                setState(() => _dragging = null);
                widget.onChanged(v);
              },
            ),
          ),
          Text(percent,
              style: TextStyle(
                  color: AppColors.textMuted, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}
