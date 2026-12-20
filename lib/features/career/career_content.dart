/// Inhalte des Karrieremodus: Computerspieler, Turniere, Titel, Sponsoren.
///
/// Alle Personen, Firmen und Turniere sind frei erfunden. Titel sind
/// virtuelle ChessRegent-Titel (Kürzel „CR“), keine offiziellen FIDE-Titel.
library;

import '../../core/l10n/strings.dart';
import '../tournament/tournament_core.dart';

enum Personality {
  attacker('Angreifer', 'Attacker', 'Will immer den König jagen.', 'Always hunts the king.'),
  defender('Verteidiger', 'Defender', 'Steht fest wie ein Turm.', 'Stands firm like a rook.'),
  tactician('Taktiker', 'Tactician', 'Sieht jede Gabel.', 'Sees every fork.'),
  strategist('Stratege', 'Strategist', 'Plant zehn Züge voraus.', 'Plans ten moves ahead.'),
  trickster('Trickser', 'Trickster', 'Stellt gern Fallen.', 'Loves setting traps.'),
  veteran('Routinier', 'Veteran', 'Hat schon alles gesehen.', 'Has seen it all.');

  const Personality(this._de, this._en, this._quoteDe, this._quoteEn);
  final String _de;
  final String _en;
  final String _quoteDe;
  final String _quoteEn;
  String get label => tx(_de, _en);
  String get quote => tx(_quoteDe, _quoteEn);
}

class NpcPlayer {
  const NpcPlayer(this.id, this.name, this.country, this.rating, this.personality);
  final String id;
  final String name;
  final String country;
  final int rating;
  final Personality personality;
}

/// 40 erfundene Spielerinnen und Spieler von 650 bis 2650.
const npcPlayers = <NpcPlayer>[
  NpcPlayer('n01', 'Paul Brenner', 'DE', 650, Personality.attacker),
  NpcPlayer('n02', 'Mia Kowalczyk', 'PL', 700, Personality.trickster),
  NpcPlayer('n03', 'Jonas Albrecht', 'DE', 760, Personality.defender),
  NpcPlayer('n04', 'Emma Lindqvist', 'SE', 820, Personality.tactician),
  NpcPlayer('n05', 'Luca Ferraro', 'IT', 880, Personality.attacker),
  NpcPlayer('n06', 'Sophie Wagner', 'AT', 940, Personality.strategist),
  NpcPlayer('n07', 'Noah Petit', 'FR', 1000, Personality.trickster),
  NpcPlayer('n08', 'Hanna Vogel', 'DE', 1060, Personality.veteran),
  NpcPlayer('n09', 'Mateo Ruiz', 'ES', 1120, Personality.attacker),
  NpcPlayer('n10', 'Clara Novak', 'CZ', 1180, Personality.defender),
  NpcPlayer('n11', 'Finn Hartmann', 'DE', 1240, Personality.tactician),
  NpcPlayer('n12', 'Yara Haddad', 'LB', 1300, Personality.strategist),
  NpcPlayer('n13', 'Oskar Nyberg', 'NO', 1360, Personality.veteran),
  NpcPlayer('n14', 'Lea Schuster', 'CH', 1420, Personality.trickster),
  NpcPlayer('n15', 'Daniel Moreau', 'FR', 1480, Personality.attacker),
  NpcPlayer('n16', 'Ida Jensen', 'DK', 1540, Personality.defender),
  NpcPlayer('n17', 'Kenji Mori', 'JP', 1600, Personality.strategist),
  NpcPlayer('n18', 'Amara Okafor', 'NG', 1660, Personality.tactician),
  NpcPlayer('n19', 'Tobias Reiter', 'AT', 1720, Personality.veteran),
  NpcPlayer('n20', 'Elif Demir', 'TR', 1780, Personality.attacker),
  NpcPlayer('n21', 'Rafael Costa', 'BR', 1840, Personality.trickster),
  NpcPlayer('n22', 'Nina Petrova', 'BG', 1900, Personality.strategist),
  NpcPlayer('n23', 'Arjun Mehta', 'IN', 1960, Personality.tactician),
  NpcPlayer('n24', 'Greta Holm', 'SE', 2020, Personality.defender),
  NpcPlayer('n25', 'Marek Zielinski', 'PL', 2080, Personality.attacker),
  NpcPlayer('n26', 'Lucía Vargas', 'AR', 2140, Personality.strategist),
  NpcPlayer('n27', 'Henrik Falk', 'DE', 2200, Personality.veteran),
  NpcPlayer('n28', 'Mei Lin Chen', 'CN', 2250, Personality.tactician),
  NpcPlayer('n29', 'Samuel Adeyemi', 'GH', 2300, Personality.attacker),
  NpcPlayer('n30', 'Ingrid Solberg', 'NO', 2350, Personality.defender),
  NpcPlayer('n31', 'Diego Navarro', 'MX', 2400, Personality.trickster),
  NpcPlayer('n32', 'Anya Volkova', 'UA', 2440, Personality.strategist),
  NpcPlayer('n33', 'Felix Baumann', 'DE', 2480, Personality.tactician),
  NpcPlayer('n34', 'Priya Raman', 'IN', 2510, Personality.attacker),
  NpcPlayer('n35', 'Jan de Vries', 'NL', 2540, Personality.veteran),
  NpcPlayer('n36', 'Sakura Ito', 'JP', 2570, Personality.strategist),
  NpcPlayer('n37', 'Leon Wolff', 'DE', 2590, Personality.defender),
  NpcPlayer('n38', 'Valentina Rossi', 'IT', 2610, Personality.trickster),
  NpcPlayer('n39', 'Erik Lund', 'DK', 2630, Personality.tactician),
  NpcPlayer('n40', 'Zara Malik', 'PK', 2650, Personality.attacker),
];

NpcPlayer? npcById(String id) => npcPlayers.where((n) => n.id == id).firstOrNull;

enum EventTier {
  club('Verein', 'Club', 0, 400, 3),
  city('Stadt', 'City', 850, 900, 6),
  regional('Region', 'Regional', 1150, 2000, 10),
  national('National', 'National', 1450, 4000, 18),
  international('International', 'International', 1800, 9000, 30),
  elite('Weltelite', 'World elite', 2150, 20000, 50);

  const EventTier(this._de, this._en, this.minRating, this.prizeFund, this.fame);
  final String _de;
  final String _en;

  /// Nötige Karriere-Wertung zur Anmeldung.
  final int minRating;

  /// Preisgeld (virtuelle Taler) für das ganze Feld.
  final int prizeFund;
  final int fame;
  String get label => tx(_de, _en);
}

class CareerEvent {
  const CareerEvent(this.id, this._nameDe, this._nameEn, this.tier, this.format,
      this.rounds, this.fieldSize, this.ratingOffset, {this.entryFee = 0});

  final String id;
  final String _nameDe;
  final String _nameEn;
  final EventTier tier;
  final TournamentFormat format;
  final int rounds;

  /// Teilnehmer inklusive dir.
  final int fieldSize;

  /// Feldstärke relativ zur Mindestwertung der Stufe.
  final int ratingOffset;
  final int entryFee;

  String get name => tx(_nameDe, _nameEn);

  /// Preis für Platz 1, 2, 3 (Rest leer).
  List<int> get prizes => [
        (tier.prizeFund * 0.5).round(),
        (tier.prizeFund * 0.3).round(),
        (tier.prizeFund * 0.2).round(),
      ];
}

/// Turniere einer Saison (10 Wochen). Jedes Turnier einmal pro Saison,
/// eine Woche je Turnier. Gegner und Feld wechseln jede Saison.
const careerCalendar = <CareerEvent>[
  CareerEvent('club_open', 'Vereinsturnier Grünfeld', 'Grünfeld Club Open', EventTier.club,
      TournamentFormat.swiss, 3, 8, 0),
  CareerEvent('club_league', 'Kreisliga-Runde', 'District League', EventTier.club,
      TournamentFormat.roundRobin, 3, 4, 100),
  CareerEvent('club_blitz', 'Vereins-Arena', 'Club Arena', EventTier.club,
      TournamentFormat.arena, 4, 8, 150),
  CareerEvent('city_champ', 'Stadtmeisterschaft', 'City Championship', EventTier.city,
      TournamentFormat.swiss, 4, 10, 0, entryFee: 50),
  CareerEvent('rapid_arena', 'Schnellschach-Arena', 'Rapid Arena', EventTier.city,
      TournamentFormat.arena, 5, 10, 100, entryFee: 30),
  CareerEvent('regional_open', 'Regionale Open', 'Regional Open', EventTier.regional,
      TournamentFormat.swiss, 5, 12, 0, entryFee: 100),
  CareerEvent('national_champ', 'Nationale Meisterschaft', 'National Championship',
      EventTier.national, TournamentFormat.swiss, 5, 12, 50, entryFee: 200),
  CareerEvent('intl_open', 'Internationales Open', 'International Open',
      EventTier.international, TournamentFormat.swiss, 5, 14, 0, entryFee: 400),
  CareerEvent('masters', 'Masters-Rundenturnier', 'Masters Round Robin',
      EventTier.international, TournamentFormat.roundRobin, 5, 6, 200, entryFee: 600),
  CareerEvent('world_final', 'ChessRegent-Weltfinale', 'ChessRegent World Final', EventTier.elite,
      TournamentFormat.roundRobin, 5, 6, 250, entryFee: 1000),
];

CareerEvent? eventById(String id) => careerCalendar.where((e) => e.id == id).firstOrNull;

class CareerTitle {
  const CareerTitle(this.short, this._de, this._en, this.minPeak);
  final String short;
  final String _de;
  final String _en;
  final int minPeak;
  String get label => tx(_de, _en);
}

/// Virtuelle Titel. Bewusst „CR-…“, damit sie nicht mit FIDE-Titeln
/// (GM, IM, FM) verwechselt werden.
const careerTitles = <CareerTitle>[
  CareerTitle('', 'Amateur', 'Amateur', 0),
  CareerTitle('CR-V', 'CR-Vereinsspieler', 'CR Club Player', 1000),
  CareerTitle('CR-R', 'CR-Regionalmeister', 'CR Regional Master', 1300),
  CareerTitle('CR-N', 'CR-Nationalmeister', 'CR National Master', 1600),
  CareerTitle('CR-IM', 'CR-Internationaler Meister', 'CR International Master', 1950),
  CareerTitle('CR-GM', 'CR-Großmeister', 'CR Grandmaster', 2300),
];

/// Wird zusätzlich vergeben, wenn du das Weltfinale gewinnst.
String get worldChampionTitle => tx('CR-Weltmeister', 'CR World Champion');

class Sponsor {
  const Sponsor(this.id, this.name, this.minFame, this.perEvent, this.winBonus,
      this._pitchDe, this._pitchEn);
  final String id;
  final String name;
  final int minFame;

  /// Taler je gespieltem Turnier.
  final int perEvent;

  /// Extra bei Turniersieg.
  final int winBonus;
  final String _pitchDe;
  final String _pitchEn;
  String get pitch => tx(_pitchDe, _pitchEn);
}

/// Erfundene Sponsoren (virtuell, keine echten Firmen, kein echtes Geld).
const sponsors = <Sponsor>[
  Sponsor('cafe', 'Café Rochade', 5, 40, 100,
      'Der Lieblingsort deines Vereins spendiert Kaffee und ein kleines Startgeld.',
      'Your club\'s favourite café pays coffee and a small starting fee.'),
  Sponsor('sport', 'Springer Sportswear', 20, 120, 300,
      'Trainingsanzug mit Springer-Logo. Wer gewinnt, bekommt einen Bonus.',
      'A tracksuit with a knight logo. Winners get a bonus.'),
  Sponsor('tea', 'Damenflügel Tee', 45, 250, 600,
      'Ruhige Nerven für lange Partien.', 'Calm nerves for long games.'),
  Sponsor('logistics', 'Läufer Logistik', 80, 500, 1200,
      'Schnell auf der Diagonale, schnell beim Turnier.', 'Fast on the diagonal, fast to every event.'),
  Sponsor('bank', 'Turmbank (virtuell)', 140, 1000, 2500,
      'Solide wie ein Turm auf der offenen Linie.', 'Solid as a rook on an open file.'),
];

Sponsor? sponsorById(String id) => sponsors.where((s) => s.id == id).firstOrNull;

/// Entscheidungen für eine turnierfreie Woche.
enum WeekAction {
  training('Training', 'Training', 'Form +15, Energie −10', 'Form +15, energy −10'),
  rest('Erholung', 'Rest', 'Energie +35', 'Energy +35'),
  media('Interview geben', 'Give an interview', 'Ruhm +6, Energie −5',
      'Fame +6, energy −5'),
  coach('Trainerstunde (150 Taler)', 'Coaching session (150 coins)',
      'Form +30, Energie −5', 'Form +30, energy −5'),
  simul('Simultanvorstellung', 'Simultaneous exhibition',
      'Taler +100, Ruhm +3, Energie −20', 'Coins +100, fame +3, energy −20');

  const WeekAction(this._de, this._en, this._effectDe, this._effectEn);
  final String _de;
  final String _en;
  final String _effectDe;
  final String _effectEn;
  String get label => tx(_de, _en);
  String get effect => tx(_effectDe, _effectEn);
}
