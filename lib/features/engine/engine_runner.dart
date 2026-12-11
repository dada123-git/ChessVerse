/// Startet Suchen der Engine, ohne die Oberfläche zu blockieren.
///
/// * Im Browser rechnet die Engine in einem Web Worker
///   (Datei web/engine_worker.js, erzeugt aus tool/engine_worker.dart).
/// * Auf Android, iOS und Desktop rechnet sie in einem eigenen Isolate
///   (einem echten Hintergrund-Thread von Dart).
/// * In Tests und als Notlösung rechnet sie direkt in der App.
library;

import '../board/chess_position.dart';
import 'chess_engine.dart';
import 'engine_runner_stub.dart'
    if (dart.library.js_interop) 'engine_runner_web.dart'
    if (dart.library.io) 'engine_runner_native.dart' as platform;

abstract class EngineRunner {
  /// Wählt automatisch die passende Variante für die Plattform.
  factory EngineRunner() =>
      forceInProcess ? InProcessEngineRunner() : platform.createRunner();

  /// Auf true setzen, um die Engine immer direkt in der App zu rechnen
  /// (z. B. für Tests).
  static bool forceInProcess = false;

  /// Sucht einen Zug. Liefert null, wenn es keinen Zug gibt oder die Suche
  /// mit [cancel] abgebrochen wurde.
  Future<EngineResult?> findMove(
    ChessPosition position,
    EngineLevel level, {
    List<ChessPosition> history = const [],
    ThinkTime thinkTime = ThinkTime.normal,
    int? maxTimeMs,
  });

  /// Bricht die laufende Suche sofort ab.
  void cancel();

  /// Gibt Hintergrund-Thread bzw. Worker frei.
  void dispose();

  /// Kurzer Name der Variante (für Anzeige und Tests).
  String get mode;
}

/// Rechnet direkt in der App (mit kurzen Pausen nach jedem Wurzelzug).
class InProcessEngineRunner implements EngineRunner {
  InProcessEngineRunner([ChessEngine? engine])
      : _engine = engine ?? ChessEngine();

  final ChessEngine _engine;
  int _searchId = 0;

  @override
  String get mode => 'direkt';

  @override
  Future<EngineResult?> findMove(
    ChessPosition position,
    EngineLevel level, {
    List<ChessPosition> history = const [],
    ThinkTime thinkTime = ThinkTime.normal,
    int? maxTimeMs,
  }) {
    final id = ++_searchId;
    return _engine.findMove(position, level,
        history: history,
        thinkTime: thinkTime,
        maxTimeMs: maxTimeMs,
        isCancelled: () => id != _searchId);
  }

  @override
  void cancel() => _searchId++;

  @override
  void dispose() => cancel();
}
