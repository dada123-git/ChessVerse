import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../board/chess_position.dart';
import '../board/game_page.dart';
import '../engine/chess_engine.dart';
import 'tournament_core.dart';

String formatPoints(double p) =>
    p == p.roundToDouble() ? p.toInt().toString() : p.toStringAsFixed(1).replaceAll('.', isEnglish ? '.' : ',');

/// Öffnet deine nächste Turnierpartie am Brett.
Future<void> playTournamentGame(
  BuildContext context, {
  required Tournament tournament,
  required String title,
  required Future<void> Function(double score) onResult,
}) async {
  final p = tournament.myPairing;
  if (p == null) return;
  final opp = tournament.entrant(p.opponentOf(Entrant.meId)!)!;
  final level = EngineLevel.all[levelForRating(opp.rating) - 1];
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => GamePage(
      computerLevel: level,
      humanColor: tournament.myColor ?? PieceColor.white,
      event: GameEvent(
        title: title,
        opponent: opp.name,
        onFinished: (score, _) => onResult(score),
      ),
    ),
  ));
}

/// Tabelle (Platz, Name, Wertung, Punkte).
class StandingsTable extends StatelessWidget {
  const StandingsTable({super.key, required this.tournament, this.limit});

  final Tournament tournament;
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final rows = tournament.standings();
    final shown = limit == null ? rows : rows.take(limit!).toList();
    final me = rows.indexWhere((s) => s.entrant.isMe);
    return LuxuryCard(
      key: const Key('standings'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(children: [
        Row(children: [
          const SizedBox(width: 28, child: Text('#')),
          Expanded(child: Text(tx('Name', 'Name'))),
          SizedBox(width: 52, child: Text(tx('Wertung', 'Rating'), textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
          SizedBox(width: 52, child: Text(tx('Punkte', 'Points'), textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.textMuted, fontSize: 11.5))),
        ]),
        const Divider(height: 12),
        for (var i = 0; i < shown.length; i++) _row(i, shown[i]),
        if (limit != null && me >= limit!) ...[
          const Text('…'),
          _row(me, rows[me]),
        ],
      ]),
    );
  }

  Widget _row(int i, Standing s) {
    final me = s.entrant.isMe;
    final style = TextStyle(
      fontWeight: me ? FontWeight.w800 : FontWeight.w500,
      color: me ? AppColors.gold : AppColors.text,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        SizedBox(width: 28, child: Text('${i + 1}', style: style)),
        Expanded(
          child: Text(
            '${s.entrant.name}${s.entrant.country.isEmpty ? '' : ' · ${s.entrant.country}'}',
            style: style,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: 52, child: Text('${s.entrant.rating}', textAlign: TextAlign.right, style: style)),
        SizedBox(
          width: 52,
          child: Text(formatPoints(s.points),
              key: me ? const Key('my_points') : null, textAlign: TextAlign.right, style: style),
        ),
      ]),
    );
  }
}

/// Deine bisherigen Partien im Turnier.
class MyGamesList extends StatelessWidget {
  const MyGamesList({super.key, required this.tournament});

  final Tournament tournament;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    var n = 0;
    for (final r in tournament.rounds) {
      for (final p in r) {
        if (!p.involves(Entrant.meId)) continue;
        n++;
        final s = p.scoreOf(Entrant.meId);
        final oppId = p.opponentOf(Entrant.meId);
        final opp = oppId == null ? null : tournament.entrant(oppId);
        final color = p.white == Entrant.meId ? '⚪' : '⚫';
        rows.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            SizedBox(width: 70, child: Text(tx('Partie $n', 'Game $n'),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5))),
            Expanded(
              child: Text(opp == null ? tx('Freilos', 'Bye') : '$color ${opp.name} (${opp.rating})',
                  overflow: TextOverflow.ellipsis),
            ),
            Text(s == null ? tx('offen', 'open') : formatPoints(s),
                style: AppText.display(15, weight: 700)),
          ]),
        ));
      }
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return LuxuryCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(children: rows),
    );
  }
}
