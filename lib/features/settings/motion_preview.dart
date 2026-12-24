import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../board/chess_board.dart';
import '../board/chess_position.dart';
import 'app_settings.dart';

/// Vorschau-Brett. Nach jeder Änderung an der Figuren-Bewegung und auf
/// „Vorführen“ ziehen Springer, Springer und Läufer nacheinander.
class MotionPreview extends StatefulWidget {
  const MotionPreview({super.key, required this.settings, this.demo});

  final AppSettings settings;

  /// Zählt hoch, wenn vorgeführt werden soll.
  final ValueNotifier<int>? demo;

  @override
  State<MotionPreview> createState() => MotionPreviewState();
}

class MotionPreviewState extends State<MotionPreview> {
  static const _show = [('g8', 'f6'), ('b1', 'c3'), ('f8', 'c5')];

  /// Beispielstellung (Italienische Partie).
  static final _example = ChessPosition.fromFen(
      'r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3');

  ChessPosition _position = _example;
  ChessMove _last = ChessMove(parseSquare('f1'), parseSquare('c4'));
  int _count = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.demo?.addListener(_start);
  }

  @override
  void dispose() {
    widget.demo?.removeListener(_start);
    _timer?.cancel();
    super.dispose();
  }

  static List<Object> _look(AppSettings s) => [
        s.animations, s.animationSpeed, s.pieceMotion, s.walkSwing, s.walkTempo, //
        s.walkKnightOnly, s.walkShadow, s.knightTurns, s.knightJumps,
        s.walkSound, s.walkVolume,
      ];

  @override
  void didUpdateWidget(MotionPreview old) {
    super.didUpdateWidget(old);
    if (!listEquals(_look(old.settings), _look(widget.settings))) _start();
  }

  void _start() {
    // Erst zurückstellen (Sprung um 2 = ohne Animation), dann ziehen.
    setState(() {
      _position = _example;
      _count += 2;
    });
    _timer?.cancel();
    // Kurz warten: Beim Schieben eines Reglers startet es nur einmal.
    _timer = Timer(const Duration(milliseconds: 250), () => _play(0));
  }

  void _play(int i) {
    if (!mounted || i >= _show.length) return;
    final from = parseSquare(_show[i].$1), to = parseSquare(_show[i].$2);
    final move = ChessMove(from, to);
    setState(() {
      _position = ChessPosition.fromFen(_position.toFen())..play(from, to);
      _last = move;
      _count++;
    });
    final travel = ChessBoard.travelTime(context, move,
        piece: _position.pieceAt(to)?.type);
    _timer = Timer(
        travel + const Duration(milliseconds: 250), () => _play(i + 1));
  }

  @override
  Widget build(BuildContext context) => ChessBoard(
        key: const Key('preview_board'),
        position: _position,
        selected: _count == 0 ? parseSquare('g8') : null,
        lastMove: _last,
        moveCount: _count,
        interactive: false,
        onSquareTap: (_) {},
        onDragStart: (_) {},
        onDrop: (_, _) {},
      );
}
