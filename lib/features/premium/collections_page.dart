import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_alert.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../profile/game_labels.dart';
import '../profile/game_review_page.dart';
import '../shop/shop_service.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'collections.dart';
import 'insights.dart';
import 'premium_features.dart';
import 'premium_widgets.dart';
import 'save_text.dart';

class CollectionsPage extends StatelessWidget {
  const CollectionsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      PremiumGate(feature: PremiumFeature.collections, builder: (_) => const _Collections());
}

class _Collections extends StatefulWidget {
  const _Collections();
  @override
  State<_Collections> createState() => _CollectionsState();
}

class _CollectionsState extends State<_Collections> {
  final _search = TextEditingController();

  /// null = alle, 'star' = Lieblingspartien, sonst Ordner-ID.
  String? _filter;
  double? _score;
  int _shown = _page;
  static const _page = 30;

  CollectionService get _service => CollectionService.instance;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _match(GameRecord r, String q) {
    final m = _service.markOf(r.id);
    if (_filter == 'star' && !m.star) return false;
    if (_filter != null && _filter != 'star' && !m.folders.contains(_filter)) return false;
    if (_score != null && r.playerScore != _score) return false;
    if (q.isEmpty) return true;
    return [
      opponentLabel(r.settings),
      m.note,
      openingOf(r)?.name ?? '',
      dateLabel(r.endedAt),
      r.settings.whiteName ?? '',
      r.settings.blackName ?? '',
    ].any((s) => s.toLowerCase().contains(q));
  }

  void _reset(VoidCallback f) => setState(() {
        f();
        _shown = _page;
      });

  Future<void> _export(List<GameRecord> games) async {
    final text = games.map((g) => g.pgn.trim()).join('\n\n\n');
    final saved = saveTextFile(text, fileName: 'chessregent-partien.pgn');
    if (!saved) await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    final n = games.length;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved
          ? tx('$n ${n == 1 ? 'Partie' : 'Partien'} als Datei gespeichert.', '$n ${n == 1 ? 'game' : 'games'} saved as a file.')
          : tx('$n ${n == 1 ? 'Partie' : 'Partien'} kopiert.', '$n ${n == 1 ? 'game' : 'games'} copied.')),
    ));
  }

  Future<void> _folderMenu(GameFolder f) async {
    final name = await askText(context, title: tx('Ordner umbenennen', 'Rename folder'), initial: f.name, deleteLabel: tx('Ordner löschen', 'Delete folder'));
    if (name == null || !mounted) return;
    if (name.isEmpty) {
      final ok = await confirmRoyal(
        context,
        icon: Icons.delete_outline,
        title: tx('„${f.name}“ löschen?', 'Delete “${f.name}”?'),
        content: tx('Nur der Ordner verschwindet, deine Partien bleiben.', 'Only the folder is removed, your games stay.'),
        yesLabel: tx('Löschen', 'Delete'),
        noLabel: tx('Abbrechen', 'Cancel'),
        yesKey: const Key('folder_delete_confirm'),
      );
      if (!ok) return;
      _reset(() => _filter = null);
      await _service.removeFolder(f.id);
    } else {
      await _service.renameFolder(f.id, name);
    }
  }

  @override
  Widget build(BuildContext context) => RoyalScaffold(
        appBar: AppBar(title: Text(PremiumFeature.collections.title), centerTitle: true),
        child: ListenableBuilder(
          listenable: Listenable.merge([_service, AppData.instance]),
          builder: (context, _) {
            final all = AppData.instance.history;
            final q = _search.text.trim().toLowerCase();
            final games = [for (final r in all) if (_match(r, q)) r];
            final folder = _service.folders.where((f) => f.id == _filter).firstOrNull;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                TextField(
                  key: const Key('collections_search'),
                  controller: _search,
                  onChanged: (_) => _reset(() {}),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: tx('Gegner, Eröffnung oder Notiz suchen', 'Search opponent, opening or note'),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  ChoiceChip(
                    key: const Key('collection_all'),
                    label: Text(tx('Alle (${all.length})', 'All (${all.length})')),
                    selected: _filter == null,
                    onSelected: (_) => _reset(() => _filter = null),
                  ),
                  ChoiceChip(
                    key: const Key('collection_star'),
                    label: Text(tx('Lieblingspartien', 'Favourites')),
                    selected: _filter == 'star',
                    onSelected: (_) => _reset(() => _filter = 'star'),
                  ),
                  for (final f in _service.folders)
                    ChoiceChip(
                      key: Key('collection_${f.name}'),
                      label: Text('${f.name} (${_service.countIn(f.id, all)})'),
                      selected: _filter == f.id,
                      onSelected: (_) => _reset(() => _filter = f.id),
                    ),
                  ActionChip(
                    key: const Key('collection_new'),
                    avatar: Icon(Icons.create_new_folder_outlined, size: 18, color: AppColors.gold),
                    label: Text(tx('Neuer Ordner', 'New folder')),
                    onPressed: () async {
                      final n = await askText(context, title: tx('Neuer Ordner', 'New folder'));
                      if (n != null && n.isNotEmpty) await _service.addFolder(n);
                    },
                  ),
                ]),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (s, label) in [
                    (null, tx('Jedes Ergebnis', 'Any result')),
                    (1.0, tx('Siege', 'Wins')),
                    (0.5, tx('Remis', 'Draws')),
                    (0.0, tx('Niederlagen', 'Losses')),
                  ])
                    ChoiceChip(
                      key: Key('collection_score_$s'),
                      label: Text(label),
                      selected: _score == s,
                      onSelected: (_) => _reset(() => _score = s),
                    ),
                ]),
                const SizedBox(height: 14),
                Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(tx('${games.length} ${games.length == 1 ? 'Partie' : 'Partien'}', '${games.length} ${games.length == 1 ? 'game' : 'games'}'),
                      key: const Key('collections_count'),
                      style: TextStyle(color: AppColors.textMuted)),
                  if (games.isNotEmpty)
                    OutlinedButton.icon(
                      key: const Key('collections_export'),
                      icon: const Icon(Icons.download, size: 18),
                      label: Text(tx('Exportieren (PGN)', 'Export (PGN)')),
                      onPressed: () => _export(games),
                    ),
                  if (folder != null)
                    TextButton.icon(
                      key: const Key('folder_edit'),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(tx('Ordner bearbeiten', 'Edit folder')),
                      onPressed: () => _folderMenu(folder),
                    ),
                ]),
                const SizedBox(height: 12),
                if (games.isEmpty)
                  Text(
                    all.isEmpty
                        ? tx('Noch keine beendeten Partien.', 'No finished games yet.')
                        : tx('Hier ist noch nichts. Tippe bei einer Partie auf den Stern oder den Ordner, um sie zu merken.',
                            'Nothing here yet. Tap the star or the folder on a game to keep it.'),
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                for (final r in games.take(_shown)) ...[
                  _Tile(record: r),
                  const SizedBox(height: 10),
                ],
                if (games.length > _shown)
                  OutlinedButton(
                    key: const Key('collections_more'),
                    onPressed: () => setState(() => _shown += _page),
                    child: Text(tx('Mehr anzeigen', 'Show more')),
                  ),
              ],
            );
          },
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.record});
  final GameRecord record;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final service = CollectionService.instance;
    final m = service.markOf(r.id);
    final opening = openingOf(r)?.name;
    final folders = [for (final f in service.folders) if (m.folders.contains(f.id)) f.name];
    return LuxuryCard(
      key: Key('mark_${r.id}'),
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => GameReviewPage(record: r))),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${resultLabel(r)} · ${opponentLabel(r.settings)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            const SizedBox(height: 3),
            Text([dateLabel(r.endedAt), ?opening].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
            if (folders.isNotEmpty)
              Text(folders.join(', '), style: TextStyle(color: AppColors.gold, fontSize: 12.5)),
            if (m.note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(m.note, maxLines: 3, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13)),
            ],
          ]),
        ),
        IconButton(
          key: Key('star_${r.id}'),
          tooltip: tx('Lieblingspartie', 'Favourite'),
          color: AppColors.gold,
          icon: Icon(m.star ? Icons.star : Icons.star_border),
          onPressed: () => service.toggleStar(r.id),
        ),
        IconButton(
          key: Key('sort_${r.id}'),
          tooltip: tx('Ordner und Notiz', 'Folder and note'),
          color: AppColors.gold,
          icon: const Icon(Icons.create_new_folder_outlined),
          onPressed: () => openMarkSheet(context, r),
        ),
      ]),
    );
  }
}

/// Öffnet „Merken“ für eine Partie; ohne Premium die Erklärseite.
void openMarkSheet(BuildContext context, GameRecord record) {
  if (!ShopService.instance.premium) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CollectionsPage()));
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceLow,
    builder: (_) => _MarkSheet(record: record),
  );
}

class _MarkSheet extends StatefulWidget {
  const _MarkSheet({required this.record});
  final GameRecord record;
  @override
  State<_MarkSheet> createState() => _MarkSheetState();
}

class _MarkSheetState extends State<_MarkSheet> {
  final _service = CollectionService.instance;
  late final _note = TextEditingController(text: _service.markOf(widget.record.id).note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.record.id;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: ListenableBuilder(
          listenable: _service,
          builder: (context, _) {
            final m = _service.markOf(id);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(tx('Partie merken', 'Keep this game')),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  FilterChip(
                    key: const Key('sheet_star'),
                    label: Text(tx('Lieblingspartie', 'Favourite')),
                    selected: m.star,
                    onSelected: (_) => _service.toggleStar(id),
                  ),
                  for (final f in _service.folders)
                    FilterChip(
                      key: Key('sheet_folder_${f.name}'),
                      label: Text(f.name),
                      selected: m.folders.contains(f.id),
                      onSelected: (_) => _service.toggleFolder(id, f.id),
                    ),
                  ActionChip(
                    key: const Key('sheet_new_folder'),
                    avatar: Icon(Icons.add, size: 18, color: AppColors.gold),
                    label: Text(tx('Neuer Ordner', 'New folder')),
                    onPressed: () async {
                      final n = await askText(context, title: tx('Neuer Ordner', 'New folder'));
                      if (n == null || n.isEmpty) return;
                      final f = await _service.addFolder(n);
                      if (f != null && !_service.markOf(id).folders.contains(f.id)) {
                        await _service.toggleFolder(id, f.id);
                      }
                    },
                  ),
                ]),
                const SizedBox(height: 14),
                TextField(
                  key: const Key('sheet_note'),
                  controller: _note,
                  maxLines: 3,
                  maxLength: CollectionService.maxNote,
                  decoration: InputDecoration(labelText: tx('Deine Notiz', 'Your note')),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('sheet_done'),
                  onPressed: () {
                    _service.setNote(id, _note.text);
                    Navigator.of(context).pop();
                  },
                  child: Text(tx('Fertig', 'Done')),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Kleines Eingabefenster. null = abgebrochen, '' = [deleteLabel] gewählt.
Future<String?> askText(BuildContext context,
        {required String title, String initial = '', String? deleteLabel}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _AskText(title: title, initial: initial, deleteLabel: deleteLabel),
    );

class _AskText extends StatefulWidget {
  const _AskText({required this.title, required this.initial, this.deleteLabel});
  final String title, initial;
  final String? deleteLabel;
  @override
  State<_AskText> createState() => _AskTextState();
}

class _AskTextState extends State<_AskText> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _ok() {
    final t = _c.text.trim();
    if (t.isNotEmpty) Navigator.of(context).pop(t);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: TextField(
          key: const Key('ask_text'),
          controller: _c,
          autofocus: true,
          maxLength: CollectionService.maxFolderName,
          onSubmitted: (_) => _ok(),
        ),
        actions: [
          if (widget.deleteLabel != null)
            TextButton(
                key: const Key('ask_delete'),
                onPressed: () => Navigator.of(context).pop(''),
                child: Text(widget.deleteLabel!)),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tx('Abbrechen', 'Cancel'))),
          FilledButton(key: const Key('ask_ok'), onPressed: _ok, child: const Text('OK')),
        ],
      );
}
