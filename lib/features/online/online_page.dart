import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'online_models.dart';

/// Kleines Schild „Bald online“.
class SoonBadge extends StatelessWidget {
  const SoonBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      tx('Bald online', 'Coming soon'),
      style: TextStyle(
        color: AppColors.gold,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Vorschau der Online-Funktionen (noch ohne Server).
class OnlinePreviewPage extends StatelessWidget {
  const OnlinePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      (
        Icons.public,
        tx('Online spielen', 'Play online'),
        tx(
          'Echte Gegner mit ähnlicher Spielstärke, mit Schachuhr.',
          'Real opponents of similar strength, with a clock.',
        ),
      ),
      (
        Icons.groups_outlined,
        tx('Clans und Vereine', 'Clans and clubs'),
        tx(
          'Gemeinsam trainieren, Clan-Turniere, Clan-Rangliste.',
          'Train together, clan tournaments, clan ranking.',
        ),
      ),
      (
        Icons.person_add_alt,
        tx('Freunde', 'Friends'),
        tx(
          'Freunde per Code hinzufügen und herausfordern.',
          'Add friends by code and challenge them.',
        ),
      ),
      (
        Icons.chat_bubble_outline,
        tx('Chat', 'Chat'),
        tx(
          'Nur mit Freunden und im Clan, mit Melden-Knopf und Filter.',
          'Only with friends and in your clan, with report button and filter.',
        ),
      ),
      (
        Icons.leaderboard_outlined,
        tx('Globale Rangliste', 'Global ranking'),
        tx(
          'Alle Spieler weltweit nach ChessRegent-Wertung.',
          'All players worldwide by ChessRegent rating.',
        ),
      ),
    ];
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Online', 'Online'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          PageHeader(
            overline: tx('Vorschau', 'Preview'),
            title: tx('ChessRegent Online', 'ChessRegent Online'),
            subtitle: tx(
              'Diese Funktionen sind vorbereitet, aber noch nicht verbunden. '
                  'Es gibt noch kein Konto und keinen Server.',
              'These features are prepared but not connected yet. '
                  'There is no account and no server yet.',
            ),
          ),
          const SizedBox(height: 16),
          for (final (icon, title, sub) in features) ...[
            LuxuryCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.gold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          sub,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SoonBadge(),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          GoldButton(
            key: const Key('open_clan_draft'),
            label: tx('Clan schon jetzt entwerfen', 'Design your clan now'),
            icon: Icons.shield_outlined,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ClanDraftPage()),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            tx(
              'Dein Entwurf bleibt auf diesem Gerät, bis es Online-Konten gibt.',
              'Your draft stays on this device until online accounts exist.',
            ),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Clan entwerfen (nur lokal).
class ClanDraftPage extends StatefulWidget {
  const ClanDraftPage({super.key});

  @override
  State<ClanDraftPage> createState() => _ClanDraftPageState();
}

class _ClanDraftPageState extends State<ClanDraftPage> {
  late final _d = ClanDraftService.instance.draft;
  late final _name = TextEditingController(text: _d?.name ?? '');
  late final _tag = TextEditingController(text: _d?.tag ?? '');
  late final _motto = TextEditingController(text: _d?.motto ?? '');
  late int _color = _d?.colorValue ?? 0xFFD4B477;
  late bool _open = _d?.open ?? true;
  String? _error;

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
    _name.dispose();
    _tag.dispose();
    _motto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final saved = ClanDraftService.instance.draft;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Clan entwerfen', 'Design a clan'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          if (saved != null) ...[
            LuxuryCard(
              key: const Key('clan_preview'),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color(saved.colorValue),
                    child: Text(
                      saved.tag.substring(0, 1),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '[${saved.tag}] ${saved.name}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (saved.motto.isNotEmpty) Text('„${saved.motto}“'),
                        Text(
                          saved.open
                              ? tx('Offen für alle', 'Open to all')
                              : tx('Beitritt auf Anfrage', 'Join on request'),
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SoonBadge(),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            key: const Key('clan_name'),
            controller: _name,
            decoration: InputDecoration(
              labelText: tx('Clan-Name', 'Clan name'),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('clan_tag'),
            controller: _tag,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: tx('Kürzel (2–5 Zeichen)', 'Tag (2–5 characters)'),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _motto,
            decoration: InputDecoration(
              labelText: tx('Motto (freiwillig)', 'Motto (optional)'),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            children: [
              for (final c in _colors)
                GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(c),
                    child: _color == c
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _open,
            onChanged: (v) => setState(() => _open = v),
            title: Text(tx('Jeder darf beitreten', 'Anyone may join')),
          ),
          if (_error != null)
            Text(
              _error!,
              key: const Key('clan_error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 12),
          GoldButton(
            key: const Key('clan_save'),
            label: tx('Entwurf speichern', 'Save draft'),
            icon: Icons.save_outlined,
            onPressed: () async {
              final e = await ClanDraftService.instance.saveDraft(
                name: _name.text,
                tag: _tag.text,
                motto: _motto.text,
                colorValue: _color,
                open: _open,
              );
              if (mounted) setState(() => _error = e);
            },
          ),
          if (saved != null)
            TextButton(
              onPressed: () async {
                await ClanDraftService.instance.deleteDraft();
                if (mounted) setState(() {});
              },
              child: Text(tx('Entwurf löschen', 'Delete draft')),
            ),
        ],
      ),
    );
  }
}
