import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/royal_alert.dart';
import '../storage/app_data.dart';
import '../storage/backup.dart';
import '../storage/key_value_store.dart';
import 'settings_service.dart';
import 'settings_widgets.dart';
import '../../core/errors/error_texts.dart';

KeyValueStore get _store => backupStore ??= DeviceStore();

/// Einstellungen → Datensicherung (Export / Import als Text).
class BackupSection extends StatelessWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context) {
    TextStyle t() => TextStyle(color: AppColors.text, fontWeight: FontWeight.w600);
    TextStyle sub() => TextStyle(color: AppColors.textMuted);
    return SettingsSection(
      title: tx('Datensicherung', 'Backup'),
      icon: Icons.save_alt,
      children: [
        ListTile(
          key: const Key('backup_export'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.upload_outlined, color: AppColors.gold),
          title: Text(tx('Sicherung erstellen', 'Create backup'), style: t()),
          subtitle: Text(
            tx('Alle Spielstände als Text kopieren (ohne Online-Anmeldung).',
                'Copy all progress as text (without online sign-in).'),
            style: sub(),
          ),
          onTap: () => _export(context),
        ),
        ListTile(
          key: const Key('backup_import'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.download_outlined, color: AppColors.gold),
          title: Text(tx('Sicherung einspielen', 'Restore backup'), style: t()),
          subtitle: Text(
            tx('Text einer Sicherung einfügen. Ersetzt die enthaltenen Bereiche.',
                'Paste backup text. Replaces the included areas.'),
            style: sub(),
          ),
          onTap: () => _import(context),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context) async {
    final text = await exportBackup(_store, appVersion: AppInfo.version);
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    final kb = (text.length / 1024).ceil();
    await showDialog<void>(
      context: context,
      builder: (context) => royalAlert(
        icon: Icons.check_circle_outline,
        title: tx('Sicherung kopiert', 'Backup copied'),
        content: tx(
          'Die Sicherung ($kb KB) liegt in der Zwischenablage. Füge sie z. B. in eine Notiz oder Textdatei ein und bewahre sie gut auf.',
          'The backup ($kb KB) is on the clipboard. Paste it into a note or text file and keep it safe.',
        ),
        actions: [
          TextButton(
            key: const Key('backup_ok'),
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final text = await showDialog<String>(
      context: context,
      builder: (context) => const _ImportDialog(),
    );
    if (text == null || text.trim().isEmpty || !context.mounted) return;
    final Map<String, String> entries;
    try {
      entries = parseBackup(text);
    } on FormatException catch (e) {
      await _info(context, tx('Nicht eingespielt', 'Not restored'), errorText(e.message));
      return;
    }
    if (!context.mounted) return;
    final ok = await confirmRoyal(
      context,
      icon: Icons.warning_amber_rounded,
      title: tx('Wirklich einspielen?', 'Really restore?'),
      content: tx(
        '${entries.length} Bereiche werden durch die Sicherung ersetzt. Das lässt sich nicht rückgängig machen. Tipp: Vorher selbst eine Sicherung erstellen.',
        '${entries.length} areas will be replaced by the backup. This cannot be undone. Tip: create a backup first.',
      ),
      yesLabel: tx('Einspielen', 'Restore'),
      noLabel: tx('Abbrechen', 'Cancel'),
      yesKey: const Key('backup_confirm'),
    );
    if (!ok) return;
    final n = await importBackup(_store, text);
    await SettingsService.instance.load();
    await AppData.instance.load();
    if (!context.mounted) return;
    await _info(
      context,
      tx('Sicherung eingespielt', 'Backup restored'),
      tx('$n Bereiche übernommen. Bitte starte die App einmal neu (im Browser: Seite neu laden), damit alles angezeigt wird.',
          '$n areas restored. Please restart the app once (in the browser: reload the page) so everything shows up.'),
    );
  }

  Future<void> _info(BuildContext context, String title, String text) => showDialog<void>(
    context: context,
    builder: (context) => royalAlert(
      icon: Icons.info_outline,
      title: title,
      content: text,
      actions: [
        TextButton(
          key: const Key('backup_info_ok'),
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

/// Eingabe der Sicherung (eigener State, damit der Text-Controller erst nach
/// dem Schließen freigegeben wird).
class _ImportDialog extends StatefulWidget {
  const _ImportDialog();

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tx('Sicherung einspielen', 'Restore backup')),
      content: SizedBox(
        width: 420,
        child: TextField(
          key: const Key('backup_text'),
          controller: _ctrl,
          maxLines: 8,
          decoration: InputDecoration(
            hintText: tx('Sicherung hier einfügen', 'Paste backup here'),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tx('Abbrechen', 'Cancel')),
        ),
        TextButton(
          key: const Key('backup_check'),
          onPressed: () => Navigator.pop(context, _ctrl.text),
          child: Text(tx('Weiter', 'Continue')),
        ),
      ],
    );
  }
}
