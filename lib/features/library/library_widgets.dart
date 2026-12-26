import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/left_to_right.dart';
import '../../core/widgets/luxury_card.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import 'library_service.dart';

/// Brett zum Nachspielen einer Zugfolge (Anfang, zurück, vor, Ende).
class MovesViewer extends StatefulWidget {
  const MovesViewer({super.key, required this.game, this.flipped = false, this.startAtEnd = true});

  final ChessGame game;
  final bool flipped;
  final bool startAtEnd;

  @override
  State<MovesViewer> createState() => _MovesViewerState();
}

class _MovesViewerState extends State<MovesViewer> {
  late int _ply = widget.startAtEnd ? widget.game.moves.length : 0;

  int get _max => widget.game.moves.length;

  void _go(int ply) => setState(() => _ply = ply.clamp(0, _max));

  String _moveText(int i) {
    final n = i ~/ 2 + 1;
    final white = widget.game.positions.first.sideToMove == PieceColor.white;
    final isWhiteMove = (i % 2 == 0) == white;
    final prefix = isWhiteMove ? '$n.' : (i == 0 ? '$n...' : '');
    return '$prefix${san(widget.game.moves[i].notation)}';
  }

  @override
  Widget build(BuildContext context) {
    final pos = widget.game.positions[_ply];
    final last = _ply == 0 ? null : widget.game.moves[_ply - 1].move;
    return LeftToRight(
        child: Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ChessBoard(
            key: const Key('viewer_board'),
            position: pos,
            selected: null,
            lastMove: last,
            moveCount: _ply,
            flipped: widget.flipped,
            interactive: false,
            onSquareTap: (_) {},
            onDragStart: (_) {},
            onDrop: (_, _) {},
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
                key: const Key('viewer_first'),
                onPressed: _ply > 0 ? () => _go(0) : null,
                icon: const Icon(Icons.first_page)),
            IconButton(
                key: const Key('viewer_prev'),
                onPressed: _ply > 0 ? () => _go(_ply - 1) : null,
                icon: const Icon(Icons.chevron_left)),
            SizedBox(
              width: 70,
              child: Text('$_ply / $_max',
                  key: const Key('viewer_ply'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted)),
            ),
            IconButton(
                key: const Key('viewer_next'),
                onPressed: _ply < _max ? () => _go(_ply + 1) : null,
                icon: const Icon(Icons.chevron_right)),
            IconButton(
                key: const Key('viewer_last'),
                onPressed: _ply < _max ? () => _go(_max) : null,
                icon: const Icon(Icons.last_page)),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (var i = 0; i < _max; i++)
              InkWell(
                onTap: () => _go(i + 1),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: i + 1 == _ply ? AppColors.gold.withValues(alpha: 0.25) : null,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(_moveText(i), style: const TextStyle(fontSize: 13)),
                ),
              ),
          ],
        ),
      ],
    ));
  }
}

/// Stern zum Merken als Favorit.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LibraryService.instance,
      builder: (context, _) {
        final fav = LibraryService.instance.isFavorite(id);
        return IconButton(
          key: const Key('favorite_button'),
          tooltip: fav ? tx('Aus Favoriten entfernen', 'Remove from favourites')
              : tx('Als Favorit merken', 'Add to favourites'),
          onPressed: () => LibraryService.instance.toggleFavorite(id),
          icon: Icon(fav ? Icons.star : Icons.star_border, color: AppColors.gold),
        );
      },
    );
  }
}

/// Eigene Notiz zu einer Eröffnung, Partie oder Zugfolge. Speichert beim Tippen.
class NoteCard extends StatefulWidget {
  const NoteCard(this.id, {super.key});

  final String id;

  @override
  State<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard> {
  late final _controller = TextEditingController(text: LibraryService.instance.note(widget.id));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: TextField(
        key: const Key('note_field'),
        controller: _controller,
        minLines: 2,
        maxLines: 6,
        decoration: InputDecoration(
          border: InputBorder.none,
          labelText: tx('Meine Notiz', 'My note'),
          hintText: tx('Was willst du dir merken?', 'What do you want to remember?'),
        ),
        onChanged: (t) => LibraryService.instance.setNote(widget.id, t),
      ),
    );
  }
}
