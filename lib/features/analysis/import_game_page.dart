import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'game_analysis_page.dart';
import 'pgn_import.dart';
import '../../core/l10n/strings.dart';

/// Fremde Partie (PGN) oder Stellung (FEN) einfügen und analysieren.
class ImportGamePage extends StatefulWidget {
  const ImportGamePage({super.key});

  @override
  State<ImportGamePage> createState() => _ImportGamePageState();
}

class _ImportGamePageState extends State<ImportGamePage> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (mounted && data?.text != null) setState(() => _controller.text = data!.text!);
  }

  void _analyse() {
    try {
      final imported = importGame(_controller.text);
      setState(() => _error = null);
      final text = _controller.text.trim();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GameAnalysisPage(
            id: 'import-${text.hashCode}',
            game: imported.game,
            white: imported.white,
            black: imported.black,
            subtitle: imported.game.moves.isEmpty
                ? tx('Stellung aus FEN', 'Position from FEN')
                : [
                    if (imported.headers['Event'] != null)
                      imported.headers['Event']!,
                    if (imported.result != null) imported.result!,
                  ].join(' · '),
            persist: false,
          ),
        ),
      );
    } on ImportException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Partie analysieren', 'Analyse a game')),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          PageHeader(
            overline: tx('Analyse', 'Analysis'),
            title: tx('Partie einfügen', 'Paste a game'),
            subtitle: tx(
              'Füge eine Partie im PGN-Format (z. B. von Lichess '
                  'oder Chess.com) oder eine einzelne Stellung als FEN ein.',
              'Paste a game in PGN format (e.g. from Lichess or '
                  'Chess.com) or a single position as FEN.',
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            key: const Key('import_field'),
            controller: _controller,
            minLines: 8,
            maxLines: 14,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: InputDecoration(
              hintText: '1. e4 e5 2. Nf3 Nc6 3. Bb5 …',
              errorText: _error,
              errorMaxLines: 3,
              filled: true,
              fillColor: AppColors.surfaceLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: _paste,
              icon: const Icon(Icons.content_paste, size: 18),
              label: Text(tx('Aus Zwischenablage einfügen', 'Paste from clipboard')),
            ),
          ),
          const SizedBox(height: 14),
          GoldButton(
            key: const Key('import_analyse'),
            label: tx('Analysieren', 'Analyse'),
            icon: Icons.query_stats,
            onPressed: _analyse,
          ),
          const SizedBox(height: 14),
          Text(
            tx(
              'Eingefügte Partien werden nur angezeigt, nicht gespeichert, und '
                  'zählen nicht für deine Spielstärke.',
              'Pasted games are only shown, not saved, and do not count '
                  'towards your rating.',
            ),
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
