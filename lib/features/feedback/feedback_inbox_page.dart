/// Posteingang für Rückmeldungen, nur mit dem Besitzer-Konto (SQL 025).
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_alert.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../online/online_alerts.dart';
import '../online/online_api.dart';
import '../online/online_service.dart';
import 'feedback_page.dart';

class FeedbackInboxPage extends StatefulWidget {
  const FeedbackInboxPage({super.key});

  @override
  State<FeedbackInboxPage> createState() => _FeedbackInboxPageState();
}

class _FeedbackInboxPageState extends State<FeedbackInboxPage> {
  List<FeedbackItem>? _items;
  bool _showDone = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await OnlineService.instance.api.feedbackList();
      if (!mounted) return;
      setState(() {
        _items = list;
        _error = null;
      });
      OnlineAlerts.instance.setFeedback(list.where((f) => !f.done).length);
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object e) {
    debugPrint('Rückmeldungen: $e');
    if (!mounted) return;
    setState(() => _error = tx('Das hat nicht geklappt. Bist du mit dem Internet verbunden?',
        'That did not work. Are you connected to the internet?'));
  }

  Future<void> _change(Future<void> Function(OnlineApi api) action) async {
    try {
      await action(OnlineService.instance.api);
    } catch (e) {
      _fail(e);
      return;
    }
    await _load();
  }

  Future<void> _delete(FeedbackItem f) async {
    final ok = await confirmRoyal(
      context,
      icon: Icons.delete_outline,
      title: tx('Rückmeldung löschen?', 'Delete this feedback?'),
      content: tx('Sie ist danach endgültig weg.', 'It will be gone for good.'),
      yesLabel: tx('Löschen', 'Delete'),
      noLabel: tx('Abbrechen', 'Cancel'),
      yesKey: const Key('inbox_delete_yes'),
    );
    if (ok) await _change((api) => api.deleteFeedback(f.id));
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final shown = [for (final f in items ?? const <FeedbackItem>[]) if (f.done == _showDone) f];
    return RoyalScaffold(
      maxWidth: 640,
      appBar: AppBar(title: Text(tx('Rückmeldungen', 'Feedback inbox'))),
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final done in [false, true])
                ChoiceChip(
                  key: Key(done ? 'inbox_done' : 'inbox_open'),
                  label: Text('${done ? tx('Erledigt', 'Done') : tx('Neu', 'New')}'
                      ' (${(items ?? const []).where((f) => f.done == done).length})'),
                  selected: _showDone == done,
                  onSelected: (_) => setState(() => _showDone = done),
                ),
            ]),
            const SizedBox(height: 16),
            if (_error != null) ...[
              Text(_error!, key: const Key('inbox_error'), style: const TextStyle(color: Color(0xFFE57373))),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('inbox_retry'),
                  onPressed: _load,
                  child: Text(tx('Nochmal versuchen', 'Try again')),
                ),
              ),
            ],
            if (items == null && _error == null)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (items != null && shown.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text(
                  _showDone
                      ? tx('Noch nichts erledigt.', 'Nothing done yet.')
                      : tx('Keine neuen Rückmeldungen.', 'No new feedback.'),
                  key: const Key('inbox_empty'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                ),
              ),
            for (final f in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _FeedbackTile(
                  f,
                  key: Key('inbox_item_${f.id}'),
                  onDone: () => _change((api) => api.setFeedbackDone(f.id, !f.done)),
                  onDelete: () => _delete(f),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackTile extends StatelessWidget {
  const _FeedbackTile(this.f, {super.key, required this.onDone, required this.onDelete});
  final FeedbackItem f;
  final VoidCallback onDone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final kind = FeedbackKind.values.firstWhere((k) => k.value == f.kind, orElse: () => FeedbackKind.other);
    final d = f.createdAt;
    final time = '${dateText(d)}, ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
    // Ohne Konto ist der Name frei gewählt, deshalb als Gast kennzeichnen.
    final guest = tx('Gast', 'Guest');
    final own = f.name?.trim() ?? '';
    final who = f.username ?? (own.isEmpty ? guest : '$own ($guest)');
    final small = TextStyle(color: AppColors.textMuted, fontSize: 12.5);
    return LuxuryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(kind.icon, color: AppColors.gold, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(kind.label, style: AppText.display(17))),
            if (f.stars case final n?)
              Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < n; i++) Icon(Icons.star_rounded, color: AppColors.gold, size: 16),
              ]),
          ]),
          const SizedBox(height: 4),
          Text('$who · $time', style: small),
          const SizedBox(height: 10),
          SelectableText(f.message, style: const TextStyle(fontSize: 15, height: 1.45)),
          const SizedBox(height: 8),
          Text([f.appVersion, f.device].whereType<String>().join(' · '), style: small),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  key: Key('inbox_done_${f.id}'),
                  icon: Icon(f.done ? Icons.undo : Icons.check),
                  label: Text(f.done ? tx('Wieder öffnen', 'Reopen') : tx('Erledigt', 'Done')),
                  onPressed: onDone,
                ),
              ),
            ),
            IconButton(
              key: Key('inbox_delete_${f.id}'),
              tooltip: tx('Löschen', 'Delete'),
              icon: Icon(Icons.delete_outline, color: AppColors.textMuted),
              onPressed: onDelete,
            ),
          ]),
        ],
      ),
    );
  }
}
