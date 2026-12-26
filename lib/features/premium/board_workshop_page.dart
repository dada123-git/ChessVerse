import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../settings/board_themes.dart';
import '../settings/settings_service.dart';
import 'premium_features.dart';
import 'premium_widgets.dart';
import '../../core/widgets/left_to_right.dart';

/// Sind helle und dunkle Felder gut zu unterscheiden?
/// Kontrast nach WCAG; ab 1,6 sind Felder klar getrennt.
bool boardColorsClear(Color light, Color dark) {
  final a = light.computeLuminance(), b = dark.computeLuminance();
  final hi = a > b ? a : b, lo = a > b ? b : a;
  return (hi + 0.05) / (lo + 0.05) >= 1.6;
}

/// Fertige Mischungen (hell, dunkel, Markierung), die zusammenpassen.
const kBoardMixes = <(String, String, int, int, int)>[
  ('Nebel', 'Mist', 0xFFE8DCC0, 0xFF4B5D67, 0xFFE0B85A),
  ('Salbei', 'Sage', 0xFFEDE8D5, 0xFF6F8565, 0xFFE8C468),
  ('Ozean', 'Ocean', 0xFFE1EDF0, 0xFF2F6F7E, 0xFFF0C75E),
  ('Beere', 'Berry', 0xFFF1E1E6, 0xFF7C3E5C, 0xFFE9BE5F),
  ('Karamell', 'Caramel', 0xFFF6E6CB, 0xFFA9692F, 0xFFFFD873),
  ('Nachtblau', 'Night blue', 0xFFBFC8DA, 0xFF2B3656, 0xFFE4BE62),
];

class BoardWorkshopPage extends StatelessWidget {
  const BoardWorkshopPage({super.key});

  @override
  Widget build(BuildContext context) =>
      PremiumGate(feature: PremiumFeature.workshop, builder: (_) => const _Workshop());
}

class _Workshop extends StatefulWidget {
  const _Workshop();
  @override
  State<_Workshop> createState() => _WorkshopState();
}

class _WorkshopState extends State<_Workshop> {
  late final List<HSVColor> _colors = [
    for (final c in [
      SettingsService.instance.value.customLight,
      SettingsService.instance.value.customDark,
      SettingsService.instance.value.customMark,
    ])
      HSVColor.fromColor(Color(c)),
  ];
  int _part = 0;

  Color _c(int i) => _colors[i].toColor();

  void _use() {
    SettingsService.instance.update((s) => s.copyWith(
          boardTheme: BoardTheme.customId,
          customLight: _c(0).toARGB32(),
          customDark: _c(1).toARGB32(),
          customMark: _c(2).toARGB32(),
        ));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tx('Dein Brett ist jetzt aktiv.', 'Your board is now active.'))));
  }

  Widget _slider(String key, String label, double value, double max, Color thumb,
          HSVColor Function(HSVColor, double) change) =>
      Row(children: [
        SizedBox(width: 92, child: Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 13))),
        Expanded(
          child: Slider(
            key: Key('slider_$key'),
            value: value.clamp(0, max),
            max: max,
            activeColor: AppColors.gold,
            thumbColor: thumb,
            onChanged: (v) => setState(() => _colors[_part] = change(_colors[_part], v)),
          ),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final clear = boardColorsClear(_c(0), _c(1));
    final cur = _colors[_part];
    final names = [
      tx('Helle Felder', 'Light squares'),
      tx('Dunkle Felder', 'Dark squares'),
      tx('Letzter Zug', 'Last move'),
    ];
    return RoyalScaffold(
      appBar: AppBar(title: Text(PremiumFeature.workshop.title), centerTitle: true),
      child: LayoutBuilder(
        builder: (context, box) => Column(children: [
          // Vorschau bleibt stehen, damit man jede Änderung sofort sieht.
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: _MiniBoard(
              size: (box.maxHeight * 0.32).clamp(120.0, 300.0),
              light: _c(0),
              dark: _c(1),
              mark: _c(2),
            ),
          ),
          Expanded(
            child: ListView(
              key: const Key('workshop'),
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
              children: [
                SectionHeader(tx('Farbe mischen', 'Mix a colour')),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var i = 0; i < 3; i++)
                    ChoiceChip(
                      key: Key('part_$i'),
                      avatar: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                              color: _c(i),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.textMuted))),
                      showCheckmark: false,
                      label: Text(names[i]),
                      selected: _part == i,
                      onSelected: (_) => setState(() => _part = i),
                    ),
                ]),
                const SizedBox(height: 8),
                _slider('hue', tx('Farbton', 'Hue'), cur.hue, 360, HSVColor.fromAHSV(1, cur.hue, 1, 1).toColor(),
                    (c, v) => c.withHue(v)),
                _slider('sat', tx('Kräftigkeit', 'Strength'), cur.saturation, 1, cur.toColor(),
                    (c, v) => c.withSaturation(v)),
                _slider('val', tx('Helligkeit', 'Brightness'), cur.value, 1, cur.toColor(),
                    (c, v) => c.withValue(v)),
                if (!clear)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      tx('Die Felder sehen sich zu ähnlich. Mach die einen heller oder die anderen dunkler.',
                          'The squares look too similar. Make one lighter or the other darker.'),
                      key: const Key('workshop_warning'),
                      style: TextStyle(color: AppColors.gold),
                    ),
                  ),
                const SizedBox(height: 18),
                SectionHeader(tx('Fertige Mischungen', 'Ready-made mixes')),
                const SizedBox(height: 10),
                Wrap(spacing: 10, runSpacing: 12, children: [
                  for (final (de, en, l, d, m) in kBoardMixes)
                    InkWell(
                      key: Key('mix_$en'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() {
                        for (final (i, c) in [l, d, m].indexed) {
                          _colors[i] = HSVColor.fromColor(Color(c));
                        }
                      }),
                      child: Column(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                              width: 64,
                              height: 64,
                              child: BoardSurface(BoardTheme.custom(l, d, m), squares: 4)),
                        ),
                        const SizedBox(height: 4),
                        Text(tx(de, en), style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ]),
                    ),
                ]),
                const SizedBox(height: 22),
                if (clear)
                  GoldButton(
                    key: const Key('workshop_use'),
                    icon: Icons.check,
                    label: tx('Dieses Brett benutzen', 'Use this board'),
                    onPressed: _use,
                  ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

/// Vorschaubrett in den gemischten Farben (Italienische Partie).
class _MiniBoard extends StatelessWidget {
  const _MiniBoard({required this.size, required this.light, required this.dark, required this.mark});
  final double size;
  final Color light, dark, mark;

  static final _pos = ChessPosition.fromFen(
      'r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3');
  static final _marked = {parseSquare('f1'), parseSquare('c4')};

  @override
  Widget build(BuildContext context) {
    final sq = size / 8;
    return LeftToRight(child: SizedBox(
      width: size,
      height: size,
      child: Stack(children: [
        Positioned.fill(
            child: BoardSurface(BoardTheme.custom(light.toARGB32(), dark.toARGB32(), mark.toARGB32()))),
        for (var r = 0; r < 8; r++)
          for (var f = 0; f < 8; f++)
            if (_marked.contains(squareOf(f, 7 - r)) || _pos.pieceAt(squareOf(f, 7 - r)) != null)
              Positioned(
                left: f * sq,
                top: r * sq,
                width: sq,
                height: sq,
                child: ColoredBox(
                  color: _marked.contains(squareOf(f, 7 - r))
                      ? mark.withValues(alpha: 0.55)
                      : Colors.transparent,
                  child: switch (_pos.pieceAt(squareOf(f, 7 - r))) {
                    final p? => PieceView(p, size: sq),
                    _ => null,
                  },
                ),
              ),
      ]),
    ));
  }
}
