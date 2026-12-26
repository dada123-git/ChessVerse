/// Sprachknopf mit Weltkugel (Begrüßung, Startseite) und die Liste dahinter.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import 'app_settings.dart';
import 'settings_service.dart';

/// Öffnet die Sprachauswahl. Weltkugel und Name der Sprache versteht man auch
/// dann, wenn man die eingestellte Sprache nicht lesen kann.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key, this.short = false});

  /// Nur das Kürzel („DE“) statt des Namens, wo wenig Platz ist.
  final bool short;

  @override
  Widget build(BuildContext context) {
    final language = SettingsService.instance.value.language;
    return Tooltip(
      message: tr.language,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(horizontal: short ? 10 : 14),
          minimumSize: const Size(0, 40),
        ),
        icon: Icon(Icons.language, size: 19, color: AppColors.gold),
        label: Text(
          short ? language.name.toUpperCase() : language.nativeName,
          semanticsLabel: '${tr.language}: ${language.nativeName}',
        ),
        onPressed: () => showLanguageSheet(context),
      ),
    );
  }
}

/// Liste aller Sprachen, jede in ihrer eigenen Schreibweise.
Future<void> showLanguageSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceLow,
      constraints: BoxConstraints(
          maxWidth: 480, maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      builder: (_) => const _LanguageSheet(),
    );

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context) {
    final service = SettingsService.instance;
    final current = service.value.language;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              current == AppLanguage.en
                  ? 'Language'
                  : '${tr.language} · Language',
              style: TextStyle(
                  color: AppColors.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w600),
            ),
          ),
          for (final l in AppLanguage.values)
            ListTile(
              key: Key('pick_lang_${l.name}'),
              selected: l == current,
              selectedColor: AppColors.gold,
              textColor: AppColors.text,
              title: Text(l.nativeName),
              trailing: l == current
                  ? Icon(Icons.check, color: AppColors.gold)
                  : null,
              onTap: () async {
                final navigator = Navigator.of(context);
                await service.update((s) => s.copyWith(language: l));
                if (context.mounted) navigator.pop();
              },
            ),
        ],
      ),
    );
  }
}
