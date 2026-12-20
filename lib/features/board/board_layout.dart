import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import 'chess_position.dart';
import 'move_strip.dart';

/// Wie das Brett angeordnet wird.
enum BoardLayoutMode {
  /// Hochformat (Handy): Brett über die volle Breite, alles darunter.
  portrait,

  /// Querformat (Handy quer, Tablet, PC): Brett links, Seitenleiste rechts.
  side,
}

/// Berechnet Brettgröße und Anordnung aus dem verfügbaren Platz.
///
/// Ziel: Das Brett ist immer quadratisch und so groß wie möglich. Auf dem
/// Handy im Hochformat nutzt es fast die ganze Breite.
class BoardLayout {
  const BoardLayout._(this.mode, this.boardSize, this.stripsBeside);

  /// Platz, der im Hochformat neben dem Brett sichtbar bleiben muss:
  /// Status und die zwei Spielerzeilen. Knöpfe und Zugverlauf darunter
  /// dürfen gescrollt werden (seit 0.84: Brett so breit wie möglich).
  static const double portraitReserve = 150;

  /// Rand links/rechts neben dem Brett im Hochformat (je Seite 2 px).
  static const double portraitMargin = 4;

  /// Seitenleiste im Querformat mindestens so breit.
  static const double sideMinWidth = 270;

  factory BoardLayout.of(BoxConstraints c) {
    final w = c.maxWidth;
    final h = c.maxHeight.isFinite ? c.maxHeight : 900.0;
    final landscape = w >= 600 && w > h * 1.1;
    if (landscape) {
      // Wenig Höhe (Handy quer): Spielerzeilen in die Seitenleiste,
      // damit das Brett die volle Höhe bekommt.
      final beside = h < 560;
      final byHeight = beside ? h - 12 : h - 2 * 46 - 34;
      final size = byHeight
          .clamp(200.0, (w - sideMinWidth - 28).clamp(200.0, 760.0))
          .toDouble();
      return BoardLayout._(BoardLayoutMode.side, size, beside);
    }
    final byWidth = w - portraitMargin;
    final byHeight = h - portraitReserve;
    final size = (byWidth < byHeight ? byWidth : byHeight)
        .clamp(220.0, 760.0)
        .toDouble();
    // Nie breiter als der Bildschirm (sehr kleine Geräte).
    return BoardLayout._(
      BoardLayoutMode.portrait,
      size > byWidth ? byWidth.clamp(120.0, 760.0).toDouble() : size,
      false,
    );
  }

  final BoardLayoutMode mode;

  /// Kantenlänge des Bretts samt Rahmen.
  final double boardSize;

  /// Nur Querformat: Spielerzeilen stehen in der Seitenleiste statt
  /// über/unter dem Brett.
  final bool stripsBeside;
}

/// Brettgröße im Hochformat: fast volle Breite, aber [reserve] Pixel Höhe
/// für alles andere frei lassen.
double narrowBoardSize(BoxConstraints c, {double reserve = 150}) {
  final byWidth = c.maxWidth - BoardLayout.portraitMargin;
  final h = c.maxHeight.isFinite ? c.maxHeight : 900.0;
  final byHeight = h - reserve;
  final size = (byWidth < byHeight ? byWidth : byHeight).clamp(220.0, 760.0);
  return size > byWidth ? byWidth.clamp(120.0, 760.0).toDouble() : size.toDouble();
}

/// Kleiner Knopf unter dem Brett: Symbol mit kurzer Beschriftung.
class BoardToolButton extends StatelessWidget {
  const BoardToolButton({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Goldener Hintergrund (z. B. „Remis annehmen“).
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.38,
      child: Tooltip(
        message: label,
        child: Material(
          color: highlight
              ? AppColors.gold.withValues(alpha: 0.22)
              : AppColors.surfaceHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: AppColors.gold),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reihe gleich breiter Bedienknöpfe.
class BoardToolRow extends StatelessWidget {
  const BoardToolRow({super.key, required this.tools});

  final List<Widget> tools;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < tools.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: tools[i]),
        ],
      ],
    );
  }
}

/// Hochformat: Status, Spieler oben, Brett, Spieler unten, Knöpfe,
/// ausklappbarer Zugverlauf.
class BoardPortraitLayout extends StatefulWidget {
  const BoardPortraitLayout({
    super.key,
    required this.layout,
    required this.board,
    required this.topStrip,
    required this.bottomStrip,
    required this.header,
    required this.moves,
    required this.tools,
    this.moveController,
    this.below = const [],
    this.underBoard = const [],
    this.emptyMovesText,
  });

  final BoardLayout layout;
  final Widget board;
  final Widget topStrip;
  final Widget bottomStrip;
  final List<Widget> header;
  final List<PlayedMove> moves;
  final List<Widget> tools;
  final ScrollController? moveController;

  /// Weitere Inhalte ganz unten (z. B. Chat).
  final List<Widget> below;

  /// Direkt unter dem Brett (z. B. Lernbereich des Trainers).
  final List<Widget> underBoard;
  final String? emptyMovesText;

  @override
  State<BoardPortraitLayout> createState() => _BoardPortraitLayoutState();
}

class _BoardPortraitLayoutState extends State<BoardPortraitLayout> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final size = widget.layout.boardSize;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 16),
      child: Center(
        child: SizedBox(
          width: size,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(children: widget.header),
              ),
              const SizedBox(height: 6),
              widget.topStrip,
              const SizedBox(height: 4),
              widget.board,
              const SizedBox(height: 4),
              widget.bottomStrip,
              ...widget.underBoard,
              const SizedBox(height: 8),
              if (widget.tools.isNotEmpty) BoardToolRow(tools: widget.tools),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: MoveStrip(
                      moves: widget.moves,
                      controller: widget.moveController,
                      emptyText: widget.emptyMovesText,
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    height: 42,
                    child: OutlinedButton(
                      key: const Key('moves_toggle'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(42, 42),
                      ),
                      onPressed: () => setState(() => _expanded = !_expanded),
                      child: Icon(
                        _expanded ? Icons.expand_less : Icons.list_alt,
                        size: 20,
                        semanticLabel: _expanded
                            ? tx('Zugliste schließen', 'Hide moves')
                            : tx('Zugliste öffnen', 'Show moves'),
                      ),
                    ),
                  ),
                ],
              ),
              if (_expanded) ...[
                const SizedBox(height: 6),
                MoveTable(
                  key: const Key('move_table_mobile'),
                  moves: widget.moves,
                  height: 220,
                ),
              ],
              ...widget.below,
            ],
          ),
        ),
      ),
    );
  }
}

/// Querformat: Brett links (volle Höhe), rechts Status, Zugliste, Knöpfe.
class BoardSideLayout extends StatelessWidget {
  const BoardSideLayout({
    super.key,
    required this.layout,
    required this.board,
    required this.topStrip,
    required this.bottomStrip,
    required this.header,
    required this.moves,
    required this.tools,
    this.moveTableKey,
    this.extra = const [],
  });

  final BoardLayout layout;
  final Widget board;
  final Widget topStrip;
  final Widget bottomStrip;
  final List<Widget> header;
  final List<PlayedMove> moves;
  final List<Widget> tools;
  final Key? moveTableKey;

  /// Zusätzliche Inhalte in der Seitenleiste unter den Knöpfen.
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final size = layout.boardSize;
    final beside = layout.stripsBeside;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: size,
            child: Column(
              children: [
                if (!beside) ...[topStrip, const SizedBox(height: 6)],
                board,
                if (!beside) ...[const SizedBox(height: 6), bottomStrip],
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              children: [
                if (beside) ...[topStrip, const SizedBox(height: 6)],
                ...header,
                const SizedBox(height: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => box.maxHeight >= 90
                        ? MoveTable(
                            key: moveTableKey,
                            moves: moves,
                            height: box.maxHeight,
                          )
                        : box.maxHeight >= 44
                        ? Align(
                            alignment: Alignment.topCenter,
                            child: MoveStrip(moves: moves),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 8),
                if (tools.isNotEmpty) BoardToolRow(tools: tools),
                ...extra,
                if (beside) ...[const SizedBox(height: 6), bottomStrip],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
