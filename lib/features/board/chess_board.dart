import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'chess_position.dart';

/// Interaktives Schachbrett: Figuren antippen oder ziehen.
class ChessBoard extends StatelessWidget {
  const ChessBoard({
    super.key,
    required this.position,
    required this.selected,
    required this.lastMove,
    required this.onSquareTap,
    required this.onDragStart,
    required this.onDrop,
    this.flipped = false,
    this.interactive = true,
    this.hint,
  });

  /// Vorschlag (z. B. bester Zug in der Analyse): Felder grün markiert.
  final ChessMove? hint;

  final ChessPosition position;
  final int? selected;
  final ChessMove? lastMove;
  final bool flipped;

  /// false = Partie vorbei, Figuren lassen sich nicht mehr ziehen.
  final bool interactive;
  final void Function(int square) onSquareTap;
  final void Function(int square) onDragStart;
  final void Function(int from, int to) onDrop;

  @override
  Widget build(BuildContext context) {
    final targets =
        selected == null ? const <int>[] : position.legalTargets(selected!);
    final checkedKing = position.isInCheck(position.sideToMove)
        ? position.kingSquare(position.sideToMove)
        : null;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          gradient: AppColors.goldGradient,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.12),
              blurRadius: 40,
            ),
          ],
        ),
        child: Container(
          // feine dunkle Fuge zwischen Goldrahmen und Feldern
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2116),
            borderRadius: BorderRadius.circular(6),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Stack(children: [
              LayoutBuilder(
                builder: (context, c) {
                  final size = c.maxWidth / 8;
                  return Column(
                    children: [
                      for (var row = 0; row < 8; row++)
                        Row(
                          children: [
                            for (var col = 0; col < 8; col++)
                              _buildSquare(
                                _squareAt(row, col),
                                size,
                                row: row,
                                col: col,
                                isTarget: targets.contains(_squareAt(row, col)),
                                inCheck: checkedKing == _squareAt(row, col),
                              ),
                          ],
                        ),
                    ],
                  );
                },
              ),
              // Dezenter Lichtschimmer über dem ganzen Brett (wie poliert)
              const Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0x14FFFFFF),
                          Color(0x00FFFFFF),
                          Color(0x00000000),
                          Color(0x1A000000),
                        ],
                        stops: [0, 0.4, 0.6, 1],
                      ),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  /// Bildschirm-Zeile/Spalte -> Feldnummer (berücksichtigt Brettdrehung).
  int _squareAt(int row, int col) =>
      flipped ? squareOf(7 - col, row) : squareOf(col, 7 - row);

  Widget _buildSquare(int sq, double size,
      {required int row,
      required int col,
      required bool isTarget,
      required bool inCheck}) {
    final isLight = (fileOf(sq) + rankOf(sq)).isOdd;
    final piece = position.pieceAt(sq);
    final isLast =
        lastMove != null && (lastMove!.from == sq || lastMove!.to == sq);
    final isSelected = selected == sq;
    final labelColor = isLight ? AppColors.darkSquare : AppColors.lightSquare;

    Widget content = Stack(
      children: [
        // Feldfarbe
        Positioned.fill(
          child: ColoredBox(
            color: isLight ? AppColors.lightSquare : AppColors.darkSquare,
          ),
        ),
        // Letzter Zug
        if (isLast)
          Positioned.fill(
            child: ColoredBox(
                color: AppColors.gold.withValues(alpha: isLight ? 0.55 : 0.45)),
          ),
        // Vorschlag (Analyse)
        if (hint != null && (hint!.from == sq || hint!.to == sq))
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF4FA36B)
                    .withValues(alpha: hint!.to == sq ? 0.55 : 0.35),
                border: Border.all(
                    color: const Color(0xFF2E7D4F).withValues(alpha: 0.9),
                    width: 2),
              ),
            ),
          ),
        // Ausgewählte Figur
        if (isSelected)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.goldLight.withValues(alpha: 0.55),
                border: Border.all(color: AppColors.goldDeep, width: 2),
              ),
            ),
          ),
        // König im Schach
        if (inCheck)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(colors: [
                  const Color(0xFFE0452F).withValues(alpha: 0.85),
                  const Color(0xFFE0452F).withValues(alpha: 0.0),
                ]),
              ),
            ),
          ),
        // Koordinaten am Rand
        if (col == 0)
          Positioned(
            left: 3,
            top: 2,
            child: Text('${rankOf(sq) + 1}',
                style: TextStyle(
                    color: labelColor,
                    fontSize: size * 0.17,
                    fontWeight: FontWeight.w700)),
          ),
        if (row == 7)
          Positioned(
            right: 3,
            bottom: 1,
            child: Text('abcdefgh'[fileOf(sq)],
                style: TextStyle(
                    color: labelColor,
                    fontSize: size * 0.17,
                    fontWeight: FontWeight.w700)),
          ),
        // Figur
        if (piece != null)
          Positioned.fill(
            child: Draggable<int>(
              data: sq,
              maxSimultaneousDrags:
                  interactive && piece.color == position.sideToMove ? 1 : 0,
              onDragStarted: () => onDragStart(sq),
              feedback: SizedBox(
                width: size * 1.15,
                height: size * 1.15,
                child: PieceView(piece, size: size * 1.15, lifted: true),
              ),
              childWhenDragging: const SizedBox.shrink(),
              child: PieceView(piece, size: size),
            ),
          ),
        // Mögliche Zielfelder
        if (isTarget)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: piece == null
                    ? Container(
                        width: size * 0.3,
                        height: size * 0.3,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.goldDeep.withValues(alpha: 0.6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldDeep.withValues(alpha: 0.7),
                            width: size * 0.07,
                          ),
                        ),
                      ),
              ),
            ),
          ),
      ],
    );

    return SizedBox(
      width: size,
      height: size,
      child: DragTarget<int>(
        onWillAcceptWithDetails: (d) => position.isLegal(d.data, sq),
        onAcceptWithDetails: (d) => onDrop(d.data, sq),
        builder: (context, candidates, _) => GestureDetector(
          key: Key('square_${squareName(sq)}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => onSquareTap(sq),
          child: MouseRegion(
            cursor: interactive &&
                    (piece != null && piece.color == position.sideToMove ||
                        isTarget)
                ? SystemMouseCursors.click
                : MouseCursor.defer,
            child: candidates.isEmpty
                ? content
                : Stack(children: [
                    content,
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppColors.goldLight, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ]),
          ),
        ),
      ),
    );
  }
}

/// Darstellung einer Figur (Bild aus assets/pieces).
class PieceView extends StatelessWidget {
  const PieceView(this.piece,
      {super.key, required this.size, this.lifted = false});

  final Piece piece;
  final double size;

  /// Figur wird gerade gezogen: etwas größer mit weichem Schatten.
  final bool lifted;

  /// Figurensatz „Celtic“ von Maurizio Monge (MIT-Lizenz), in den
  /// Royal-Luxury-Farben eingefärbt. Siehe assets/pieces/LICENSE.txt.
  static String assetFor(Piece piece) {
    final c = piece.color == PieceColor.white ? 'w' : 'b';
    final t = switch (piece.type) {
      PieceType.king => 'K',
      PieceType.queen => 'Q',
      PieceType.rook => 'R',
      PieceType.bishop => 'B',
      PieceType.knight => 'N',
      PieceType.pawn => 'P',
    };
    return 'assets/pieces/$c$t.png';
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      assetFor(piece),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: lifted
            ? Stack(
                clipBehavior: Clip.none,
                children: [
                  // Schatten der angehobenen Figur
                  Positioned.fill(
                    top: size * 0.12,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(
                          sigmaX: size * 0.06, sigmaY: size * 0.06),
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                            Color(0x88000000), BlendMode.srcIn),
                        child: image,
                      ),
                    ),
                  ),
                  image,
                ],
              )
            : image,
      ),
    );
  }
}
