import 'package:material_ui/material_ui.dart';

import 'core/app_info.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/account/account_pages.dart';
import 'features/account/account_service.dart';
import 'features/settings/settings_service.dart';

/// Wurzel-Widget der App. Hört auf die Einstellungen: Farben (Hell/Dunkel,
/// hoher Kontrast), Sprache und Schriftgröße wirken sofort überall.
class ChessVerseApp extends StatefulWidget {
  const ChessVerseApp({super.key, this.home});

  /// Startseite (nur für Vorschaubilder; sonst das Hauptmenü).
  final Widget? home;

  @override
  State<ChessVerseApp> createState() => _ChessVerseAppState();
}

class _ChessVerseAppState extends State<ChessVerseApp>
    with WidgetsBindingObserver {
  SettingsService get _settings => SettingsService.instance;
  late String _look;

  /// Alles, was eine Neuzeichnung aller Seiten braucht.
  String _lookKey() =>
      '${AppColors.palette.name}|${_settings.value.language.name}';

  @override
  void initState() {
    super.initState();
    _look = _lookKey();
    WidgetsBinding.instance.addObserver(this);
    _settings.setPlatformBrightness(
        WidgetsBinding.instance.platformDispatcher.platformBrightness);
    _settings.addListener(_onSettings);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // App geht in den Hintergrund (oder Tab wird versteckt): Spielstand sichern.
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      AccountService.instance.saveNow(onlyIfChanged: true);
    }
  }

  @override
  void didChangePlatformBrightness() {
    _settings.setPlatformBrightness(
        WidgetsBinding.instance.platformDispatcher.platformBrightness);
  }

  void _onSettings() {
    final look = _lookKey();
    if (look != _look) {
      _look = look;
      // Farben und Texte werden direkt gelesen. Damit auch schon offene
      // Seiten (z. B. die Einstellungen selbst) sofort umschalten, werden
      // alle Bausteine einmal neu gebaut.
      void rebuild(Element e) {
        e.markNeedsBuild();
        e.visitChildren(rebuild);
      }

      if (mounted) (context as Element).visitChildren(rebuild);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettings);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.current;
    final scale = _settings.value.textSize.factor;
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      themeMode: AppColors.isDark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          // Größere Schrift (Barrierefreiheit) zusätzlich zur Geräte-Einstellung
          data: mq.copyWith(
            textScaler: scale == 1
                ? mq.textScaler
                : TextScaler.linear(mq.textScaler.scale(1) * scale),
          ),
          child: Directionality(
            textDirection: _settings.value.language.rtl
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: child!,
          ),
        );
      },
      home: widget.home ?? const StartGate(),
    );
  }
}
