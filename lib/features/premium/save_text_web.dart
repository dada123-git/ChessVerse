import 'dart:js_interop';

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSString> parts, _BlobOptions options);
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({String type});
}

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

bool saveTextFile(String text, String fileName) {
  try {
    final url = _createObjectUrl(
        _Blob(<JSString>[text.toJS].toJS, _BlobOptions(type: 'application/x-chess-pgn')));
    _document.createElement('a')
      ..href = url
      ..download = fileName
      ..click();
    Future<void>.delayed(const Duration(seconds: 5), () => _revokeObjectUrl(url));
    return true;
  } catch (_) {
    return false;
  }
}
