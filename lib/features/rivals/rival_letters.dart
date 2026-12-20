/// Texte der Königsbriefe (Deutsch/Englisch). Die Auswahl hängt von der
/// Partie ab, ist aber für denselben Brief immer gleich.
library;

import '../../core/l10n/strings.dart';
import '../engine/chess_engine.dart';
import '../profile/game_labels.dart';
import 'rival_service.dart';

/// Absender: „Computer · Stufe 4“ und darunter Elo/Rang.
String letterSender(RivalLetter l) => tx('Computer · Stufe ${l.level}', 'Computer · level ${l.level}');

String letterSenderRank(int level) => EngineLevel.all[(level - 1).clamp(0, 8)].name;

int _pick(String id, int n) => id.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0x7fffffff) % n;

/// Der Brief als Absätze: Anrede, Rückblick, Herausforderung, Gruß.
List<String> letterParagraphs(RivalLetter l, String playerName) {
  final r = l.loss;
  final moves = fullMoves(r.moves.length);
  final greet = [
    tx('Sei gegrüßt, $playerName!', 'Greetings, $playerName!'),
    tx('Werte Herausforderung, $playerName!', 'A word with you, $playerName!'),
    tx('An $playerName, mit königlichem Gruß.', 'To $playerName, with royal regards.'),
  ][_pick(r.id, 3)];

  final review = switch (r.reason) {
    'checkmate' => tx(
        'Nach $moves Zügen stand dein König schachmatt. Am Hofe spricht man noch heute davon.',
        'After $moves moves your king was checkmated. The court still talks about it.'),
    'timeout' => tx(
        'Deine Uhr lief ab, bevor du mich bezwingen konntest. Schade, es war spannend.',
        'Your clock ran out before you could beat me. A pity, it was exciting.'),
    'resignation' => tx(
        'Nach $moves Zügen hast du aufgegeben. Ich nehme den Sieg an, doch ich spüre: Du kannst mehr.',
        'After $moves moves you resigned. I accept the win, but I sense you can do better.'),
    _ => tx('Unsere letzte Partie ging an mich.', 'Our last game went my way.'),
  };

  final challenge = switch (l.lossesInRow) {
    1 => [
        tx('Ich gewähre dir eine Revanche. Doch sei gewarnt: Ich habe mir deine Züge gemerkt.',
            'I grant you a rematch. But be warned: I remember your moves.'),
        tx('Wenn du den Mut hast, erwarte ich dich erneut am Brett.',
            'If you have the courage, I await you at the board once more.'),
      ][_pick(r.id, 2)],
    2 => tx('Zweimal in Folge habe ich gesiegt. Wagst du einen dritten Versuch?',
        'Twice in a row I have won. Do you dare a third attempt?'),
    final n => tx(
        '$n Siege in Folge. Am Hofe nennt man mich schon deinen Schatten. Beweise, dass sie sich irren.',
        '$n wins in a row. The court already calls me your shadow. Prove them wrong.'),
  };

  final tip = tx(
      'Ein Rat unter Rivalen: Schau vor jedem Zug, was ich danach angreifen kann.',
      'A word between rivals: before each move, check what I can attack next.');

  return [greet, review, challenge, tip];
}

String letterSignature(RivalLetter l) =>
    tx('Hochachtungsvoll, dein Rivale', 'Respectfully, your rival');
