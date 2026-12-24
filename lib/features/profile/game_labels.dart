/// Texte zu gespeicherten Partien (für Listen und Karten).
library;

import '../board/chess_position.dart';
import '../engine/chess_engine.dart';
import '../storage/models.dart';
import '../../core/l10n/strings.dart';

String opponentLabel(GameSettings s) {
  if (s.mode == GameMode.local) return tx('Zu zweit am Gerät', 'Two players, one device');
  if (s.mode == GameMode.online) return 'Online · ${s.opponentName ?? '?'}';
  if (s.mirror != null) return tx('Spiegelgegner', 'Mirror opponent');
  final n = s.computerLevel ?? 1;
  final name = EngineLevel.all[(n - 1).clamp(0, 8)].name;
  return tx('Computer · Stufe $n ($name)', 'Computer · level $n ($name)');
}

String settingsDetails(GameSettings s) => [
  if (s.mode != GameMode.local)
    s.humanColor == PieceColor.white
        ? tx('Du: Weiß', 'You: White')
        : tx('Du: Schwarz', 'You: Black'),
  s.timeBase == null
      ? tx('Ohne Uhr', 'No clock')
      : s.timeBase! >= 86400
      ? tx('${s.timeBase! ~/ 86400} T/Zug', '${s.timeBase! ~/ 86400} d/move')
      : '${_minutes(s.timeBase!)}+${s.timeIncrement ?? 0}',
  if (s.chess960) 'Chess960 ${tx('Nr.', 'no.')} ${s.chess960Number}',
  if (s.antichess) tx('Räuberschach', 'Antichess'),
].join(' · ');

String _minutes(int seconds) {
  if (seconds == 30) return '½';
  final m = seconds / 60;
  return m == m.roundToDouble() ? '${m.round()}' : m.toStringAsFixed(1);
}

/// "Sieg", "Remis", "Niederlage" bzw. bei lokalen Partien "Weiß gewinnt" …
String resultLabel(GameRecord r) {
  final score = r.playerScore;
  if (score != null) {
    return switch (score) {
      1 => tx('Sieg', 'Win'),
      0.5 => tx('Remis', 'Draw'),
      _ => tx('Niederlage', 'Loss'),
    };
  }
  return switch (r.result) {
    '1-0' => tx('Weiß gewinnt', 'White wins'),
    '0-1' => tx('Schwarz gewinnt', 'Black wins'),
    _ => tx('Remis', 'Draw'),
  };
}

String reasonLabel(String reason) => GameEndReason.values
    .firstWhere((e) => e.name == reason, orElse: () => GameEndReason.checkmate)
    .label;

String dateLabel(DateTime t) {
  final l = t.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  final time = '${two(l.hour)}:${two(l.minute)}';
  return isEnglish
      ? '${l.year}-${two(l.month)}-${two(l.day)}, $time'
      : '${two(l.day)}.${two(l.month)}.${l.year}, $time';
}

/// Anzahl ganzer Züge (1. e4 e5 = 1 Zug).
int fullMoves(int plies) => (plies + 1) ~/ 2;

/// "1 Zug", "12 Züge"
String movesLabel(int plies) {
  final n = fullMoves(plies);
  return isEnglish
      ? (n == 1 ? '1 move' : '$n moves')
      : (n == 1 ? '1 Zug' : '$n Züge');
}
