// Listet alle Texte der App, die in tool/l10n/texts.txt noch fehlen.
//
//   cd tool/l10n/check && dart pub get && dart run bin/missing.dart
//
// Findet tx('Deutsch', 'English'), Aufzählungen und Datensätze mit deutschem
// und englischem Text hintereinander sowie Felder name/nameEn. Eingesetzte
// Werte erscheinen als {0}, {1} … genau so gehören sie in die Tabelle.
import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

/// Eine mögliche Ausprägung eines Text-Ausdrucks.
class V {
  V(this.cond, this.parts);
  final Map<String, bool> cond;
  final List<Object> parts; // String oder Ph
}
class Ph { Ph(this.src); final String src; }

List<V> join(List<V> a, List<V> b) => [
  for (final x in a) for (final y in b)
    if (!y.cond.entries.any((e) => x.cond.containsKey(e.key) && x.cond[e.key] != e.value))
      V({...x.cond, ...y.cond}, [...x.parts, ...y.parts]),
];
bool textual(Expression e) => switch (e) {
  StringLiteral() => true,
  ParenthesizedExpression() => textual(e.expression),
  ConditionalExpression() => textual(e.thenExpression) || textual(e.elseExpression),
  _ => false,
};
List<V> variants(Expression e) {
  if (e is ParenthesizedExpression) return variants(e.expression);
  if (e is SimpleStringLiteral) return [V({}, [e.value])];
  if (e is AdjacentStrings) return e.strings.map(variants).reduce(join);
  if (e is StringInterpolation) {
    var r = [V({}, [])];
    for (final x in e.elements) {
      if (x is InterpolationString) { r = join(r, [V({}, [x.value])]); }
      else if (x is InterpolationExpression) {
        r = join(r, textual(x.expression) ? variants(x.expression) : [V({}, [Ph(x.expression.toSource())])]);
      }
    }
    return r;
  }
  if (e is BinaryExpression && e.operator.lexeme == '+') return join(variants(e.leftOperand), variants(e.rightOperand));
  if (e is ConditionalExpression && textual(e)) {
    final c = e.condition.toSource();
    return [
      ...join([V({c: true}, [])], variants(e.thenExpression)),
      ...join([V({c: false}, [])], variants(e.elseExpression)),
    ];
  }
  return [V({}, [Ph(e.toSource())])];
}
String norm(String s) => s.replaceAll("' und '", "' and '").replaceAll('"', "'");
final out = <String, Map<String, Object>>{};
void add(Expression de, Expression en, String where, String kind) {
  final d = variants(de), n = variants(en);
  final used = <String>{};
  for (final x in d) for (final y in n) {
    if (join([x], [y]).isEmpty) continue;
    final ph = <String>[];
    final hints = <String>[];
    String ser(List<Object> p, bool isEn) {
      final b = StringBuffer();
      for (final q in p) {
        if (q is String) { b.write(q.replaceAll('{', '⦃').replaceAll('}', '⦄')); continue; }
        final s = norm((q as Ph).src);
        var i = ph.indexOf(s);
        if (i < 0) { ph.add(s); i = ph.length - 1; if (isEn) hints.add('en-only:$s'); }
        b.write('{$i}');
      }
      return b.toString();
    }
    final ds = ser(x.parts, false);
    final es = ser(y.parts, true);
    if (es.replaceAll(RegExp(r'\{\d+\}'), '').trim().isEmpty) continue;
    if (!used.add('$ds|$es')) continue;
    out.putIfAbsent('$ds\u0000$es', () => {'de': ds, 'en': es, 'ph': ph, 'at': where, 'kind': kind});
  }
}
class Vis extends RecursiveAstVisitor<void> {
  Vis(this.file, this.line);
  final String file; final int Function(int) line;
  String at(AstNode n) => '$file:${line(n.offset)}';
  bool lit(Expression e) => e is StringLiteral;
  void args(ArgumentList l, String name) {
    final a = l.arguments.map((x) => x is NamedArgument ? null : x.argumentExpression).toList();
    if (name == 'tx' && a.length == 2) { add(a[0]!, a[1]!, at(l), 'tx'); return; }
    for (var i = 0; i + 1 < a.length; i++) {
      final x = a[i], y = a[i + 1];
      if (x != null && y != null && lit(x) && lit(y)) { add(x, y, at(l), 'pair:$name:$i'); }
    }
    final named = {for (final x in l.arguments) if (x is NamedArgument) x.name.lexeme: x.argumentExpression};
    for (final e in named.entries) {
      final stem = e.key.endsWith('De') ? e.key.substring(0, e.key.length - 2) : e.key;
      if (stem.endsWith('En')) continue;
      // „nameEn“ kann fehlen, dann gilt der Name in allen Sprachen.
      final o = named['${stem}En'] ?? (e.key == 'name' && l.parent.toString().contains('PieceSet') ? e.value : null);
      if (o != null && textual(e.value) && textual(o)) add(e.value, o, at(l), 'named');
    }
  }
  @override void visitMethodInvocation(MethodInvocation n) { args(n.argumentList, n.methodName.name); super.visitMethodInvocation(n); }
  @override void visitInstanceCreationExpression(InstanceCreationExpression n) { args(n.argumentList, n.constructorName.toSource()); super.visitInstanceCreationExpression(n); }
  @override void visitEnumConstantDeclaration(EnumConstantDeclaration n) { final a = n.arguments; if (a != null) args(a.argumentList, 'enum ${n.name.lexeme}'); super.visitEnumConstantDeclaration(n); }
  @override void visitRecordLiteral(RecordLiteral n) {
    final a = n.fields.map((x) => x is RecordLiteralNamedField ? null : x.fieldExpression).toList();
    for (var i = 0; i + 1 < a.length; i++) { final x = a[i], y = a[i + 1];
      if (x != null && y != null && lit(x) && lit(y)) { add(x, y, at(n), 'pair:record:$i'); } }
    super.visitRecordLiteral(n);
  }
  /// Zusammengehörige Listen und Tabellen: _monthsDe und _monthsEn.
  @override void visitTopLevelVariableDeclaration(TopLevelVariableDeclaration n) {
    for (final v in n.variables.variables) {
      final i = v.initializer;
      final name = v.name.lexeme;
      if (i != null && name.endsWith('De')) german[name.substring(0, name.length - 2)] = i;
      final d = i == null || !name.endsWith('En') ? null
          : german[name.substring(0, name.length - 2)] ?? german[name.replaceFirst('En', 'Accusative')];
      if (d is ListLiteral && i is ListLiteral) {
        for (var k = 0; k < i.elements.length && k < d.elements.length; k++) {
          final a = d.elements[k], b = i.elements[k];
          if (a is StringLiteral && b is StringLiteral) add(a, b, at(b), 'list');
        }
      } else if (i is SetOrMapLiteral && name == 'errorTexts') {
        for (final e in i.elements) {
          if (e is MapLiteralEntry) add(e.key as Expression, e.value, at(e), 'list');
        }
      } else if (i is SetOrMapLiteral && name.endsWith('En')) {
        for (final (k, e) in i.elements.indexed) {
          final a = d is SetOrMapLiteral && k < d.elements.length ? d.elements[k] : e;
          if (e is MapLiteralEntry && a is MapLiteralEntry && textual(e.value)) add(a.value, e.value, at(e), 'list');
        }
      }
    }
    super.visitTopLevelVariableDeclaration(n);
  }
  final german = <String, Expression>{};
  @override void visitConditionalExpression(ConditionalExpression n) {
    if (n.condition.toSource() == 'isEnglish') add(n.elseExpression, n.thenExpression, at(n), 'cond');
    super.visitConditionalExpression(n);
  }
}

/// Aufrufe mit zwei Texten hintereinander, die keine Übersetzung sind.
const _noText = {
  'NpcPlayer', 'replaceAll', 'replaceFirst', 'eq', 'Opening', 'ClassicGame',
  'Sponsor', 'CareerEvent', '_finish',
};

/// Baupläne: „your {Figur}“ steht für jede Figur einzeln in der Tabelle.
final _perPiece = RegExp(r'^(your|my|the) \{\d\}$');

void main(List<String> args) {
  final root = args.isEmpty ? '../../..' : args[0];
  final known = <String>{
    for (final l in File('$root/tool/l10n/texts.txt').readAsLinesSync())
      if (!l.startsWith('# ')) l.split('|').first.replaceAll('⏎', '\n'),
  };
  final files = Directory('$root/lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.contains('/l10n/'))
      .toList()
    ..sort((x, y) => x.path.compareTo(y.path));
  for (final f in files) {
    final r = parseString(
        content: f.readAsStringSync(), throwIfDiagnostics: false);
    r.unit.accept(Vis(f.path.substring(root.length + 5),
        (o) => r.lineInfo.getLocation(o).lineNumber));
  }
  final names = RegExp(r"get (\w+) =>\s*'((?:[^'\\]|\\.)*)'");
  final strings = File('$root/lib/core/l10n/strings.dart').readAsStringSync();
  final english = strings.substring(strings.indexOf('class StringsEn'));
  for (final m in names.allMatches(english)) {
    if (m[1] == 'pieceLetters' || m[1] == 'localeTag') continue;
    out[m[1]!] = {'en': m[2]!.replaceAll(r"\'", "'"), 'de': m[1]!, 'at': 'strings', 'kind': 'tr'};
  }
  // Steht in einer Aufzählung (Kürzel, Deutsch, Englisch), dann ist der
  // deutsche Text auch einmal der „zweite“; den nicht mitzählen.
  final german = {for (final x in out.values) x['de']};
  var n = 0;
  for (final x in out.values) {
    final en = x['en'] as String, kind = (x['kind'] as String).split(':');
    if (kind.length > 1 && _noText.contains(kind[1])) continue;
    if (kind.length > 1 && german.contains(en) && x['de'] != en) continue;
    if (_perPiece.hasMatch(en) || x['at'].toString().startsWith('features/settings/app_settings')) continue;
    if (known.contains(en) || known.contains('§${x['de']}')) continue;
    if (!en.replaceAll(RegExp(r'\{\d\}'), '').contains(RegExp('[A-Za-z]{2}'))) continue;
    n++;
    stdout.writeln('${x['at']}: ${en.replaceAll('\n', '⏎')}   [${x['de'].toString().replaceAll('\n', '⏎')}]');
  }
  stdout.writeln('$n Texte ohne Übersetzung (${out.length} geprüft)');
  exitCode = n == 0 ? 0 : 1;
}
