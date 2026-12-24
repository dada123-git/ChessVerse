import 'dart:js_interop';

@JS('devicePixelRatio')
external double get _ratio;

/// Aus web/index.html.
@JS('chessRegentMaxResolution')
external JSFunction? get _setter;

@JS('chessRegentMaxResolution')
external void _set(double max);

double currentResolution() => _ratio;

void setMaxResolution(double max) {
  if (_setter != null) _set(max);
}
