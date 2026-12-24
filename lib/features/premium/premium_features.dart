/// Verzeichnis aller Premium-Extras (für Übersicht, Sperr-Seiten, Shop).
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../settings/personalization_page.dart';
import 'board_workshop_page.dart';
import 'chronicle_page.dart';
import 'collections_page.dart';
import 'mirror_page.dart';
import 'sound_packs_page.dart';
import 'stats_plus_page.dart';

enum PremiumFeature {
  mirror(Icons.people_alt_outlined),
  stats(Icons.insights),
  collections(Icons.folder_special_outlined),
  chronicle(Icons.auto_stories_outlined),
  workshop(Icons.brush_outlined),
  sounds(Icons.graphic_eq),
  designs(Icons.palette_outlined);

  const PremiumFeature(this.icon);
  final IconData icon;

  String get title => switch (this) {
        mirror => tx('Spiegelgegner', 'Mirror opponent'),
        stats => tx('Statistik Plus', 'Stats Plus'),
        collections => tx('Partie-Sammlungen', 'Game collections'),
        chronicle => tx('Schach-Rückblick', 'Chess recap'),
        workshop => tx('Brett-Werkstatt', 'Board workshop'),
        sounds => tx('Klangpakete', 'Sound packs'),
        designs => tx('Alle Figuren und Bretter', 'All pieces and boards'),
      };

  String get subtitle => switch (this) {
        mirror => tx('Spiel gegen dich selbst', 'Play against yourself'),
        stats => tx('Was dir liegt und wo du Punkte verlierst', 'What suits you and where you drop points'),
        collections => tx('Lieblingspartien, Ordner, Notizen, Export', 'Favourites, folders, notes, export'),
        chronicle => tx('Dein Monat und dein Jahr als Bild', 'Your month and year as a picture'),
        workshop => tx('Misch dir dein eigenes Brett', 'Mix your own board'),
        sounds => tx('Vier neue Klänge für deine Züge', 'Four new sounds for your moves'),
        designs => tx('Alle Designpakete inklusive', 'All design packs included'),
      };

  /// Was man bekommt (für die Sperr-Seite).
  List<String> get points => switch (this) {
        mirror => [
            tx('Ein Computer, der deine eigenen Eröffnungen spielt', 'A computer that plays your own openings'),
            tx('Er zieht ungefähr so genau wie du', 'It plays about as accurately as you do'),
            tx('Fordere auch dein früheres Ich heraus', 'Challenge your former self, too'),
          ],
        stats => [
            tx('Punkte je Eröffnung, Farbe, Tageszeit und Wochentag', 'Score by opening, colour, time of day and weekday'),
            tx('Genauigkeit in Eröffnung, Mitte und spätem Spiel', 'Accuracy early, in the middle and late in the game'),
            tx('Viele Partien auf einmal analysieren lassen', 'Analyse many games in one go'),
          ],
        collections => [
            tx('Lieblingspartien merken, sie werden nie automatisch gelöscht', 'Keep favourite games, they are never deleted automatically'),
            tx('Eigene Ordner und Notizen', 'Your own folders and notes'),
            tx('Suchen und als PGN-Datei exportieren', 'Search and export as a PGN file'),
          ],
        chronicle => [
            tx('Jeder Monat als edle Bildkarte zum Teilen', 'Every month as a classy picture card to share'),
            tx('Spielzeit, beste Partie, Lieblingseröffnung', 'Playing time, best game, favourite opening'),
            tx('Der Jahresrückblick ist für alle gratis', 'The yearly recap is free for everyone'),
          ],
        workshop => [
            tx('Farben für helle und dunkle Felder frei wählen', 'Freely choose light and dark square colours'),
            tx('Markierung des letzten Zugs in deiner Farbe', 'Last-move highlight in your colour'),
            tx('Vorschläge, die immer zusammenpassen', 'Suggestions that always match'),
          ],
        sounds => [
            tx('Kristall, Samt, Palast und Arcade', 'Crystal, Velvet, Palace and Arcade'),
            tx('Probehören geht immer', 'You can always listen first'),
          ],
        designs => [
            tx('Alle Figurensätze und alle Bretter', 'All piece sets and all boards'),
          ],
      };

  WidgetBuilder get page => switch (this) {
        mirror => (_) => const MirrorPage(),
        stats => (_) => const StatsPlusPage(),
        collections => (_) => const CollectionsPage(),
        chronicle => (_) => const ChroniclePage(),
        workshop => (_) => const BoardWorkshopPage(),
        sounds => (_) => const SoundPacksPage(),
        designs => (_) => const PersonalizationPage(),
      };
}
