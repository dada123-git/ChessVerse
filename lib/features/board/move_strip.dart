import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import 'chess_position.dart';
import '../../core/widgets/left_to_right.dart';

/// Zugliste in Notation, z. B. „1. e4 e5 2. Sf3“, als waagrechter Streifen.
///
/// Ohne [controller] scrollt der Streifen bei neuen Zügen selbst ans Ende.
class MoveStrip extends StatefulWidget {
  const MoveStrip({
    super.key,
    required this.moves,
    this.controller,
    this.emptyText,
  });

  final List<PlayedMove> moves;
  final ScrollController? controller;

  /// Text, solange noch kein Zug gespielt ist.
  final String? emptyText;

  @override
  State<MoveStrip> createState() => _MoveStripState();
}

class _MoveStripState extends State<MoveStrip> {
  ScrollController? _own;

  ScrollController get _controller =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void didUpdateWidget(MoveStrip old) {
    super.didUpdateWidget(old);
    if (widget.controller == null && widget.moves.length != old.moves.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _own;
        if (c == null || !c.hasClients || !mounted) return;
        c.animateTo(
          c.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moves = widget.moves;
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
      ),
      alignment: moves.isEmpty
          ? AlignmentDirectional.centerStart
          : Alignment.centerLeft,
      child: moves.isEmpty
          ? Text(
              widget.emptyText ??
                  tx(
                    'Tippe eine Figur an oder ziehe sie.',
                    'Tap a piece or drag it.',
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textMuted, fontSize: 14),
            )
          : LeftToRight(child: SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < moves.length; i++) ...[
                    if (i.isEven)
                      Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0 : 10),
                        child: Text(
                          '${i ~/ 2 + 1}.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        san(moves[i].notation),
                        style: TextStyle(
                          color: i == moves.length - 1
                              ? AppColors.gold
                              : AppColors.text,
                          fontSize: 15,
                          fontWeight: i == moves.length - 1
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )),
    );
  }
}

/// Zugliste als Tabelle (Nr. · Weiß · Schwarz) für breite Seitenleisten.
class MoveTable extends StatefulWidget {
  const MoveTable({super.key, required this.moves, this.height = 220});

  final List<PlayedMove> moves;
  final double height;

  @override
  State<MoveTable> createState() => _MoveTableState();
}

class _MoveTableState extends State<MoveTable> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(MoveTable old) {
    super.didUpdateWidget(old);
    if (widget.moves.length != old.moves.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients || !mounted) return;
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moves = widget.moves;
    final rows = (moves.length + 1) ~/ 2;
    TextStyle style(int i) => TextStyle(
      color: i == moves.length - 1 ? AppColors.gold : AppColors.text,
      fontWeight: i == moves.length - 1 ? FontWeight.w700 : FontWeight.w500,
      fontSize: 14,
    );
    return LeftToRight(child: Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
      ),
      child: moves.isEmpty
          ? Center(
              child: Text(
                tx('Noch keine Züge', 'No moves yet'),
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          : ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: rows,
              itemBuilder: (context, r) => Container(
                color: r.isOdd
                    ? AppColors.gold.withValues(alpha: 0.04)
                    : Colors.transparent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${r + 1}.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        san(moves[2 * r].notation),
                        style: style(2 * r),
                      ),
                    ),
                    Expanded(
                      child: 2 * r + 1 < moves.length
                          ? Text(
                              san(moves[2 * r + 1].notation),
                              style: style(2 * r + 1),
                            )
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
            ),
    ));
  }
}
