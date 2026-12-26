/// Royal Banner: Daten, Freischaltungen und Speicherformat.
///
/// Ein Banner besteht aus einer Kollektion (Hintergrund), einem Rang-Rahmen,
/// einem Schachmotiv, einem Wappen, einer Edition und bis zu drei Erfolgen.
///
/// Entscheidungen (0.67):
/// - Kollektionen werden über Spielen, Serien und Erfolge freigeschaltet, die
///   meisten ohne hohe Elo. Nur „Legend“ braucht den Legend-Rang oder alle
///   20 Erfolge.
/// - Rahmen = Rang-Belohnung (höchster je bestätigter Rang, bleibt nach
///   Abstieg). Bronze ist immer frei.
/// - Edition nach Anzahl Erfolge: 0 Standard, 5 Rare, 10 Epic,
///   15 Legendary, 20 Mythic. Niedrigere Editionen darf man weiter wählen.
/// - Gespeichert lokal (Key chessverse.banner.v1) als JSON, damit es später
///   1:1 in die Cloud kann. Keine Animationen, keine Profilbilder.
library;

import '../../core/l10n/strings.dart';
import '../achievements/royal_achievements.dart';
import '../rating/rating_book.dart';
import '../rating/royal_rank.dart';
import '../storage/lifetime_stats.dart';

/// Alles, was für Freischaltungen zählt (aus AppData).
class BannerProgress {
  const BannerProgress({
    required this.achievements,
    required this.games,
    required this.wins,
    required this.bestStreak,
    required this.reachedRank,
  });

  factory BannerProgress.from({
    required Map<String, DateTime> unlocked,
    required LifetimeStats lifetime,
    required RatingBook ratings,
  }) => BannerProgress(
    achievements: unlocked.length,
    games: lifetime.games + lifetime.localGames,
    wins: lifetime.wins,
    bestStreak: lifetime.bestStreak,
    reachedRank: highestReachedRank(ratings),
  );

  final int achievements;
  final int games;
  final int wins;
  final int bestStreak;
  final RoyalRank? reachedRank;

  bool hasRank(RoyalRank r) => reachedRank != null && reachedRank!.index >= r.index;

  /// Höchste verfügbare Edition.
  Rarity get edition => editionFor(achievements);
}

/// Edition nach Anzahl freigeschalteter Erfolge.
Rarity editionFor(int achievements) {
  if (achievements >= 20) return Rarity.mythic;
  if (achievements >= 15) return Rarity.legendary;
  if (achievements >= 10) return Rarity.epic;
  if (achievements >= 5) return Rarity.rare;
  return Rarity.common;
}

/// Ab so vielen Erfolgen gibt es die Edition.
int editionThreshold(Rarity r) => switch (r) {
  Rarity.common => 0,
  Rarity.rare => 5,
  Rarity.epic => 10,
  Rarity.legendary => 15,
  Rarity.mythic => 20,
};

String editionName(Rarity r) => switch (r) {
  Rarity.common => tx('Standard Edition', 'Standard Edition'),
  Rarity.rare => tx('Rare Edition', 'Rare Edition'),
  Rarity.epic => tx('Epic Edition', 'Epic Edition'),
  Rarity.legendary => tx('Legendary Edition', 'Legendary Edition'),
  Rarity.mythic => tx('Mythic Edition', 'Mythic Edition'),
};

/// Kurzer Name der Edition für die Auswahl.
String editionShortName(Rarity r) => r == Rarity.common
    ? tx('Standard', 'Standard')
    : isEnglish
        ? r.label
        : editionName(r).replaceAll(' Edition', '');

/// Die zehn Banner-Kollektionen.
enum BannerStyle {
  royalLuxury('Royal Luxury'),
  classic('Classic Chess'),
  vintageClub('Vintage Chess Club'),
  artDeco('Art Déco'),
  esport('Modern E-Sport'),
  obsidian('Obsidian'),
  emerald('Emerald'),
  crystal('Crystal'),
  imperial('Imperial'),
  legend('Legend');

  const BannerStyle(this._title);
  final String _title;
  String get title => tx(_title, _title);

  bool unlocked(BannerProgress p) => switch (this) {
    royalLuxury || classic => true,
    vintageClub => p.games >= 10,
    artDeco => p.achievements >= 3,
    esport => p.wins >= 5,
    obsidian => p.bestStreak >= 7,
    emerald => p.achievements >= 8 || p.hasRank(RoyalRank.emerald),
    crystal => p.achievements >= 12 || p.hasRank(RoyalRank.diamond),
    imperial => p.achievements >= 16 || p.hasRank(RoyalRank.imperial),
    legend => p.achievements >= 20 || p.hasRank(RoyalRank.legend),
  };

  /// Bedingung als Text.
  String get condition => switch (this) {
    royalLuxury || classic => tx('Immer frei', 'Always free'),
    vintageClub => tx('10 Partien spielen', 'Play 10 games'),
    artDeco => tx('3 Erfolge', '3 achievements'),
    esport => tx('5 Siege', '5 wins'),
    obsidian => tx('7 Tage in Folge spielen', 'Play 7 days in a row'),
    emerald => tx('8 Erfolge oder Rang Royal Emerald', '8 achievements or Royal Emerald rank'),
    crystal => tx('12 Erfolge oder Rang Royal Diamond', '12 achievements or Royal Diamond rank'),
    imperial => tx('16 Erfolge oder Rang Royal Imperial', '16 achievements or Royal Imperial rank'),
    legend => tx('Alle 20 Erfolge oder Rang ChessRegent Legend', 'All 20 achievements or ChessRegent Legend rank'),
  };
}

/// Großes Schachmotiv im Hintergrund.
enum BannerMotif {
  none('Ohne', 'None', null),
  king('König', 'King', 'K'),
  queen('Dame', 'Queen', 'Q'),
  rook('Turm', 'Rook', 'R'),
  bishop('Läufer', 'Bishop', 'B'),
  knight('Springer', 'Knight', 'N'),
  pawn('Bauer', 'Pawn', 'P');

  const BannerMotif(this._de, this._en, this.piece);
  final String _de;
  final String _en;

  /// Figur (K, Q, R, B, N, P) oder null.
  final String? piece;

  String get label => tx(_de, _en);

  bool unlocked(BannerProgress p) => switch (this) {
    none || knight || pawn || king => true,
    rook => p.games >= 5,
    bishop => p.wins >= 3,
    queen => p.achievements >= 5,
  };

  String get condition => switch (this) {
    none || knight || pawn || king => tx('Immer frei', 'Always free'),
    rook => tx('5 Partien', '5 games'),
    bishop => tx('3 Siege', '3 wins'),
    queen => tx('5 Erfolge', '5 achievements'),
  };
}

/// Wappen oben rechts.
enum BannerCrest {
  none('Ohne', 'None'),
  tower('Turm-Wappen', 'Tower crest'),
  knight('Ritter-Wappen', 'Knight crest'),
  lion('Löwen-Wappen', 'Lion crest'),
  crown('Kronen-Wappen', 'Crown crest');

  const BannerCrest(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);

  bool unlocked(BannerProgress p) => switch (this) {
    none || tower => true,
    knight => p.achievements >= 2,
    lion => p.bestStreak >= 3 || p.achievements >= 6,
    crown => p.achievements >= 10 || p.hasRank(RoyalRank.gold),
  };

  String get condition => switch (this) {
    none || tower => tx('Immer frei', 'Always free'),
    knight => tx('2 Erfolge', '2 achievements'),
    lion => tx('3 Tage in Folge oder 6 Erfolge', '3-day streak or 6 achievements'),
    crown => tx('10 Erfolge oder Rang Royal Gold', '10 achievements or Royal Gold rank'),
  };
}

/// Ist der Rang-Rahmen frei? Bronze immer.
bool frameUnlocked(RoyalRank frame, BannerProgress p) =>
    frame == RoyalRank.copper || p.hasRank(frame);

/// Gespeicherte Banner-Auswahl.
class BannerConfig {
  const BannerConfig({
    this.style = BannerStyle.royalLuxury,
    this.frame,
    this.motif = BannerMotif.knight,
    this.crest = BannerCrest.tower,
    this.edition,
    this.achievements = const [],
  });

  final BannerStyle style;

  /// null = automatisch höchster erreichter Rahmen.
  final RoyalRank? frame;
  final BannerMotif motif;
  final BannerCrest crest;

  /// null = automatisch höchste Edition.
  final Rarity? edition;

  /// Bis zu drei Erfolgs-IDs.
  final List<String> achievements;

  static const maxAchievements = 3;

  BannerConfig copyWith({
    BannerStyle? style,
    RoyalRank? Function()? frame,
    BannerMotif? motif,
    BannerCrest? crest,
    Rarity? Function()? edition,
    List<String>? achievements,
  }) => BannerConfig(
    style: style ?? this.style,
    frame: frame != null ? frame() : this.frame,
    motif: motif ?? this.motif,
    crest: crest ?? this.crest,
    edition: edition != null ? edition() : this.edition,
    achievements: achievements ?? this.achievements,
  );

  /// Was tatsächlich gezeigt wird: Gesperrtes fällt auf Freies zurück.
  ResolvedBanner resolve(BannerProgress p, Set<String> unlockedIds) {
    final auto = p.reachedRank ?? RoyalRank.copper;
    final f = frame;
    final e = edition;
    return ResolvedBanner(
      style: style.unlocked(p) ? style : BannerStyle.royalLuxury,
      frame: f != null && frameUnlocked(f, p) ? f : auto,
      motif: motif.unlocked(p) ? motif : BannerMotif.knight,
      crest: crest.unlocked(p) ? crest : BannerCrest.tower,
      edition: e != null && e.index <= p.edition.index ? e : p.edition,
      achievements: [
        for (final id in achievements)
          if (unlockedIds.contains(id) && achievementById(id) != null) achievementById(id)!,
      ].take(maxAchievements).toList(),
    );
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'style': style.name,
    'frame': frame?.name,
    'motif': motif.name,
    'crest': crest.name,
    'edition': edition?.name,
    'achievements': achievements,
  };

  factory BannerConfig.fromJson(Map<String, Object?> j) {
    T? byName<T extends Enum>(List<T> values, Object? n) {
      for (final v in values) {
        if (v.name == n) return v;
      }
      return null;
    }

    final a = j['achievements'];
    return BannerConfig(
      style: byName(BannerStyle.values, j['style']) ?? BannerStyle.royalLuxury,
      frame: byName(RoyalRank.values, j['frame']),
      motif: byName(BannerMotif.values, j['motif']) ?? BannerMotif.knight,
      crest: byName(BannerCrest.values, j['crest']) ?? BannerCrest.tower,
      edition: byName(Rarity.values, j['edition']),
      achievements: a is List
          ? [for (final x in a) if (x is String) x].take(maxAchievements).toList()
          : const [],
    );
  }
}

/// Fertig aufgelöstes Banner (nur Freigeschaltetes).
class ResolvedBanner {
  const ResolvedBanner({
    required this.style,
    required this.frame,
    required this.motif,
    required this.crest,
    required this.edition,
    required this.achievements,
  });

  final BannerStyle style;
  final RoyalRank frame;
  final BannerMotif motif;
  final BannerCrest crest;
  final Rarity edition;
  final List<RoyalAchievement> achievements;
}
