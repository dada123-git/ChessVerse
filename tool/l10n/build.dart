// Baut aus tool/l10n/texts.txt die Sprachdateien assets/l10n/<Sprache>.json.
//
//   dart run tool/l10n/build.dart
//
// Bricht mit einer Fehlerliste ab, wenn ein Feld fehlt oder Platzhalter nicht
// zusammenpassen.
import 'dart:convert';
import 'dart:io';

const languages = ['zh', 'hi', 'es', 'ar', 'fr', 'bn', 'pt', 'id', 'ur', 'ru'];

/// Figurenbuchstaben (König, Dame, Turm, Läufer, Springer), wo die Sprache
/// eigene hat; sonst bleiben die englischen.
const pieceLetters = {
  'es': 'RDTAC',
  'fr': 'RDTFC',
  'pt': 'RDTBC',
  'id': 'RMBGK',
};

/// Eingabe-Beispiel: Das Feld versteht nur deutsche und englische Buchstaben.
const keepEnglishMoves = {'e.g. 1. e4 e5 2. Nf3 Nc6 3. Bc4'};

final _placeholder = RegExp(r'\{\d\}');
final _pieceInMove = RegExp(
    r'(?<![A-Za-z{])[KQRBN](?=[a-h]?[1-8]?x?[a-h][1-8](?![0-9]))|(?<==)[QRBN]');

/// Lateinische Stücke (Züge, Namen) und Zahlenpaare wie {0}–{1}: In Arabisch
/// und Urdu als Ganzes von links nach rechts setzen.
final _leftToRight = RegExp(r'\{\d\}(?:(?:[ ]?%?[ ]?→[ ]?|[ ]?[–\-/×][ ]?|:)\{\d\}(?:[ ]?%)?)+'
    r'|[+\-−#]?[0-9A-Za-z](?:[0-9A-Za-z .+#=\-–/@’' "'" r']*[0-9A-Za-z+#])?');

String localizeMoves(String text, String letters) => text.replaceAllMapped(
    _pieceInMove, (m) => letters['KQRBN'.indexOf(m[0]!)]);

String isolateLatin(String text) =>
    text.replaceAllMapped(_leftToRight, (m) {
      final s = m[0]!;
      final before = m.start > 0 ? text[m.start - 1] : '';
      if (before == '{') return s; // Ziffer eines Platzhalters
      final simple = RegExp(r'^\d+$').hasMatch(s);
      return simple ? s : '\u2066$s\u2069';
    });

void main() {
  final errors = <String>[];
  final tables = {for (final l in languages) l: <String, String>{}};
  final lines = File('tool/l10n/texts.txt').readAsLinesSync();
  for (final (i, line) in lines.indexed) {
    if (line.isEmpty || line.startsWith('# ')) continue;
    final p = line.split('|');
    if (p.length != languages.length + 1) {
      errors.add('Zeile ${i + 1}: ${p.length} statt ${languages.length + 1} Felder');
      continue;
    }
    final key = p[0].replaceAll('⏎', '\n');
    final wanted = _placeholders(key);
    for (final (n, lang) in languages.indexed) {
      var t = p[n + 1].replaceAll('⏎', '\n');
      if (t.trim().isEmpty) errors.add('Zeile ${i + 1} ($lang): leer');
      if (_placeholders(t) != wanted) {
        errors.add('Zeile ${i + 1} ($lang): Platzhalter passen nicht');
      }
      final letters = pieceLetters[lang];
      if (letters != null && !keepEnglishMoves.contains(key)) {
        t = localizeMoves(t, letters);
      }
      if (lang == 'ar' || lang == 'ur') t = isolateLatin(t);
      if (tables[lang]!.containsKey(key)) errors.add('Zeile ${i + 1}: doppelt');
      tables[lang]![key] = t;
    }
  }
  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exit(1);
  }
  for (final e in tables.entries) {
    File('assets/l10n/${e.key}.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(const JsonEncoder.withIndent('').convert(e.value));
  }
  stdout.writeln('${tables.values.first.length} Texte in ${tables.length} Sprachen');
}

String _placeholders(String s) =>
    (_placeholder.allMatches(s).map((m) => m[0]).toSet().toList()..sort())
        .join();
