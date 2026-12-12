/// Ergänzt Rätsel um taktische Motive (Gabel, Fesselung, Spieß …).
///   dart run tool/classify_puzzles.dart assets/puzzles/puzzles.json
library;

import 'dart:convert';
import 'dart:io';

import 'package:chessverse/features/puzzles/motifs.dart';

void main(List<String> args) {
  final file = File(args.first);
  final list = (jsonDecode(file.readAsStringSync()) as List).cast<Map<String, dynamic>>();
  final count = <String, int>{};
  for (final p in list) {
    final themes = [for (final t in p['themes'] as List) t as String]
      ..removeWhere(_motifs.contains);
    final motifs = classifyPuzzle(p['fen'] as String, (p['moves'] as List).cast<String>());
    for (final m in motifs) {
      count[m] = (count[m] ?? 0) + 1;
    }
    // Matt-Rätsel bleiben „Matt in n“, Motive kommen dahinter.
    // Taktik-Rätsel bekommen das wichtigste Motiv nach vorn.
    final isMate = themes.first.startsWith('mate');
    p['themes'] = isMate ? [...themes, ...motifs] : [...motifs, ...themes];
  }
  file.writeAsStringSync('${jsonEncode(list)}\n');
  stdout.writeln('${list.length} Rätsel, Motive: $count');
}

const _motifs = {
  'fork', 'pin', 'skewer', 'discoveredAttack', 'doubleCheck', 'backRankMate', 'smotheredMate'
};
