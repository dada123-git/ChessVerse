/// Bausteine für die Seiten „Einstellungen“ und „Personalisierung“.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';

/// Abschnitt mit Überschrift und Karte.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Row(
              children: [
                Icon(icon, color: AppColors.gold, size: 18),
                const SizedBox(width: 8),
                Text(title.toUpperCase(), style: AppText.overline()),
              ],
            ),
          ),
          LuxuryCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Divider(height: 1, color: AppColors.divider),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Zeile mit Titel, Erklärung und Schalter.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            color: AppColors.text,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!,
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12.5)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: value,
                onChanged: onChanged,
                activeThumbColor: AppColors.onGold,
                activeTrackColor: AppColors.gold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zeile mit Titel und einer Auswahl aus wenigen Möglichkeiten (Chips).
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.title,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.keyPrefix,
    this.enabled = true,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;

  /// Schlüssel der Chips: '<keyPrefix>_<Wert>' (für Tests).
  final String? keyPrefix;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 10, 6, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                    color: AppColors.text,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in values)
                  ChoicePill(
                    key: keyPrefix == null
                        ? null
                        : Key('${keyPrefix}_${v is Enum ? v.name : v}'),
                    label: label(v),
                    selected: v == selected,
                    onTap: enabled ? () => onSelected(v) : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Runder Auswahl-Knopf (gold, wenn ausgewählt).
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.gold : AppColors.surfaceLow,
        shape: StadiumBorder(
            side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45))),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Text(label,
                style: TextStyle(
                    color: selected ? AppColors.onGold : AppColors.text,
                    fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}
