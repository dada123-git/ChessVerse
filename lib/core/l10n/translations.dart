/// Übersetzungstabelle für alle Sprachen außer Deutsch und Englisch.
///
/// Die Texte stehen in `tool/l10n/texts.txt` (eine Zeile je Text, der
/// englische Text ist der Schlüssel). `dart run tool/l10n/build.dart` macht
/// daraus je Sprache eine Datei `assets/l10n/<Sprache>.json`. Geladen wird nur
/// die gewählte Sprache.
///
/// Texte mit eingesetzten Werten stehen mit Platzhaltern in der Tabelle, z. B.
/// `{0} games`. Beim Nachschlagen ist der Wert schon eingesetzt („12 games“),
/// deshalb wird der fertige Text gegen die Vorlagen geprüft.
library;

import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Translations {
  Translations(this.table, {this.rtl = false}) {
    for (final e in table.entries) {
      if (!e.key.contains('{0}') || e.key.startsWith(germanKey)) continue;
      final t = _Template(e.key, e.value);
      // Vorlagen ohne eigenes Wort („{0} {1}“) würden auf alles passen.
      if (!t.usable) continue;
      (_byStart[t.start] ??= []).add(t);
    }
    for (final l in _byStart.values) {
      l.sort((a, b) => b.weight.compareTo(a.weight));
    }
  }

  /// Zeilen, deren Schlüssel der deutsche Text ist (wenn derselbe englische
  /// Text zwei Bedeutungen hat, z. B. „wins“ = Siege oder gewinnt).
  static const germanKey = '§';

  /// Tabelle der gewählten Sprache; `null` auf Deutsch und Englisch.
  static Translations? current;

  /// Texte ohne Übersetzung (nur beim Entwickeln gesammelt).
  static final Set<String> missing = {};

  final Map<String, String> table;
  final bool rtl;
  final Map<String, List<_Template>> _byStart = {};
  final LinkedHashMap<String, String> _cache = LinkedHashMap();
  static const _cacheSize = 1500;

  static Future<Translations> load(String code, {bool rtl = false}) async {
    // Nicht loadString: das startet bei großen Dateien einen Hintergrund-Job.
    final data = await rootBundle.load('assets/l10n/$code.json');
    final text = utf8.decode(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    return Translations((jsonDecode(text) as Map).cast<String, String>(),
        rtl: rtl);
  }

  /// Übersetzung von [en] (deutscher Text: [de]); sonst Englisch.
  String text(String de, String en) {
    final key = '$de\u0000$en';
    final hit = _cache.remove(key);
    if (hit != null) return _cache[key] = hit;
    var t = _find(de, en);
    if (t == null) {
      if (kDebugMode && en.contains(_word)) missing.add(en);
      t = en;
    }
    if (_cache.length >= _cacheSize) _cache.remove(_cache.keys.first);
    return _cache[key] = t;
  }

  static final _word = RegExp('[A-Za-z]{3}');

  String? _find(String de, String en) {
    final exact = table['$germanKey$de'] ?? table[en];
    if (exact != null) return exact;
    _Template? best;
    RegExpMatch? match;
    for (final start in [_Template.startOf(en), '']) {
      for (final t in _byStart[start] ?? const <_Template>[]) {
        if (best != null && t.weight <= best.weight) break;
        final m = t.pattern.firstMatch(en);
        if (m == null) continue;
        best = t;
        match = m;
        break;
      }
    }
    if (best == null || match == null) return null;
    final values = <String, String>{};
    for (final (i, n) in best.order.indexed) {
      final v = _value(match.group(i + 1)!, de);
      // Fehlt ein Teil, lieber den ganzen Satz englisch als gemischt.
      if (v == null) return null;
      values[n] = v;
    }
    final german = table['$germanKey${_germanShape(de, match, best)}'];
    return (german ?? best.translation).replaceAllMapped(
        _Template.placeholder, (m) => values[m[1]] ?? '');
  }

  /// Setzt im deutschen Text die Werte wieder als Platzhalter ein, damit auch
  /// Vorlagen über den deutschen Text gefunden werden („{0} gewinnt“).
  String _germanShape(String de, RegExpMatch m, _Template t) {
    if (t.order.length != 1) return de;
    return de.replaceFirst(m.group(1)!, '{${t.order.first}}');
  }

  /// Eingesetzter Wert: Namen, Zahlen und Züge stehen in beiden Fassungen
  /// gleich und bleiben. Alles andere ist noch englisch und wird übersetzt.
  String? _value(String en, String de) {
    final v = de.contains(en) || !en.contains(_word) ? en : _find(de, en);
    if (v == null) return null;
    // Von rechts nach links: Werte für sich setzen, sonst springen Zahlen,
    // Züge und Satzzeichen an die falsche Stelle.
    return rtl && _latin.hasMatch(v) ? '\u2068$v\u2069' : v;
  }

  static final _latin = RegExp('[A-Za-z0-9]');
}

class _Template {
  _Template(String key, this.translation)
      : order = [for (final m in placeholder.allMatches(key)) m[1]!] {
    final parts = key.split(placeholder);
    final literal = parts.join();
    weight = literal.length;
    usable = literal.contains(RegExp('[A-Za-z]'));
    start = startOf(parts.first, whole: false);
    // Doppelte Platzhalter müssen denselben Wert haben.
    final b = StringBuffer('^');
    final seen = <String, int>{};
    for (var i = 0; i < parts.length; i++) {
      b.write(RegExp.escape(parts[i]));
      if (i >= order.length) continue;
      final before = seen[order[i]];
      b.write(before == null ? '(.+?)' : '(\\$before)');
      seen[order[i]] ??= i + 1;
    }
    b.write(r'$');
    _source = b.toString();
  }

  static final placeholder = RegExp(r'\{(\d)\}');

  final List<String> order;
  final String translation;
  late final int weight;
  late final bool usable;
  late final String start;
  late final String _source;
  late final RegExp pattern = RegExp(_source, dotAll: true);

  /// Die ersten drei Zeichen als Schublade; '' wenn die Vorlage gleich mit
  /// einem Wert beginnt.
  static String startOf(String s, {bool whole = true}) =>
      s.length >= 3 ? s.substring(0, 3) : (whole ? s : '');
}
