/// Texte zu gespeicherten Partien (für Listen und Karten).
library;

import '../board/chess_position.dart';
import '../engine/chess_engine.dart';
import '../storage/models.dart';

String opponentLabel(GameSettings s) {
  if (s.mode == GameMode.local) return 'Zu zweit am Gerät';
  final n = s.computerLevel ?? 1;
  final name = EngineLevel.all[(n - 1).clamp(0, 8)].name;
  return 'Computer · Stufe $n ($name)';
}

String settingsDetails(GameSettings s) => [
  if (s.mode == GameMode.computer)
    s.humanColor == PieceColor.white ? 'Du: Weiß' : 'Du: Schwarz',
  s.timeBase == null
      ? 'Ohne Uhr'
      : '${_minutes(s.timeBase!)}+${s.timeIncrement ?? 0}',
  if (s.chess960) 'Chess960 Nr. ${s.chess960Number}',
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
      1 => 'Sieg',
      0.5 => 'Remis',
      _ => 'Niederlage',
    };
  }
  return switch (r.result) {
    '1-0' => 'Weiß gewinnt',
    '0-1' => 'Schwarz gewinnt',
    _ => 'Remis',
  };
}

String reasonLabel(String reason) => GameEndReason.values
    .firstWhere((e) => e.name == reason, orElse: () => GameEndReason.checkmate)
    .label;

String dateLabel(DateTime t) {
  final l = t.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(l.day)}.${two(l.month)}.${l.year}, ${two(l.hour)}:${two(l.minute)}';
}

/// Anzahl ganzer Züge (1. e4 e5 = 1 Zug).
int fullMoves(int plies) => (plies + 1) ~/ 2;

/// "1 Zug", "12 Züge"
String movesLabel(int plies) {
  final n = fullMoves(plies);
  return n == 1 ? '1 Zug' : '$n Züge';
}
