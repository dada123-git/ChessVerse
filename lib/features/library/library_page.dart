import 'package:material_ui/material_ui.dart';

import '../../core/widgets/royal_alert.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/menu_list_page.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/pgn_import.dart';
import '../board/chess_position.dart';
import '../home/showcase_widgets.dart';
import '../profile/game_labels.dart';
import '../profile/game_review_page.dart';
import '../storage/app_data.dart';
import 'library_content.dart';
import 'library_service.dart';
import 'library_widgets.dart';
import 'openings_page.dart';

/// Schachbibliothek: Übersicht.
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  static List<MenuEntry> get entries => [
    MenuEntry(
      tx('Eröffnungslexikon', 'Opening lexicon'),
      Icons.auto_stories_outlined,
      subtitle: tx(
        '${openings.length} Eröffnungen mit Idee und Brett',
        '${openings.length} openings with idea and board',
      ),
      page: (_) => const OpeningsPage(),
    ),
    MenuEntry(
      tx('Schachbegriffe', 'Chess terms'),
      Icons.translate,
      subtitle: tx(
        '${glossary.length} Begriffe einfach erklärt',
        '${glossary.length} terms explained simply',
      ),
      page: (_) => const GlossaryPage(),
    ),
    MenuEntry(
      tx('Klassische Partien', 'Classic games'),
      Icons.history_edu,
      subtitle: tx(
        'Berühmte Partien zum Nachspielen',
        'Famous games to replay',
      ),
      page: (_) => const ClassicGamesPage(),
    ),
    MenuEntry(
      tx('Mein Repertoire', 'My repertoire'),
      Icons.playlist_play,
      subtitle: tx(
        'Deine Eröffnungen als Weiß und Schwarz',
        'Your openings as White and Black',
      ),
      page: (_) => const RepertoirePage(),
    ),
    MenuEntry(
      tx('Favoriten und Notizen', 'Favourites and notes'),
      Icons.star_outline,
      subtitle: tx('Alles, was du dir gemerkt hast', 'Everything you saved'),
      page: (_) => const FavoritesPage(),
    ),
  ];

  /// Eröffnung des Tages (wechselt täglich).
  static Opening openingOfToday([DateTime? now]) {
    final d = now ?? DateTime.now();
    final day = DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime.utc(2026)).inDays;
    return openings[day.abs() % openings.length];
  }

  @override
  Widget build(BuildContext context) {
    final o = openingOfToday();
    return MenuListPage(
      overline: tx('Lernen', 'Learn'),
      title: tx('Bibliothek', 'Library'),
      subtitle: tx(
        'Nachschlagen, nachspielen, merken.',
        'Look up, replay, remember.',
      ),
      hero: HeroBanner(
        key: const Key('library_hero'),
        compactSide: true,
        overline: tx('Eröffnung des Tages', 'Opening of the day'),
        title: o.name,
        text: '${o.eco} · ${lineMovesLabel(o.moves)}',
        stats: [
          StatCell(
            Icons.auto_stories_outlined,
            '${openings.length}',
            tx('Eröffnungen', 'Openings'),
          ),
          StatCell(
            Icons.translate,
            '${glossary.length}',
            tx('Begriffe', 'Terms'),
          ),
          StatCell(
            Icons.history_edu,
            '${classicGames.length}',
            tx('Klassiker', 'Classics'),
          ),
        ],
        actions: [
          GhostButton(
            label: tx('Ansehen', 'Open'),
            icon: Icons.visibility_outlined,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => OpeningDetailPage(opening: o),
              ),
            ),
          ),
        ],
        side: MiniBoard(position: gameFromMoves(o.moves).position, size: 140),
      ),
      sectionTitle: tx('Bereiche', 'Sections'),
      entries: entries,
      footer: const [TipOfTheDayCard()],
    );
  }
}

// ---------------------------------------------------------------- Begriffe

class GlossaryPage extends StatefulWidget {
  const GlossaryPage({super.key});

  @override
  State<GlossaryPage> createState() => _GlossaryPageState();
}

class _GlossaryPageState extends State<GlossaryPage> {
  String _query = '';
  TermCategory? _category;
  final Set<String> _open = {};

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list =
        glossary.where((t) {
          if (_category != null && t.category != _category) return false;
          return q.isEmpty ||
              t.term.toLowerCase().contains(q) ||
              t.text.toLowerCase().contains(q);
        }).toList()..sort(
          (a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()),
        );
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Schachbegriffe', 'Chess terms'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          TextField(
            key: const Key('glossary_search'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: tx('Begriff suchen', 'Search a term'),
            ),
            onChanged: (t) => setState(() => _query = t),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: Text(tx('Alle', 'All')),
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
              for (final c in TermCategory.values)
                ChoiceChip(
                  key: Key('cat_${c.name}'),
                  label: Text(c.label),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            Text(
              tx('Nichts gefunden.', 'Nothing found.'),
              style: TextStyle(color: AppColors.textMuted),
            ),
          for (final t in list) ...[
            LuxuryCard(
              key: Key('term_${t.id}'),
              onTap: () => setState(
                () =>
                    _open.contains(t.id) ? _open.remove(t.id) : _open.add(t.id),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.term,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        t.category.label,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                      Icon(
                        _open.contains(t.id)
                            ? Icons.expand_less
                            : Icons.expand_more,
                        color: AppColors.gold,
                      ),
                    ],
                  ),
                  if (_open.contains(t.id) || q.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(t.text, key: Key('term_text_${t.id}')),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Klassiker

class ClassicGamesPage extends StatelessWidget {
  const ClassicGamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Klassische Partien', 'Classic games'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Text(
            tx(
              'Berühmte Partien aus der Schachgeschichte (gemeinfrei). Zum Nachspielen, '
                  'Analysieren und Weiterspielen.',
              'Famous games from chess history (public domain). Replay, analyse and play on.',
            ),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          for (final g in classicGames) ...[
            LuxuryCard(
              key: Key('classic_${g.id}'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ClassicGamePage(game: g),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gold.withValues(alpha: 0.10),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.5),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${g.year}',
                      style: AppText.display(14, weight: 700, color: AppColors.gold),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.title, style: AppText.display(17, weight: 700)),
                        Text(
                          '${g.white} – ${g.blackLabel} · ${g.eventLabel} · ${g.result}',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class ClassicGamePage extends StatelessWidget {
  const ClassicGamePage({super.key, required this.game});

  final ClassicGame game;

  @override
  Widget build(BuildContext context) {
    final g = gameFromMoves(game.pgn);
    return RoyalScaffold(
      appBar: AppBar(
        title: Text('${game.year}', style: AppText.display(20)),
        centerTitle: true,
        actions: [FavoriteButton(game.favoriteId)],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          PageHeader(
            overline: '${game.white} – ${game.blackLabel}',
            title: game.title,
            subtitle: game.story,
          ),
          const SizedBox(height: 16),
          MovesViewer(game: g, startAtEnd: false),
          const SizedBox(height: 16),
          LineActions(game: g, title: game.title),
          const SizedBox(height: 16),
          NoteCard(game.favoriteId),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Repertoire

class RepertoirePage extends StatefulWidget {
  const RepertoirePage({super.key});

  @override
  State<RepertoirePage> createState() => _RepertoirePageState();
}

class _RepertoirePageState extends State<RepertoirePage> {
  PieceColor _color = PieceColor.white;

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Mein Repertoire', 'My repertoire'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListenableBuilder(
        listenable: LibraryService.instance,
        builder: (context, _) {
          final lines = LibraryService.instance.linesFor(_color);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Text(
                tx(
                  'Sammle die Eröffnungen, die du spielen willst. Aus dem Lexikon '
                      'oder als eigene Zugfolge.',
                  'Collect the openings you want to play. From the lexicon or as your own moves.',
                ),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final c in PieceColor.values)
                    ChoiceChip(
                      key: Key('rep_tab_${c.name}'),
                      label: Text(
                        c == PieceColor.white
                            ? tx(
                                'Als Weiß (${LibraryService.instance.linesFor(c).length})',
                                'As White (${LibraryService.instance.linesFor(c).length})',
                              )
                            : tx(
                                'Als Schwarz (${LibraryService.instance.linesFor(c).length})',
                                'As Black (${LibraryService.instance.linesFor(c).length})',
                              ),
                      ),
                      selected: _color == c,
                      onSelected: (_) => setState(() => _color = c),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (lines.isEmpty)
                LuxuryCard(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: Column(
                    children: [
                      Icon(Icons.auto_stories_outlined,
                          size: 40, color: AppColors.gold.withValues(alpha: 0.8)),
                      const SizedBox(height: 8),
                      Text(
                        tx('Noch keine Zugfolgen.', 'No lines yet.'),
                        key: const Key('rep_empty'),
                        style: AppText.display(17, weight: 700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tx(
                          'Dein Repertoire sind die Eröffnungen, die du immer spielst. '
                              'Leg sie hier ab und übe sie gegen den Computer.',
                          'Your repertoire is the openings you always play. '
                              'Save them here and practise them against the computer.',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              for (final l in lines) ...[
                LuxuryCard(
                  key: Key('line_${l.id}'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RepertoireLinePage(line: l),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        lineMovesLabel(l.moves),
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
              GoldButton(
                key: const Key('rep_new'),
                label: tx('Eigene Zugfolge', 'Own line'),
                icon: Icons.add,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => NewLinePage(color: _color),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.auto_stories_outlined),
                label: Text(
                  tx('Aus dem Eröffnungslexikon', 'From the opening lexicon'),
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const OpeningsPage()),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Neue Zugfolge eingeben (als Text, z. B. „1. e4 e5 2. Sf3“).
class NewLinePage extends StatefulWidget {
  const NewLinePage({super.key, required this.color});

  final PieceColor color;

  @override
  State<NewLinePage> createState() => _NewLinePageState();
}

class _NewLinePageState extends State<NewLinePage> {
  final _name = TextEditingController();
  final _moves = TextEditingController();
  late PieceColor _color = widget.color;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _moves.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(
        () =>
            _error = tx('Bitte einen Namen eingeben.', 'Please enter a name.'),
      );
      return;
    }
    try {
      final g = importGame(_moves.text).game;
      if (g.moves.isEmpty)
        throw ImportException(tx('Keine Züge gefunden.', 'No moves found.'));
    } on ImportException catch (e) {
      setState(() => _error = e.message);
      return;
    }
    await LibraryService.instance.addLine(_name.text, _color, _moves.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Eigene Zugfolge', 'Own line'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          TextField(
            key: const Key('line_name'),
            controller: _name,
            decoration: InputDecoration(labelText: tx('Name', 'Name')),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('line_moves'),
            controller: _moves,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: tx('Züge', 'Moves'),
              hintText: tx(
                'z. B. 1. e4 e5 2. Sf3 Sc6 3. Lc4',
                'e.g. 1. e4 e5 2. Nf3 Nc6 3. Bc4',
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tx(
              'Deutsche (S, L, T, D) oder englische Buchstaben (N, B, R, Q) gehen beide.',
              'German (S, L, T, D) or English letters (N, B, R, Q) both work.',
            ),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final c in PieceColor.values)
                ChoiceChip(
                  key: Key('line_color_${c.name}'),
                  label: Text(
                    c == PieceColor.white
                        ? tx('Ich spiele Weiß', 'I play White')
                        : tx('Ich spiele Schwarz', 'I play Black'),
                  ),
                  selected: _color == c,
                  onSelected: (_) => setState(() => _color = c),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              key: const Key('line_error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          GoldButton(
            key: const Key('line_save'),
            label: tx('Speichern', 'Save'),
            icon: Icons.check,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class RepertoireLinePage extends StatelessWidget {
  const RepertoireLinePage({super.key, required this.line});

  final RepertoireLine line;

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmRoyal(
      context,
      icon: Icons.delete_outline,
      title: tx('Zugfolge löschen?', 'Delete this line?'),
      content: line.name,
      yesLabel: tx('Löschen', 'Delete'),
      noLabel: tx('Abbrechen', 'Cancel'),
      yesKey: const Key('line_delete_ok'),
    );
    if (ok != true) return;
    await LibraryService.instance.removeLine(line.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final g = gameFromMoves(line.moves);
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(line.name, style: AppText.display(20)),
        centerTitle: true,
        actions: [
          FavoriteButton(line.favoriteId),
          IconButton(
            key: const Key('line_delete'),
            tooltip: tx('Löschen', 'Delete'),
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Text(
            line.color == PieceColor.white
                ? tx('Du spielst Weiß', 'You play White')
                : tx('Du spielst Schwarz', 'You play Black'),
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          MovesViewer(game: g, flipped: line.color == PieceColor.black),
          const SizedBox(height: 16),
          LineActions(game: g, title: line.name, human: line.color),
          const SizedBox(height: 16),
          NoteCard(line.favoriteId),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Favoriten

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(
          tx('Favoriten und Notizen', 'Favourites and notes'),
          style: AppText.display(20),
        ),
        centerTitle: true,
      ),
      child: ListenableBuilder(
        listenable: LibraryService.instance,
        builder: (context, _) {
          final lib = LibraryService.instance;
          final items = <_SavedItem>[];
          final ids = {...lib.favorites, ...lib.notes.keys};
          for (final id in ids) {
            final item = _SavedItem.resolve(id);
            if (item != null) items.add(item);
          }
          items.sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Text(
                tx(
                  'Tippe in Eröffnungen, Partien oder deinem Verlauf auf den Stern, um sie hier zu sammeln.',
                  'Tap the star in openings, games or your history to collect them here.',
                ),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 14),
              if (items.isEmpty)
                Text(
                  tx('Noch nichts gespeichert.', 'Nothing saved yet.'),
                  key: const Key('fav_empty'),
                  style: TextStyle(color: AppColors.textMuted),
                ),
              for (final it in items) ...[
                LuxuryCard(
                  key: Key('saved_${it.id}'),
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: it.page)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(it.icon, color: AppColors.gold),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              it.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (lib.note(it.id).isNotEmpty)
                              Text(
                                '📝 ${lib.note(it.id)}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12.5,
                                ),
                              )
                            else
                              Text(
                                it.kind,
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (lib.isFavorite(it.id))
                        Icon(Icons.star, color: AppColors.gold, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SavedItem {
  _SavedItem(this.id, this.title, this.kind, this.icon, this.page);

  final String id;
  final String title;
  final String kind;
  final IconData icon;
  final WidgetBuilder page;

  static _SavedItem? resolve(String id) {
    final i = id.indexOf(':');
    if (i < 0) return null;
    final type = id.substring(0, i);
    final key = id.substring(i + 1);
    switch (type) {
      case 'opening':
        final o = openingById(key);
        if (o == null) return null;
        return _SavedItem(
          id,
          o.name,
          tx('Eröffnung', 'Opening'),
          Icons.auto_stories_outlined,
          (_) => OpeningDetailPage(opening: o),
        );
      case 'classic':
        final g = classicById(key);
        if (g == null) return null;
        return _SavedItem(
          id,
          g.title,
          tx('Klassische Partie', 'Classic game'),
          Icons.history_edu,
          (_) => ClassicGamePage(game: g),
        );
      case 'line':
        final l = LibraryService.instance.repertoire
            .where((l) => l.id == key)
            .firstOrNull;
        if (l == null) return null;
        return _SavedItem(
          id,
          l.name,
          tx('Repertoire', 'Repertoire'),
          Icons.playlist_play,
          (_) => RepertoireLinePage(line: l),
        );
      case 'game':
        final r = AppData.instance.history
            .where((r) => r.id == key)
            .firstOrNull;
        if (r == null) return null;
        return _SavedItem(
          id,
          '${resultLabel(r)} · ${dateLabel(r.endedAt)}',
          tx('Eigene Partie', 'Own game'),
          Icons.person_outline,
          (_) => GameReviewPage(record: r),
        );
    }
    return null;
  }
}
