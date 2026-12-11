/// Einstiegspunkt des Engine-Web-Workers.
///
/// Nach jeder Änderung an der Engine neu erzeugen (im Projektordner):
///   dart compile js -O2 -o web/engine_worker.js tool/engine_worker.dart
/// Danach die Hilfsdateien web/engine_worker.js.deps und
/// web/engine_worker.js.map löschen (werden nicht gebraucht).
library;

import 'dart:js_interop';

import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/engine/engine_protocol.dart';

@JS('self')
external _WorkerScope get _self;

extension type _WorkerScope._(JSObject _) implements JSObject {
  external set onmessage(JSFunction f);
  external void postMessage(JSAny? message);
}

extension type _MessageEvent._(JSObject _) implements JSObject {
  external JSAny? get data;
}

void main() {
  final engine = ChessEngine();
  _self.onmessage = ((_MessageEvent e) {
    final request = (e.data as JSString).toDart;
    handleEngineRequest(engine, request)
        .then((response) => _self.postMessage(response.toJS));
  }).toJS;
}
