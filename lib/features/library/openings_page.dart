import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/game_analysis_page.dart';
import '../flashcards/flashcards.dart';
import '../flashcards/flashcards_page.dart';
import '../analysis/pgn_import.dart';
import '../board/chess_position.dart';
import '../coach/practice_page.dart';
import 'library_content.dart';
import 'library_service.dart';
import 'library_widgets.dart';

/// Zugfolge als Partie (wirft nie: Inhalte sind getestet, eigene Zeilen geprüft).
ChessGame gameFromMoves(String moves) {
  try {
    return importGame(moves).game;
  } on ImportException {
    return ChessGame();
  }
}

/// Eröffnungslexikon mit Suche und Filter.
class OpeningsPage extends StatefulWidget {
  const OpeningsPage({super.key});

  @override
  State<OpeningsPage> createState() => _OpeningsPageState();
}

class _OpeningsPageState extends State<OpeningsPage> {
  String _query = '';
  OpeningFamily? _family;
  bool _beginner = false;

  List<Opening> get _filtered {
    final q = _query.trim().toLowerCase();
    return openings.where((o) {
      if (_family != null && o.family != _family) return false;
      if (_beginner && !o.beginner) return false;
      if (q.isEmpty) return true;
      return o.name.toLowerCase().contains(q) ||
          o.eco.toLowerCase().contains(q) ||
          o.moves.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return RoyalScaffold(
      appBar: AppBar(
          title: Text(tx('Eröffnungslexikon', 'Opening lexicon'), style: AppText.display(20)),
          centerTitle: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          TextField(
            key: const Key('opening_search'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: tx('Name, ECO-Code oder Züge', 'Name, ECO code or moves'),
            ),
            onChanged: (t) => setState(() => _query = t),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 6, children: [
            ChoiceChip(
              label: Text(tx('Alle', 'All')),
              selected: _family == null,
              onSelected: (_) => setState(() => _family = null),
            ),
            for (final f in OpeningFamily.values)
              ChoiceChip(
                key: Key('family_${f.name}'),
                label: Text(f.label),
                selected: _family == f,
                onSelected: (_) => setState(() => _family = f),
              ),
            FilterChip(
              key: const Key('opening_beginner'),
              label: Text(tx('Für Einsteiger', 'For beginners')),
              selected: _beginner,
              onSelected: (v) => setState(() => _beginner = v),
            ),
          ]),
          const SizedBox(height: 14),
          Text(tx('${list.length} Eröffnungen', '${list.length} openings'),
              key: const Key('opening_count'),
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          const SizedBox(height: 8),
          for (final o in list) ...[
            LuxuryCard(
              key: Key('opening_${o.id}'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => OpeningDetailPage(opening: o))),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                SizedBox(
                  width: 44,
                  child: Text(o.eco, style: AppText.display(15, weight: 700)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(lineMovesLabel(o.moves),
                          style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                    ],
                  ),
                ),
                ListenableBuilder(
                  listenable: LibraryService.instance,
                  builder: (_, _) => LibraryService.instance.isFavorite(o.favoriteId)
                      ? Icon(Icons.star, color: AppColors.gold, size: 18)
                      : const SizedBox.shrink(),
                ),
              ]),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// Zugfolge mit den Figurenbuchstaben der gewählten Sprache.
String lineMovesLabel(String moves) {
  if (AppStrings.current.pieceLetters == 'KQRBN') return ltr(moves);
  final g = gameFromMoves(moves);
  final b = StringBuffer();
  for (var i = 0; i < g.moves.length; i++) {
    if (i.isEven) b.write('${i ~/ 2 + 1}. ');
    b.write('${san(g.moves[i].notation)} ');
  }
  return ltr(b.toString().trim());
}

/// Brett und Zugfolge öffnen: Analyse oder gegen den Computer weiterspielen.
class LineActions extends StatelessWidget {
  const LineActions({super.key, required this.game, required this.title, this.human});

  final ChessGame game;
  final String title;
  final PieceColor? human;

  @override
  Widget build(BuildContext context) {
    final end = game.position;
    return Wrap(spacing: 10, runSpacing: 10, children: [
      GoldButton(
        key: const Key('line_practice'),
        label: tx('Ab hier gegen den Computer', 'Play on vs the computer'),
        icon: Icons.smart_toy_outlined,
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => PracticePage(
            start: end,
            title: title,
            human: human ?? end.sideToMove,
            intro: tx('Spiele die Stellung gegen den Computer weiter.',
                'Play the position on against the computer.'),
          ),
        )),
      ),
      OutlinedButton.icon(
        key: const Key('line_analyse'),
        icon: const Icon(Icons.analytics_outlined),
        label: Text(tx('Analysieren', 'Analyse')),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => GameAnalysisPage(
            id: 'library-${title.hashCode}',
            game: game,
            subtitle: title,
            persist: false,
          ),
        )),
      ),
    ]);
  }
}

class OpeningDetailPage extends StatelessWidget {
  const OpeningDetailPage({super.key, required this.opening});

  final Opening opening;

  Future<void> _addToRepertoire(BuildContext context) async {
    final color = await showDialog<PieceColor>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tx('Ins Repertoire', 'Add to repertoire')),
        content: Text(tx('Mit welcher Farbe spielst du diese Eröffnung?',
            'Which colour do you play this opening with?')),
        actions: [
          TextButton(
              key: const Key('rep_white'),
              onPressed: () => Navigator.pop(ctx, PieceColor.white),
              child: Text(tx('Weiß', 'White'))),
          TextButton(
              key: const Key('rep_black'),
              onPressed: () => Navigator.pop(ctx, PieceColor.black),
              child: Text(tx('Schwarz', 'Black'))),
        ],
      ),
    );
    if (color == null) return;
    await LibraryService.instance.addLine(opening.name, color, opening.moves);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tx('Zum Repertoire hinzugefügt.', 'Added to your repertoire.'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = gameFromMoves(opening.moves);
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(opening.eco, style: AppText.display(20)),
        centerTitle: true,
        actions: [FavoriteButton(opening.favoriteId)],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          PageHeader(overline: opening.family.label, title: opening.name, subtitle: opening.idea),
          const SizedBox(height: 16),
          MovesViewer(game: game),
          const SizedBox(height: 16),
          LineActions(game: game, title: opening.name),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('add_repertoire'),
            icon: const Icon(Icons.playlist_add),
            label: Text(tx('Zu meinem Repertoire', 'Add to my repertoire')),
            onPressed: () => _addToRepertoire(context),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('opening_flashcard'),
            icon: const Icon(Icons.style_outlined),
            label: Text(tx('Als Karteikarte üben', 'Practise as a flashcard')),
            onPressed: () {
              final card = allFlashcards().firstWhere((c) => c.id == opening.favoriteId);
              Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => FlashcardDrillPage(cards: [card])));
            },
          ),
          const SizedBox(height: 16),
          NoteCard(opening.favoriteId),
        ],
      ),
    );
  }
}
