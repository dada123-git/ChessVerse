import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'chess_clock.dart';

/// Überschrift über einer Gruppe von Bedenkzeiten, z. B. „BLITZ · schnell“.
class TimeCategoryTitle extends StatelessWidget {
  const TimeCategoryTitle(this.category, {super.key});

  final ClockCategory category;

  static String hint(ClockCategory c) => switch (c) {
        ClockCategory.bullet => tx('superschnell', 'super fast'),
        ClockCategory.blitz => tx('schnell', 'fast'),
        ClockCategory.rapid => tx('Zeit zum Nachdenken', 'time to think'),
        ClockCategory.classical => tx('lange Partie', 'long game'),
      };

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(
          text: category.label.toUpperCase(),
          style: AppText.overline(),
          children: [
            TextSpan(
              text: '  ${hint(category)}',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        key: Key('time_title_${category.name}'),
      );
}

/// Bedenkzeiten, nach Art (Bullet, Blitz, Rapid, Klassisch) gruppiert.
/// [item] baut die Auswahl für die Zeit mit dem Index aus [times].
class TimeGroups extends StatelessWidget {
  const TimeGroups({super.key, required this.times, required this.item});

  final List<TimeControl> times;
  final Widget Function(int index, TimeControl time) item;

  @override
  Widget build(BuildContext context) {
    final groups = [
      for (final c in ClockCategory.values)
        if (times.any((t) => t.category == c)) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (g, c) in groups.indexed) ...[
          if (g > 0) const SizedBox(height: 12),
          TimeCategoryTitle(c),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, t) in times.indexed)
                if (t.category == c) item(i, t),
            ],
          ),
        ],
      ],
    );
  }
}

/// [TimeGroups] mit Auswahl-Knöpfen für Zeiten als (Minuten, Zuschlag).
/// Knopf-Schlüssel: „[keyPrefix]_0“, „_1“ … in der Reihenfolge von [times].
class TimeChips extends StatelessWidget {
  const TimeChips({
    super.key,
    required this.keyPrefix,
    required this.times,
    required this.selected,
    required this.onSelected,
  });

  final String keyPrefix;
  final List<(int, int)> times;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => TimeGroups(
        times: [for (final (m, s) in times) TimeControl(m * 60, s)],
        item: (i, t) => ChoiceChip(
          key: Key('${keyPrefix}_$i'),
          label: Text(t.label),
          selected: selected == i,
          onSelected: (_) => onSelected(i),
        ),
      );
}
