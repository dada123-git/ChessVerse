/// Inhalte der Schachbibliothek: Eröffnungen, Begriffe, klassische Partien.
///
/// Alle Texte sind eigene Formulierungen. Die Partien stammen aus dem
/// 18. bis frühen 20. Jahrhundert (gemeinfrei, Züge sind ohnehin Fakten).
/// Jede Zugfolge wird in `test/library_test.dart` auf Gültigkeit geprüft.
library;

import '../../core/l10n/strings.dart';

enum OpeningFamily {
  open('Offene Spiele (1.e4 e5)', 'Open games (1.e4 e5)'),
  semiOpen('Halboffene Spiele (1.e4, andere Antwort)', 'Semi-open games (1.e4, other replies)'),
  closed('Geschlossene Spiele (1.d4 d5)', 'Closed games (1.d4 d5)'),
  indian('Indische Verteidigungen (1.d4 Sf6)', 'Indian defences (1.d4 Nf6)'),
  flank('Flankeneröffnungen', 'Flank openings');

  const OpeningFamily(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

class Opening {
  const Opening(this.id, this.eco, this._nameDe, this._nameEn, this.moves,
      this.family, this._ideaDe, this._ideaEn, {this.beginner = false});

  final String id;

  /// ECO-Code (Einteilung der Eröffnungen, A00 bis E99).
  final String eco;
  final String _nameDe;
  final String _nameEn;

  /// Zugfolge in Standard-Notation (englische Buchstaben, wie in PGN).
  final String moves;
  final OpeningFamily family;
  final String _ideaDe;
  final String _ideaEn;

  /// Gut für Anfänger geeignet.
  final bool beginner;

  String get name => tx(_nameDe, _nameEn);
  String get idea => tx(_ideaDe, _ideaEn);
  String get favoriteId => 'opening:$id';
}

const openings = <Opening>[
  // Offene Spiele
  Opening('italian', 'C50', 'Italienische Partie', 'Italian Game',
      '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5', OpeningFamily.open,
      'Schnelle Entwicklung, der Läufer zielt auf f7. Ideal zum Lernen: Rochade, Zentrum mit c3 und d4.',
      'Quick development, the bishop aims at f7. Ideal for learning: castle, then build the centre with c3 and d4.',
      beginner: true),
  Opening('two_knights', 'C55', 'Zweispringerspiel im Nachzuge', 'Two Knights Defence',
      '1. e4 e5 2. Nf3 Nc6 3. Bc4 Nf6', OpeningFamily.open,
      'Schwarz greift sofort e4 an. Nach 4.Sg5 wird es scharf, Schwarz opfert oft einen Bauern für Aktivität.',
      'Black attacks e4 at once. After 4.Ng5 it gets sharp, Black often gives a pawn for activity.'),
  Opening('evans', 'C51', 'Evans-Gambit', 'Evans Gambit',
      '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. b4', OpeningFamily.open,
      'Weiß opfert einen Bauern, um mit c3 und d4 Tempo zu gewinnen. Beliebt im 19. Jahrhundert.',
      'White gives a pawn to gain time with c3 and d4. Popular in the 19th century.'),
  Opening('ruy_lopez', 'C60', 'Spanische Partie', 'Ruy Lopez (Spanish Game)',
      '1. e4 e5 2. Nf3 Nc6 3. Bb5 a6', OpeningFamily.open,
      'Der Läufer greift den Verteidiger von e5 an. Eine der tiefsten Eröffnungen mit langem Druck.',
      'The bishop attacks the defender of e5. One of the deepest openings, with long-lasting pressure.'),
  Opening('scotch', 'C44', 'Schottische Partie', 'Scotch Game',
      '1. e4 e5 2. Nf3 Nc6 3. d4 exd4 4. Nxd4', OpeningFamily.open,
      'Weiß öffnet sofort das Zentrum. Klare Stellungen, freies Figurenspiel.',
      'White opens the centre right away. Clear positions and free piece play.',
      beginner: true),
  Opening('petrov', 'C42', 'Russische Verteidigung', 'Petrov Defence',
      '1. e4 e5 2. Nf3 Nf6', OpeningFamily.open,
      'Schwarz greift zurück statt zu decken. Solide und symmetrisch.',
      'Black counter-attacks instead of defending. Solid and symmetrical.'),
  Opening('philidor', 'C41', 'Philidor-Verteidigung', 'Philidor Defence',
      '1. e4 e5 2. Nf3 d6', OpeningFamily.open,
      'Schwarz deckt e5 mit einem Bauern. Etwas passiv, aber fest.',
      'Black protects e5 with a pawn. A little passive, but sturdy.'),
  Opening('kings_gambit', 'C30', 'Königsgambit', "King's Gambit",
      '1. e4 e5 2. f4', OpeningFamily.open,
      'Weiß opfert den f-Bauern für schnelles Spiel auf der f-Linie. Romantisch und riskant.',
      'White gives the f-pawn for fast play on the f-file. Romantic and risky.'),
  Opening('vienna', 'C25', 'Wiener Partie', 'Vienna Game',
      '1. e4 e5 2. Nc3', OpeningFamily.open,
      'Erst den Springer, dann oft f4. Flexibel und überraschend.',
      'Knight first, then often f4. Flexible and surprising.'),
  // Halboffen
  Opening('sicilian', 'B20', 'Sizilianische Verteidigung', 'Sicilian Defence',
      '1. e4 c5', OpeningFamily.semiOpen,
      'Schwarz kämpft von der Seite um d4. Unausgeglichen, beide Seiten haben Chancen.',
      'Black fights for d4 from the side. Unbalanced, with chances for both sides.'),
  Opening('najdorf', 'B90', 'Sizilianisch: Najdorf-Variante', 'Sicilian: Najdorf Variation',
      '1. e4 c5 2. Nf3 d6 3. d4 cxd4 4. Nxd4 Nf6 5. Nc3 a6', OpeningFamily.semiOpen,
      'Der kleine Zug a6 bereitet e5 oder b5 vor. Sehr beliebt bei Spitzenspielern.',
      'The small move a6 prepares e5 or b5. Very popular among top players.'),
  Opening('dragon', 'B70', 'Sizilianisch: Drachen-Variante', 'Sicilian: Dragon Variation',
      '1. e4 c5 2. Nf3 d6 3. d4 cxd4 4. Nxd4 Nf6 5. Nc3 g6', OpeningFamily.semiOpen,
      'Der Läufer auf g7 schaut über die lange Diagonale. Oft Angriffe auf beiden Flügeln.',
      'The bishop on g7 looks down the long diagonal. Often attacks on both wings.'),
  Opening('french', 'C00', 'Französische Verteidigung', 'French Defence',
      '1. e4 e6 2. d4 d5', OpeningFamily.semiOpen,
      'Schwarz greift e4 mit d5 an. Fest, aber der Läufer c8 ist oft eingesperrt.',
      'Black challenges e4 with d5. Solid, but the c8 bishop is often shut in.'),
  Opening('french_advance', 'C02', 'Französisch: Vorstoß-Variante', 'French: Advance Variation',
      '1. e4 e6 2. d4 d5 3. e5', OpeningFamily.semiOpen,
      'Weiß gewinnt Raum. Schwarz greift die Bauernkette mit c5 an ihrer Basis an.',
      'White gains space. Black attacks the pawn chain at its base with c5.'),
  Opening('caro_kann', 'B10', 'Caro-Kann-Verteidigung', 'Caro-Kann Defence',
      '1. e4 c6 2. d4 d5', OpeningFamily.semiOpen,
      'Wie Französisch, aber der Läufer c8 bleibt frei. Sehr solide.',
      'Like the French, but the c8 bishop stays free. Very solid.',
      beginner: true),
  Opening('caro_advance', 'B12', 'Caro-Kann: Vorstoß-Variante', 'Caro-Kann: Advance Variation',
      '1. e4 c6 2. d4 d5 3. e5 Bf5', OpeningFamily.semiOpen,
      'Weiß nimmt Raum, Schwarz entwickelt den Läufer vor die Bauernkette.',
      'White takes space, Black develops the bishop outside the pawn chain.'),
  Opening('scandinavian', 'B01', 'Skandinavische Verteidigung', 'Scandinavian Defence',
      '1. e4 d5 2. exd5 Qxd5', OpeningFamily.semiOpen,
      'Schwarz tauscht sofort im Zentrum. Einfache Pläne, die Dame muss aber oft ausweichen.',
      'Black trades in the centre at once. Simple plans, though the queen often has to move again.'),
  Opening('pirc', 'B07', 'Pirc-Verteidigung', 'Pirc Defence',
      '1. e4 d6 2. d4 Nf6 3. Nc3 g6', OpeningFamily.semiOpen,
      'Schwarz lässt Weiß das Zentrum und greift es später an.',
      'Black allows White the centre and attacks it later.'),
  Opening('alekhine', 'B02', 'Aljechin-Verteidigung', 'Alekhine Defence',
      '1. e4 Nf6', OpeningFamily.semiOpen,
      'Der Springer lockt die weißen Bauern nach vorn, um sie später anzugreifen.',
      'The knight lures the white pawns forward, to attack them later.'),
  // Geschlossen
  Opening('queens_gambit', 'D06', 'Damengambit', "Queen's Gambit",
      '1. d4 d5 2. c4', OpeningFamily.closed,
      'Weiß bietet einen Bauern an, um das Zentrum zu gewinnen. Kein echtes Opfer, der Bauer kommt meist zurück.',
      'White offers a pawn to win the centre. Not a real sacrifice, the pawn usually comes back.',
      beginner: true),
  Opening('qgd', 'D30', 'Abgelehntes Damengambit', "Queen's Gambit Declined",
      '1. d4 d5 2. c4 e6', OpeningFamily.closed,
      'Schwarz hält d5 mit e6. Klassisch und sehr solide.',
      'Black holds d5 with e6. Classical and very solid.'),
  Opening('qga', 'D20', 'Angenommenes Damengambit', "Queen's Gambit Accepted",
      '1. d4 d5 2. c4 dxc4', OpeningFamily.closed,
      'Schwarz nimmt den Bauern und gibt dafür das Zentrum vorübergehend auf.',
      'Black takes the pawn and gives up the centre for a while.'),
  Opening('slav', 'D10', 'Slawische Verteidigung', 'Slav Defence',
      '1. d4 d5 2. c4 c6', OpeningFamily.closed,
      'Schwarz deckt d5 mit c6 und hält den Läufer c8 beweglich.',
      'Black defends d5 with c6 and keeps the c8 bishop mobile.'),
  Opening('london', 'D02', 'London-System', 'London System',
      '1. d4 d5 2. Nf3 Nf6 3. Bf4', OpeningFamily.closed,
      'Immer der gleiche Aufbau: Lf4, e3, c3, Ld3. Wenig Theorie, gut für Einsteiger.',
      'Always the same setup: Bf4, e3, c3, Bd3. Little theory, good for beginners.',
      beginner: true),
  // Indisch
  Opening('kings_indian', 'E60', 'Königsindische Verteidigung', "King's Indian Defence",
      '1. d4 Nf6 2. c4 g6 3. Nc3 Bg7 4. e4 d6', OpeningFamily.indian,
      'Schwarz überlässt Weiß das Zentrum und greift später am Königsflügel an.',
      'Black gives White the centre and attacks later on the kingside.'),
  Opening('nimzo', 'E20', 'Nimzoindische Verteidigung', 'Nimzo-Indian Defence',
      '1. d4 Nf6 2. c4 e6 3. Nc3 Bb4', OpeningFamily.indian,
      'Der Läufer fesselt den Springer c3 und kontrolliert e4.',
      'The bishop pins the c3 knight and controls e4.'),
  Opening('grunfeld', 'D80', 'Grünfeld-Indische Verteidigung', 'Grünfeld Defence',
      '1. d4 Nf6 2. c4 g6 3. Nc3 d5', OpeningFamily.indian,
      'Schwarz greift das weiße Zentrum sofort mit d5 an.',
      'Black attacks the white centre at once with d5.'),
  Opening('benko', 'A57', 'Wolga-Gambit (Benkö-Gambit)', 'Benko Gambit',
      '1. d4 Nf6 2. c4 c5 3. d5 b5', OpeningFamily.indian,
      'Schwarz opfert einen Bauern für offene Linien am Damenflügel.',
      'Black gives a pawn for open files on the queenside.'),
  Opening('dutch', 'A80', 'Holländische Verteidigung', 'Dutch Defence',
      '1. d4 f5', OpeningFamily.indian,
      'Schwarz kontrolliert e4 mit dem f-Bauern. Kämpferisch, aber der König steht luftiger.',
      'Black controls e4 with the f-pawn. Combative, but the king is more exposed.'),
  // Flanke
  Opening('english', 'A10', 'Englische Eröffnung', 'English Opening',
      '1. c4', OpeningFamily.flank,
      'Weiß kontrolliert d5 von der Seite. Flexibel, oft geht es in andere Eröffnungen über.',
      'White controls d5 from the side. Flexible, often transposes to other openings.'),
  Opening('reti', 'A09', 'Réti-Eröffnung', 'Réti Opening',
      '1. Nf3 d5 2. c4', OpeningFamily.flank,
      'Weiß greift das Zentrum aus der Ferne an, statt es mit Bauern zu besetzen.',
      'White attacks the centre from a distance instead of occupying it with pawns.'),
];

enum TermCategory {
  rules('Regeln', 'Rules'),
  tactics('Taktik', 'Tactics'),
  strategy('Strategie', 'Strategy'),
  endgame('Endspiel', 'Endgame'),
  general('Allgemein', 'General');

  const TermCategory(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

class GlossaryTerm {
  const GlossaryTerm(this.id, this.category, this._termDe, this._termEn,
      this._textDe, this._textEn);

  final String id;
  final TermCategory category;
  final String _termDe;
  final String _termEn;
  final String _textDe;
  final String _textEn;

  String get term => tx(_termDe, _termEn);
  String get text => tx(_textDe, _textEn);
}

const glossary = <GlossaryTerm>[
  // Regeln
  GlossaryTerm('castling', TermCategory.rules, 'Rochade', 'Castling',
      'Doppelzug von König und Turm. Der König zieht zwei Felder zum Turm, der Turm springt über ihn. Nur erlaubt, wenn beide noch nicht gezogen haben, nichts dazwischen steht und der König nicht im Schach steht oder über ein angegriffenes Feld zieht.',
      'A double move of king and rook. The king moves two squares towards the rook, the rook jumps over it. Only allowed if neither has moved, nothing stands between them, and the king is not in check or crossing an attacked square.'),
  GlossaryTerm('en_passant', TermCategory.rules, 'En passant', 'En passant',
      'Schlagen im Vorbeigehen: Zieht ein Bauer zwei Felder und landet neben einem gegnerischen Bauern, darf dieser ihn sofort so schlagen, als wäre er nur ein Feld gezogen.',
      'Capturing in passing: if a pawn moves two squares and lands next to an enemy pawn, that pawn may capture it right away as if it had moved only one square.'),
  GlossaryTerm('promotion', TermCategory.rules, 'Umwandlung', 'Promotion',
      'Erreicht ein Bauer die letzte Reihe, wird er zu Dame, Turm, Läufer oder Springer. Meist wählt man die Dame.',
      'When a pawn reaches the last rank it becomes a queen, rook, bishop or knight. Usually you choose the queen.'),
  GlossaryTerm('check', TermCategory.rules, 'Schach', 'Check',
      'Der König wird angegriffen. Man muss das Schach sofort aufheben: ziehen, dazwischenstellen oder den Angreifer schlagen.',
      'The king is attacked. You must deal with it at once: move, block or capture the attacker.'),
  GlossaryTerm('mate', TermCategory.rules, 'Schachmatt', 'Checkmate',
      'Der König steht im Schach und kann sich nicht retten. Die Partie ist vorbei.',
      'The king is in check and cannot escape. The game is over.'),
  GlossaryTerm('stalemate', TermCategory.rules, 'Patt', 'Stalemate',
      'Wer am Zug ist, hat keinen erlaubten Zug, steht aber nicht im Schach. Das ist Remis.',
      'The side to move has no legal move but is not in check. The game is a draw.'),
  GlossaryTerm('draw', TermCategory.rules, 'Remis', 'Draw',
      'Unentschieden. Zum Beispiel durch Patt, dreifache Stellungswiederholung, 50-Züge-Regel, zu wenig Material oder Einigung.',
      'A tie. For example by stalemate, threefold repetition, the 50-move rule, insufficient material or agreement.'),
  GlossaryTerm('perpetual', TermCategory.rules, 'Dauerschach', 'Perpetual check',
      'Eine Seite gibt immer wieder Schach, die andere kann nicht entkommen. Endet meist durch Stellungswiederholung remis.',
      'One side keeps giving check and the other cannot escape. Usually ends in a draw by repetition.'),
  GlossaryTerm('fifty', TermCategory.rules, '50-Züge-Regel', 'Fifty-move rule',
      'Gab es 50 Züge lang (je Seite) keinen Bauernzug und kein Schlagen, ist die Partie remis.',
      'If 50 moves (by each side) pass without a pawn move or capture, the game is a draw.'),
  GlossaryTerm('chess960', TermCategory.rules, 'Chess960', 'Chess960',
      'Variante mit zufälliger Aufstellung der Figuren auf der Grundreihe (960 Möglichkeiten). Eröffnungswissen hilft wenig, Verständnis zählt.',
      'A variant with a random setup of the back-rank pieces (960 possibilities). Opening knowledge helps little, understanding counts.'),
  // Taktik
  GlossaryTerm('fork', TermCategory.tactics, 'Gabel', 'Fork',
      'Eine Figur greift zwei oder mehr gegnerische Figuren gleichzeitig an. Besonders gefährlich: die Springergabel.',
      'One piece attacks two or more enemy pieces at once. Especially dangerous: the knight fork.'),
  GlossaryTerm('pin', TermCategory.tactics, 'Fesselung', 'Pin',
      'Eine Figur kann nicht (oder nur mit Verlust) ziehen, weil dahinter eine wertvollere Figur oder der König steht.',
      'A piece cannot move (or only at a loss) because a more valuable piece or the king stands behind it.'),
  GlossaryTerm('skewer', TermCategory.tactics, 'Spieß', 'Skewer',
      'Wie eine Fesselung, nur umgekehrt: Die wertvollere Figur steht vorn, muss weg, und die dahinter geht verloren.',
      'Like a pin in reverse: the more valuable piece stands in front, has to move, and the one behind is lost.'),
  GlossaryTerm('discovered', TermCategory.tactics, 'Abzugsangriff', 'Discovered attack',
      'Eine Figur zieht weg und gibt dadurch die Linie einer anderen eigenen Figur frei. Ist das ein Schach, heißt es Abzugsschach.',
      'A piece moves away and opens the line of another of your pieces. If that gives check, it is a discovered check.'),
  GlossaryTerm('double_check', TermCategory.tactics, 'Doppelschach', 'Double check',
      'Zwei Figuren geben gleichzeitig Schach. Der König muss ziehen, Dazwischenstellen oder Schlagen hilft nicht.',
      'Two pieces give check at once. The king must move, blocking or capturing does not help.'),
  GlossaryTerm('zwischenzug', TermCategory.tactics, 'Zwischenzug', 'Zwischenzug (in-between move)',
      'Statt sofort zurückzuschlagen, macht man erst einen starken anderen Zug, oft ein Schach oder eine Drohung.',
      'Instead of recapturing at once, you first play another strong move, often a check or a threat.'),
  GlossaryTerm('deflection', TermCategory.tactics, 'Ablenkung', 'Deflection',
      'Eine verteidigende Figur wird weggelockt, damit sie ihre Aufgabe nicht mehr erfüllen kann.',
      'A defending piece is lured away so it can no longer do its job.'),
  GlossaryTerm('decoy', TermCategory.tactics, 'Hinlenkung', 'Decoy',
      'Eine gegnerische Figur wird auf ein bestimmtes Feld gezwungen, oft durch ein Opfer, um dort eine Taktik auszuführen.',
      'An enemy piece is forced onto a certain square, often by a sacrifice, to set up a tactic there.'),
  GlossaryTerm('overload', TermCategory.tactics, 'Überlastung', 'Overloading',
      'Eine Figur muss zwei Dinge gleichzeitig verteidigen und schafft nicht beides.',
      'A piece has to defend two things at once and cannot manage both.'),
  GlossaryTerm('back_rank', TermCategory.tactics, 'Grundreihenmatt', 'Back-rank mate',
      'Matt durch Turm oder Dame auf der Grundreihe, weil die eigenen Bauern dem König die Flucht versperren. Gegenmittel: ein Luftloch (z. B. h3).',
      'Mate by a rook or queen on the back rank because your own pawns block the king. Remedy: make an escape square (e.g. h3).'),
  GlossaryTerm('smothered', TermCategory.tactics, 'Ersticktes Matt', 'Smothered mate',
      'Ein Springer setzt matt, weil der König von eigenen Figuren eingeschlossen ist.',
      'A knight gives mate because the king is boxed in by its own pieces.'),
  GlossaryTerm('sacrifice', TermCategory.tactics, 'Opfer', 'Sacrifice',
      'Absichtlich Material hergeben, um etwas Wertvolleres zu bekommen: Angriff, Matt oder mehr Material später.',
      'Giving up material on purpose to get something more valuable: an attack, mate, or more material later.'),
  GlossaryTerm('hanging', TermCategory.tactics, 'Hängende Figur', 'Hanging piece',
      'Eine Figur, die angegriffen und nicht gedeckt ist. Häufigster Grund für Materialverlust bei Anfängern.',
      'A piece that is attacked and not defended. The most common reason beginners lose material.'),
  // Strategie
  GlossaryTerm('centre', TermCategory.strategy, 'Zentrum', 'Centre',
      'Die Felder d4, d5, e4, e5. Wer sie kontrolliert, hat mehr Platz und beweglichere Figuren.',
      'The squares d4, d5, e4, e5. Whoever controls them has more space and more mobile pieces.'),
  GlossaryTerm('development', TermCategory.strategy, 'Entwicklung', 'Development',
      'Figuren von der Grundreihe ins Spiel bringen. Faustregel: Springer und Läufer zuerst, dann rochieren, die Dame nicht zu früh.',
      'Bringing pieces from the back rank into play. Rule of thumb: knights and bishops first, then castle, not the queen too early.'),
  GlossaryTerm('tempo', TermCategory.strategy, 'Tempo', 'Tempo',
      'Ein Zug als Zeiteinheit. Wer mit Drohungen entwickelt, „gewinnt Tempo“.',
      'One move as a unit of time. Developing with threats "gains a tempo".'),
  GlossaryTerm('initiative', TermCategory.strategy, 'Initiative', 'Initiative',
      'Wer die Initiative hat, stellt Drohungen auf, und der Gegner muss reagieren.',
      'Whoever has the initiative makes threats, and the opponent has to react.'),
  GlossaryTerm('gambit', TermCategory.strategy, 'Gambit', 'Gambit',
      'Eröffnung, in der man einen Bauern (selten mehr) für schnelle Entwicklung oder Angriff opfert.',
      'An opening in which you give a pawn (rarely more) for quick development or an attack.'),
  GlossaryTerm('fianchetto', TermCategory.strategy, 'Fianchetto', 'Fianchetto',
      'Der Läufer wird nach b2/g2 (oder b7/g7) gestellt und wirkt über die lange Diagonale.',
      'The bishop is placed on b2/g2 (or b7/g7) and works along the long diagonal.'),
  GlossaryTerm('open_file', TermCategory.strategy, 'Offene Linie', 'Open file',
      'Eine Linie ohne Bauern. Ideal für Türme.',
      'A file without pawns. Ideal for rooks.'),
  GlossaryTerm('outpost', TermCategory.strategy, 'Vorposten', 'Outpost',
      'Ein gedecktes Feld in der gegnerischen Hälfte, das kein gegnerischer Bauer mehr angreifen kann. Perfekt für Springer.',
      'A protected square in the enemy half that no enemy pawn can attack any more. Perfect for knights.'),
  GlossaryTerm('bishop_pair', TermCategory.strategy, 'Läuferpaar', 'Bishop pair',
      'Beide Läufer zu haben ist in offenen Stellungen ein kleiner, aber echter Vorteil.',
      'Having both bishops is a small but real advantage in open positions.'),
  GlossaryTerm('exchange', TermCategory.strategy, 'Qualität', 'The exchange',
      'Der Unterschied zwischen Turm und Leichtfigur. „Qualität gewinnen“ heißt: Turm gegen Läufer oder Springer tauschen.',
      'The difference between a rook and a minor piece. "Winning the exchange" means getting a rook for a bishop or knight.'),
  GlossaryTerm('isolani', TermCategory.strategy, 'Isolani', 'Isolated pawn',
      'Ein Bauer ohne eigene Bauern auf den Nachbarlinien. Er kann nur von Figuren gedeckt werden.',
      'A pawn with no friendly pawns on the neighbouring files. Only pieces can defend it.'),
  GlossaryTerm('doubled', TermCategory.strategy, 'Doppelbauer', 'Doubled pawns',
      'Zwei eigene Bauern auf derselben Linie. Meist eine Schwäche.',
      'Two of your pawns on the same file. Usually a weakness.'),
  GlossaryTerm('backward', TermCategory.strategy, 'Rückständiger Bauer', 'Backward pawn',
      'Ein Bauer, der hinter seinen Nachbarn zurückgeblieben ist und nicht sicher vorrücken kann.',
      'A pawn that has fallen behind its neighbours and cannot advance safely.'),
  GlossaryTerm('pawn_chain', TermCategory.strategy, 'Bauernkette', 'Pawn chain',
      'Schräg verbundene Bauern, die sich decken. Angreifen sollte man die Basis der Kette.',
      'Pawns linked diagonally, defending each other. Attack the base of the chain.'),
  // Endspiel
  GlossaryTerm('passed', TermCategory.endgame, 'Freibauer', 'Passed pawn',
      'Ein Bauer, den kein gegnerischer Bauer mehr aufhalten kann. Im Endspiel oft entscheidend.',
      'A pawn that no enemy pawn can stop any more. Often decisive in the endgame.'),
  GlossaryTerm('opposition', TermCategory.endgame, 'Opposition', 'Opposition',
      'Die Könige stehen sich mit einem Feld Abstand gegenüber. Wer nicht am Zug ist, „hat die Opposition“ und gewinnt oft das Bauernendspiel.',
      'The kings face each other with one square between them. The side not to move "has the opposition" and often wins the pawn ending.'),
  GlossaryTerm('zugzwang', TermCategory.endgame, 'Zugzwang', 'Zugzwang',
      'Jeder mögliche Zug verschlechtert die eigene Stellung, man müsste am liebsten passen. Häufig im Endspiel.',
      'Every possible move makes your position worse, you would rather pass. Common in the endgame.'),
  GlossaryTerm('square_rule', TermCategory.endgame, 'Quadratregel', 'Rule of the square',
      'Schnelltest: Passt der gegnerische König in das Quadrat vom Freibauern bis zur Umwandlungsreihe, holt er ihn ein.',
      'Quick test: if the enemy king can step into the square from the passed pawn to the promotion rank, it catches the pawn.'),
  GlossaryTerm('ladder', TermCategory.endgame, 'Treppenmatt', 'Ladder mate',
      'Zwei Türme (oder Dame und Turm) setzen abwechselnd Schach und sperren Reihe für Reihe ab, bis der König am Rand matt ist.',
      'Two rooks (or queen and rook) take turns giving check and cutting off rank after rank until the king is mated on the edge.'),
  GlossaryTerm('key_squares', TermCategory.endgame, 'Schlüsselfelder', 'Key squares',
      'Felder vor einem Bauern: Erreicht der eigene König eines davon, gewinnt der Bauer im Endspiel König und Bauer gegen König.',
      'Squares in front of a pawn: if your king reaches one of them, the pawn wins in a king and pawn versus king ending.'),
  GlossaryTerm('tarrasch_rule', TermCategory.endgame, 'Turm hinter den Freibauern', 'Rook behind the passed pawn',
      'Faustregel von Siegbert Tarrasch: Türme gehören hinter Freibauern – hinter die eigenen, um sie zu schieben, und hinter die gegnerischen, um sie zu bremsen.',
      'Rule of thumb by Siegbert Tarrasch: rooks belong behind passed pawns – behind your own to push them and behind the opponent\'s to stop them.'),
  GlossaryTerm('blunder', TermCategory.general, 'Patzer', 'Blunder',
      'Ein schwerer Fehler, der viel Material oder die Partie kostet, zum Beispiel eine Figur einstellen.',
      'A serious mistake that costs a lot of material or the game, for example leaving a piece hanging.'),
  GlossaryTerm('king_activity', TermCategory.endgame, 'Aktiver König', 'Active king',
      'Im Endspiel ist der König eine starke Figur und gehört in die Mitte.',
      'In the endgame the king is a strong piece and belongs in the centre.'),
  // Allgemein
  GlossaryTerm('opening', TermCategory.general, 'Eröffnung', 'Opening',
      'Die ersten etwa 10 bis 15 Züge: Figuren entwickeln, Zentrum, König in Sicherheit.',
      'Roughly the first 10 to 15 moves: develop pieces, fight for the centre, make the king safe.'),
  GlossaryTerm('middlegame', TermCategory.general, 'Mittelspiel', 'Middlegame',
      'Die Phase nach der Eröffnung mit vielen Figuren: Pläne, Angriffe, Taktik.',
      'The phase after the opening with many pieces: plans, attacks, tactics.'),
  GlossaryTerm('endgame', TermCategory.general, 'Endspiel', 'Endgame',
      'Wenige Figuren sind übrig. Könige werden aktiv, Freibauern wichtig.',
      'Few pieces are left. Kings become active, passed pawns matter.'),
  GlossaryTerm('elo', TermCategory.general, 'Elo-Zahl', 'Elo rating',
      'Zahl für die Spielstärke. Gewinnt man gegen Stärkere, steigt sie stark. Die ChessRegent-Wertung ist eine eigene App-Wertung, keine offizielle Elo.',
      'A number for playing strength. Beating stronger players raises it a lot. The ChessRegent rating is the app\'s own rating, not an official Elo.'),
  GlossaryTerm('notation', TermCategory.general, 'Notation', 'Notation',
      'Aufschreiben der Züge: Figur, Zielfeld. Deutsch K, D, T, L, S (König, Dame, Turm, Läufer, Springer), Englisch K, Q, R, B, N. „x“ heißt schlagen, „+“ Schach, „#“ Matt.',
      'Writing down moves: piece, target square. English K, Q, R, B, N. "x" means capture, "+" check, "#" mate.'),
  GlossaryTerm('pgn', TermCategory.general, 'PGN', 'PGN',
      'Textformat für ganze Partien (Kopfzeilen und Züge). Damit lassen sich Partien kopieren und in anderen Programmen öffnen.',
      'A text format for whole games (headers and moves). It lets you copy games and open them in other programs.'),
  GlossaryTerm('fen', TermCategory.general, 'FEN', 'FEN',
      'Eine Textzeile, die eine einzelne Stellung beschreibt.',
      'A single line of text that describes one position.'),
  GlossaryTerm('time_control', TermCategory.general, 'Bedenkzeit', 'Time control',
      'Wie viel Zeit jede Seite hat. Bullet unter 3 Min., Blitz 3–9 Min., Schnellschach 10–59 Min., klassisch ab 60 Min.',
      'How much time each side has. Bullet under 3 min, blitz 3–9 min, rapid 10–59 min, classical 60 min and more.'),
  GlossaryTerm('theory', TermCategory.general, 'Theorie', 'Theory',
      'Das gesammelte Wissen über gute Züge in bekannten Stellungen, vor allem in Eröffnungen.',
      'The collected knowledge of good moves in known positions, mainly openings.'),
  GlossaryTerm('repertoire', TermCategory.general, 'Repertoire', 'Repertoire',
      'Die Eröffnungen, die du selbst spielst, als Weiß und als Schwarz. In der Bibliothek kannst du dein eigenes anlegen.',
      'The openings you play yourself, as White and as Black. You can build your own in the library.'),
];

class ClassicGame {
  const ClassicGame(this.id, this.white, this.black, this.event, this.year,
      this.result, this._titleDe, this._titleEn, this._storyDe, this._storyEn,
      this.moves);

  final String id;
  final String white;
  final String black;
  final String event;
  final int year;
  final String result;
  final String _titleDe;
  final String _titleEn;
  final String _storyDe;
  final String _storyEn;
  final String moves;

  String get title => tx(_titleDe, _titleEn);
  String get story => tx(_storyDe, _storyEn);
  String get favoriteId => 'classic:$id';

  /// Ort und Gegner für die Anzeige (die Partie selbst speichert deutsch).
  String get eventLabel => switch (event) {
        'Paris (Oper)' => tx('Paris (Oper)', 'Paris (Opera)'),
        'Wien' => tx('Wien', 'Vienna'),
        _ => event,
      };
  String get blackLabel => id == 'opera'
      ? tx('Herzog Karl & Graf Isouard', 'Duke Karl & Count Isouard')
      : black;

  String get pgn => '[Event "$event"]\n[Date "$year.??.??"]\n'
      '[White "$white"]\n[Black "$black"]\n[Result "$result"]\n\n$moves $result';
}

const classicGames = <ClassicGame>[
  ClassicGame('legal', 'Kermur de Legall', 'Saint Brie', 'Paris', 1750, '1-0',
      'Das Seekadettenmatt', "Légal's Mate",
      'Weiß lässt die Dame schlagen und setzt mit drei Leichtfiguren matt. Der Name „Seekadettenmatt“ ist bis heute bekannt. Lehre: Erst die Folgen prüfen, bevor man die Dame nimmt.',
      'White lets the queen be taken and mates with three minor pieces. Lesson: check the consequences before grabbing the queen.',
      '1. e4 e5 2. Nf3 d6 3. Bc4 Bg4 4. Nc3 g6 5. Nxe5 Bxd1 6. Bxf7+ Ke7 7. Nd5#'),
  ClassicGame('immortal', 'Adolf Anderssen', 'Lionel Kieseritzky', 'London', 1851, '1-0',
      'Die Unsterbliche Partie', 'The Immortal Game',
      'Anderssen opfert beide Türme, einen Läufer und zuletzt die Dame und setzt mit den kleinen Figuren matt. Das Musterbeispiel des romantischen Schachs.',
      'Anderssen gives up both rooks, a bishop and finally the queen, and mates with the minor pieces. The model of romantic chess.',
      '1. e4 e5 2. f4 exf4 3. Bc4 Qh4+ 4. Kf1 b5 5. Bxb5 Nf6 6. Nf3 Qh6 7. d3 Nh5 '
          '8. Nh4 Qg5 9. Nf5 c6 10. g4 Nf6 11. Rg1 cxb5 12. h4 Qg6 13. h5 Qg5 14. Qf3 Ng8 '
          '15. Bxf4 Qf6 16. Nc3 Bc5 17. Nd5 Qxb2 18. Bd6 Bxg1 19. e5 Qxa1+ 20. Ke2 Na6 '
          '21. Nxg7+ Kd8 22. Qf6+ Nxf6 23. Be7#'),
  ClassicGame('evergreen', 'Adolf Anderssen', 'Jean Dufresne', 'Berlin', 1852, '1-0',
      'Die Immergrüne Partie', 'The Evergreen Game',
      'Aus dem Evans-Gambit entsteht ein Angriff mit einem Damenopfer und einem Matt durch zwei Läufer. Steinitz nannte sie „den immergrünen Lorbeer“.',
      'An Evans Gambit leads to an attack with a queen sacrifice and a mate by two bishops. Steinitz called it "the evergreen in Anderssen\'s laurel wreath".',
      '1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. b4 Bxb4 5. c3 Ba5 6. d4 exd4 7. O-O d3 '
          '8. Qb3 Qf6 9. e5 Qg6 10. Re1 Nge7 11. Ba3 b5 12. Qxb5 Rb8 13. Qa4 Bb6 '
          '14. Nbd2 Bb7 15. Ne4 Qf5 16. Bxd3 Qh5 17. Nf6+ gxf6 18. exf6 Rg8 19. Rad1 Qxf3 '
          '20. Rxe7+ Nxe7 21. Qxd7+ Kxd7 22. Bf5+ Ke8 23. Bd7+ Kf8 24. Bxe7#'),
  ClassicGame('opera', 'Paul Morphy', 'Herzog Karl & Graf Isouard', 'Paris (Oper)', 1858, '1-0',
      'Die Opernpartie', 'The Opera Game',
      'Morphy spielte in einer Opernloge gegen zwei Adlige. Schnelle Entwicklung, offene Linien und ein Damenopfer: die perfekte Lehrpartie für Anfänger.',
      'Morphy played two noblemen in an opera box. Rapid development, open lines and a queen sacrifice: the perfect teaching game for beginners.',
      '1. e4 e5 2. Nf3 d6 3. d4 Bg4 4. dxe5 Bxf3 5. Qxf3 dxe5 6. Bc4 Nf6 7. Qb3 Qe7 '
          '8. Nc3 c6 9. Bg5 b5 10. Nxb5 cxb5 11. Bxb5+ Nbd7 12. O-O-O Rd8 13. Rxd7 Rxd7 '
          '14. Rd1 Qe6 15. Bxd7+ Nxd7 16. Qb8+ Nxb8 17. Rd8#'),
  ClassicGame('reti_tartakower', 'Richard Réti', 'Savielly Tartakower', 'Wien', 1910, '1-0',
      'Réti gegen Tartakower', 'Réti vs Tartakower',
      'Nur 11 Züge: Ein Damenopfer auf d8 und ein Doppelschach beenden die Partie. Lehre: Der König in der Mitte ist gefährdet.',
      'Only 11 moves: a queen sacrifice on d8 and a double check end the game. Lesson: a king in the centre is in danger.',
      '1. e4 c6 2. d4 d5 3. Nc3 dxe4 4. Nxe4 Nf6 5. Qd3 e5 6. dxe5 Qa5+ 7. Bd2 Qxe5 '
          '8. O-O-O Nxe4 9. Qd8+ Kxd8 10. Bg5+ Kc7 11. Bd8#'),
  ClassicGame('lasker_thomas', 'Edward Lasker', 'George Alan Thomas', 'London', 1912, '1-0',
      'Die Königsjagd', 'The King Hunt',
      'Nach einem Damenopfer auf h7 wird der schwarze König über das ganze Brett bis nach g1 gejagt und dort matt gesetzt.',
      'After a queen sacrifice on h7 the black king is chased across the whole board to g1 and mated there.',
      '1. d4 e6 2. Nf3 f5 3. Nc3 Nf6 4. Bg5 Be7 5. Bxf6 Bxf6 6. e4 fxe4 7. Nxe4 b6 '
          '8. Ne5 O-O 9. Bd3 Bb7 10. Qh5 Qe7 11. Qxh7+ Kxh7 12. Nxf6+ Kh6 13. Neg4+ Kg5 '
          '14. h4+ Kf4 15. g3+ Kf3 16. Be2+ Kg2 17. Rh2+ Kg1 18. Kd2#'),
  ClassicGame('gold_coins', 'Stefan Levitsky', 'Frank Marshall', 'Breslau', 1912, '0-1',
      'Der Goldmünzen-Zug', 'The Gold Coins Game',
      'Marshall stellt seine Dame auf g3 – dreifach angreifbar, aber jedes Schlagen verliert. Die Zuschauer sollen begeistert Goldmünzen aufs Brett geworfen haben. Weiß gab sofort auf.',
      'Marshall puts his queen on g3 where it can be taken three ways, yet every capture loses. Legend says the spectators showered the board with gold coins. White resigned at once.',
      '1. d4 e6 2. e4 d5 3. Nc3 c5 4. Nf3 Nc6 5. exd5 exd5 6. Be2 Nf6 7. O-O Be7 '
          '8. Bg5 O-O 9. dxc5 Be6 10. Nd4 Bxc5 11. Nxe6 fxe6 12. Bg4 Qd6 13. Bh3 Rae8 '
          '14. Qd2 Bb4 15. Bxf6 Rxf6 16. Rad1 Qc5 17. Qe2 Bxc3 18. bxc3 Qxc3 19. Rxd5 Nd4 '
          '20. Qh5 Ref8 21. Re5 Rh6 22. Qg5 Rxh3 23. Rc5 Qg3'),
  ClassicGame('century', 'Donald Byrne', 'Robert James Fischer', 'New York', 1956, '0-1',
      'Die Partie des Jahrhunderts', 'The Game of the Century',
      'Der 13-jährige Fischer opfert seine Dame und jagt danach mit Läufern, Turm und Springer den weißen König bis zum Matt. Lehre: Aktive Figuren sind mehr wert als Material.',
      'Thirteen-year-old Fischer sacrifices his queen and then hunts the white king with bishops, rook and knight until mate. Lesson: active pieces are worth more than material.',
      '1. Nf3 Nf6 2. c4 g6 3. Nc3 Bg7 4. d4 O-O 5. Bf4 d5 6. Qb3 dxc4 7. Qxc4 c6 '
          '8. e4 Nbd7 9. Rd1 Nb6 10. Qc5 Bg4 11. Bg5 Na4 12. Qa3 Nxc3 13. bxc3 Nxe4 '
          '14. Bxe7 Qb6 15. Bc4 Nxc3 16. Bc5 Rfe8+ 17. Kf1 Be6 18. Bxb6 Bxc4+ 19. Kg1 Ne2+ '
          '20. Kf1 Nxd4+ 21. Kg1 Ne2+ 22. Kf1 Nc3+ 23. Kg1 axb6 24. Qb4 Ra4 25. Qxb6 Nxd1 '
          '26. h3 Rxa2 27. Kh2 Nxf2 28. Re1 Rxe1 29. Qd8+ Bf8 30. Nxe1 Bd5 31. Nf3 Ne4 '
          '32. Qb8 b5 33. h4 h5 34. Ne5 Kg7 35. Kg1 Bc5+ 36. Kf1 Ng3+ 37. Ke1 Bb4+ '
          '38. Kd1 Bb3+ 39. Kc1 Ne2+ 40. Kb1 Nc3+ 41. Kc1 Rc2#'),
];

Opening? openingById(String id) => openings.where((o) => o.id == id).firstOrNull;
ClassicGame? classicById(String id) =>
    classicGames.where((g) => g.id == id).firstOrNull;
