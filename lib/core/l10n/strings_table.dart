import '../../features/settings/app_settings.dart';
import 'strings.dart';

/// Alle Sprachen außer Deutsch und Englisch: schlägt den englischen Text in
/// der geladenen Tabelle nach.
class StringsTable extends AppStrings {
  const StringsTable(this.lang);
  final AppLanguage lang;

  static const _de = StringsDe();
  static const _en = StringsEn();

  @override
  String get pieceLetters => lang.pieceLetters;
  @override
  bool get decimalComma => switch (lang) {
        AppLanguage.es ||
        AppLanguage.fr ||
        AppLanguage.pt ||
        AppLanguage.id ||
        AppLanguage.ru =>
          true,
        _ => false,
      };
  @override
  DateOrder get dateOrder => switch (lang) {
        AppLanguage.zh => DateOrder.iso,
        AppLanguage.ru => DateOrder.dots,
        _ => DateOrder.slashes,
      };
  @override
  String get localeTag => lang.localeTag;

  @override
  String boardName(String de, String en) => tx(de, en);

  @override
  String get navHome => tx(_de.navHome, _en.navHome);
  @override
  String get navPlay => tx(_de.navPlay, _en.navPlay);
  @override
  String get navLearn => tx(_de.navLearn, _en.navLearn);
  @override
  String get navCareer => tx(_de.navCareer, _en.navCareer);
  @override
  String get navProfile => tx(_de.navProfile, _en.navProfile);
  @override
  String get profileOverline => tx(_de.profileOverline, _en.profileOverline);
  @override
  String get profileTitle => tx(_de.profileTitle, _en.profileTitle);
  @override
  String get profileSubtitle => tx(_de.profileSubtitle, _en.profileSubtitle);
  @override
  String get chessDna => tx(_de.chessDna, _en.chessDna);
  @override
  String get chessDnaSub => tx(_de.chessDnaSub, _en.chessDnaSub);
  @override
  String get statistics => tx(_de.statistics, _en.statistics);
  @override
  String get statisticsSub => tx(_de.statisticsSub, _en.statisticsSub);
  @override
  String get friends => tx(_de.friends, _en.friends);
  @override
  String get friendsSub => tx(_de.friendsSub, _en.friendsSub);
  @override
  String get history => tx(_de.history, _en.history);
  @override
  String get historySub => tx(_de.historySub, _en.historySub);
  @override
  String get analyseGame => tx(_de.analyseGame, _en.analyseGame);
  @override
  String get analyseGameSub => tx(_de.analyseGameSub, _en.analyseGameSub);
  @override
  String get personalization => tx(_de.personalization, _en.personalization);
  @override
  String get personalizationSub => tx(_de.personalizationSub, _en.personalizationSub);
  @override
  String get settings => tx(_de.settings, _en.settings);
  @override
  String get settingsSub => tx(_de.settingsSub, _en.settingsSub);
  @override
  String get appearance => tx(_de.appearance, _en.appearance);
  @override
  String get themeDark => tx(_de.themeDark, _en.themeDark);
  @override
  String get themeLight => tx(_de.themeLight, _en.themeLight);
  @override
  String get themeSystem => tx(_de.themeSystem, _en.themeSystem);
  @override
  String get board => tx(_de.board, _en.board);
  @override
  String get pieces => tx(_de.pieces, _en.pieces);
  @override
  String get preview => tx(_de.preview, _en.preview);
  @override
  String get animations => tx(_de.animations, _en.animations);
  @override
  String get animationsSub => tx(_de.animationsSub, _en.animationsSub);
  @override
  String get speed => tx(_de.speed, _en.speed);
  @override
  String get speedSlow => tx(_de.speedSlow, _en.speedSlow);
  @override
  String get speedNormal => tx(_de.speedNormal, _en.speedNormal);
  @override
  String get speedFast => tx(_de.speedFast, _en.speedFast);
  @override
  String get settingsOverline => tx(_de.settingsOverline, _en.settingsOverline);
  @override
  String get game => tx(_de.game, _en.game);
  @override
  String get legalMoves => tx(_de.legalMoves, _en.legalMoves);
  @override
  String get legalMovesSub => tx(_de.legalMovesSub, _en.legalMovesSub);
  @override
  String get coordinates => tx(_de.coordinates, _en.coordinates);
  @override
  String get coordinatesSub => tx(_de.coordinatesSub, _en.coordinatesSub);
  @override
  String get lastMove => tx(_de.lastMove, _en.lastMove);
  @override
  String get lastMoveSub => tx(_de.lastMoveSub, _en.lastMoveSub);
  @override
  String get autoQueen => tx(_de.autoQueen, _en.autoQueen);
  @override
  String get autoQueenSub => tx(_de.autoQueenSub, _en.autoQueenSub);
  @override
  String get sound => tx(_de.sound, _en.sound);
  @override
  String get soundSub => tx(_de.soundSub, _en.soundSub);
  @override
  String get volume => tx(_de.volume, _en.volume);
  @override
  String get testSound => tx(_de.testSound, _en.testSound);
  @override
  String get language => tx(_de.language, _en.language);
  @override
  String get accessibility => tx(_de.accessibility, _en.accessibility);
  @override
  String get textSize => tx(_de.textSize, _en.textSize);
  @override
  String get textNormal => tx(_de.textNormal, _en.textNormal);
  @override
  String get textLarge => tx(_de.textLarge, _en.textLarge);
  @override
  String get textExtraLarge => tx(_de.textExtraLarge, _en.textExtraLarge);
  @override
  String get highContrast => tx(_de.highContrast, _en.highContrast);
  @override
  String get highContrastSub => tx(_de.highContrastSub, _en.highContrastSub);
  @override
  String get resetSettings => tx(_de.resetSettings, _en.resetSettings);
  @override
  String get resetDone => tx(_de.resetDone, _en.resetDone);
  @override
  String get about => tx(_de.about, _en.about);
  @override
  String get licenses => tx(_de.licenses, _en.licenses);
  @override
  String get licensesSub => tx(_de.licensesSub, _en.licensesSub);
  @override
  String get savedOnDevice => tx(_de.savedOnDevice, _en.savedOnDevice);
}
