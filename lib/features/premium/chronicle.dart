/// Schach-Rückblick: ein Monat oder ein Jahr auf einer Bildkarte.
library;

import '../../core/l10n/strings.dart';
import '../analysis/analysis_service.dart';
import '../library/library_content.dart';
import '../profile/game_labels.dart';
import '../storage/lifetime_stats.dart';
import '../storage/models.dart';
import '../treasury/treasury.dart';
import 'insights.dart';

const _monthsDe = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'];
const _monthsEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

String monthName(int m) => tx(_monthsDe[m - 1], _monthsEn[m - 1]);

/// Ein Zeitraum: ganzes Jahr ([month] null) oder ein Monat.
class ChroniclePeriod {
  const ChroniclePeriod(this.year, [this.month]);
  final int year;
  final int? month;

  bool contains(DateTime t) {
    final l = t.toLocal();
    return l.year == year && (month == null || l.month == month);
  }

  String get title => month == null ? '$year' : '${monthName(month!)} $year';

  @override
  bool operator ==(Object other) => other is ChroniclePeriod && other.year == year && other.month == month;
  @override
  int get hashCode => Object.hash(year, month);
}

/// Alle Monate bzw. Jahre mit Partien, neueste zuerst.
List<ChroniclePeriod> chroniclePeriods(List<GameRecord> history, {required bool months}) {
  final out = <ChroniclePeriod>{};
  for (final r in history) {
    if (!r.isValid) continue;
    final t = r.endedAt.toLocal();
    out.add(ChroniclePeriod(t.year, months ? t.month : null));
  }
  return out.toList()..sort((a, b) => (b.year * 12 + (b.month ?? 0)).compareTo(a.year * 12 + (a.month ?? 0)));
}

class Chronicle {
  Chronicle._(this.period);

  final ChroniclePeriod period;
  int games = 0;
  final tally = Tally();
  int playMs = 0;
  int days = 0;

  /// Partien je Monat (Jahr, 12 Werte) bzw. je Wochentag (Monat, 7 Werte).
  late final List<int> buckets = List.filled(period.month == null ? 12 : 7, 0);
  int streak = 0;
  int longestMoves = 0;
  int gems = 0;
  Opening? opening;
  int openingGames = 0;
  GameRecord? bestWin;

  bool get isEmpty => games == 0;

  /// „12 Std. 5 Min.“
  String get playTime {
    final min = playMs ~/ 60000;
    if (min < 60) return tx('$min Min.', '$min min');
    return tx('${min ~/ 60} Std. ${min % 60} Min.', '${min ~/ 60} h ${min % 60} min');
  }

  String? get bestWinText => bestWin == null ? null : opponentLabel(bestWin!.settings);

  /// Ehrentitel des Zeitraums, aus den Zahlen abgeleitet.
  String get honorTitle {
    if (tally.games >= 5 && tally.percent >= 70) return tx('Auf Eroberungskurs', 'On a conquest');
    if (gems >= 5) return tx('Auf Schatzsuche', 'Treasure hunting');
    if (streak >= 7) return tx('Nicht zu bremsen', 'Unstoppable');
    if (longestMoves >= 70) return tx('Langer Atem', 'Staying power');
    if (tally.games >= 5 && tally.draws * 3 >= tally.games) return tx('Diplomatisches Geschick', 'Diplomatic touch');
    if (games >= 20) return tx('Schach im Blut', 'Chess at heart');
    return tx('Auf dem Weg nach oben', 'On the way up');
  }

  factory Chronicle.of(List<GameRecord> history, ChroniclePeriod period, {AnalysisService? analysis}) {
    final c = Chronicle._(period);
    final games = [for (final r in history) if (r.isValid && period.contains(r.endedAt)) r];
    final life = LifetimeStats();
    final op = <Opening, int>{};
    for (final r in games) {
      c.games++;
      c.playMs += r.playTimeMs;
      final t = r.endedAt.toLocal();
      c.buckets[period.month == null ? t.month - 1 : t.weekday - 1]++;
      life.days.add(LifetimeStats.dayKey(r.endedAt));
      final n = fullMoves(r.moves.length);
      if (n > c.longestMoves) c.longestMoves = n;
      final score = r.playerScore;
      if (score == null) continue;
      c.tally.add(score);
      final o = openingOf(r);
      if (o != null) op.update(o, (n) => n + 1, ifAbsent: () => 1);
      if (score == 1 && (c.bestWin == null || _weight(r) > _weight(c.bestWin!))) c.bestWin = r;
    }
    c.days = life.days.length;
    c.streak = life.bestStreak;
    c.gems = collectGems(games, analysis: analysis).length;
    for (final e in op.entries) {
      if (e.value > c.openingGames) {
        c.opening = e.key;
        c.openingGames = e.value;
      }
    }
    return c;
  }

  /// Online-Siege zählen vor Computer-Siegen, dann die Stufe.
  static int _weight(GameRecord r) =>
      r.mode == GameMode.online ? 100 : (r.settings.computerLevel ?? 0);
}
