/// Android, iOS, Windows, macOS, Linux: Engine in einem eigenen Isolate.
library;

import 'dart:async';
import 'dart:io' show Platform;
import 'dart:isolate';

import '../board/chess_position.dart';
import 'chess_engine.dart';
import 'engine_protocol.dart';
import 'engine_runner.dart';

EngineRunner createRunner() =>
    // In `flutter test` läuft die Zeit nur simuliert; ein echter
    // Hintergrund-Thread würde dort nie fertig. Darum dort direkt rechnen.
    Platform.environment.containsKey('FLUTTER_TEST')
        ? InProcessEngineRunner()
        : IsolateEngineRunner();

class IsolateEngineRunner implements EngineRunner {
  Isolate? _isolate;
  ReceivePort? _inbox;
  Future<SendPort>? _ready;
  Completer<SendPort>? _readyCompleter;
  Completer<String?>? _pending;

  @override
  String get mode => 'Isolate';

  Future<SendPort> _start() {
    final inbox = ReceivePort();
    final ready = Completer<SendPort>();
    _readyCompleter = ready;
    _inbox = inbox;
    inbox.listen((msg) {
      if (msg is SendPort) {
        if (!ready.isCompleted) ready.complete(msg);
      } else if (msg is String) {
        final p = _pending;
        _pending = null;
        p?.complete(msg);
      }
    });
    Isolate.spawn(_engineMain, inbox.sendPort, debugName: 'ChessRegent-Engine')
        .then<void>((iso) {
      // Wurde inzwischen abgebrochen, das neue Isolate gleich wieder beenden.
      if (identical(_inbox, inbox)) {
        _isolate = iso;
      } else {
        iso.kill(priority: Isolate.immediate);
      }
    }, onError: ready.completeError);
    return ready.future;
  }

  @override
  Future<EngineResult?> findMove(
    ChessPosition position,
    EngineLevel level, {
    List<ChessPosition> history = const [],
    ThinkTime thinkTime = ThinkTime.normal,
    int? maxTimeMs,
  }) async {
    cancel();
    final request = encodeEngineRequest(position, level,
        history: history, thinkTime: thinkTime, maxTimeMs: maxTimeMs);
    final pending = Completer<String?>();
    _pending = pending;
    final SendPort port;
    try {
      port = await (_ready ??= _start());
    } on StateError {
      return null; // beim Starten abgebrochen
    }
    if (!identical(_pending, pending)) return null; // inzwischen abgebrochen
    port.send(request);
    final response = await pending.future;
    if (response == null) return null;
    return decodeEngineResponse(position, response);
  }

  @override
  void cancel() {
    final p = _pending;
    if (p == null) return;
    _pending = null;
    // Laufende Suche hart beenden; beim nächsten Zug startet ein neues Isolate.
    _shutdown();
    p.complete(null);
  }

  void _shutdown() {
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _inbox?.close();
    _inbox = null;
    final ready = _readyCompleter;
    if (ready != null && !ready.isCompleted) {
      ready.future.ignore();
      ready.completeError(StateError('abgebrochen'));
    }
    _readyCompleter = null;
    _ready = null;
  }

  @override
  void dispose() {
    cancel();
    _shutdown();
  }
}

/// Läuft im Hintergrund-Isolate.
void _engineMain(SendPort toApp) {
  final inbox = ReceivePort();
  toApp.send(inbox.sendPort);
  final engine = ChessEngine();
  inbox.listen((msg) async {
    toApp.send(await handleEngineRequest(engine, msg as String));
  });
}
