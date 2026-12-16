/// Chess DNA: dein Spielstil, berechnet aus analysierten Partien und Rätseln.
///
/// Basisversion: einfache, nachvollziehbare Regeln, keine KI.
library;

import 'dart:math';

import '../../core/l10n/strings.dart';
import '../analysis/analysis_service.dart';
import '../analysis/game_analysis.dart';
import '../board/chess_position.dart';
import '../puzzles/puzzle_service.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';

/// Eigenschaften im Profil (je 0–100).
enum Trait {
  accuracy('Genauigkeit', 'Accuracy', 'Wie nah deine Züge am besten Zug sind.',
      'How close your moves are to the best move.'),
  opening('Eröffnung', 'Opening', 'Deine ersten zwölf Züge.', 'Your first twelve moves.'),
  middlegame('Mittelspiel', 'Middlegame', 'Die Phase mit vielen Figuren nach der Eröffnung.',
      'The phase with many pieces after the opening.'),
  endgame('Endspiel', 'Endgame', 'Wenn nur noch wenige Figuren auf dem Brett sind.',
      'When only a few pieces are left on the board.'),
  tactics('Taktik', 'Tactics', 'Rätsel und verpasste Schlag- oder Mattchancen.',
      'Puzzles and missed captures or mates.'),
  aggression('Angriffslust', 'Aggression', 'Wie oft du schlägst oder Schach gibst.',
      'How often you capture or give check.'),
  safety('Sicherheit', 'Safety', 'Wie selten du Figuren einstellst oder Patzer machst.',
      'How rarely you hang pieces or blunder.');

  const Trait(this._de, this._en, this._dDe, this._dEn);
  final String _de;
  final String _en;
  final String _dDe;
  final String _dEn;
  String get label => tx(_de, _en);
  String get description => tx(_dDe, _dEn);
}

/// Spielstil-Typ.
enum PlayStyle {
  attacker('Angreifer', 'Attacker',
      'Du suchst die Initiative und spielst trotzdem genau. Weiter so – und denk an die Absicherung deines Königs.',
      'You seek the initiative and still play accurately. Keep it up – and remember your king\'s safety.'),
  daredevil('Draufgänger', 'Daredevil',
      'Du greifst gern an, gehst dabei aber Risiken ein. Prüfe vor jedem Schlagzug, was danach hängt.',
      'You love to attack but take risks. Before every capture, check what is left hanging.'),
  strategist('Stratege', 'Strategist',
      'Du spielst ruhig und sicher. Trau dich öfter, aktiv zu werden, wenn die Stellung es erlaubt.',
      'You play calmly and safely. Dare to be more active when the position allows it.'),
  technician('Endspiel-Techniker', 'Endgame technician',
      'Wenn es einfacher wird, wirst du stark. Tausche, wenn du vorne liegst.',
      'You get strong when things simplify. Trade pieces when you are ahead.'),
  allrounder('Allrounder', 'All-rounder',
      'Ausgeglichen in allen Bereichen. Die Wiederholung deiner schwächsten Phase bringt am meisten.',
      'Balanced in all areas. Practising your weakest phase pays off most.'),
  newcomer('Entdecker', 'Explorer',
      'Noch zu wenige Partien für ein Profil. Spiel ein paar Partien gegen den Computer – sie werden automatisch analysiert.',
      'Not enough games for a profile yet. Play a few games against the computer – they are analysed automatically.');

  const PlayStyle(this._de, this._en, this._dDe, this._dEn);
  final String _de;
  final String _en;
  final String _dDe;
  final String _dEn;
  String get label => tx(_de, _en);
  String get description => tx(_dDe, _dEn);
}

class DnaReport {
  DnaReport({
    required this.games,
    required this.moves,
    required this.traits,
    required this.style,
    required this.mistakes,
  });

  /// Analysierte Partien und eigene Züge darin.
  final int games;
  final int moves;

  /// Werte 0–100 (fehlt, wenn es dafür noch keine Daten gibt).
  final Map<Trait, int> traits;
  final PlayStyle style;

  /// Wiederkehrende Fehlerarten (nur Fehler und Patzer), häufigste zuerst.
  final Map<MistakeKind, int> mistakes;

  bool get hasData => games > 0;

  List<Trait> get strengths {
    final l = traits.entries.where((e) => e.value >= 60).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in l.take(2)) e.key];
  }

  List<Trait> get weaknesses {
    final l = traits.entries.where((e) => e.value < 60).toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return [for (final e in l.take(2)) e.key];
  }

  MistakeKind? get topMistake => mistakes.isEmpty ? null : mistakes.keys.first;
}

int _pieces(ChessPosition p) {
  var n = 0;
  for (var sq = 0; sq < 64; sq++) {
    if (p.pieceAt(sq) != null) n++;
  }
  return n;
}

int _avg(List<double> v) =>
    (v.reduce((a, b) => a + b) / v.length).round().clamp(0, 100);

/// Rechnet das Profil aus den letzten [maxGames] analysierten Partien
/// gegen den Computer und dem Rätsel-Fortschritt.
DnaReport computeDna({int maxGames = 40}) {
  final acc = <double>[], open = <double>[], mid = <double>[], end = <double>[];
  var moves = 0, games = 0, aggressive = 0, blunders = 0, missed = 0;
  final mistakes = <MistakeKind, int>{};
  for (final record in AppData.instance.history) {
    if (games >= maxGames) break;
    if (record.settings.mode != GameMode.computer) continue;
    final a = AnalysisService.instance.analysisOfRecord(record);
    if (a == null) continue;
    final me = record.settings.humanColor;
    final mine = a.moves.where((m) => m.mover == me).toList();
    if (mine.isEmpty) continue;
    games++;
    for (final m in mine) {
      moves++;
      acc.add(m.accuracy);
      final before = a.game.positions[m.ply];
      final after = a.game.positions[m.ply + 1];
      if (m.ply < 24) {
        open.add(m.accuracy);
      } else if (_pieces(before) <= 12) {
        end.add(m.accuracy);
      } else {
        mid.add(m.accuracy);
      }
      if (m.played.captured != null || after.isInCheck(after.sideToMove)) {
        aggressive++;
      }
      if (m.moveClass == MoveClass.blunder) blunders++;
      if (m.kind == MistakeKind.missedCapture || m.kind == MistakeKind.missedMate) {
        missed++;
      }
      if (m.moveClass == MoveClass.mistake || m.moveClass == MoveClass.miss || m.moveClass == MoveClass.blunder) {
        if (m.kind != MistakeKind.none) {
          mistakes[m.kind] = (mistakes[m.kind] ?? 0) + 1;
        }
      }
    }
  }

  final traits = <Trait, int>{};
  if (acc.isNotEmpty) traits[Trait.accuracy] = _avg(acc);
  if (open.length >= 3) traits[Trait.opening] = _avg(open);
  if (mid.length >= 3) traits[Trait.middlegame] = _avg(mid);
  if (end.length >= 3) traits[Trait.endgame] = _avg(end);
  if (moves >= 10) {
    traits[Trait.aggression] = (aggressive / moves * 220).round().clamp(0, 100);
    traits[Trait.safety] = (100 - blunders / moves * 500).round().clamp(0, 100);
  }
  final ps = PuzzleService.instance.stats;
  final tacticParts = <double>[];
  if (ps.attempts >= 5) {
    tacticParts.add(((ps.rating - 400) / 16).clamp(0, 100).toDouble());
  }
  if (moves >= 10) tacticParts.add(100 - min(100, missed / moves * 600));
  if (tacticParts.isNotEmpty) traits[Trait.tactics] = _avg(tacticParts);

  final sorted = mistakes.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return DnaReport(
    games: games,
    moves: moves,
    traits: traits,
    style: _style(traits, games),
    mistakes: {for (final e in sorted) e.key: e.value},
  );
}

PlayStyle _style(Map<Trait, int> t, int games) {
  if (games == 0 || t[Trait.aggression] == null) return PlayStyle.newcomer;
  final aggression = t[Trait.aggression]!;
  final accuracy = t[Trait.accuracy] ?? 0;
  final safety = t[Trait.safety] ?? 0;
  final endgame = t[Trait.endgame];
  if (aggression >= 60) {
    return accuracy >= 70 ? PlayStyle.attacker : PlayStyle.daredevil;
  }
  if (endgame != null &&
      endgame >= 70 &&
      endgame >= (t[Trait.middlegame] ?? 0) + 10) {
    return PlayStyle.technician;
  }
  if (aggression < 40 && safety >= 70) return PlayStyle.strategist;
  return PlayStyle.allrounder;
}
