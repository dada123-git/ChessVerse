/// Nachrichtenformat zwischen App und Hintergrund-Engine.
///
/// Die Engine läuft im Hintergrund (Web Worker im Browser, Isolate auf
/// Android/iOS/Desktop). Dorthin kann man nur einfache Daten schicken,
/// deshalb werden Stellung und Ergebnis als JSON-Text übertragen.
library;

import 'dart:convert';

import '../board/chess_position.dart';
import 'chess_engine.dart';

/// Baut die Anfrage für eine Suche.
String encodeEngineRequest(
  ChessPosition position,
  EngineLevel level, {
  List<ChessPosition> history = const [],
  ThinkTime thinkTime = ThinkTime.normal,
  int? maxTimeMs,
}) =>
    jsonEncode({
      'fen': position.toFen(),
      'chess960': position.chess960,
      if (position.antichess) 'antichess': true,
      'history': [
        for (final p in history)
          if (!identical(p, position)) p.toFen(),
      ],
      'level': level.number,
      // Volle Einstellungen, damit auch Trainer-Stufen (eigene Elo) im
      // Hintergrund genau so rechnen.
      'lv': [level.maxDepth, level.timeMs, level.noise, level.randomMoveChance, level.quiescence],
      'think': thinkTime.name,
      'maxTimeMs': maxTimeMs,
    });

/// Führt eine Anfrage mit [engine] aus und liefert die Antwort als JSON-Text.
/// Läuft im Hintergrund (Worker oder Isolate).
Future<String> handleEngineRequest(ChessEngine engine, String request) async {
  try {
    final r = jsonDecode(request) as Map<String, dynamic>;
    final is960 = r['chess960'] as bool;
    final anti = r['antichess'] == true;
    final position = ChessPosition.fromFen(r['fen'] as String,
        chess960: is960, antichess: anti);
    final history = [
      for (final f in (r['history'] as List).cast<String>())
        ChessPosition.fromFen(f, chess960: is960, antichess: anti),
    ];
    final lv = r['lv'] as List?;
    final level = lv == null
        ? EngineLevel.all.firstWhere((l) => l.number == r['level'])
        : EngineLevel(
            number: r['level'] as int,
            name: '',
            nameEn: '',
            description: '',
            descriptionEn: '',
            maxDepth: lv[0] as int,
            timeMs: lv[1] as int,
            noise: lv[2] as int,
            randomMoveChance: (lv[3] as num).toDouble(),
            quiescence: lv[4] as bool,
          );
    final think = ThinkTime.values.byName(r['think'] as String);
    final result = await engine.findMove(position, level,
        history: history, thinkTime: think, maxTimeMs: r['maxTimeMs'] as int?);
    if (result == null) return jsonEncode({'move': null});
    return jsonEncode({
      'move': result.move.uci,
      'score': result.score,
      'depth': result.depth,
      'nodes': result.nodes,
    });
  } catch (e) {
    return jsonEncode({'error': e.toString()});
  }
}

/// Wandelt die Antwort wieder in ein [EngineResult] für [position] um.
/// Wirft eine Ausnahme, wenn die Antwort einen Fehler meldet.
EngineResult? decodeEngineResponse(ChessPosition position, String response) {
  final r = jsonDecode(response) as Map<String, dynamic>;
  if (r['error'] != null) throw StateError('Engine: ${r['error']}');
  final uci = r['move'] as String?;
  if (uci == null) return null;
  final move = position.legalMoves.firstWhere((m) => m.uci == uci);
  return EngineResult(
      move, r['score'] as int, r['depth'] as int, r['nodes'] as int);
}
