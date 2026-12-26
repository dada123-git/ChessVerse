/// Bedenkzeit und Farbe wählen: in der Lobby und beim Herausfordern
/// eines Freundes.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../board/time_chips.dart';
import 'online_api.dart';

/// Bedenkzeiten für Online-Partien: (Minuten, Sekunden Zuschlag).
const onlineTimeControls = [(3, 2), (5, 3), (10, 0), (15, 10)];

/// Bedenkzeiten für Fernschach (Tage pro Zug).
const onlineDailyDays = [1, 3, 7];

/// Alle wählbaren Bedenkzeiten: erst normale, dann Fernschach.
/// (Millisekunden, Zuschlag in Millisekunden)
final List<(int, int)> onlineControls = [
  for (final (min, inc) in onlineTimeControls) (min * 60000, inc * 1000),
  for (final d in onlineDailyDays) (d * OnlineGame.dayMs, 0),
];

/// Auswahl der Bedenkzeit; [selected] ist der Platz in [onlineControls].
class OnlineTimePicker extends StatelessWidget {
  const OnlineTimePicker({
    super.key,
    required this.keyPrefix,
    required this.selected,
    required this.onSelected,
  });

  final String keyPrefix;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TimeChips(
        keyPrefix: '${keyPrefix}_tc',
        times: onlineTimeControls,
        selected: selected,
        onSelected: onSelected,
      ),
      const SizedBox(height: 10),
      Text(
        tx('FERNSCHACH (ZEIT PRO ZUG)', 'DAILY CHESS (TIME PER MOVE)'),
        style: AppText.overline(),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, d) in onlineDailyDays.indexed)
            ChoiceChip(
              key: Key('${keyPrefix}_daily_$i'),
              label: Text(
                d == 1
                    ? tx('24 Stunden', '24 hours')
                    : tx('$d Tage', '$d days'),
              ),
              selected: selected == onlineTimeControls.length + i,
              onSelected: (_) => onSelected(onlineTimeControls.length + i),
            ),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        tx(
          'Ganz in Ruhe über den Tag verteilt: Für jeden Zug habt ihr so lange Zeit.',
          'Take it easy during the day: you both have this long for every move.',
        ),
        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
      ),
    ],
  );
}

/// Eigene Farbe: white, random oder black.
class ColorPick extends StatelessWidget {
  const ColorPick({super.key, required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final (c, de, en) in const [
        ('white', 'Weiß', 'White'),
        ('random', 'Zufall', 'Random'),
        ('black', 'Schwarz', 'Black'),
      ])
        ChoiceChip(
          key: Key('color_$c'),
          label: Text(tx(de, en)),
          selected: selected == c,
          onSelected: (_) => onSelected(c),
        ),
    ],
  );
}

typedef ChallengePick = ({int initialMs, int incrementMs, String color});

/// Fragt Bedenkzeit und Farbe für eine Herausforderung an [name] ab.
/// null = abgebrochen.
Future<ChallengePick?> showChallengeSheet(BuildContext context, String name) {
  var tc = 1; // 5+3
  var color = 'random';
  return showModalBottomSheet<ChallengePick>(
    context: context,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tx('$name herausfordern', 'Challenge $name'),
                style: AppText.display(20),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              OnlineTimePicker(
                keyPrefix: 'challenge',
                selected: tc,
                onSelected: (i) => setSheet(() => tc = i),
              ),
              const SizedBox(height: 12),
              ColorPick(
                selected: color,
                onSelected: (c) => setSheet(() => color = c),
              ),
              const SizedBox(height: 16),
              GoldButton(
                key: const Key('challenge_send'),
                label: tx('Herausforderung senden', 'Send challenge'),
                icon: Icons.sports_esports_outlined,
                onPressed: () {
                  final (ms, inc) = onlineControls[tc];
                  Navigator.of(context)
                      .pop((initialMs: ms, incrementMs: inc, color: color));
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
