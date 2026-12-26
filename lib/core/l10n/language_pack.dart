import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../features/settings/app_settings.dart';
import 'translations.dart';

/// Lädt, was eine Sprache braucht (Texttabelle, bei fremden Schriftzeichen die Schrift).
/// Nur die gewählte Sprache kostet Ladezeit.
class LanguagePack {
  LanguagePack._();

  /// Schriften (Noto Sans, OFL) für Schriftzeichen, die in den mitgelieferten
  /// Schriften fehlen (Russisch ist in Roboto und Playfair Display enthalten),
  /// Name wie die Datei in assets/fonts. Die chinesische enthält rund 3.800
  /// Zeichen.
  static const fonts = [
    'NotoSansSC',
    'NotoSansArabic',
    'NotoSansBengali',
    'NotoSansDevanagari',
  ];

  static String? _fontOf(AppLanguage l) => switch (l) {
        AppLanguage.zh => 'NotoSansSC',
        AppLanguage.ar || AppLanguage.ur => 'NotoSansArabic',
        AppLanguage.bn => 'NotoSansBengali',
        AppLanguage.hi => 'NotoSansDevanagari',
        _ => null,
      };

  static final Set<String> _fontsLoaded = {};
  static AppLanguage? _loaded;
  static Translations? _table;

  /// Danach darf die Sprache mit [activate] eingeschaltet werden. Klappt das
  /// Laden nicht (z. B. ohne Netz), erscheinen die Texte auf Englisch.
  static Future<void> prepare(AppLanguage l) async {
    if (!l.usesTable || _loaded == l) return;
    try {
      final table = await Translations.load(l.name, rtl: l.rtl);
      final font = _fontOf(l);
      if (font != null && !_fontsLoaded.contains(font)) {
        final loader = FontLoader(font)
          ..addFont(rootBundle.load('assets/fonts/$font-Subset.ttf'));
        await loader.load();
        _fontsLoaded.add(font);
      }
      _table = table;
      _loaded = l;
    } catch (e) {
      debugPrint('Sprache ${l.name} nicht geladen: $e');
    }
  }

  /// Schaltet die Tabelle passend zur Sprache um.
  static void activate(AppLanguage l) =>
      Translations.current = l.usesTable && _loaded == l ? _table : null;
}
