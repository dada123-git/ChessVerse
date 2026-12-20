/// Teilen im Browser (eingebaute Web Share API, kostenlos, ohne Paket).
library;

import 'dart:js_interop';
import 'dart:typed_data';

import 'share_image.dart';

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts, _BlobOptions options);
}

@JS('File')
extension type _File._(JSObject _) implements JSObject {
  external factory _File(JSArray<JSAny> parts, String name, _BlobOptions options);
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({String type});
}

extension type _ShareData._(JSObject _) implements JSObject {
  external factory _ShareData({JSArray<_File> files, String text, String title});
}

extension type _Navigator._(JSObject _) implements JSObject {
  external JSFunction? get share;
  external JSFunction? get canShare;
  @JS('canShare')
  external bool canShareData(_ShareData d);
  @JS('share')
  external JSPromise<JSAny?> shareData(_ShareData d);
}

@JS('navigator')
external _Navigator get _navigator;

@JS('URL.createObjectURL')
external String _createObjectUrl(_Blob b);

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(String url);

extension type _Anchor._(JSObject _) implements JSObject {
  external set href(String v);
  external set download(String v);
  external void click();
}

extension type _Document._(JSObject _) implements JSObject {
  external _Anchor createElement(String tag);
}

@JS('document')
external _Document get _document;

Future<ShareOutcome> shareImage(Uint8List png, {required String fileName, required String text}) async {
  final parts = <JSAny>[png.toJS].toJS;
  try {
    final nav = _navigator;
    if (nav.share != null && nav.canShare != null) {
      final file = _File(parts, fileName, _BlobOptions(type: 'image/png'));
      final data = _ShareData(files: <_File>[file].toJS, text: text, title: fileName);
      if (nav.canShareData(data)) {
        try {
          await nav.shareData(data).toDart;
          return ShareOutcome.shared;
        } catch (e) {
          // Selbst abgebrochen: nichts weiter tun. Sonst Download.
          if (e.toString().contains('AbortError')) return ShareOutcome.cancelled;
        }
      }
    }
  } catch (_) {}
  try {
    final url = _createObjectUrl(_Blob(parts, _BlobOptions(type: 'image/png')));
    final a = _document.createElement('a');
    a.href = url;
    a.download = fileName;
    a.click();
    Future<void>.delayed(const Duration(seconds: 5), () => _revokeObjectUrl(url));
    return ShareOutcome.downloaded;
  } catch (_) {
    return ShareOutcome.failed;
  }
}
