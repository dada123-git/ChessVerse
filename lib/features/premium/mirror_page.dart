import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_position.dart';
import '../board/game_page.dart';
import '../coach/coach_elo.dart';
import 'mirror.dart';
import 'premium_features.dart';
import 'premium_widgets.dart';

class MirrorPage extends StatelessWidget {
  const MirrorPage({super.key});

  @override
  Widget build(BuildContext context) =>
      PremiumGate(feature: PremiumFeature.mirror, builder: (_) => const _Mirror());
}

class _Mirror extends StatefulWidget {
  const _Mirror();
  @override
  State<_Mirror> createState() => _MirrorState();
}

class _MirrorState extends State<_Mirror> {
  MirrorAge _age = MirrorAge.now;

  /// null = zufällig.
  PieceColor? _color = PieceColor.white;
  MirrorProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final age = _age;
    final p = await MirrorProfile.build(age: age);
    if (mounted && age == _age) setState(() => _profile = p);
  }

  void _play(MirrorProfile p) {
    final me = _color ?? PieceColor.values[Random().nextInt(2)];
    Navigator.of(context)
        .push(MaterialPageRoute<void>(
          builder: (_) => GamePage(
            computerLevel: coachEngineLevel(p.elo),
            coachElo: p.elo,
            humanColor: me,
            rated: false,
            mirror: p.age,
          ),
        ))
        .then((_) => mounted ? _load() : null);
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    return RoyalScaffold(
      appBar: AppBar(title: Text(PremiumFeature.mirror.title), centerTitle: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          PageHeader(
            overline: 'Premium',
            title: tx('Spiel gegen dich selbst', 'Play against yourself'),
            subtitle: tx(
              'Der Spiegelgegner spielt deine Eröffnungen und zieht ungefähr so genau wie du. So merkst du, wo man dich schlagen kann.',
              'The mirror opponent plays your openings and is about as accurate as you. It shows you how you can be beaten.',
            ),
          ),
          const SizedBox(height: 18),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final a in MirrorAge.values)
              ChoiceChip(
                key: Key('mirror_${a.name}'),
                label: Text(a.label),
                selected: _age == a,
                onSelected: (_) {
                  setState(() {
                    _age = a;
                    _profile = null;
                  });
                  _load();
                },
              ),
          ]),
          const SizedBox(height: 16),
          if (p == null)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
          else if (!p.ready)
            LuxuryCard(
              key: const Key('mirror_empty'),
              child: Text(p.age == MirrorAge.past
                  ? tx('Dein früheres Ich lernt aus Partien, die älter als $kPastDays Tage sind. Davon gibt es bisher ${p.games}, nötig sind $kMirrorMinGames.',
                      'Your former self learns from games older than $kPastDays days. There are ${p.games} so far, $kMirrorMinGames are needed.')
                  : tx('Dein Spiegelbild braucht mindestens $kMirrorMinGames beendete Partien gegen den Computer oder online. Bisher sind es ${p.games}.',
                      'Your mirror image needs at least $kMirrorMinGames finished games against the computer or online. So far there are ${p.games}.')),
            )
          else ...[
            LuxuryCard(
              key: const Key('mirror_profile'),
              child: PointList(icon: Icons.fingerprint, [
                tx('Gelernt aus ${p.games} Partien, ${p.knownPositions} Stellungen im Gedächtnis',
                    'Learned from ${p.games} games, remembers ${p.knownPositions} positions'),
                p.accuracy == null
                    ? tx('Noch keine Partie analysiert, darum erst einmal mittlere Stärke (${p.strengthLabel})',
                        'No analysed game yet, so medium strength for now (${p.strengthLabel})')
                    : tx('Genauigkeit rund ${p.accuracy!.round()} %, gespielt wird auf Stufe ${p.strengthLabel} (geschätzt)',
                        'Accuracy about ${p.accuracy!.round()} %, plays at level ${p.strengthLabel} (estimated)'),
                if (p.favorites[PieceColor.white] case final o?)
                  tx('Mit Weiß am liebsten: ${o.name}', 'Favourite with White: ${o.name}'),
                if (p.favorites[PieceColor.black] case final o?)
                  tx('Mit Schwarz am liebsten: ${o.name}', 'Favourite with Black: ${o.name}'),
              ]),
            ),
            const SizedBox(height: 18),
            SectionHeader(tx('Deine Farbe', 'Your colour')),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (c, label) in [
                (PieceColor.white, tx('Weiß', 'White')),
                (PieceColor.black, tx('Schwarz', 'Black')),
                (null, tx('Zufall', 'Random')),
              ])
                ChoiceChip(
                  key: Key('mirror_color_${c?.name ?? 'random'}'),
                  label: Text(label),
                  selected: _color == c,
                  onSelected: (_) => setState(() => _color = c),
                ),
            ]),
            const SizedBox(height: 20),
            GoldButton(
              key: const Key('mirror_play'),
              icon: Icons.play_arrow,
              label: tx('Spiegelpartie starten', 'Start mirror game'),
              onPressed: () => _play(p),
            ),
            const SizedBox(height: 10),
            Text(
              tx('Zählt nicht für Elo. Alles wird auf deinem Gerät berechnet.',
                  'Does not count for Elo. Everything is calculated on your device.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }
}
