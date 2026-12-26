/// Erfolge (Abzeichen) und Tagesziele. Alles wird aus den vorhandenen Daten
/// berechnet, nichts kann gekauft werden (kein Pay-to-win).
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../academy/academy_service.dart';
import '../analysis/analysis_service.dart';
import '../career/career_service.dart';
import '../competition/competition_service.dart';
import '../library/library_service.dart';
import '../puzzles/puzzle_service.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';

enum BadgeGroup {
  games('Partien', 'Games'),
  puzzles('Rätsel', 'Puzzles'),
  learning('Lernen', 'Learning'),
  competition('Wettkampf', 'Competition'),
  online('Online', 'Online');

  const BadgeGroup(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

class Achievement {
  const Achievement(this.id, this.group, this.icon, this.title, this.description, this.current, this.target);

  final String id;
  final BadgeGroup group;
  final IconData icon;
  final String title;
  final String description;
  final int current;
  final int target;

  /// Besitzer-Konto hat alles.
  bool get earned => current >= target || AppData.instance.owner;
  double get progress => AppData.instance.owner ? 1.0 : (current / target).clamp(0.0, 1.0);
}

List<GameRecord> get _computerGames =>
    AppData.instance.history
        .where((r) => r.settings.mode == GameMode.computer && !r.settings.antichess)
        .toList();

int _bestLevelBeaten() {
  var best = 0;
  for (final r in _computerGames) {
    if (r.playerScore == 1 && (r.settings.computerLevel ?? 0) > best) best = r.settings.computerLevel!;
  }
  return best;
}

int _bestAccuracy() {
  var best = 0.0;
  for (final r in _computerGames) {
    final a = AnalysisService.instance.analysisOfRecord(r);
    if (a == null) continue;
    final s = a.summary(r.settings.humanColor);
    if (s.moves.length >= 10 && s.accuracy > best) best = s.accuracy;
  }
  return best.round();
}

int _analysedCount() =>
    _computerGames.where((r) => AnalysisService.instance.analysisOfRecord(r) != null).length;

/// Alle Abzeichen mit Fortschritt.
List<Achievement> computeBadges() {
  final games = AppData.instance.history;
  final wins = _computerGames.where((r) => r.playerScore == 1).length;
  final level = _bestLevelBeaten();
  final ps = PuzzleService.instance.stats;
  final daily = PuzzleService.instance.dailyStreak();
  final acad = AcademyService.instance;
  final career = CareerService.instance;
  final comp = CompetitionService.instance;
  final lib = LibraryService.instance;
  final online = games.where((r) => r.settings.mode == GameMode.online).toList();
  final onlineWins = online.where((r) => r.playerScore == 1).length;
  final w960 = _computerGames.where((r) => r.settings.chess960 && r.playerScore == 1).length;
  return [
    Achievement('first_game', BadgeGroup.games, Icons.flag_outlined, tx('Erster Zug', 'First move'),
        tx('Spiele deine erste Partie.', 'Play your first game.'), games.length, 1),
    Achievement('games_25', BadgeGroup.games, Icons.grid_on, tx('Stammgast', 'Regular'),
        tx('Spiele 25 Partien.', 'Play 25 games.'), games.length, 25),
    Achievement('first_win', BadgeGroup.games, Icons.emoji_events_outlined, tx('Erster Sieg', 'First win'),
        tx('Besiege den Computer.', 'Beat the computer.'), wins, 1),
    Achievement('wins_10', BadgeGroup.games, Icons.military_tech_outlined, tx('Siegesserie', 'Winner'),
        tx('Gewinne 10 Partien gegen den Computer.', 'Win 10 games against the computer.'), wins, 10),
    Achievement('level_5', BadgeGroup.games, Icons.trending_up, tx('Aufsteiger', 'Climber'),
        tx('Besiege Stufe 5.', 'Beat level 5.'), level, 5),
    Achievement('level_9', BadgeGroup.games, Icons.workspace_premium, tx('Maschinenbezwinger', 'Machine tamer'),
        tx('Besiege die stärkste Stufe 9.', 'Beat the strongest level 9.'), level, 9),
    Achievement('chess960', BadgeGroup.games, Icons.shuffle, tx('Zufallskünstler', 'Random artist'),
        tx('Gewinne eine Chess960-Partie.', 'Win a Chess960 game.'), w960, 1),
    Achievement('accuracy_90', BadgeGroup.games, Icons.gps_fixed, tx('Präzise', 'Precise'),
        tx('Spiele eine Partie mit mindestens 90 % Genauigkeit (ab 10 Zügen).',
            'Play a game with at least 90% accuracy (10+ moves).'), _bestAccuracy(), 90),
    Achievement('analysed_5', BadgeGroup.learning, Icons.analytics_outlined, tx('Selbstkritisch', 'Self-critic'),
        tx('Lass 5 Partien analysieren.', 'Have 5 games analysed.'), _analysedCount(), 5),
    Achievement('puzzles_10', BadgeGroup.puzzles, Icons.extension_outlined, tx('Rätselfreund', 'Puzzle friend'),
        tx('Löse 10 Rätsel.', 'Solve 10 puzzles.'), ps.solved, 10),
    Achievement('puzzles_100', BadgeGroup.puzzles, Icons.psychology_outlined, tx('Taktikfuchs', 'Tactics fox'),
        tx('Löse 100 Rätsel.', 'Solve 100 puzzles.'), ps.solved, 100),
    Achievement('daily_7', BadgeGroup.puzzles, Icons.calendar_today, tx('Jeden Tag dabei', 'Every day'),
        tx('Löse 7 Tagesrätsel in Folge.', 'Solve 7 daily puzzles in a row.'), daily, 7),
    Achievement('rush_15', BadgeGroup.puzzles, Icons.timer_outlined, tx('Blitzdenker', 'Quick thinker'),
        tx('Schaffe 15 Rätsel in der Zeit-Challenge.', 'Solve 15 in the time challenge.'), ps.rushBest, 15),
    Achievement('lessons_5', BadgeGroup.learning, Icons.school_outlined, tx('Fleißig', 'Diligent'),
        tx('Schließe 5 Lektionen ab.', 'Complete 5 lessons.'), acad.lessons.length, 5),
    Achievement('certificate', BadgeGroup.learning, Icons.verified_outlined, tx('Zertifiziert', 'Certified'),
        tx('Bestehe eine Kursprüfung.', 'Pass a course exam.'), acad.certificates.length, 1),
    Achievement('repertoire', BadgeGroup.learning, Icons.playlist_play, tx('Repertoire-Bauer', 'Repertoire builder'),
        tx('Lege 3 Zugfolgen im Repertoire an.', 'Add 3 lines to your repertoire.'), lib.repertoire.length, 3),
    Achievement('tournament_win', BadgeGroup.competition, Icons.emoji_events, tx('Turniersieger', 'Champion'),
        tx('Gewinne ein Turnier im Wettkampfzentrum.', 'Win a tournament in the competition centre.'),
        comp.results.where((r) => r.place == 1).length, 1),
    Achievement('arena_streak', BadgeGroup.competition, Icons.local_fire_department_outlined,
        tx('In Flammen', 'On fire'), tx('Gewinne 3 Arena-Partien in Folge.', 'Win 3 arena games in a row.'),
        comp.bestArenaStreak, 3),
    Achievement('career_win', BadgeGroup.competition, Icons.workspace_premium_outlined,
        tx('Karrierestart', 'Career kick-off'), tx('Gewinne ein Karriere-Turnier.', 'Win a career tournament.'),
        career.tournamentWins, 1),
    Achievement('career_title', BadgeGroup.competition, Icons.stars_outlined, tx('Titelträger', 'Title holder'),
        tx('Erreiche den Titel CR-Nationalmeister (virtuell).', 'Reach the CR National Master title (virtual).'),
        career.started ? career.peakRating : 0, 1600),
    Achievement('online_first', BadgeGroup.online, Icons.public, tx('Weltbürger', 'Citizen of the world'),
        tx('Beende eine Online-Partie.', 'Finish an online game.'), online.length, 1),
    Achievement('online_win', BadgeGroup.online, Icons.handshake_outlined, tx('Erster Online-Sieg', 'First online win'),
        tx('Gewinne eine Online-Partie gegen einen echten Gegner.', 'Win an online game against a real opponent.'),
        onlineWins, 1),
    Achievement('online_wins_10', BadgeGroup.online, Icons.public_outlined, tx('Weltklasse', 'World class'),
        tx('Gewinne 10 Online-Partien.', 'Win 10 online games.'), onlineWins, 10),
    Achievement('online_games_25', BadgeGroup.online, Icons.groups_outlined, tx('Stammspieler', 'Regular player'),
        tx('Spiele 25 Online-Partien.', 'Play 25 online games.'), online.length, 25),
    Achievement('daily_game', BadgeGroup.online, Icons.mail_outline, tx('Fernschachspieler', 'Correspondence player'),
        tx('Beende eine Fernpartie (Tage pro Zug).', 'Finish a daily game (days per move).'),
        online.where((r) => (r.settings.timeBase ?? 0) >= 86400).length, 1),
  ];
}

// ---------------------------------------------------------------- Tagesziele

class DailyGoal {
  const DailyGoal(this.id, this.title, this.current, this.target);
  final String id;
  final String title;
  final int current;
  final int target;
  bool get done => current >= target;
}

String _key(DateTime d) => PuzzleService.dateKey(d);

int _gamesOn(String day) =>
    AppData.instance.history.where((r) => _key(r.endedAt.toLocal()) == day).length;

int _puzzlesOn(String day) => PuzzleService.instance.stats.days[day] ?? 0;

int _lessonsOn(String day) => AcademyService.instance.lessonDates.values.where((d) => d == day).length;

/// Drei feste Tagesziele: 1 Partie, 3 Rätsel, 1 Lektion oder Tagesrätsel.
List<DailyGoal> dailyGoals([DateTime? now]) {
  final day = _key(now ?? DateTime.now());
  final dailyDone = PuzzleService.instance.stats.daily[day] != null ? 1 : 0;
  return [
    DailyGoal('game', tx('1 Partie spielen', 'Play 1 game'), _gamesOn(day), 1),
    DailyGoal('puzzles', tx('3 Rätsel lösen', 'Solve 3 puzzles'), _puzzlesOn(day), 3),
    DailyGoal('learn', tx('1 Lektion oder das Tagesrätsel', '1 lesson or the daily puzzle'),
        _lessonsOn(day) + dailyDone, 1),
  ];
}

bool _allDone(DateTime d) => dailyGoals(d).every((g) => g.done);

/// Tage in Folge mit allen Tageszielen (heute zählt mit, wenn schon erledigt).
int dailyGoalStreak([DateTime? now]) {
  final today = now ?? DateTime.now();
  var d = DateTime(today.year, today.month, today.day);
  // Kalendertage statt 24 Stunden (Zeitumstellung).
  if (!_allDone(d)) d = DateTime(d.year, d.month, d.day - 1);
  var n = 0;
  while (n < 3650 && _allDone(d)) {
    n++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return n;
}
