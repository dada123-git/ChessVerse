/// Spiegelgegner: Ein Computer, der deine eigenen Eröffnungen spielt und
/// ungefähr so genau zieht wie du. Alles wird auf dem Gerät aus dem
/// Partieverlauf berechnet, nichts verlässt das Gerät.
library;

import 'dart:math';

import '../../core/l10n/strings.dart';
import '../analysis/analysis_service.dart';
import '../board/chess_position.dart';
import '../coach/coach_elo.dart';
import '../library/library_content.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'insights.dart';

/// Welches „Ich“ spielt.
enum MirrorAge {
  /// Aus den letzten Partien.
  now,

  /// Nur aus Partien, die mindestens [kPastDays] Tage alt sind.
  past;

  String get label => switch (this) {
        now => tx('Dein heutiges Ich', 'Your present self'),
        past => tx('Dein früheres Ich', 'Your former self'),
      };
}

const kPastDays = 60;

/// So viele eigene Partien braucht der Spiegel mindestens.
const kMirrorMinGames = 3;

class MirrorProfile {
  MirrorProfile._(this.age, this.games, this.elo, this.accuracy, this._book, this.favorites);

  final MirrorAge age;

  /// Ausgewertete Partien.
  final int games;

  /// Eingestellte Rechenstärke (Stufe aus kCoachElos).
  final int elo;

  /// Eigene Genauigkeit in Prozent; null = noch keine Partie analysiert.
  final double? accuracy;

  /// Stellung -> eigene Züge mit Häufigkeit.
  final Map<String, Map<String, int>> _book;

  /// Häufigste eigene Eröffnungen je Farbe.
  final Map<PieceColor, Opening?> favorites;

  bool get ready => games >= kMirrorMinGames;

  /// Verschiedene Stellungen, die der Spiegel aus deinen Partien kennt.
  int get knownPositions => _book.length;

  /// Eigene Züge bis zu diesem Halbzug werden gemerkt.
  static const maxPly = 30;

  static String _key(ChessPosition p) => p.toFen().split(' ').take(4).join(' ');

  /// Partien, aus denen der Spiegel lernt: normales Schach, nicht zu zweit.
  static bool usable(GameRecord r) =>
      r.mode != GameMode.local &&
      r.isValid &&
      !r.settings.antichess &&
      !r.settings.chess960 &&
      r.startFen == ChessPosition.initialFen;

  /// Lernt aus dem Verlauf. Gibt zwischendurch die Kontrolle ab, damit
  /// nichts ruckelt.
  static Future<MirrorProfile> build({
    MirrorAge age = MirrorAge.now,
    List<GameRecord>? history,
    AnalysisService? analysis,
    DateTime? now,
  }) async {
    final limit = (now ?? DateTime.now()).subtract(const Duration(days: kPastDays));
    final games = [
      for (final r in history ?? AppData.instance.history)
        if (usable(r) && (age == MirrorAge.now || r.endedAt.isBefore(limit))) r,
    ].take(120).toList();
    final service = analysis ?? AnalysisService.instance;
    final book = <String, Map<String, int>>{};
    final fav = {for (final c in PieceColor.values) c: <Opening, int>{}};
    var acc = 0.0, accN = 0;
    final watch = Stopwatch()..start();
    for (final (i, r) in games.indexed) {
      if (watch.elapsedMilliseconds > 12) {
        await Future<void>.delayed(Duration.zero);
        watch.reset();
      }
      final me = r.settings.humanColor;
      final game = replayGame(r.startFen, r.moves.take(maxPly).toList());
      for (final (ply, m) in game.moves.indexed) {
        if ((ply.isEven ? PieceColor.white : PieceColor.black) != me) continue;
        book.putIfAbsent(_key(game.positions[ply]), () => {}).update(m.move.uci, (n) => n + 1, ifAbsent: () => 1);
      }
      final o = openingOf(r);
      if (o != null) fav[me]!.update(o, (n) => n + 1, ifAbsent: () => 1);
      // Genauigkeit aus den neuesten 20 analysierten Partien reicht.
      if (i < 40 && accN < 20 && service.has(r.id)) {
        final s = service.analysisOfRecord(r)?.summary(me);
        if (s != null && s.moves.length >= 5) {
          acc += s.accuracy;
          accN++;
        }
      }
    }
    final accuracy = accN == 0 ? null : acc / accN;
    Opening? top(PieceColor c) {
      final l = fav[c]!.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      return l.isEmpty ? null : l.first.key;
    }

    return MirrorProfile._(age, games.length, eloForAccuracy(accuracy), accuracy, book,
        {for (final c in PieceColor.values) c: top(c)});
  }

  /// Grobe Zuordnung Genauigkeit -> Stufe. Bewusst geschätzt, es ist keine
  /// Elo-Messung.
  static int eloForAccuracy(double? a) {
    if (a == null) return 800;
    if (a < 50) return 100;
    if (a < 60) return 300;
    if (a < 68) return 500;
    if (a < 75) return 800;
    if (a < 80) return 1000;
    if (a < 85) return 1200;
    if (a < 90) return 1500;
    if (a < 94) return 1800;
    return 2000;
  }

  String get strengthLabel => coachEloFor(elo).label;

  /// Zug, den du in dieser Stellung schon gespielt hast (häufigere öfter);
  /// null = Stellung unbekannt, dann rechnet die Engine.
  ChessMove? pick(ChessPosition p, [Random? random]) {
    final known = _book[_key(p)];
    if (known == null) return null;
    final legal = {for (final m in p.legalMoves) m.uci: m};
    final options = [for (final e in known.entries) if (legal.containsKey(e.key)) e];
    final sum = options.fold<int>(0, (n, e) => n + e.value);
    if (sum == 0) return null;
    var x = (random ?? Random()).nextInt(sum);
    for (final e in options) {
      x -= e.value;
      if (x < 0) return legal[e.key];
    }
    return null;
  }
}
