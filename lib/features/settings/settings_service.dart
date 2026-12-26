/// Lädt und speichert die Einstellungen und setzt Farben und Sprache.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../shop/shop_service.dart';
import '../sound/sound_packs.dart';
import '../storage/key_value_store.dart';
import 'app_settings.dart';
import 'board_themes.dart';
import '../../core/l10n/language_pack.dart';

class SettingsService extends ChangeNotifier {
  SettingsService(this._store);

  /// Die Einstellungen der laufenden App. In Tests austauschbar.
  static SettingsService instance = SettingsService(MemoryStore());

  static const key = 'chessverse.settings.v1';

  final KeyValueStore _store;
  AppSettings _settings = const AppSettings();
  Brightness _platformBrightness = Brightness.dark;

  AppSettings get value => _settings;

  /// Wurde auf diesem Gerät schon etwas eingestellt?
  bool _saved = false;

  /// Beim allerersten Start die Sprache des Geräts übernehmen. Eine schon
  /// gespeicherte Auswahl bleibt unangetastet.
  Future<void> useDeviceLanguage(Iterable<String> languageCodes) async {
    if (_saved) return;
    await update(
        (s) => s.copyWith(language: AppLanguage.forDevice(languageCodes)));
  }

  /// Brett-Farben inkl. hohem Kontrast.
  BoardTheme get board {
    var t = _settings.boardTheme == BoardTheme.customId
        ? customBoard
        : BoardTheme.byId(_settings.boardTheme);
    // Gesperrtes Shop-Design (z. B. Abo abgelaufen): Standardbrett.
    if (!ShopService.instance.owns(t.product)) t = BoardTheme.royal;
    return _settings.highContrast ? t.contrasted() : t;
  }

  /// Eigenes Brett aus der Brett-Werkstatt (Premium).
  BoardTheme get customBoard => BoardTheme.custom(
      _settings.customLight, _settings.customDark, _settings.customMark);

  /// Klangpaket; gesperrt (z. B. Abo abgelaufen) = klassisch.
  SoundPack get soundPack {
    final p = SoundPack.byId(_settings.soundPack);
    return ShopService.instance.owns(p.product) ? p : SoundPack.classic;
  }

  /// Gesperrter Shop-Satz (z. B. Abo abgelaufen): Standardfiguren.
  PieceSet get pieceSet {
    final p = PieceSet.byId(_settings.pieceSet);
    return ShopService.instance.owns(p.product) ? p : PieceSet.celtic;
  }

  /// Ist gerade der dunkle Modus aktiv?
  bool get isDark => switch (_settings.themeMode) {
        AppThemeMode.dark => true,
        AppThemeMode.light => false,
        AppThemeMode.system => _platformBrightness == Brightness.dark,
      };

  Future<void> load() async {
    try {
      final raw = await _store.read(key);
      _saved = raw != null;
      if (raw != null) {
        _settings = AppSettings.fromJson(
            (jsonDecode(raw) as Map).cast<String, Object?>());
      }
    } catch (e) {
      debugPrint('Einstellungen nicht lesbar: $e');
    }
    await LanguagePack.prepare(_settings.language);
    _apply();
    notifyListeners();
  }

  /// Ändert Einstellungen und speichert sofort, z. B.
  /// `update((s) => s.copyWith(sound: false))`.
  Future<void> update(AppSettings Function(AppSettings s) change) async {
    var next = change(_settings);
    if (next == _settings) return;
    if (next.language != _settings.language) {
      // Erst die Texte laden, dann umschalten. Danach neu anwenden, falls
      // inzwischen etwas anderes geändert wurde.
      await LanguagePack.prepare(next.language);
      next = change(_settings);
    }
    _settings = next;
    _saved = true;
    _apply();
    notifyListeners();
    try {
      await _store.write(key, jsonEncode(_settings.toJson()));
    } catch (e) {
      debugPrint('Einstellungen nicht gespeichert: $e');
    }
  }

  Future<void> reset() => update((_) => const AppSettings());

  /// Vom Gerät gemeldete Hell/Dunkel-Einstellung (für „Wie Gerät“).
  void setPlatformBrightness(Brightness b) {
    if (b == _platformBrightness) return;
    _platformBrightness = b;
    if (_settings.themeMode == AppThemeMode.system) {
      _apply();
      notifyListeners();
    }
  }

  void _apply() {
    AppColors.palette =
        AppPalette.pick(dark: isDark, highContrast: _settings.highContrast);
    LanguagePack.activate(_settings.language);
    AppStrings.current = AppStrings.of(_settings.language);
  }
}
