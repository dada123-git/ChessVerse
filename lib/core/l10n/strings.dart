/// Texte der Oberfläche in Deutsch und Englisch (Grundlage für die
/// Mehrsprachigkeit).
///
/// So funktioniert es: Jeder Text hat hier einen Namen (z. B. `navPlay`).
/// [StringsDe] und [StringsEn] liefern die Übersetzung. Weil beide Klassen
/// alle Namen haben MÜSSEN, meldet Dart sofort, wenn eine Übersetzung fehlt.
/// Im Code steht dann `tr.navPlay` statt 'Spielen'.
///
/// Für die vielen kleinen Texte direkt im Code gibt es [tx]:
/// `tx('Neue Partie', 'New game')`. Der deutsche Text ist dabei der
/// Schlüssel (wie bei „gettext“): Für eine dritte Sprache kann später eine
/// Tabelle Deutsch -> neue Sprache ergänzt werden, ohne alle Stellen zu ändern.
library;

import '../../features/settings/app_settings.dart';

/// Die Texte der aktuell gewählten Sprache.
AppStrings get tr => AppStrings.current;

/// Ist gerade Englisch eingestellt?
bool get isEnglish => AppStrings.current is StringsEn;

/// Text in der aktuellen Sprache: [de] auf Deutsch, [en] auf Englisch.
String tx(String de, String en) => isEnglish ? en : de;

const _sanGermanToEnglish = {
  'D': 'Q',
  'T': 'R',
  'L': 'B',
  'S': 'N',
};

/// Zugnotation für die Anzeige: intern deutsch („Sf3“, „e8=D“, „0-0“),
/// auf Englisch als „Nf3“, „e8=Q“, „O-O“.
String san(String german) {
  if (!isEnglish) return german;
  if (german.startsWith('0-0')) return german.replaceAll('0', 'O');
  final b = StringBuffer();
  for (var i = 0; i < german.length; i++) {
    final c = german[i];
    final isPieceLetter = i == 0 || german[i - 1] == '=';
    b.write(isPieceLetter ? (_sanGermanToEnglish[c] ?? c) : c);
  }
  return b.toString();
}

abstract class AppStrings {
  const AppStrings();

  static AppStrings current = const StringsDe();

  static AppStrings of(AppLanguage l) => switch (l) {
        AppLanguage.de => const StringsDe(),
        AppLanguage.en => const StringsEn(),
      };

  // Navigation
  String get navHome;
  String get navPlay;
  String get navLearn;
  String get navCareer;
  String get navProfile;

  // Profil
  String get profileOverline;
  String get profileTitle;
  String get profileSubtitle;
  String get chessDna;
  String get chessDnaSub;
  String get statistics;
  String get statisticsSub;
  String get friends;
  String get friendsSub;
  String get history;
  String get historySub;
  String get analyseGame;
  String get analyseGameSub;
  String get personalization;
  String get personalizationSub;
  String get settings;
  String get settingsSub;

  // Personalisierung
  String get appearance;
  String get themeDark;
  String get themeLight;
  String get themeSystem;
  String get board;
  String get pieces;
  String get preview;
  String get animations;
  String get animationsSub;
  String get speed;
  String get speedSlow;
  String get speedNormal;
  String get speedFast;

  // Einstellungen
  String get settingsOverline;
  String get game;
  String get legalMoves;
  String get legalMovesSub;
  String get coordinates;
  String get coordinatesSub;
  String get lastMove;
  String get lastMoveSub;
  String get autoQueen;
  String get autoQueenSub;
  String get sound;
  String get soundSub;
  String get volume;
  String get testSound;
  String get language;
  String get accessibility;
  String get textSize;
  String get textNormal;
  String get textLarge;
  String get textExtraLarge;
  String get highContrast;
  String get highContrastSub;
  String get resetSettings;
  String get resetDone;
  String get about;
  String get licenses;
  String get licensesSub;
  String get savedOnDevice;

  String boardName(String de, String en);
}

class StringsDe extends AppStrings {
  const StringsDe();

  @override
  String get navHome => 'Home';
  @override
  String get navPlay => 'Spielen';
  @override
  String get navLearn => 'Lernen';
  @override
  String get navCareer => 'Karriere';
  @override
  String get navProfile => 'Profil';

  @override
  String get profileOverline => 'Dein Profil';
  @override
  String get profileTitle => 'Profil';
  @override
  String get profileSubtitle => 'Gespeichert auf diesem Gerät, ohne Konto.';
  @override
  String get chessDna => 'Chess DNA';
  @override
  String get chessDnaSub => 'Dein persönlicher Spielstil';
  @override
  String get statistics => 'Statistiken';
  @override
  String get statisticsSub => 'Leistung und Entwicklung';
  @override
  String get friends => 'Freunde und Clubs';
  @override
  String get friendsSub => 'Deine Schach-Community';
  @override
  String get history => 'Partieverlauf';
  @override
  String get historySub => 'Alle gespielten Partien';
  @override
  String get analyseGame => 'Partie analysieren';
  @override
  String get analyseGameSub => 'PGN oder FEN einfügen';
  @override
  String get personalization => 'Personalisierung';
  @override
  String get personalizationSub => 'Bretter, Figuren, Farben';
  @override
  String get settings => 'Einstellungen';
  @override
  String get settingsSub => 'Spiel, Sound, Sprache, Barrierefreiheit';

  @override
  String get appearance => 'Erscheinungsbild';
  @override
  String get themeDark => 'Dunkel';
  @override
  String get themeLight => 'Hell';
  @override
  String get themeSystem => 'Wie Gerät';
  @override
  String get board => 'Brett';
  @override
  String get pieces => 'Figuren';
  @override
  String get preview => 'Vorschau';
  @override
  String get animations => 'Animationen';
  @override
  String get animationsSub => 'Figuren gleiten zum Zielfeld';
  @override
  String get speed => 'Geschwindigkeit';
  @override
  String get speedSlow => 'Langsam';
  @override
  String get speedNormal => 'Normal';
  @override
  String get speedFast => 'Schnell';

  @override
  String get settingsOverline => 'Deine App';
  @override
  String get game => 'Spiel';
  @override
  String get legalMoves => 'Zug-Hinweise';
  @override
  String get legalMovesSub => 'Mögliche Zielfelder als Punkte zeigen';
  @override
  String get coordinates => 'Koordinaten';
  @override
  String get coordinatesSub => 'Buchstaben a–h und Zahlen 1–8 am Rand';
  @override
  String get lastMove => 'Letzten Zug markieren';
  @override
  String get lastMoveSub => 'Start- und Zielfeld golden hervorheben';
  @override
  String get autoQueen => 'Automatisch Dame';
  @override
  String get autoQueenSub => 'Bauern ohne Nachfrage in eine Dame umwandeln';
  @override
  String get sound => 'Sound';
  @override
  String get soundSub => 'Zug, Schlagen, Schach und Spielende';
  @override
  String get volume => 'Lautstärke';
  @override
  String get testSound => 'Probehören';
  @override
  String get language => 'Sprache';
  @override
  String get accessibility => 'Barrierefreiheit';
  @override
  String get textSize => 'Schriftgröße';
  @override
  String get textNormal => 'Normal';
  @override
  String get textLarge => 'Groß';
  @override
  String get textExtraLarge => 'Sehr groß';
  @override
  String get highContrast => 'Hoher Kontrast';
  @override
  String get highContrastSub => 'Kräftigere Farben, besser lesbar';
  @override
  String get resetSettings => 'Auf Standard zurücksetzen';
  @override
  String get resetDone => 'Einstellungen zurückgesetzt.';
  @override
  String get about => 'Über die App';
  @override
  String get licenses => 'Lizenzen';
  @override
  String get licensesSub => 'Figuren, Sounds, Schrift und Pakete';
  @override
  String get savedOnDevice =>
      'Alle Einstellungen werden sofort auf diesem Gerät gespeichert.';

  @override
  String boardName(String de, String en) => de;
}

class StringsEn extends AppStrings {
  const StringsEn();

  @override
  String get navHome => 'Home';
  @override
  String get navPlay => 'Play';
  @override
  String get navLearn => 'Learn';
  @override
  String get navCareer => 'Career';
  @override
  String get navProfile => 'Profile';

  @override
  String get profileOverline => 'Your profile';
  @override
  String get profileTitle => 'Profile';
  @override
  String get profileSubtitle => 'Saved on this device, no account needed.';
  @override
  String get chessDna => 'Chess DNA';
  @override
  String get chessDnaSub => 'Your personal playing style';
  @override
  String get statistics => 'Statistics';
  @override
  String get statisticsSub => 'Performance and progress';
  @override
  String get friends => 'Friends and clubs';
  @override
  String get friendsSub => 'Your chess community';
  @override
  String get history => 'Game history';
  @override
  String get historySub => 'All games you played';
  @override
  String get analyseGame => 'Analyse a game';
  @override
  String get analyseGameSub => 'Paste PGN or FEN';
  @override
  String get personalization => 'Personalisation';
  @override
  String get personalizationSub => 'Boards, pieces, colours';
  @override
  String get settings => 'Settings';
  @override
  String get settingsSub => 'Game, sound, language, accessibility';

  @override
  String get appearance => 'Appearance';
  @override
  String get themeDark => 'Dark';
  @override
  String get themeLight => 'Light';
  @override
  String get themeSystem => 'System';
  @override
  String get board => 'Board';
  @override
  String get pieces => 'Pieces';
  @override
  String get preview => 'Preview';
  @override
  String get animations => 'Animations';
  @override
  String get animationsSub => 'Pieces glide to their square';
  @override
  String get speed => 'Speed';
  @override
  String get speedSlow => 'Slow';
  @override
  String get speedNormal => 'Normal';
  @override
  String get speedFast => 'Fast';

  @override
  String get settingsOverline => 'Your app';
  @override
  String get game => 'Game';
  @override
  String get legalMoves => 'Move hints';
  @override
  String get legalMovesSub => 'Show possible target squares as dots';
  @override
  String get coordinates => 'Coordinates';
  @override
  String get coordinatesSub => 'Letters a–h and numbers 1–8 on the edge';
  @override
  String get lastMove => 'Highlight last move';
  @override
  String get lastMoveSub => 'Mark start and target square in gold';
  @override
  String get autoQueen => 'Auto-queen';
  @override
  String get autoQueenSub => 'Promote pawns to a queen without asking';
  @override
  String get sound => 'Sound';
  @override
  String get soundSub => 'Move, capture, check and game end';
  @override
  String get volume => 'Volume';
  @override
  String get testSound => 'Play test sound';
  @override
  String get language => 'Language';
  @override
  String get accessibility => 'Accessibility';
  @override
  String get textSize => 'Text size';
  @override
  String get textNormal => 'Normal';
  @override
  String get textLarge => 'Large';
  @override
  String get textExtraLarge => 'Extra large';
  @override
  String get highContrast => 'High contrast';
  @override
  String get highContrastSub => 'Stronger colours, easier to read';
  @override
  String get resetSettings => 'Reset to defaults';
  @override
  String get resetDone => 'Settings reset.';
  @override
  String get about => 'About';
  @override
  String get licenses => 'Licences';
  @override
  String get licensesSub => 'Pieces, sounds, font and packages';
  @override
  String get savedOnDevice => 'All settings are saved on this device at once.';

  @override
  String boardName(String de, String en) => en;
}
