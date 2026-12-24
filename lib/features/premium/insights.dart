/// Statistik Plus: Auswertung des Partieverlaufs (Eröffnungen, Farben,
/// Tageszeit, Partiephasen, Verlauf je Monat). Nur Auswertung, kein
/// Einfluss auf Partien, Elo oder Erfolge.
library;

import '../../core/l10n/strings.dart';
import '../analysis/analysis_service.dart';
import '../analysis/game_analysis.dart';
import '../analysis/pgn_import.dart';
import '../board/chess_position.dart';
import '../library/library_content.dart';
import '../storage/models.dart';

/// Punkte-Zähler für eine Gruppe von Partien.
class Tally {
  int wins = 0, draws = 0, losses = 0;

  int get games => wins + draws + losses;

  /// Punkte-Quote in Prozent (Sieg 1, Remis ½).
  int get percent => games == 0 ? 0 : ((wins + draws / 2) * 100 / games).round();

  void add(double score) {
    if (score == 1) {
      wins++;
    } else if (score == 0) {
      losses++;
    } else {
      draws++;
    }
  }
}

Map<String, Opening>? _openingCache;

/// Zugfolge (UCI) -> Eröffnung aus der Bibliothek.
Map<String, Opening> get _openings => _openingCache ??= () {
      final out = <String, Opening>{};
      for (final o in openings) {
        try {
          out[[for (final m in importGame(o.moves).game.moves) m.move.uci].join(' ')] = o;
        } catch (_) {}
      }
      return out;
    }();

/// Genaueste bekannte Eröffnung einer Partie (null = unbekannt oder keine
/// normale Grundstellung).
Opening? openingOf(GameRecord r) {
  final s = r.settings;
  if (s.chess960 || s.antichess || r.startFen != ChessPosition.initialFen) return null;
  for (var n = r.moves.length.clamp(0, 24); n > 0; n--) {
    final hit = _openings[r.moves.take(n).join(' ')];
    if (hit != null) return hit;
  }
  return null;
}

/// Zeitraum der Auswertung.
enum InsightPeriod {
  month(30),
  quarter(90),
  all(null);

  const InsightPeriod(this.days);
  final int? days;

  String get label => switch (this) {
        month => tx('30 Tage', '30 days'),
        quarter => tx('90 Tage', '90 days'),
        all => tx('Alles', 'All time'),
      };
}

/// Tageszeit einer Partie.
enum DayPart {
  morning,
  afternoon,
  evening,
  night;

  static DayPart of(DateTime t) {
    final h = t.toLocal().hour;
    if (h >= 5 && h < 12) return morning;
    if (h >= 12 && h < 18) return afternoon;
    if (h >= 18 && h < 23) return evening;
    return night;
  }

  String get label => switch (this) {
        morning => tx('Vormittag', 'Morning'),
        afternoon => tx('Nachmittag', 'Afternoon'),
        evening => tx('Abend', 'Evening'),
        night => tx('Nacht', 'Night'),
      };
}

/// Partiephase nach Zugnummer (bewusst einfach und nachvollziehbar).
enum Phase {
  opening,
  middle,
  late;

  static Phase of(int ply) => ply < 20 ? opening : (ply < 60 ? middle : late);

  String get label => switch (this) {
        opening => tx('Züge 1–10', 'Moves 1–10'),
        middle => tx('Züge 11–30', 'Moves 11–30'),
        late => tx('Ab Zug 31', 'From move 31'),
      };
}

class MonthPoint {
  MonthPoint(this.year, this.month);
  final int year, month;
  final tally = Tally();
}

/// Kennzahlen einer analysierten Partie (einmal berechnet, dann gemerkt).
class _GameNumbers {
  double sum = 0;
  int moves = 0;
  final phaseSum = {for (final p in Phase.values) p: 0.0};
  final phaseMoves = {for (final p in Phase.values) p: 0};
  bool hadWinning = false, hadLosing = false;
}

final Map<String, (bool, _GameNumbers)> _numbers = {};

_GameNumbers? _numbersOf(GameRecord r, AnalysisService service) {
  if (!service.has(r.id)) return null;
  final deep = service.isDeep(r.id);
  final hit = _numbers[r.id];
  if (hit != null && hit.$1 == deep) return hit.$2;
  final a = service.analysisOfRecord(r);
  if (a == null) return null;
  final n = _GameNumbers();
  final me = r.settings.humanColor;
  for (final m in a.moves) {
    final w = winPercent(m.evalAfter);
    final mine = me == PieceColor.white ? w : 100 - w;
    if (mine >= 85) n.hadWinning = true;
    if (mine <= 15) n.hadLosing = true;
    if (m.mover != me) continue;
    n.sum += m.accuracy;
    n.moves++;
    final p = Phase.of(m.ply);
    n.phaseSum[p] = n.phaseSum[p]! + m.accuracy;
    n.phaseMoves[p] = n.phaseMoves[p]! + 1;
  }
  _numbers[r.id] = (deep, n);
  return n;
}

class Insights {
  final total = Tally();
  final byColor = {for (final c in PieceColor.values) c: Tally()};
  final byPart = {for (final p in DayPart.values) p: Tally()};
  final byWeekday = [for (var i = 0; i < 7; i++) Tally()];
  final openings = <String, (Opening, Tally)>{};
  final winReasons = <String, int>{};
  final lossReasons = <String, int>{};
  final months = <MonthPoint>[];

  int analysed = 0;
  int plies = 0;
  double? accuracy;
  final phaseAccuracy = <Phase, double>{};

  /// Klar bessere Stellung (über 85 % Gewinnchance) nicht gewonnen.
  int missedWins = 0;

  /// Klar schlechtere Stellung (unter 15 %) noch gerettet.
  int savedGames = 0;

  /// Durchschnittliche Länge in ganzen Zügen.
  int get averageMoves => total.games == 0 ? 0 : (plies / 2 / total.games).round();

  /// Eröffnungen, häufigste zuerst.
  List<(Opening, Tally)> get topOpenings =>
      openings.values.toList()..sort((a, b) => b.$2.games.compareTo(a.$2.games));

  /// Kurze Sätze zu dem, was auffällt. Nur bei genug Partien, damit keine
  /// Zufälle als Erkenntnis verkauft werden.
  List<String> get highlights {
    final out = <String>[];
    final w = byColor[PieceColor.white]!, b = byColor[PieceColor.black]!;
    if (w.games >= 5 && b.games >= 5 && (w.percent - b.percent).abs() >= 12) {
      final white = w.percent > b.percent;
      out.add(white
          ? tx('Mit Weiß holst du ${w.percent} % der Punkte, mit Schwarz nur ${b.percent} %.',
              'You score ${w.percent} % with White but only ${b.percent} % with Black.')
          : tx('Mit Schwarz bist du stärker: ${b.percent} % statt ${w.percent} % mit Weiß.',
              'You are stronger with Black: ${b.percent} % versus ${w.percent} % with White.'));
    }
    final parts = [for (final e in byPart.entries) if (e.value.games >= 5) e]
      ..sort((a, b) => b.value.percent.compareTo(a.value.percent));
    if (parts.length >= 2 && parts.first.value.percent - parts.last.value.percent >= 12) {
      final p = parts.first;
      out.add(tx('Deine beste Tageszeit: ${p.key.label} (${p.value.percent} % der Punkte).',
          'Your best time of day: ${p.key.label.toLowerCase()} (${p.value.percent} % score).'));
    }
    final op = [for (final o in openings.values) if (o.$2.games >= 4) o]
      ..sort((a, b) => b.$2.percent.compareTo(a.$2.percent));
    if (op.isNotEmpty && op.first.$2.percent >= 55) {
      out.add(tx('Am besten läuft „${op.first.$1.name}“: ${op.first.$2.percent} % aus ${op.first.$2.games} Partien.',
          'Your best opening is “${op.first.$1.name}”: ${op.first.$2.percent} % from ${op.first.$2.games} games.'));
    }
    if (op.length >= 2 && op.last.$2.percent <= 40) {
      out.add(tx('Schwierig ist „${op.last.$1.name}“ (${op.last.$2.percent} %). Schau sie dir in der Bibliothek an.',
          '“${op.last.$1.name}” is difficult (${op.last.$2.percent} %). Have a look at it in the library.'));
    }
    if (analysed >= 3 && phaseAccuracy.length >= 2) {
      final ph = phaseAccuracy.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
      if (ph.last.value - ph.first.value >= 5) {
        out.add(tx('Am ungenauesten spielst du hier: ${ph.first.key.label} (${ph.first.value.round()} % Genauigkeit).',
            'You are least accurate here: ${ph.first.key.label.toLowerCase()} (${ph.first.value.round()} % accuracy).'));
      }
    }
    if (missedWins >= 2) {
      out.add(tx('In $missedWins Partien standest du klar besser und hast nicht gewonnen. Nimm dir dort mehr Zeit.',
          'In $missedWins games you were clearly better but did not win. Take more time there.'));
    }
    if (savedGames >= 2) {
      out.add(tx('Kämpferherz: $savedGames fast verlorene Partien hast du noch gerettet.',
          'Fighting spirit: you saved $savedGames games that were almost lost.'));
    }
    return out;
  }
}

/// Partien, die in die Auswertung gehören (nicht zu zweit am Gerät).
bool countsForInsights(GameRecord r) => r.playerScore != null && r.isValid && !r.settings.antichess;

List<GameRecord> filterForInsights(List<GameRecord> history, InsightPeriod period,
    {GameMode? mode, DateTime? now}) {
  final since = period.days == null ? null : (now ?? DateTime.now()).subtract(Duration(days: period.days!));
  return [
    for (final r in history)
      if (countsForInsights(r) && (mode == null || r.mode == mode) && (since == null || r.endedAt.isAfter(since))) r,
  ];
}

/// Rechnet [games] aus. Gibt zwischendurch die Kontrolle ab, damit die
/// Oberfläche auch auf schwachen Handys flüssig bleibt.
Future<Insights> computeInsights(List<GameRecord> games, {AnalysisService? analysis}) async {
  final service = analysis ?? AnalysisService.instance;
  final out = Insights();
  final months = <int, MonthPoint>{};
  var accSum = 0.0, accMoves = 0;
  final phSum = {for (final p in Phase.values) p: 0.0};
  final phMoves = {for (final p in Phase.values) p: 0};
  final watch = Stopwatch()..start();
  for (final r in games) {
    if (watch.elapsedMilliseconds > 12) {
      await Future<void>.delayed(Duration.zero);
      watch.reset();
    }
    final score = r.playerScore;
    if (score == null) continue;
    final t = r.endedAt.toLocal();
    out.total.add(score);
    out.plies += r.moves.length;
    out.byColor[r.settings.humanColor]!.add(score);
    out.byPart[DayPart.of(t)]!.add(score);
    out.byWeekday[t.weekday - 1].add(score);
    if (score == 1) out.winReasons.update(r.reason, (n) => n + 1, ifAbsent: () => 1);
    if (score == 0) out.lossReasons.update(r.reason, (n) => n + 1, ifAbsent: () => 1);
    final o = openingOf(r);
    if (o != null) out.openings.putIfAbsent(o.id, () => (o, Tally())).$2.add(score);
    months.putIfAbsent(t.year * 12 + t.month - 1, () => MonthPoint(t.year, t.month)).tally.add(score);
    final n = _numbersOf(r, service);
    if (n != null && n.moves > 0) {
      out.analysed++;
      accSum += n.sum;
      accMoves += n.moves;
      for (final p in Phase.values) {
        phSum[p] = phSum[p]! + n.phaseSum[p]!;
        phMoves[p] = phMoves[p]! + n.phaseMoves[p]!;
      }
      if (n.hadWinning && score < 1) out.missedWins++;
      if (n.hadLosing && score > 0) out.savedGames++;
    }
  }
  if (accMoves > 0) out.accuracy = accSum / accMoves;
  for (final p in Phase.values) {
    if (phMoves[p]! >= 10) out.phaseAccuracy[p] = phSum[p]! / phMoves[p]!;
  }
  if (months.isNotEmpty) {
    // Lücken füllen, höchstens die letzten 12 Monate.
    final keys = months.keys.toList()..sort();
    final last = keys.last;
    final first = keys.first < last - 11 ? last - 11 : keys.first;
    for (var k = first; k <= last; k++) {
      out.months.add(months[k] ?? MonthPoint(k ~/ 12, k % 12 + 1));
    }
  }
  return out;
}
