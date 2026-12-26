import 'package:material_ui/material_ui.dart';

import '../board/chess_position.dart';
import '../profile/game_labels.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'game_analysis_page.dart';
import '../../core/l10n/strings.dart';

/// Spielernamen einer gespeicherten Partie (Weiß, Schwarz).
(String, String) playerNames(GameSettings s) {
  if (s.mode == GameMode.local) {
    return (s.whiteName ?? tx('Weiß', 'White'), s.blackName ?? tx('Schwarz', 'Black'));
  }
  final me = AppData.instance.profile.displayName;
  final cpu = s.mode == GameMode.online
      ? (s.opponentName ?? '?')
      : '${tx('Computer', 'Computer')} ${s.computerLevel ?? ''}'.trim();
  return s.humanColor == PieceColor.white ? (me, cpu) : (cpu, me);
}

/// Öffnet die Analyse einer Partie aus dem Verlauf.
Future<void> openRecordAnalysis(BuildContext context, GameRecord record) {
  final (white, black) = playerNames(record.settings);
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => GameAnalysisPage(
        id: record.id,
        game: replayGame(
          record.startFen,
          record.moves,
          chess960: record.settings.chess960,
        antichess: record.settings.antichess,
        ),
        white: white,
        black: black,
        subtitle: '${resultLabel(record)} · ${dateLabel(record.endedAt)}',
        focus: record.mode == GameMode.local ? null : record.settings.humanColor,
        flipped:
            record.mode != GameMode.local &&
            record.settings.humanColor == PieceColor.black,
      ),
    ),
  );
}
