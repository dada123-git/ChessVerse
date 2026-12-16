/// Einstellungen: Online-Konto löschen (Pflicht für Google Play).
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/royal_alert.dart';
import '../online/online_service.dart';
import 'settings_widgets.dart';

class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final online = OnlineService.instance;
    if (!online.configured) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: online,
      builder: (context, _) => SettingsSection(
        title: tx('Online-Konto', 'Online account'),
        icon: Icons.manage_accounts_outlined,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 6, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  online.ready
                      ? tx(
                          'Löscht dein Online-Profil, Freunde, Nachrichten und Online-Wertungen endgültig. Deine Partien und dein Fortschritt auf diesem Gerät bleiben.',
                          'Permanently deletes your online profile, friends, messages and online ratings. Your games and progress on this device stay.')
                      : tx('Du bist gerade nicht online verbunden.',
                          'You are not connected online right now.'),
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const Key('delete_account'),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: Text(tx('Online-Konto löschen', 'Delete online account')),
                  onPressed: online.ready ? () => _delete(context) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmRoyal(
      context,
      icon: Icons.delete_forever_outlined,
      title: tx('Online-Konto löschen?', 'Delete online account?'),
      content: tx(
        'Das kann nicht rückgängig gemacht werden. Profil, Freunde, Nachrichten, Clan-Mitgliedschaft und Online-Wertungen werden gelöscht.',
        'This cannot be undone. Profile, friends, messages, clan membership and online ratings will be deleted.'),
      yesLabel: tx('Endgültig löschen', 'Delete permanently'),
      noLabel: tx('Abbrechen', 'Cancel'),
      yesKey: const Key('delete_account_ok'),
    );
    if (!ok) return;
    String text;
    try {
      await OnlineService.instance.deleteAccount();
      text = tx('Dein Online-Konto wurde gelöscht.', 'Your online account was deleted.');
    } catch (e) {
      text = tx('Löschen hat nicht geklappt: $e', 'Deleting failed: $e');
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
