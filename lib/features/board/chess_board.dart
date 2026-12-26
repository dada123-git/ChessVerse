import 'dart:math' show max;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../settings/app_settings.dart' show PieceMotion;
import '../sound/walk_sounds.dart';
import '../settings/board_themes.dart';
import '../settings/settings_service.dart';
import 'chess_position.dart';
import 'piece_walk.dart';
import '../../core/widgets/left_to_right.dart';

/// Interaktives Schachbrett: Figuren antippen oder ziehen.
///
/// Farben, Figurensatz, Koordinaten, Zug-Hinweise und Animationen kommen
/// aus den Einstellungen ([SettingsService]).
class ChessBoard extends StatefulWidget {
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
    this.moveCount,
    this.premove = const [],
    this.arrows = const [],
    this.marks = const {},
    this.turnedColor,
    this.turnAll = false,
    this.turnLabels = false,
    this.shadow = true,
    this.hurry = false,
    this.fallenKing,
  });

  /// Zeitnot: Figuren gleiten kurz, auch wenn „Laufen“ eingestellt ist.
  final bool hurry;

  /// Partie entschieden: Auf diesem Feld kippt der König um und bleibt liegen.
  final int? fallenKing;

  /// Wie lange die Figur bei [move] unterwegs ist (0 = keine Animation).
  /// [piece] ist die ziehende Figur.
  static Duration travelTime(BuildContext context, ChessMove move,
      {required PieceType? piece, bool hurry = false}) {
    final s = SettingsService.instance.value;
    if (!s.animations) return Duration.zero;
    if (hurry || !walks(context, piece)) return s.moveDuration;
    return walkDuration(
        walkPath(move.from, move.to).length - 1, s.walkTempo);
  }

  /// Läuft [piece] (statt zu gleiten)? „Bewegung reduzieren“ am Gerät hat
  /// Vorrang.
  static bool walks(BuildContext context, PieceType? piece) {
    final s = SettingsService.instance.value;
    return s.animations &&
        s.pieceMotion != PieceMotion.glide &&
        (!s.walkKnightOnly || piece == PieceType.knight) &&
        !MediaQuery.disableAnimationsOf(context);
  }

  /// Koordinaten (a–h, 1–8) auf dem Kopf (Tischmodus mit ganzem Brett).
  final bool turnLabels;

  /// ALLE Figuren stehen auf dem Kopf (Tischmodus / Figuren drehen).
  /// Zusammen mit [flipped] sieht das Brett dann für die Person auf der
  /// gegenüberliegenden Seite genau richtig herum aus.
  final bool turnAll;

  /// Tischmodus: Figuren dieser Farbe werden um 180° gedreht gezeichnet
  /// (Brett, Koordinaten und Felder bleiben, wie sie sind).
  final PieceColor? turnedColor;

  /// Schatten um das Brett. Aus bei Vorschau-Brettern, die ihn abschneiden.
  final bool shadow;

  /// Pfeile auf dem Brett (z. B. bester Zug in der Analyse).
  final List<BoardArrow> arrows;

  /// Farbig markierte Felder (Feld -> Farbe), z. B. Fehler in der Analyse.
  final Map<int, Color> marks;

  /// Vorschlag (z. B. bester Zug in der Analyse): Felder grün markiert.
  final ChessMove? hint;

  /// Vorgemerkter Zug (Von- und Zielfeld), rötlich markiert.
  final List<int> premove;

  final ChessPosition position;
  final int? selected;
  final ChessMove? lastMove;
  final bool flipped;

  /// false = Partie vorbei, Figuren lassen sich nicht mehr ziehen.
  final bool interactive;
  final void Function(int square) onSquareTap;
  final void Function(int square) onDragStart;
  final void Function(int from, int to) onDrop;

  /// Anzahl gespielter Züge. Steigt sie um genau 1, gleitet die gezogene
  /// Figur animiert ins Ziel (wenn Animationen an sind). Ohne Angabe: keine
  /// Animation.
  final int? moveCount;

  @override
  State<ChessBoard> createState() => _ChessBoardState();
}

/// Eine Figur, die gerade von [from] nach [to] gleitet.
class _Slide {
  const _Slide(this.piece, this.from, this.to,
      [this.path, this.occupied = const {}]);
  final Piece piece;
  final int from;
  final int to;

  /// Laufen: Felder auf dem Weg. null = direkt gleiten.
  final List<int>? path;

  /// Stellen auf dem Weg, an denen andere Figuren stehen.
  final Set<int> occupied;
}

class _ChessBoardState extends State<ChessBoard>
    with TickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this)
    ..addListener(_playSteps)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        _endSlides();
      }
    });

  /// Umkippender König (0 = steht, 1 = liegt).
  late final AnimationController _fall = AnimationController(vsync: this);
  Curve _fallCurve = Curves.bounceOut;

  late List<Piece?> _board;

  /// Laufen: geschlagene Figur (Feld, Figur) bleibt stehen, bis die
  /// ziehende Figur da ist.
  (int, Piece)? _victim;

  void _endSlides() => setState(() {
        _anim.stop();
        _slides = const [];
        _victim = null;
      });
  List<_Slide> _slides = const [];

  /// Zuletzt per Ziehen (Drag & Drop) abgelegter Zug: nicht nochmal animieren.
  (int, int)? _dropped;

  @override
  void initState() {
    super.initState();
    _board = _snapshot(widget.position);
    if (widget.fallenKing != null) _fall.value = 1;
  }

  static List<Piece?> _snapshot(ChessPosition p) =>
      List<Piece?>.generate(64, p.pieceAt);

  ChessPosition get position => widget.position;
  int? get selected => widget.selected;
  ChessMove? get lastMove => widget.lastMove;
  ChessMove? get hint => widget.hint;
  bool get flipped => widget.flipped;
  bool get interactive => widget.interactive;
  List<int> get premove => widget.premove;

  @override
  void didUpdateWidget(ChessBoard old) {
    super.didUpdateWidget(old);
    _updateFall(old);
    // Nur neu bauen (z. B. Uhr tickt), Stellung unverändert: laufende
    // Animation nicht unterbrechen.
    if (old.moveCount == widget.moveCount &&
        old.lastMove == widget.lastMove &&
        identical(old.position, widget.position)) {
      return;
    }
    final before = _board;
    _board = _snapshot(widget.position);
    final move = widget.lastMove;
    final dropped = _dropped;
    _dropped = null;
    final duration = SettingsService.instance.value.moveDuration;
    final isNext = old.moveCount != null &&
        widget.moveCount != null &&
        widget.moveCount == old.moveCount! + 1;
    if (!isNext || move == null || duration == Duration.zero) {
      if (_slides.isNotEmpty) {
        _anim.stop();
        _slides = const [];
        _victim = null;
      }
      return;
    }
    _victim = null;
    if (dropped != null && dropped.$1 == move.from && dropped.$2 == move.to) {
      _anim.stop();
      _slides = const [];
      return; // Spieler hat die Figur selbst hingezogen
    }
    var slides = _slidesFor(move, before, _board);
    if (slides.isEmpty) return;
    final mover = before[move.from]?.type;
    final walk = !widget.hurry && ChessBoard.walks(context, mover);
    _steps = 0;
    if (walk) {
      slides = [
        for (final s in slides)
          // before: Der Bauer läuft als Bauer und wird erst am Ziel zur Dame.
          _walk(before[s.from] ?? s.piece, s.from, s.to, before),
      ];
      if (!move.isCastling) {
        final sq = move.isEnPassant
            ? squareOf(fileOf(move.to), rankOf(move.from))
            : move.to;
        final victim = before[sq];
        if (victim != null) _victim = (sq, victim);
      }
    }
    _slides = slides;
    _anim
      ..duration = ChessBoard.travelTime(context, move,
          piece: mover, hurry: widget.hurry)
      ..forward(from: 0);
  }

  static _Slide _walk(Piece piece, int from, int to, List<Piece?> before) {
    final path = walkPath(from, to, before);
    final jumps = piece.type == PieceType.knight &&
        SettingsService.instance.value.knightJumps;
    return _Slide(piece, from, to, path,
        jumps ? occupiedSteps(path, before) : const {});
  }

  /// Schon gehörte Schritte des laufenden Zuges.
  int _steps = 0;

  /// Bei jedem Aufsetzen ein Schritt-Klang (Rochade: nur der König).
  void _playSteps() {
    if (_slides.isEmpty) return;
    final slide = _slides.first;
    final path = slide.path;
    if (path == null) return;
    final n = footfalls(path, _anim.value, occupied: slide.occupied);
    if (n <= _steps) return;
    _steps = n;
    WalkSounds.instance.step(slide.piece.type, n);
  }

  /// König umkippen lassen, sobald der letzte Zug angekommen ist.
  void _updateFall(ChessBoard old) {
    if (old.fallenKing == widget.fallenKing) return;
    if (widget.fallenKing == null) {
      _fall.value = 0;
      return;
    }
    final s = SettingsService.instance.value;
    if (!s.animations || !s.gameShow || MediaQuery.disableAnimationsOf(context)) {
      _fall.value = 1;
      return;
    }
    final m = widget.lastMove;
    final wait = m == null || old.moveCount == widget.moveCount
        ? 0
        : ChessBoard.travelTime(context, m,
                piece: widget.position.pieceAt(m.to)?.type, hurry: widget.hurry)
            .inMilliseconds;
    const fallMs = 650;
    _fallCurve =
        Interval(wait / (wait + fallMs), 1, curve: Curves.bounceOut);
    _fall
      ..duration = Duration(milliseconds: wait + fallMs)
      ..forward(from: 0);
  }

  /// Welche Figuren bewegen sich bei [m]? (Rochade: König und Turm.)
  static List<_Slide> _slidesFor(
      ChessMove m, List<Piece?> before, List<Piece?> after) {
    final mover = before[m.from];
    if (mover == null) return const [];
    if (!m.isCastling) {
      final now = after[m.to];
      if (now == null || now.color != mover.color) return const [];
      return [_Slide(now, m.from, m.to)];
    }
    final r = rankOf(m.from);
    final kingTo = squareOf(m.castleKingSide ? 6 : 2, r);
    final rookTo = squareOf(m.castleKingSide ? 5 : 3, r);
    final slides = <_Slide>[];
    if (kingTo != m.from) slides.add(_Slide(mover, m.from, kingTo));
    for (var f = 0; f < 8; f++) {
      final sq = squareOf(f, r);
      final b = before[sq];
      final a = after[sq];
      if (sq != rookTo &&
          b != null &&
          b.type == PieceType.rook &&
          b.color == mover.color &&
          !(a != null && a.type == PieceType.rook && a.color == mover.color)) {
        final rook = after[rookTo];
        if (rook != null) slides.add(_Slide(rook, sq, rookTo));
        break;
      }
    }
    return slides;
  }

  @override
  void dispose() {
    _anim.dispose();
    _fall.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Eigene Zeichenebene: Uhr, Kommentare und Anzeigen daneben zeichnen
    // das Brett nicht jedes Mal mit neu.
    return LeftToRight(child: RepaintBoundary(
      // Antippen kürzt laufende Figuren ab und erreicht trotzdem das Feld.
      child: Listener(
        onPointerDown: (_) {
          if (_slides.any((s) => s.path != null)) _endSlides();
        },
        child: ListenableBuilder(
          listenable: SettingsService.instance,
          builder: (context, _) => _buildBoard(context),
        ),
      ),
    ));
  }

  Widget _buildBoard(BuildContext context) {
    final settings = SettingsService.instance;
    final theme = settings.board;
    final pieces = settings.pieceSet;
    final opts = settings.value;
    final targets = selected == null || !opts.showLegalMoves
        ? const <int>[]
        : position.legalTargets(selected!);
    final checkedKing = position.isInCheck(position.sideToMove)
        ? position.kingSquare(position.sideToMove)
        : null;

    // Auf dem Handy schmaler Goldrahmen, damit die Felder größer werden.
    return LayoutBuilder(builder: (context, box) => AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: EdgeInsets.all(box.maxWidth < 520 ? 2 : 5),
        decoration: BoxDecoration(
          gradient: AppColors.goldGradient,
          borderRadius: BorderRadius.circular(10),
          boxShadow: !widget.shadow ? null : [
            BoxShadow(
              color: AppColors.softShadow(0.55),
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
                  final hidden = {for (final sl in _slides) sl.to};
                  return Stack(
                    children: [
                      // Bretter mit Bild: ein Bild für alle Felder
                      if (theme.image != null)
                        Positioned.fill(child: BoardSurface(theme)),
                      Column(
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
                                    isTarget:
                                        targets.contains(_squareAt(row, col)),
                                    inCheck:
                                        checkedKing == _squareAt(row, col),
                                    theme: theme,
                                    pieces: pieces,
                                    showCoordinates: opts.showCoordinates,
                                    showLastMove: opts.showLastMove,
                                    contrast: opts.highContrast,
                                    hidden: hidden.contains(_squareAt(row, col)),
                                  ),
                              ],
                            ),
                        ],
                      ),
                      // Laufen: geschlagene Figur steht noch, bis sie am Ende
                      // der Bewegung verschwindet
                      if (_victim case (final sq, final piece))
                        Positioned(
                          left: _offsetOf(sq, size).dx,
                          top: _offsetOf(sq, size).dy,
                          width: size,
                          height: size,
                          child: IgnorePointer(
                            child: ScaleTransition(
                              scale: _victimScale,
                              child: PieceView(piece,
                                  size: size,
                                  pieceSet: pieces,
                                  turned: widget.turnAll || piece.color == widget.turnedColor),
                            ),
                          ),
                        ),
                      // Gleitende Figur(en) während der Zug-Animation
                      for (final sl in _slides)
                        if (sl.path case final path?)
                          _walker(sl, path, size, pieces)
                        else
                        AnimatedBuilder(
                          animation: _anim,
                          builder: (context, child) {
                            final t =
                                Curves.easeOutCubic.transform(_anim.value);
                            final a = _offsetOf(sl.from, size);
                            final b = _offsetOf(sl.to, size);
                            final o = Offset.lerp(a, b, t)!;
                            return Positioned(
                              left: o.dx,
                              top: o.dy,
                              width: size,
                              height: size,
                              child: child!,
                            );
                          },
                          child: IgnorePointer(
                            child: PieceView(sl.piece,
                                size: size,
                                pieceSet: pieces,
                                turned: widget.turnAll || sl.piece.color == widget.turnedColor),
                          ),
                        ),
                      for (final e in widget.marks.entries)
                        Positioned(
                          left: _offsetOf(e.key, size).dx,
                          top: _offsetOf(e.key, size).dy,
                          width: size,
                          height: size,
                          child: IgnorePointer(
                            child: ColoredBox(color: e.value.withValues(alpha: 0.38)),
                          ),
                        ),
                      if (widget.arrows.isNotEmpty)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              key: const Key('board_arrows'),
                              painter: _ArrowPainter([
                                for (final a in widget.arrows)
                                  (
                                    _offsetOf(a.from, size) + Offset(size / 2, size / 2),
                                    _offsetOf(a.to, size) + Offset(size / 2, size / 2),
                                    a.color,
                                  ),
                              ], size),
                            ),
                          ),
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
    ));
  }

  /// Bildschirm-Zeile/Spalte -> Feldnummer (berücksichtigt Brettdrehung).
  int _squareAt(int row, int col) =>
      flipped ? squareOf(7 - col, row) : squareOf(col, 7 - row);

  late final Animation<double> _victimScale = Tween(begin: 1.0, end: 0.0)
      .animate(CurvedAnimation(parent: _anim, curve: const Interval(0.75, 1)));

  /// Der gekippte König dreht sich um seine Mitte, damit er im Feld bleibt.
  Widget _maybeFallen(int sq, Widget view) => sq != widget.fallenKing
      ? view
      : AnimatedBuilder(
          key: const Key('fallen_king'),
          animation: _fall,
          builder: (context, child) => Transform.rotate(
              angle: 1.45 * _fallCurve.transform(_fall.value), child: child),
          child: view,
        );

  /// Laufende Figur mit Schatten. Alles dreht und streckt sich um die
  /// Standfläche, deshalb wirkt die Figur schwer und nicht wie ein Aufkleber.
  Widget _walker(_Slide slide, List<int> path, double size, PieceSet pieces) {
    final piece = slide.piece;
    final turned = widget.turnAll || piece.color == widget.turnedColor;
    final opts = SettingsService.instance.value;
    final figure = PieceView(piece, size: size, pieceSet: pieces);
    final shadow = Container(
      width: size * 0.66,
      height: size * 0.2,
      decoration: const ShapeDecoration(
          shape: OvalBorder(), color: Color(0x38000000)),
    );
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final p = walkPose(path, _anim.value,
            motion: opts.pieceMotion,
            swing: opts.walkSwing.factor,
            knight: piece.type == PieceType.knight,
            turns: opts.knightTurns,
            mirrored: flipped != turned,
            occupied: slide.occupied);
        return Positioned(
          key: const Key('walking_piece'),
          left: (flipped ? 7 - p.file : p.file) * size,
          top: (flipped ? p.rank : 7 - p.rank) * size,
          width: size,
          height: size,
          child: IgnorePointer(
            child: RotatedBox(
              quarterTurns: turned ? 2 : 0,
              child: Stack(clipBehavior: Clip.none, children: [
                // Je höher die Figur, desto kleiner der Schatten.
                if (opts.walkShadow) Positioned(
                  left: size * 0.17,
                  bottom: size * 0.02,
                  child: Transform.scale(scale: max(0.25, 1 - 1.4 * p.lift), child: shadow),
                ),
                Transform(
                  alignment: const Alignment(0, 0.84),
                  transform: Matrix4.translationValues(0, -p.lift * size, 0)
                    ..rotateZ(p.lean)
                    ..scaleByDouble(p.facing * (2 - p.stretch), p.stretch, 1, 1),
                  child: figure,
                ),
              ]),
            ),
          ),
        );
      },
    );
  }

  /// Linke obere Ecke eines Feldes auf dem Bildschirm.
  Offset _offsetOf(int sq, double size) {
    final col = flipped ? 7 - fileOf(sq) : fileOf(sq);
    final row = flipped ? rankOf(sq) : 7 - rankOf(sq);
    return Offset(col * size, row * size);
  }

  Widget _buildSquare(int sq, double size,
      {required int row,
      required int col,
      required bool isTarget,
      required bool inCheck,
      required BoardTheme theme,
      required PieceSet pieces,
      required bool showCoordinates,
      required bool showLastMove,
      required bool contrast,
      required bool hidden}) {
    final isLight = (fileOf(sq) + rankOf(sq)).isOdd;
    final piece = position.pieceAt(sq);
    final isLast = showLastMove &&
        lastMove != null &&
        (lastMove!.from == sq || lastMove!.to == sq);
    final isSelected = selected == sq;
    final labelColor = isLight ? theme.dark : theme.light;
    // Punkte/Ringe für Zielfelder: auf hellen Feldern dunkler, mit Kontrast kräftiger
    final dotColor = contrast
        ? const Color(0xFF1A1A1A)
        : Color.lerp(theme.dark, const Color(0xFF000000), 0.25)!;

    Widget content = Stack(
      children: [
        // Feldfarbe (bei Brettern mit Bild liegt das Bild darunter)
        if (theme.image == null) Positioned.fill(
          child: ColoredBox(
            color: isLight ? theme.light : theme.dark,
          ),
        ),
        // Letzter Zug
        if (isLast)
          Positioned.fill(
            child: ColoredBox(
                color: theme.lastMove.withValues(alpha: isLight ? 0.55 : 0.45)),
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
        // Vorgemerkter Zug
        if (premove.contains(sq))
          Positioned.fill(
            child: DecoratedBox(
              key: Key('premove_${squareName(sq)}'),
              decoration: BoxDecoration(
                color: const Color(0xFFC0604A).withValues(alpha: 0.5),
                border: Border.all(color: const Color(0xFF8E3B2C), width: 2),
              ),
            ),
          ),
        // Ausgewählte Figur
        if (isSelected)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF0DCA8).withValues(alpha: 0.55),
                border: Border.all(color: const Color(0xFFA8844A), width: 2),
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
        if (showCoordinates && col == 0)
          Positioned(
            left: 3,
            top: 2,
            child: RotatedBox(
                quarterTurns: widget.turnLabels ? 2 : 0,
                child: Text('${rankOf(sq) + 1}',
                    style: TextStyle(
                        color: labelColor,
                        fontSize: size * 0.17,
                        fontWeight: FontWeight.w700))),
          ),
        if (showCoordinates && row == 7)
          Positioned(
            right: 3,
            bottom: 1,
            child: RotatedBox(
                quarterTurns: widget.turnLabels ? 2 : 0,
                child: Text('abcdefgh'[fileOf(sq)],
                    style: TextStyle(
                        color: labelColor,
                        fontSize: size * 0.17,
                        fontWeight: FontWeight.w700))),
          ),
        // Figur
        if (piece != null)
          Positioned.fill(
            child: Draggable<int>(
              data: sq,
              maxSimultaneousDrags:
                  interactive && piece.color == position.sideToMove ? 1 : 0,
              onDragStarted: () => widget.onDragStart(sq),
              feedback: SizedBox(
                width: size * 1.15,
                height: size * 1.15,
                child: PieceView(piece,
                    size: size * 1.15,
                    lifted: true,
                    pieceSet: pieces,
                    turned: widget.turnAll || piece.color == widget.turnedColor),
              ),
              childWhenDragging: const SizedBox.shrink(),
              child: Opacity(
                opacity: hidden ? 0 : 1,
                child: _maybeFallen(sq, PieceView(piece,
                    size: size,
                    pieceSet: pieces,
                    turned: widget.turnAll || piece.color == widget.turnedColor)),
              ),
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
                          color: dotColor.withValues(alpha: 0.55),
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
                            color: dotColor.withValues(alpha: 0.6),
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
        onAcceptWithDetails: (d) {
          _dropped = (d.data, sq);
          widget.onDrop(d.data, sq);
        },
        builder: (context, candidates, _) => GestureDetector(
          key: Key('square_${squareName(sq)}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onSquareTap(sq),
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
                                color: const Color(0xFFF0DCA8), width: 3),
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
      {super.key,
      required this.size,
      this.lifted = false,
      this.pieceSet,
      this.turned = false});

  /// Um 180° gedreht (Tischmodus: Spieler sitzt gegenüber).
  final bool turned;

  final Piece piece;
  final double size;

  /// Figurensatz; ohne Angabe der aus den Einstellungen.
  final PieceSet? pieceSet;

  /// Figur wird gerade gezogen: etwas größer mit weichem Schatten.
  final bool lifted;

  /// Bild einer Figur im Satz [set]. Standard: „Celtic“ von Maurizio Monge
  /// (MIT-Lizenz), in den Royal-Luxury-Farben eingefärbt.
  /// Lizenzen: assets/pieces/LICENSE.txt und die Unterordner.
  static String assetFor(Piece piece, [PieceSet set = PieceSet.celtic]) {
    final c = piece.color == PieceColor.white ? 'w' : 'b';
    final t = switch (piece.type) {
      PieceType.king => 'K',
      PieceType.queen => 'Q',
      PieceType.rook => 'R',
      PieceType.bishop => 'B',
      PieceType.knight => 'N',
      PieceType.pawn => 'P',
    };
    return '${set.folder}/$c$t.${set.ext}';
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      assetFor(piece, pieceSet ?? SettingsService.instance.pieceSet),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );
    final view = Center(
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
    return turned ? RotatedBox(quarterTurns: 2, child: view) : view;
  }
}


/// Pfeil von [from] nach [to] (Felder 0–63).
class BoardArrow {
  const BoardArrow(this.from, this.to, this.color);
  final int from;
  final int to;
  final Color color;
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.arrows, this.square);
  final List<(Offset, Offset, Color)> arrows;
  final double square;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (a, b, color) in arrows) {
      final d = b - a;
      final len = d.distance;
      if (len < 1) continue;
      final u = d / len;
      final n = Offset(-u.dy, u.dx);
      final w = square * 0.16;
      final head = square * 0.42;
      final start = a + u * (square * 0.2);
      final neck = b - u * head;
      final path = Path()
        ..moveTo((start + n * (w / 2)).dx, (start + n * (w / 2)).dy)
        ..lineTo((neck + n * (w / 2)).dx, (neck + n * (w / 2)).dy)
        ..lineTo((neck + n * (head * 0.6)).dx, (neck + n * (head * 0.6)).dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo((neck - n * (head * 0.6)).dx, (neck - n * (head * 0.6)).dy)
        ..lineTo((neck - n * (w / 2)).dx, (neck - n * (w / 2)).dy)
        ..lineTo((start - n * (w / 2)).dx, (start - n * (w / 2)).dy)
        ..close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.78));
    }
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => true;
}
