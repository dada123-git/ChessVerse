import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/analysis_service.dart';
import '../board/chess_position.dart';
import '../profile/game_labels.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'chronicle.dart' show monthName;
import 'insights.dart';
import 'premium_features.dart';
import 'premium_widgets.dart';

class StatsPlusPage extends StatelessWidget {
  const StatsPlusPage({super.key});

  @override
  Widget build(BuildContext context) =>
      PremiumGate(feature: PremiumFeature.stats, builder: (_) => const _StatsPlus());
}

class _StatsPlus extends StatefulWidget {
  const _StatsPlus();
  @override
  State<_StatsPlus> createState() => _StatsPlusState();
}

class _StatsPlusState extends State<_StatsPlus> {
  InsightPeriod _period = InsightPeriod.all;
  GameMode? _mode;
  Insights? _data;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _compute();
  }

  Future<void> _compute() async {
    final run = ++_run;
    final r = await computeInsights(
        filterForInsights(AppData.instance.history, _period, mode: _mode));
    if (mounted && run == _run) setState(() => _data = r);
  }

  void _set(VoidCallback f) {
    setState(f);
    _compute();
  }

  String _detail(Tally t) => t.games == 0
      ? tx('noch keine Partien', 'no games yet')
      : tx('${t.games} ${t.games == 1 ? 'Partie' : 'Partien'} · ${t.wins} S · ${t.draws} R · ${t.losses} N',
          '${t.games} ${t.games == 1 ? 'game' : 'games'} · ${t.wins} W · ${t.draws} D · ${t.losses} L');

  Widget _tally(String label, Tally t) =>
      PercentRow(label: label, percent: t.games == 0 ? null : t.percent, detail: _detail(t));

  Widget _card(String title, List<Widget> children, {Key? key, String? note}) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title),
            const SizedBox(height: 10),
            LuxuryCard(
              key: key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...children,
                  if (note != null) ...[
                    const SizedBox(height: 6),
                    Text(note, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ],
              ),
            ),
          ],
        ),
      );

  Widget _reasons(String title, Map<String, int> m) {
    final l = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        for (final e in l.take(4))
          Text('${reasonLabel(e.key)}: ${e.value}×',
              style: TextStyle(color: AppColors.textMuted, height: 1.5)),
        if (l.isEmpty) Text('–', style: TextStyle(color: AppColors.textMuted)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final days = [
      tx('Montag', 'Monday'),
      tx('Dienstag', 'Tuesday'),
      tx('Mittwoch', 'Wednesday'),
      tx('Donnerstag', 'Thursday'),
      tx('Freitag', 'Friday'),
      tx('Samstag', 'Saturday'),
      tx('Sonntag', 'Sunday'),
    ];
    return RoyalScaffold(
      appBar: AppBar(title: Text(PremiumFeature.stats.title), centerTitle: true),
      child: ListView(
        key: const Key('stats_plus'),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final p in InsightPeriod.values)
              ChoiceChip(
                key: Key('period_${p.name}'),
                label: Text(p.label),
                selected: _period == p,
                onSelected: (_) => _set(() => _period = p),
              ),
            for (final (m, label) in [
              (null, tx('Alle Gegner', 'All opponents')),
              (GameMode.computer, tx('Computer', 'Computer')),
              (GameMode.online, 'Online'),
            ])
              ChoiceChip(
                key: Key('mode_${m?.name ?? 'all'}'),
                label: Text(label),
                selected: _mode == m,
                onSelected: (_) => _set(() => _mode = m),
              ),
          ]),
          const SizedBox(height: 18),
          if (d == null)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
          else if (d.total.games == 0)
            LuxuryCard(
              key: const Key('stats_plus_empty'),
              child: Text(tx(
                'In diesem Zeitraum gibt es noch keine Partien. Spiel eine Partie zu Ende, dann erscheint hier deine Auswertung.',
                'No games in this period yet. Finish a game and your insights will appear here.',
              )),
            )
          else ...[
            LayoutBuilder(builder: (context, box) {
              final w = (box.maxWidth - 12) / 2;
              Widget tile(String value, String label) => SizedBox(
                    width: w,
                    child: LuxuryCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(value, style: AppText.display(26, color: AppColors.gold)),
                          Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                        ],
                      ),
                    ),
                  );
              return Wrap(spacing: 12, runSpacing: 12, children: [
                tile('${d.total.games}', tx('Partien', 'Games')),
                tile('${d.total.percent} %', tx('der Punkte geholt', 'of the points scored')),
                tile(d.accuracy == null ? '–' : '${d.accuracy!.round()} %', tx('Genauigkeit', 'Accuracy')),
                tile('${d.averageMoves}', tx('Züge pro Partie', 'Moves per game')),
              ]);
            }),
            const SizedBox(height: 18),
            if (d.highlights.isNotEmpty)
              _card(tx('Das fällt auf', 'What stands out'),
                  [PointList(d.highlights, icon: Icons.lightbulb_outline)],
                  key: const Key('stats_plus_highlights')),
            _BatchAnalysis(onChanged: _compute),
            if (d.months.length > 1)
              _card(tx('Verlauf je Monat', 'Month by month'), [
                for (final m in d.months)
                  _tally('${monthName(m.month)} ${m.year}', m.tally),
              ]),
            if (d.openings.isNotEmpty)
              _card(tx('Deine Eröffnungen', 'Your openings'),
                  [for (final (o, t) in d.topOpenings.take(8)) _tally(o.name, t)],
                  key: const Key('stats_plus_openings'),
                  note: tx('Balken = geholte Punkte in Prozent.', 'Bar = points scored in percent.')),
            if (d.phaseAccuracy.isNotEmpty)
              _card(tx('Genauigkeit je Phase', 'Accuracy by phase'), [
                for (final p in Phase.values)
                  PercentRow(label: p.label, percent: d.phaseAccuracy[p]?.round()),
              ], note: tx('Aus ${d.analysed} analysierten Partien.', 'From ${d.analysed} analysed games.')),
            _card(tx('Nach Farbe', 'By colour'), [
              _tally(tx('Mit Weiß', 'With White'), d.byColor[PieceColor.white]!),
              _tally(tx('Mit Schwarz', 'With Black'), d.byColor[PieceColor.black]!),
            ]),
            _card(tx('Nach Tageszeit', 'By time of day'),
                [for (final p in DayPart.values) _tally(p.label, d.byPart[p]!)]),
            _card(tx('Nach Wochentag', 'By weekday'),
                [for (var i = 0; i < 7; i++) _tally(days[i], d.byWeekday[i])]),
            _card(tx('So enden deine Partien', 'How your games end'), [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: _reasons(tx('Siege', 'Wins'), d.winReasons)),
                const SizedBox(width: 12),
                Expanded(child: _reasons(tx('Niederlagen', 'Losses'), d.lossReasons)),
              ]),
            ]),
          ],
        ],
      ),
    );
  }
}

/// Mehrere Partien am Stück analysieren (im Hintergrund).
class _BatchAnalysis extends StatefulWidget {
  const _BatchAnalysis({required this.onChanged});
  final VoidCallback onChanged;

  @override
  State<_BatchAnalysis> createState() => _BatchAnalysisState();
}

class _BatchAnalysisState extends State<_BatchAnalysis> {
  static const _max = 25;
  int _seen = -1;

  List<GameRecord> get _missing {
    final s = AnalysisService.instance;
    // Mehr als maxStored Analysen werden nicht aufbewahrt.
    return [
      for (final r in AppData.instance.history.take(AnalysisService.maxStored))
        if (countsForInsights(r) && !s.has(r.id)) r,
    ];
  }

  void _start() {
    for (final r in _missing.take(_max)) {
      AnalysisService.instance.request(
        r.id,
        replayGame(r.startFen, r.moves, chess960: r.settings.chess960),
      );
    }
  }

  void _stop() {
    for (final r in AppData.instance.history) {
      AnalysisService.instance.cancel(r.id);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AnalysisService.instance,
        builder: (context, _) {
          final s = AnalysisService.instance;
          final missing = _missing;
          final running = missing.where((r) => s.progressOf(r.id) != null).length;
          if (_seen >= 0 && missing.length != _seen) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) widget.onChanged();
            });
          }
          _seen = missing.length;
          if (missing.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: LuxuryCard(
              key: const Key('batch_analysis'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    running > 0
                        ? tx('Analyse läuft: noch $running ${running == 1 ? 'Partie' : 'Partien'}',
                            'Analysing: $running ${running == 1 ? 'game' : 'games'} left')
                        : tx('${missing.length} ${missing.length == 1 ? 'Partie ist' : 'Partien sind'} noch nicht analysiert',
                            '${missing.length} ${missing.length == 1 ? 'game is' : 'games are'} not analysed yet'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tx('Du kannst dabei weiter durch die App gehen. Lass sie nur geöffnet.',
                        'You can keep using the app meanwhile. Just leave it open.'),
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                  ),
                  const SizedBox(height: 10),
                  running > 0
                      ? OutlinedButton(
                          key: const Key('batch_stop'),
                          onPressed: _stop,
                          child: Text(tx('Anhalten', 'Stop')))
                      : FilledButton.icon(
                          key: const Key('batch_start'),
                          onPressed: _start,
                          icon: const Icon(Icons.query_stats, size: 18),
                          label: Text(missing.length > _max
                              ? tx('Die neuesten $_max analysieren', 'Analyse the latest $_max')
                              : tx('Alle analysieren', 'Analyse all'))),
                ],
              ),
            ),
          );
        },
      );
}
