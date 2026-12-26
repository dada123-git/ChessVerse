/// Die 20 Royal Achievements (ab 0.65).
///
/// Alle kostenlos erreichbar, nichts ist käuflich. Einmal freigeschaltet,
/// bleibt ein Erfolg für immer (gespeichert in AppData, Key
/// chessverse.achievements.v1), auch wenn z. B. die Elo später sinkt.
///
/// Entscheidungen:
/// - „Partien“ und „Siege“ = gültige Partien gegen den Computer und online
///   (mindestens ein Zug je Seite). Partien zu zweit zählen getrennt.
/// - Spielzeit und Tage in Folge zählen alle gültigen Partien, auch zu zweit.
/// - „Bestätigte Online-Elo“ = Rekord einer Online-Kategorie (Bullet, Blitz
///   oder Rapid), der nur mit bestätigter (nicht vorläufiger) Wertung zählt.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../rating/rating_book.dart';
import '../storage/lifetime_stats.dart';

/// Seltenheit (für Farbe und Rahmen).
enum Rarity {
  common('Gewöhnlich', 'Common', Color(0xFFB08D57)),
  rare('Selten', 'Rare', Color(0xFFC0C7D1)),
  epic('Episch', 'Epic', Color(0xFFD4B477)),
  legendary('Legendär', 'Legendary', Color(0xFF4FB38A)),
  mythic('Mythisch', 'Mythic', Color(0xFFB08AE0));

  const Rarity(this._de, this._en, this.color);
  final String _de;
  final String _en;
  final Color color;
  String get label => tx(_de, _en);
}

/// Was gemessen wird.
enum AchievementMetric { games, wins, onlineWinStreak, hours, dayStreak, onlineElo }

class RoyalAchievement {
  const RoyalAchievement(
    this.id,
    this._name,
    this.icon,
    this.metric,
    this.target,
    this.rarity,
    this._de,
    this._en,
  );

  final String id;

  /// Eigenname (auf Deutsch bewusst Englisch, wie im Auftrag).
  final String _name;
  String get name => tx(_name, _name);
  final IconData icon;
  final AchievementMetric metric;
  final int target;
  final Rarity rarity;
  final String _de;
  final String _en;

  String get description => tx(_de, _en);

  /// Aktueller Wert der Messgröße.
  int current(LifetimeStats l, RatingBook r) => switch (metric) {
    AchievementMetric.games => l.games,
    AchievementMetric.wins => l.wins,
    AchievementMetric.onlineWinStreak => l.bestOnlineWinStreak,
    AchievementMetric.hours => l.playMs ~/ 3600000,
    AchievementMetric.dayStreak => l.bestStreak,
    AchievementMetric.onlineElo => confirmedOnlinePeak(r),
  };

  double progress(LifetimeStats l, RatingBook r) =>
      (current(l, r) / target).clamp(0.0, 1.0);

  bool reached(LifetimeStats l, RatingBook r) => current(l, r) >= target;
}

/// Höchster bestätigter Online-Rekord (0 = noch keiner).
int confirmedOnlinePeak(RatingBook r) {
  var best = 0;
  for (final c in RatingCategory.online) {
    final p = r[c].peak ?? 0;
    if (p > best) best = p;
  }
  return best;
}

const kRoyalAchievements = <RoyalAchievement>[
  RoyalAchievement('first_move', 'First Move', Icons.flag_outlined, AchievementMetric.games, 1, Rarity.common,
      'Spiele deine erste Partie.', 'Play your first game.'),
  RoyalAchievement('rising_player', 'Rising Player', Icons.trending_up, AchievementMetric.games, 25, Rarity.common,
      'Spiele 25 Partien.', 'Play 25 games.'),
  RoyalAchievement('chess_veteran', 'Chess Veteran', Icons.shield_outlined, AchievementMetric.games, 100, Rarity.rare,
      'Spiele 100 Partien.', 'Play 100 games.'),
  RoyalAchievement('royal_warrior', 'Royal Warrior', Icons.security, AchievementMetric.games, 500, Rarity.epic,
      'Spiele 500 Partien.', 'Play 500 games.'),
  RoyalAchievement('eternal_player', 'Eternal Player', Icons.all_inclusive, AchievementMetric.games, 1000, Rarity.legendary,
      'Spiele 1000 Partien.', 'Play 1000 games.'),
  RoyalAchievement('first_victory', 'First Victory', Icons.emoji_events_outlined, AchievementMetric.wins, 1, Rarity.common,
      'Gewinne deine erste Partie.', 'Win your first game.'),
  RoyalAchievement('victory_hunter', 'Victory Hunter', Icons.gps_fixed, AchievementMetric.wins, 25, Rarity.rare,
      'Gewinne 25 Partien.', 'Win 25 games.'),
  RoyalAchievement('champion', 'Champion', Icons.emoji_events, AchievementMetric.wins, 100, Rarity.epic,
      'Gewinne 100 Partien.', 'Win 100 games.'),
  RoyalAchievement('conqueror', 'Conqueror', Icons.castle_outlined, AchievementMetric.wins, 500, Rarity.legendary,
      'Gewinne 500 Partien.', 'Win 500 games.'),
  RoyalAchievement('unstoppable', 'Unstoppable', Icons.local_fire_department, AchievementMetric.onlineWinStreak, 10,
      Rarity.legendary, 'Gewinne 10 gewertete Online-Partien in Folge.', 'Win 10 rated online games in a row.'),
  RoyalAchievement('dedicated_mind', 'Dedicated Mind', Icons.hourglass_bottom, AchievementMetric.hours, 5, Rarity.common,
      'Spiele insgesamt 5 Stunden.', 'Play for 5 hours in total.'),
  RoyalAchievement('chess_enthusiast', 'Chess Enthusiast', Icons.hourglass_top, AchievementMetric.hours, 25, Rarity.rare,
      'Spiele insgesamt 25 Stunden.', 'Play for 25 hours in total.'),
  RoyalAchievement('true_passion', 'True Passion', Icons.favorite_outline, AchievementMetric.hours, 100, Rarity.epic,
      'Spiele insgesamt 100 Stunden.', 'Play for 100 hours in total.'),
  RoyalAchievement('royal_loyalty', 'Royal Loyalty', Icons.event_available, AchievementMetric.dayStreak, 7, Rarity.common,
      'Spiele 7 Tage in Folge (mindestens eine gültige Partie pro Tag).',
      'Play 7 days in a row (at least one valid game per day).'),
  RoyalAchievement('loyal_knight', 'Loyal Knight', Icons.calendar_month_outlined, AchievementMetric.dayStreak, 30,
      Rarity.rare, 'Spiele 30 Tage in Folge.', 'Play 30 days in a row.'),
  RoyalAchievement('eternal_loyalty', 'Eternal Loyalty', Icons.workspace_premium_outlined, AchievementMetric.dayStreak,
      100, Rarity.legendary, 'Spiele 100 Tage in Folge.', 'Play 100 days in a row.'),
  RoyalAchievement('golden_mind', 'Golden Mind', Icons.psychology_outlined, AchievementMetric.onlineElo, 1400, Rarity.rare,
      'Erreiche 1400 bestätigte Online-Elo.', 'Reach 1400 confirmed online Elo.'),
  RoyalAchievement('diamond_mind', 'Diamond Mind', Icons.diamond_outlined, AchievementMetric.onlineElo, 2000, Rarity.epic,
      'Erreiche 2000 bestätigte Online-Elo.', 'Reach 2000 confirmed online Elo.'),
  RoyalAchievement('imperial_mind', 'Imperial Mind', Icons.account_balance_outlined, AchievementMetric.onlineElo, 2400,
      Rarity.legendary, 'Erreiche 2400 bestätigte Online-Elo.', 'Reach 2400 confirmed online Elo.'),
  RoyalAchievement('living_legend', 'Living Legend', Icons.auto_awesome, AchievementMetric.onlineElo, 2600, Rarity.mythic,
      'Erreiche 2600 bestätigte Online-Elo.', 'Reach 2600 confirmed online Elo.'),
];

RoyalAchievement? achievementById(String id) {
  for (final a in kRoyalAchievements) {
    if (a.id == id) return a;
  }
  return null;
}

/// Neu erreichte Erfolge (noch nicht in [unlocked]).
List<RoyalAchievement> newlyReached(
  Map<String, DateTime> unlocked,
  LifetimeStats l,
  RatingBook r,
) => [
  for (final a in kRoyalAchievements)
    if (!unlocked.containsKey(a.id) && a.reached(l, r)) a,
];
