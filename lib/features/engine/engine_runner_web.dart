/// Browser: Engine in einem Web Worker (web/engine_worker.js).
library;

import 'dart:async';
import 'dart:js_interop';

import '../../core/app_info.dart';
import '../board/chess_position.dart';
import 'chess_engine.dart';
import 'engine_protocol.dart';
import 'engine_runner.dart';

EngineRunner createRunner() => WorkerEngineRunner();

@JS('Worker')
extension type _Worker._(JSObject _) implements JSObject {
  external factory _Worker(JSString url);
  external set onmessage(JSFunction? f);
  external set onerror(JSFunction? f);
  external void postMessage(JSAny? message);
  external void terminate();
}

extension type _MessageEvent._(JSObject _) implements JSObject {
  external JSAny? get data;
}

class WorkerEngineRunner implements EngineRunner {
  /// Datei des Workers, relativ zur Web-Adresse der App. Die Versionsnummer
  /// sorgt dafür, dass Browser nach einem Update nicht die alte Engine aus
  /// dem Zwischenspeicher nehmen.
  static final workerUrl =
      'engine_worker.js?v=${Uri.encodeComponent(AppInfo.version)}';

  _Worker? _worker;
  Completer<String?>? _pending;

  /// Wird gesetzt, wenn der Worker nicht startet (z. B. Datei fehlt).
  /// Dann rechnet die Engine wie früher direkt in der App.
  InProcessEngineRunner? _fallback;

  @override
  String get mode => _fallback == null ? 'Web Worker' : 'direkt';

  _Worker _start() {
    final w = _Worker(workerUrl.toJS);
    w.onmessage = ((_MessageEvent e) {
      final p = _pending;
      _pending = null;
      p?.complete((e.data as JSString).toDart);
    }).toJS;
    w.onerror = ((JSObject _) {
      // Worker kaputt oder nicht gefunden: auf direkte Berechnung wechseln.
      _fallback ??= InProcessEngineRunner();
      _shutdown();
      final p = _pending;
      _pending = null;
      p?.completeError(StateError('Engine-Worker nicht verfügbar'));
    }).toJS;
    return w;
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
    final fallback = _fallback;
    if (fallback != null) {
      return fallback.findMove(position, level,
          history: history, thinkTime: thinkTime, maxTimeMs: maxTimeMs);
    }
    final request = encodeEngineRequest(position, level,
        history: history, thinkTime: thinkTime, maxTimeMs: maxTimeMs);
    final pending = Completer<String?>();
    _pending = pending;
    try {
      (_worker ??= _start()).postMessage(request.toJS);
      final response = await pending.future;
      if (response == null) return null;
      return decodeEngineResponse(position, response);
    } catch (_) {
      // Worker ging nicht: direkt rechnen, damit die Partie weitergeht.
      _fallback ??= InProcessEngineRunner();
      return _fallback!.findMove(position, level,
          history: history, thinkTime: thinkTime, maxTimeMs: maxTimeMs);
    }
  }

  @override
  void cancel() {
    _fallback?.cancel();
    final p = _pending;
    if (p == null) return;
    _pending = null;
    // Laufende Suche hart beenden; beim nächsten Zug startet ein neuer Worker.
    _shutdown();
    p.complete(null);
  }

  void _shutdown() {
    _worker?.terminate();
    _worker = null;
  }

  @override
  void dispose() {
    cancel();
    _shutdown();
  }
}
