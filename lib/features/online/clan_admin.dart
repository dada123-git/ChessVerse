import 'package:material_ui/material_ui.dart';

import '../../core/widgets/royal_alert.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'online_api.dart';
import 'online_service.dart';

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// „Anführer“, „Offizier“ oder „Mitglied“.
String clanRoleLabel(String role) => switch (role) {
  'leader' => tx('Anführer', 'Leader'),
  'officer' => tx('Offizier', 'Officer'),
  _ => tx('Mitglied', 'Member'),
};

/// Rolle eines Mitglieds plus Menü mit den Aktionen, die der angemeldete
/// Spieler ([myRole]) bei diesem Mitglied ausführen darf.
class ClanMemberMenu extends StatelessWidget {
  const ClanMemberMenu({
    super.key,
    required this.member,
    required this.myRole,
    required this.isMe,
    required this.onChanged,
  });

  final ClanMemberEntry member;
  final String myRole;
  final bool isMe;
  final VoidCallback onChanged;

  bool get _canKick =>
      !isMe &&
      member.role != 'leader' &&
      (myRole == 'leader' || (myRole == 'officer' && member.role == 'member'));

  bool get _isLeader => myRole == 'leader' && !isMe;

  Future<void> _run(BuildContext context, Future<void> Function() f, String done) async {
    try {
      await f();
      if (context.mounted) _snack(context, done);
    } catch (e) {
      if (context.mounted) _snack(context, e.toString());
    }
    onChanged();
  }

  Future<bool> _confirm(BuildContext context, String title, String text) =>
      confirmRoyal(
        context,
        icon: Icons.shield_outlined,
        title: title,
        content: text,
        yesLabel: tx('Ja', 'Yes'),
        noLabel: tx('Abbrechen', 'Cancel'),
        yesKey: const Key('clan_confirm'),
      );

  Future<void> _pick(BuildContext context, String action) async {
    final api = OnlineService.instance.api;
    final id = member.player.id;
    final name = member.player.name;
    switch (action) {
      case 'officer':
        await _run(context, () => api.setClanRole(id, 'officer'),
            tx('$name ist jetzt Offizier.', '$name is now an officer.'));
      case 'member':
        await _run(context, () => api.setClanRole(id, 'member'),
            tx('$name ist wieder Mitglied.', '$name is a member again.'));
      case 'transfer':
        if (await _confirm(
          context,
          tx('Anführer übergeben?', 'Hand over leadership?'),
          tx('$name wird Anführer. Du wirst Offizier.', '$name becomes leader. You become an officer.'),
        )) {
          if (!context.mounted) return;
          await _run(context, () => api.transferClan(id),
              tx('$name ist jetzt Anführer.', '$name is now the leader.'));
        }
      case 'kick':
        if (await _confirm(
          context,
          tx('Aus dem Clan entfernen?', 'Remove from clan?'),
          tx('$name wird aus dem Clan entfernt.', '$name will be removed from the clan.'),
        )) {
          if (!context.mounted) return;
          await _run(context, () => api.kickClanMember(id),
              tx('$name wurde entfernt.', '$name was removed.'));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final actions = <(String, String)>[
      if (_isLeader && member.role == 'member') ('officer', tx('Zum Offizier ernennen', 'Make officer')),
      if (_isLeader && member.role == 'officer') ('member', tx('Zum Mitglied machen', 'Make member')),
      if (_isLeader) ('transfer', tx('Anführer übergeben', 'Hand over leadership')),
      if (_canKick) ('kick', tx('Aus dem Clan entfernen', 'Remove from clan')),
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (member.role != 'member') ...[
          Icon(
            member.role == 'leader' ? Icons.workspace_premium : Icons.military_tech_outlined,
            color: AppColors.gold,
            size: 18,
          ),
          const SizedBox(width: 4),
          Text(
            clanRoleLabel(member.role),
            style: TextStyle(color: AppColors.gold, fontSize: 12),
          ),
        ],
        if (actions.isNotEmpty)
          PopupMenuButton<String>(
            key: Key('member_menu_${member.player.name}'),
            icon: Icon(Icons.more_vert, color: AppColors.textMuted),
            onSelected: (a) => _pick(context, a),
            itemBuilder: (_) => [
              for (final (a, label) in actions)
                PopupMenuItem(value: a, key: Key('member_$a'), child: Text(label)),
            ],
          ),
      ],
    );
  }
}

/// Clan bearbeiten: Motto, Farbe, offen/geschlossen (nur Anführer).
class EditClanPage extends StatefulWidget {
  const EditClanPage({super.key, required this.clan});
  final OnlineClan clan;

  @override
  State<EditClanPage> createState() => _EditClanPageState();
}

class _EditClanPageState extends State<EditClanPage> {
  late final _motto = TextEditingController(text: widget.clan.motto);
  late int _color = widget.clan.color ?? 0xFFD4B477;
  late bool _open = widget.clan.open;
  bool _busy = false;

  static const _colors = [
    0xFFD4B477,
    0xFF8E2C2C,
    0xFF2C5F8E,
    0xFF2F7A4C,
    0xFF6B4C9A,
    0xFF5A5A5A,
  ];

  @override
  void dispose() {
    _motto.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await OnlineService.instance.api.updateClan(motto: _motto.text, color: _color, open: _open);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.clan;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text('[${c.tag}] ${c.name}', style: AppText.display(20), overflow: TextOverflow.ellipsis),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Text(
            tx('Name und Kürzel bleiben fest. Motto, Farbe und Beitritt kannst du ändern.',
                'Name and tag stay fixed. You can change motto, colour and joining.'),
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('clan_edit_motto'),
            controller: _motto,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: tx('Motto', 'Motto'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: [
              for (final col in _colors)
                GestureDetector(
                  onTap: () => setState(() => _color = col),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(col),
                    child: col == _color ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            key: const Key('clan_edit_open'),
            value: _open,
            onChanged: (v) => setState(() => _open = v),
            title: Text(tx('Offen für alle', 'Open to everyone')),
            subtitle: Text(
              tx('Geschlossen: Niemand Neues kann beitreten.', 'Closed: nobody new can join.'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
          const SizedBox(height: 14),
          GoldButton(
            key: const Key('clan_edit_save'),
            label: _busy ? tx('Speichere …', 'Saving …') : tx('Speichern', 'Save'),
            icon: Icons.save_outlined,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
