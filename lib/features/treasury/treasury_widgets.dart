/// Schatzkammer: Bildkarte eines Glanzzugs, Übersicht und Detailseite
/// mit „Teilen“ (Bild für WhatsApp, Instagram …).
library;

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../analysis/analysis_service.dart';
import '../analysis/open_analysis.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../profile/game_labels.dart';
import '../storage/app_data.dart';
import 'share_image.dart';
import 'treasury.dart';
import '../../core/widgets/left_to_right.dart';

// Feste Kartenfarben (Royal Luxury), unabhängig von Hell/Dunkel, damit
// geteilte Bilder immer gleich aussehen.
const _bg = Color(0xFF101114);
const _panel = Color(0xFF202126);
const _gold = Color(0xFFD4B477);
const _goldLight = Color(0xFFEBD9A8);
const _goldDeep = Color(0xFF9C7F45);
const _text = Color(0xFFF5F0E6);
const _muted = Color(0xFFB9B0A0);
const _light = Color(0xFFE3D3AE);
const _dark = Color(0xFF77634A);

Color gemColor(GemKind k) => switch (k) {
      GemKind.brilliant => const Color(0xFF7FD3E6),
      GemKind.mate => const Color(0xFFD9475A),
      GemKind.great => _gold,
    };

IconData gemIcon(GemKind k) => switch (k) {
      GemKind.brilliant => Icons.diamond_outlined,
      GemKind.mate => Icons.local_fire_department_outlined,
      GemKind.great => Icons.toll_outlined,
    };

/// Gegner kurz, z. B. „gegen Computer · Stufe 4“.
String gemOpponent(Gem g) {
  final s = g.record.settings;
  final n = s.opponentName;
  if (n != null && n.isNotEmpty) return tx('gegen $n', 'vs $n');
  final lv = s.computerLevel;
  if (lv != null) return tx('gegen Computer · Stufe $lv', 'vs computer · level $lv');
  return tx('online', 'online');
}

// ── Kleines Brett ohne Eingabe ──────────────────────────────────────────

class GemBoard extends StatelessWidget {
  const GemBoard({super.key, required this.gem, required this.size});
  final Gem gem;
  final double size;

  @override
  Widget build(BuildContext context) {
    final flipped = gem.record.settings.humanColor == PieceColor.black;
    final sq = size / 8;
    final hl = gemColor(gem.kind);
    final children = <Widget>[];
    for (var r = 0; r < 8; r++) {
      for (var f = 0; f < 8; f++) {
        final s = squareOf(flipped ? 7 - f : f, flipped ? r : 7 - r);
        final lightSq = (fileOf(s) + rankOf(s)).isOdd;
        final mark = s == gem.move.from || s == gem.move.to;
        final p = gem.after.pieceAt(s);
        children.add(Positioned(
          left: f * sq,
          top: r * sq,
          width: sq,
          height: sq,
          child: Container(
            color: lightSq ? _light : _dark,
            child: Stack(fit: StackFit.expand, children: [
              if (mark) ColoredBox(color: hl.withValues(alpha: s == gem.move.to ? 0.55 : 0.32)),
              if (p != null) PieceView(p, size: sq * 0.92),
            ]),
          ),
        ));
      }
    }
    return LeftToRight(child: SizedBox(
      width: size,
      height: size,
      child: Stack(children: [
        ...children,
        IgnorePointer(
          child: CustomPaint(
            size: Size(size, size),
            painter: _ArrowPainter(gem.move.from, gem.move.to, flipped,
                gem.kind == GemKind.great ? const Color(0xFFC98A1E) : hl),
          ),
        ),
      ]),
    ));
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.from, this.to, this.flipped, this.color);
  final int from;
  final int to;
  final bool flipped;
  final Color color;

  Offset _c(int s, double sq) {
    final f = flipped ? 7 - fileOf(s) : fileOf(s);
    final r = flipped ? rankOf(s) : 7 - rankOf(s);
    return Offset((f + 0.5) * sq, (r + 0.5) * sq);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sq = size.width / 8;
    final a = _c(from, sq), b = _c(to, sq);
    final d = b - a;
    if (d.distance < 1) return;
    final u = d / d.distance;
    final head = sq * 0.42;
    final end = b - u * head * 0.7;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = sq * 0.16
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(a, end, paint);
    final n = Offset(-u.dy, u.dx);
    final path = Path()
      ..moveTo(b.dx, b.dy)
      ..lineTo((end + n * head * 0.6 - u * head * 0.3).dx, (end + n * head * 0.6 - u * head * 0.3).dy)
      ..lineTo((end - n * head * 0.6 - u * head * 0.3).dx, (end - n * head * 0.6 - u * head * 0.3).dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(_ArrowPainter o) => o.from != from || o.to != to || o.flipped != flipped;
}

// ── Die Bildkarte (zum Teilen) ──────────────────────────────────────────

/// Bildkarte eines Glanzzugs, feste Größe 360 × 480 (wird beim Teilen
/// mit 3-facher Auflösung als PNG gespeichert).
class GemCard extends StatelessWidget {
  const GemCard({super.key, required this.gem, this.playerName});
  final Gem gem;
  final String? playerName;

  static const width = 360.0;
  static const height = 480.0;

  @override
  Widget build(BuildContext context) {
    final c = gemColor(gem.kind);
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_panel, _bg],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _gold, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          child: DefaultTextStyle(
            style: const TextStyle(color: _text, fontSize: 13, decoration: TextDecoration.none),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const CrownMark(size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppInfo.name.toUpperCase(),
                    style: TextStyle(color: _gold, fontSize: 11, letterSpacing: AppText.tracking(2.6), fontWeight: FontWeight.w700),
                  ),
                ),
                Icon(gemIcon(gem.kind), color: c, size: 18),
                const SizedBox(width: 4),
                Text(gem.kind.gem.toUpperCase(),
                    style: TextStyle(color: c, fontSize: 11, letterSpacing: AppText.tracking(1.6), fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 10),
              Text(gem.kind.label.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 11, letterSpacing: AppText.tracking(2.4), fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(
                gem.notation,
                key: const Key('gem_notation'),
                textAlign: TextAlign.center,
                style: AppText.display(34, weight: 700, color: _goldLight),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _goldDeep,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [BoxShadow(color: c.withValues(alpha: 0.25), blurRadius: 24)],
                  ),
                  child: GemBoard(gem: gem, size: 296),
                ),
              ),
              const Spacer(),
              Text(
                playerName == null ? gemOpponent(gem) : '$playerName · ${gemOpponent(gem)}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _text, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                dateLabel(gem.record.endedAt).split(',').first,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _muted, fontSize: 11.5),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Übersicht ───────────────────────────────────────────────────────────

class TreasuryPage extends StatefulWidget {
  const TreasuryPage({super.key});

  @override
  State<TreasuryPage> createState() => _TreasuryPageState();
}

class _TreasuryPageState extends State<TreasuryPage> {
  GemKind? _filter;

  @override
  Widget build(BuildContext context) => RoyalScaffold(
        appBar: AppBar(title: Text(tx('Schatzkammer', 'Treasury'), style: AppText.display(20)), centerTitle: true),
        child: ListenableBuilder(
          listenable: Listenable.merge([AppData.instance, AnalysisService.instance]),
          builder: (context, _) {
            final all = collectGems(AppData.instance.history);
            final counts = countGems(all);
            final shown = _filter == null ? all : all.where((g) => g.kind == _filter).toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                PageHeader(
                  overline: tx('Deine Glanzzüge', 'Your finest moves'),
                  title: tx('Schatzkammer', 'Treasury'),
                  subtitle: tx(
                      'Deine besten Züge aus allen Partien. Tippe auf eine Karte, um sie als Bild zu teilen.',
                      'Your best moves from all games. Tap a card to share it as a picture.'),
                ),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  ChoiceChip(
                    key: const Key('gem_filter_all'),
                    label: Text(tx('Alle (${all.length})', 'All (${all.length})')),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                  for (final k in GemKind.values)
                    ChoiceChip(
                      key: Key('gem_filter_${k.name}'),
                      avatar: Icon(gemIcon(k), size: 16, color: gemColor(k)),
                      label: Text('${k.gem} (${counts[k]})'),
                      selected: _filter == k,
                      onSelected: (_) => setState(() => _filter = _filter == k ? null : k),
                    ),
                ]),
                const SizedBox(height: 18),
                if (all.isEmpty)
                  LuxuryCard(
                    key: const Key('treasury_empty'),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(tx('Noch leer', 'Still empty'), style: AppText.display(18)),
                      const SizedBox(height: 6),
                      Text(
                        tx('Spiel eine Partie gegen den Computer. Nach der automatischen Analyse landen '
                                'brillante Züge (Diamant), hervorragende Züge (Goldmünze) und dein Mattzug (Rubin) hier.',
                            'Play a game against the computer. After the automatic analysis, brilliant moves '
                                '(diamond), great moves (gold coin) and your checkmate (ruby) appear here.'),
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ]),
                  )
                else if (shown.isEmpty)
                  Text(tx('Davon hast du noch keine.', 'None of these yet.'),
                      style: TextStyle(color: AppColors.textMuted))
                else
                  LayoutBuilder(builder: (context, c) {
                    final cols = (c.maxWidth / 190).floor().clamp(2, 5);
                    const gap = 12.0;
                    final w = (c.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(spacing: gap, runSpacing: gap, children: [
                      for (final g in shown)
                        SizedBox(
                          width: w,
                          height: w * GemCard.height / GemCard.width,
                          child: GestureDetector(
                            key: Key('gem_${g.id}'),
                            onTap: () => Navigator.of(context)
                                .push(MaterialPageRoute<void>(builder: (_) => GemDetailPage(gem: g))),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: FittedBox(child: GemCard(gem: g)),
                            ),
                          ),
                        ),
                    ]);
                  }),
              ],
            );
          },
        ),
      );
}

// ── Detail mit Teilen ───────────────────────────────────────────────────

class GemDetailPage extends StatefulWidget {
  const GemDetailPage({super.key, required this.gem});
  final Gem gem;

  @override
  State<GemDetailPage> createState() => _GemDetailPageState();
}

class _GemDetailPageState extends State<GemDetailPage> {
  final _boundary = GlobalKey();
  bool _busy = false;

  String get _shareText => tx(
        'Mein Glanzzug in ${AppInfo.name}: ${widget.gem.notation} (${widget.gem.kind.label})',
        'My finest move in ${AppInfo.name}: ${widget.gem.notation} (${widget.gem.kind.label})',
      );

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    String msg;
    try {
      final ro = _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await ro.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = data!.buffer.asUint8List();
      final name = 'glanzzug-${widget.gem.moveNumber}.png';
      final r = await shareImage(bytes, fileName: name, text: _shareText);
      msg = switch (r) {
        ShareOutcome.shared => tx('Geteilt.', 'Shared.'),
        ShareOutcome.cancelled => '',
        ShareOutcome.downloaded =>
          tx('Bild gespeichert ($name). Du findest es in deinen Downloads.', 'Picture saved ($name). Find it in your downloads.'),
        ShareOutcome.unsupported || ShareOutcome.failed => await _copyText(),
      };
    } catch (_) {
      msg = await _copyText();
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (msg.isNotEmpty) messenger.showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<String> _copyText() async {
    await Clipboard.setData(ClipboardData(text: '$_shareText\nFEN: ${widget.gem.before.toFen()}'));
    return tx('Bild teilen geht hier nicht. Der Text wurde kopiert.', 'Sharing pictures is not possible here. The text was copied.');
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.gem;
    return RoyalScaffold(
      appBar: AppBar(title: Text(g.kind.gem, style: AppText.display(20)), centerTitle: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          LayoutBuilder(builder: (context, c) {
            final w = c.maxWidth.clamp(0.0, GemCard.width);
            return Center(
              child: SizedBox(
                width: w,
                height: w * GemCard.height / GemCard.width,
                child: FittedBox(
                  child: RepaintBoundary(
                    key: _boundary,
                    child: GemCard(gem: g, playerName: AppData.instance.profile.displayName),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Text(g.kind == GemKind.mate ? tx('Mit diesem Zug hast du mattgesetzt.', 'With this move you delivered checkmate.')
              : (g.explanation ?? ''), style: TextStyle(color: AppColors.textMuted), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          GoldButton(
            key: const Key('gem_share'),
            label: _busy ? tx('Einen Moment …', 'One moment …') : tx('Als Bild teilen', 'Share as picture'),
            icon: Icons.ios_share,
            onPressed: _share,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            key: const Key('gem_open_game'),
            onPressed: () => openRecordAnalysis(context, g.record),
            icon: Icon(Icons.analytics_outlined, color: AppColors.gold),
            label: Text(tx('Ganze Partie ansehen', 'View the whole game'), style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }
}
