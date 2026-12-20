import 'dart:js_interop';

@JS('window.location.reload')
external void _reload();

/// Seite im Browser neu laden (damit alle Bereiche den neuen Spielstand lesen).
bool reloadPage() {
  _reload();
  return true;
}
