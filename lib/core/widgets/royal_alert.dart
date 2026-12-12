import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Rundes Symbol, bei [highlight] auf Goldverlauf (z. B. Sieg, Rekord).
class MedalIcon extends StatelessWidget {
  const MedalIcon(this.icon, {super.key, this.highlight = false, this.size = 64});

  final IconData icon;
  final bool highlight;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: highlight ? AppColors.goldGradient : null,
          color: highlight ? null : AppColors.surfaceHigh,
          border: highlight
              ? null
              : Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
          boxShadow: highlight
              ? [BoxShadow(color: AppColors.gold.withValues(alpha: 0.35), blurRadius: 24)]
              : null,
        ),
        child: Icon(
          icon,
          size: size / 2,
          color: highlight ? AppColors.onGold : AppColors.gold,
        ),
      );
}

/// Hinweisfenster im Royal-Luxury-Stil (Goldrand, Medaille, zentriert).
AlertDialog royalAlert({
  Key? key,
  required IconData icon,
  bool highlight = false,
  required String title,
  required String content,
  required List<Widget> actions,
}) =>
    AlertDialog(
      key: key,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      icon: MedalIcon(icon, highlight: highlight),
      title: Text(title, textAlign: TextAlign.center, style: AppText.display(24)),
      content: Text(
        content,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, height: 1.4),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: actions,
    );

/// Sicherheitsfrage im Royal-Stil. Gibt true zurück, wenn bestätigt.
/// Der Bestätigen-Knopf hat [yesKey] (für Tests).
Future<bool> confirmRoyal(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String content,
  required String yesLabel,
  required String noLabel,
  Key yesKey = const Key('royal_confirm_yes'),
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => royalAlert(
        icon: icon,
        title: title,
        content: content,
        actions: [
          TextButton(
            key: const Key('royal_confirm_no'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(noLabel),
          ),
          FilledButton(
            key: yesKey,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(yesLabel),
          ),
        ],
      ),
    ) ??
    false;
