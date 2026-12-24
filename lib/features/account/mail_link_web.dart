import 'dart:js_interop';

/// Von web/index.html gemerkt, bevor Flutter die Adresse liest.
@JS('chessRegentMailLink')
external JSString? get _link;

@JS('chessRegentMailLink')
external set _link(JSString? value);

/// Teil hinter dem # aus dem Link in der Mail (nur einmal, danach null).
String? takeMailLink() {
  final link = _link?.toDart;
  _link = null;
  return link;
}

/// Adresse dieser App ohne Anhängsel. Sie muss in Supabase unter
/// Authentication -> URL Configuration erlaubt sein, sonst gilt die Site URL.
String? get mailReturnAddress => Uri.base.origin;
