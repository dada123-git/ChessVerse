/// Eröffnungs-Karteikarten: Übersicht und Übung.
library;

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../coach/coach_analyst.dart' show moveWords;
import '../library/library_service.dart';
import '../library/openings_page.dart' show gameFromMoves;
import '../sound/sound_service.dart';
import 'flashcards.dart';

/// Übersicht: fällige Karten, Fächer, Start der Übung.
class FlashcardsPage extends StatelessWidget {
  const FlashcardsPage({super.key, this.now});

  /// Nur für Tests: fester „Heute“-Zeitpunkt.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Karteikarten', 'Flashcards'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge([FlashcardService.instance, LibraryService.instance]),
        builder: (context, _) {
          final svc = FlashcardService.instance;
          final today = now ?? DateTime.now();
          final all = allFlashcards();
          final session = svc.session(all, today);
          final due = svc.dueCount(all, today);
          final fresh = min(kNewPerSession, svc.newCount(all));
          final boxes = svc.boxCounts(all);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              PageHeader(
                overline: tx('Eröffnungs-Trainer', 'Opening trainer'),
                title: tx('Eröffnungs-Karteikarten', 'Opening flashcards'),
                subtitle: tx(
                    'Lerne Eröffnungen wie Vokabeln: Du spielst die Züge deiner Seite, die Gegenseite zieht von selbst. '
                        'Was du kannst, kommt seltener dran, was du vergisst, öfter.',
                    'Learn openings like vocabulary: you play your side\'s moves, the other side moves by itself. '
                        'What you know comes up less often, what you forget more often.'),
              ),
              const SizedBox(height: 16),
              LuxuryCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.isEmpty
                          ? tx('Für heute alles gelernt!', 'All done for today!')
                          : tx('Heute: $due fällig, $fresh neu', 'Today: $due due, $fresh new'),
                      key: const Key('fc_today'),
                      style: AppText.display(20),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tx('${svc.knownCount(all)} von ${all.length} Eröffnungen sitzen schon (ab Fach 3).',
                          '${svc.knownCount(all)} of ${all.length} openings are already known (box 3 and up).'),
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 14),
                    _BoxBar(counts: boxes),
                    const SizedBox(height: 16),
                    if (session.isNotEmpty)
                      GoldButton(
                        key: const Key('fc_start'),
                        label: tx('Jetzt üben (${session.length} Karten)', 'Practise now (${session.length} cards)'),
                        icon: Icons.style_outlined,
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => FlashcardDrillPage(cards: session, now: now),
                        )),
                      )
                    else
                      Text(
                        tx('Morgen warten wieder Karten auf dich.', 'More cards are waiting for you tomorrow.'),
                        style: TextStyle(color: AppColors.gold),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(tx('So funktioniert es', 'How it works'), style: AppText.overline()),
              const SizedBox(height: 8),
              Text(
                tx('Fach 1: heute · Fach 2: morgen · Fach 3: in 3 Tagen · Fach 4: in 7 Tagen · Fach 5: in 14 Tagen. '
                    'Gewusst = ein Fach weiter. Ein Fehler = zurück in Fach 1.\n'
                    'Eigene Zugfolgen aus deinem Repertoire (Bibliothek) kommen automatisch als Karten dazu.',
                    'Box 1: today · box 2: tomorrow · box 3: in 3 days · box 4: in 7 days · box 5: in 14 days. '
                    'Known = one box up. A mistake = back to box 1.\n'
                    'Your own lines from your repertoire (library) become cards automatically.'),
                style: TextStyle(color: AppColors.textMuted, height: 1.4),
              ),
              const SizedBox(height: 18),
              Text(tx('Alle Karten', 'All cards'), style: AppText.overline()),
              const SizedBox(height: 8),
              for (final c in all) _CardRow(card: c, now: today),
            ],
          );
        },
      ),
    );
  }
}

class _BoxBar extends StatelessWidget {
  const _BoxBar({required this.counts});
  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < counts.length; i++)
          Expanded(
            child: Container(
              key: Key('fc_box_${i + 1}'),
              margin: EdgeInsets.only(right: i == counts.length - 1 ? 0 : 6),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.08 + 0.06 * i),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
              ),
              child: Column(
                children: [
                  Text('${counts[i]}', style: AppText.display(18)),
                  Text(tx('Fach ${i + 1}', 'Box ${i + 1}'),
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.card, required this.now});
  final Flashcard card;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = FlashcardService.instance.stateOf(card.id);
    final status = s == null
        ? tx('neu', 'new')
        : tx('Fach ${s.box} · wieder ${FlashcardService.nextText(s, now)}',
            'box ${s.box} · next ${FlashcardService.nextText(s, now)}');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LuxuryCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => FlashcardDrillPage(cards: [card], now: now),
        )),
        child: Row(
          children: [
            Icon(card.own ? Icons.bookmark_outline : Icons.style_outlined, color: AppColors.gold, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    '${card.side == PieceColor.white ? tx('Du spielst Weiß', 'You play White') : tx('Du spielst Schwarz', 'You play Black')} · $status',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Übung: Karte für Karte die Züge der eigenen Seite spielen.
class FlashcardDrillPage extends StatefulWidget {
  const FlashcardDrillPage({super.key, required this.cards, this.now});

  final List<Flashcard> cards;
  final DateTime? now;

  /// Pause, bevor die Gegenseite zieht (Millisekunden).
  static int autoDelayMs = 550;

  @override
  State<FlashcardDrillPage> createState() => _FlashcardDrillPageState();
}

class _FlashcardDrillPageState extends State<FlashcardDrillPage> {
  late final List<Flashcard> _queue = [...widget.cards];
  final Set<String> _requeued = {};
  final Map<String, bool> _results = {};
  int _index = 0;

  late ChessGame _game;
  List<ChessMove> _line = const [];
  int _ply = 0;
  int _token = 0;
  bool _mistake = false;
  bool _cardDone = false;
  int? _selected;
  ChessMove? _show;
  String? _message;
  bool _messageGood = false;

  Flashcard get _card => _queue[_index];
  bool get _finished => _index >= _queue.length;
  bool get _myTurn =>
      !_finished && !_cardDone && _ply < _line.length && _game.position.sideToMove == _card.side;

  @override
  void initState() {
    super.initState();
    _startCard();
  }

  void _startCard() {
    _token++;
    _game = ChessGame();
    _line = [for (final m in gameFromMoves(_card.moves).moves) m.move];
    _ply = 0;
    _mistake = false;
    _cardDone = false;
    _selected = null;
    _show = null;
    _message = _card.side == PieceColor.white
        ? tx('Du spielst Weiß. Mach den ersten Zug der Eröffnung.', 'You play White. Make the opening\'s first move.')
        : tx('Du spielst Schwarz. Weiß zieht gleich.', 'You play Black. White moves in a moment.');
    _messageGood = false;
    _autoPlay();
  }

  Future<void> _autoPlay() async {
    final token = _token;
    while (_ply < _line.length && _game.position.sideToMove != _card.side) {
      await Future<void>.delayed(Duration(milliseconds: FlashcardDrillPage.autoDelayMs));
      if (!mounted || token != _token) return;
      final pos = _game.position;
      final m = _line[_ply];
      setState(() {
        _play(m);
        if (_ply < _line.length) {
          final who = pos.sideToMove == PieceColor.white ? tx('Weiß', 'White') : tx('Schwarz', 'Black');
          _message = tx('${_messageGood ? 'Richtig! ' : ''}$who spielt ${moveWords(pos, m)}. Dein Zug.',
              '${_messageGood ? 'Correct! ' : ''}$who plays ${moveWords(pos, m)}. Your move.');
        }
      });
    }
    if (!mounted || token != _token) return;
    if (_ply >= _line.length) _finishCard();
  }

  void _play(ChessMove m) {
    final played = _game.play(m.from, m.to, promotion: m.promotion);
    _ply++;
    if (played != null) {
      SoundService.instance.play(played.move.captured != null ? GameSound.capture : GameSound.move);
    }
  }

  void _onSquareTap(int sq) {
    if (!_myTurn) return;
    final piece = _game.position.pieceAt(sq);
    final sel = _selected;
    if (sel == null || sel == sq) {
      setState(() => _selected = sel == sq ? null : (piece?.color == _card.side ? sq : null));
      return;
    }
    if (piece != null && piece.color == _card.side) {
      setState(() => _selected = sq);
      return;
    }
    _tryMove(sel, sq);
  }

  void _tryMove(int from, int to) {
    if (!_myTurn) return;
    final pos = _game.position;
    final expected = _line[_ply];
    if (from == expected.from && to == expected.to) {
      setState(() {
        _selected = null;
        _show = null;
        _play(expected);
        _message = tx('Richtig!', 'Correct!');
        _messageGood = true;
      });
      if (_ply >= _line.length) {
        _finishCard();
      } else {
        _autoPlay();
      }
      return;
    }
    if (!pos.isLegal(from, to)) {
      setState(() => _selected = null);
      return;
    }
    setState(() {
      _selected = null;
      _mistake = true;
      _show = expected;
      _messageGood = false;
      _message = tx('Nicht ganz. In dieser Eröffnung spielt man ${moveWords(pos, expected)}. Spiel den Zug nach (grüner Pfeil).',
          'Not quite. In this opening the move is ${moveWords(pos, expected)}. Play it now (green arrow).');
    });
  }

  void _reveal() {
    if (!_myTurn) return;
    final pos = _game.position;
    final expected = _line[_ply];
    setState(() {
      _mistake = true;
      _show = expected;
      _messageGood = false;
      _message = tx('Hier kommt ${moveWords(pos, expected)}. Spiel den Zug nach (grüner Pfeil).',
          'Here comes ${moveWords(pos, expected)}. Play it now (green arrow).');
    });
  }

  Future<void> _finishCard() async {
    final card = _card;
    final correct = !_mistake;
    final s = await FlashcardService.instance.record(card.id, correct: correct, now: widget.now);
    if (!mounted) return;
    _results.putIfAbsent(card.id, () => correct);
    // Vergessene Karten kommen in dieser Übung noch einmal (einmalig).
    if (!correct && _requeued.add(card.id)) _queue.add(card);
    setState(() {
      _cardDone = true;
      _show = null;
      _messageGood = correct;
      _message = correct
          ? tx('Gewusst! Die Karte kommt ${FlashcardService.nextText(s, widget.now ?? DateTime.now())} wieder (Fach ${s.box}).',
              'Known! The card comes back ${FlashcardService.nextText(s, widget.now ?? DateTime.now())} (box ${s.box}).')
          : tx('Noch nicht ganz sicher. Die Karte kommt zurück in Fach 1 und gleich noch einmal dran.',
              'Not quite yet. The card goes back to box 1 and comes up again soon.');
    });
  }

  void _next() {
    setState(() {
      _index++;
      if (!_finished) _startCard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Karteikarten', 'Flashcards'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: _finished ? _summary(context) : _drill(context),
    );
  }

  Widget _summary(BuildContext context) {
    final known = _results.values.where((v) => v).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Icon(Icons.style_outlined, color: AppColors.gold, size: 48),
        const SizedBox(height: 10),
        Text(tx('Übung geschafft!', 'Practice done!'),
            key: const Key('fc_summary'), textAlign: TextAlign.center, style: AppText.display(26)),
        const SizedBox(height: 8),
        Text(
          tx('Auf Anhieb gewusst: $known von ${_results.length} Karten.',
              'Known at first try: $known of ${_results.length} cards.'),
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 20),
        GoldButton(
          key: const Key('fc_back'),
          label: tx('Zurück zur Übersicht', 'Back to overview'),
          icon: Icons.check,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _drill(BuildContext context) {
    final card = _card;
    final total = _queue.length;
    return LayoutBuilder(builder: (context, c) {
      final size = min(c.maxWidth - 24, min(460.0, max(220.0, c.maxHeight - 300)));
      return ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 28),
        children: [
          Text(tx('Karte ${_index + 1} von $total', 'Card ${_index + 1} of $total'),
              textAlign: TextAlign.center, style: AppText.overline()),
          const SizedBox(height: 4),
          Text(card.name, key: const Key('fc_card_name'), textAlign: TextAlign.center, style: AppText.display(22)),
          Text(
            card.side == PieceColor.white ? tx('Du spielst Weiß', 'You play White') : tx('Du spielst Schwarz', 'You play Black'),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          Center(
            child: SizedBox(
              width: size,
              child: ChessBoard(
                key: const Key('fc_board'),
                position: _game.position,
                selected: _selected,
                lastMove: _game.lastMove?.move,
                moveCount: _game.moves.length,
                flipped: card.side == PieceColor.black,
                interactive: _myTurn,
                arrows: [if (_show != null) BoardArrow(_show!.from, _show!.to, const Color(0xFF6FBF73))],
                onSquareTap: _onSquareTap,
                onDragStart: (sq) {
                  if (_myTurn && _game.position.pieceAt(sq)?.color == card.side) setState(() => _selected = sq);
                },
                onDrop: _tryMove,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_message != null)
            Text(
              _message!,
              key: const Key('fc_message'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _messageGood ? AppColors.gold : AppColors.text,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          const SizedBox(height: 12),
          if (_cardDone) ...[
            if (card.idea.isNotEmpty) ...[
              LuxuryCard(
                child: Text(tx('Idee: ${card.idea}', 'Idea: ${card.idea}'), style: const TextStyle(height: 1.4)),
              ),
              const SizedBox(height: 12),
            ],
            GoldButton(
              key: const Key('fc_next'),
              label: _index + 1 < _queue.length ? tx('Nächste Karte', 'Next card') : tx('Fertig', 'Done'),
              icon: Icons.arrow_forward,
              onPressed: _next,
            ),
          ] else
            Center(
              child: TextButton.icon(
                key: const Key('fc_reveal'),
                onPressed: _myTurn && _show == null ? _reveal : null,
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(tx('Weiß ich nicht – zeigen', 'I don\'t know – show me')),
              ),
            ),
        ],
      );
    });
  }
}
