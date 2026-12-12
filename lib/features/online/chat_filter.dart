/// Einfacher Wortfilter für den Chat: grobe Schimpfwörter werden mit
/// Sternchen ersetzt. Bewusst kurz gehalten; Melden bleibt der wichtigste Schutz.
library;

const _badWords = [
  'arsch',
  'arschloch',
  'fick',
  'ficken',
  'fotze',
  'hure',
  'hurensohn',
  'missgeburt',
  'schlampe',
  'spast',
  'spasti',
  'wichser',
  'bastard',
  'nazi',
  'scheiße',
  'scheisse',
  'fuck',
  'fucking',
  'shit',
  'bitch',
  'cunt',
  'asshole',
  'dick',
  'whore',
  'retard',
];

final _pattern = RegExp(
  '(?<![a-zäöüß])(${_badWords.map(RegExp.escape).join('|')})(?![a-zäöüß])',
  caseSensitive: false,
  unicode: true,
);

/// Ersetzt Schimpfwörter durch Sternchen (gleiche Länge).
String filterChat(String text) =>
    text.replaceAllMapped(_pattern, (m) => '*' * m.group(0)!.length);

/// Enthält der Text ein Schimpfwort?
bool hasBadWord(String text) => _pattern.hasMatch(text);
