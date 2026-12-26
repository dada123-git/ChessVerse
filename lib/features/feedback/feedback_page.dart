/// „Rückmeldung geben“: Tester schreiben direkt an die Entwicklerin.
///
/// Die Nachricht landet in Supabase (Tabelle `feedback`, SQL 022). Ohne
/// Online-Verbindung wird der Text in die Zwischenablage kopiert.
library;

import 'package:flutter/foundation.dart';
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
import '../online/online_alerts.dart';
import '../online/online_api.dart';
import '../online/online_service.dart';
import '../online/supabase_api.dart';
import '../storage/app_data.dart';
import 'feedback_inbox_page.dart';

/// Art der Rückmeldung (Wert für die Datenbank, Beschriftung).
enum FeedbackKind {
  bug('bug', 'Fehler', 'Bug', Icons.bug_report_outlined),
  idea('idea', 'Idee', 'Idea', Icons.lightbulb_outline),
  praise('praise', 'Gefällt mir', 'I like it', Icons.favorite_border),
  other('other', 'Sonstiges', 'Other', Icons.chat_bubble_outline);

  const FeedbackKind(this.value, this._de, this._en, this.icon);
  final String value;
  final String _de;
  final String _en;
  final IconData icon;
  String get label => tx(_de, _en);
}

/// Schickt eine Rückmeldung ab. In Tests austauschbar.
typedef FeedbackSender = Future<void> Function(Map<String, dynamic> params);

Future<void> _defaultSender(Map<String, dynamic> params) async {
  final online = OnlineService.instance;
  if (online.ready && online.api is SupabaseOnlineApi) {
    return (online.api as SupabaseOnlineApi).sendFeedback(params);
  }
  if (onlineConfigured) return SupabaseOnlineApi.sendFeedbackAnonymous(params);
  throw const OnlineException('offline');
}

/// Austauschbar für Tests.
FeedbackSender feedbackSender = _defaultSender;

/// Kurzer Gerätehinweis (hilft bei Fehlern), ohne persönliche Daten.
String _deviceHint(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
  return '$platform ${size.width.round()}x${size.height.round()} '
      '${Localizations.localeOf(context).languageCode}';
}

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _text = TextEditingController();
  FeedbackKind _kind = FeedbackKind.bug;
  int? _stars;
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final msg = _text.text.trim();
    if (msg.length < 3) {
      setState(() {
        _error = tx('Bitte schreib kurz, was dir aufgefallen ist.',
            'Please write briefly what you noticed.');
      });
      return;
    }
    final params = <String, dynamic>{
      'p_kind': _kind.value,
      'p_message': msg,
      'p_stars': _stars,
      'p_name': AppData.instance.profile.displayName,
      'p_version': AppInfo.version,
      'p_device': _deviceHint(context),
    };
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await feedbackSender(params);
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sent = true;
      });
    } catch (e) {
      if (!mounted) return;
      final text = '[${_kind.label}] $msg\n(${AppInfo.version})';
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = tx(
          'Senden hat nicht geklappt (keine Verbindung?). Dein Text ist in die Zwischenablage kopiert. Schick ihn einfach per Nachricht.',
          'Sending failed (no connection?). Your text was copied to the clipboard. Just send it by message.',
        );
      });
    }
  }

  void _again() => setState(() {
        _sent = false;
        _text.clear();
        _stars = null;
      });

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      maxWidth: 560,
      appBar: AppBar(title: Text(tx('Rückmeldung geben', 'Give feedback'))),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: _sent ? _thanks() : _form(),
      ),
    );
  }

  List<Widget> _thanks() => [
        const SizedBox(height: 40),
        Icon(Icons.check_circle_outline, size: 64, color: AppColors.gold),
        const SizedBox(height: 16),
        Text(
          tx('Danke! Deine Rückmeldung ist angekommen.', 'Thanks! Your feedback has arrived.'),
          key: const Key('feedback_thanks'),
          textAlign: TextAlign.center,
          style: AppText.display(22),
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          key: const Key('feedback_again'),
          onPressed: _again,
          child: Text(tx('Noch etwas melden', 'Report something else')),
        ),
      ];

  List<Widget> _form() => [
        Text(
          tx('Das ist eine Testversion. Alles, was dir auffällt, hilft: Fehler, Ideen, was dir gefällt oder nervt.',
              'This is a test version. Everything you notice helps: bugs, ideas, what you like or what annoys you.'),
          style: TextStyle(color: AppColors.textMuted, fontSize: 14.5, height: 1.45),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in FeedbackKind.values)
              ChoiceChip(
                key: Key('feedback_kind_${k.value}'),
                avatar: Icon(k.icon, size: 18),
                label: Text(k.label),
                selected: _kind == k,
                onSelected: (_) => setState(() => _kind = k),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('feedback_text'),
          controller: _text,
          minLines: 5,
          maxLines: 10,
          maxLength: 2000,
          decoration: InputDecoration(
            hintText: _kind == FeedbackKind.bug
                ? tx('Was ist passiert? Wo warst du gerade (z. B. Rätsel, Online-Partie)?',
                    'What happened? Where were you (e.g. puzzles, online game)?')
                : tx('Schreib einfach los …', 'Just start writing …'),
          ),
        ),
        const SizedBox(height: 10),
        Text(tx('Wie gefällt dir die App bisher? (freiwillig)', 'How do you like the app so far? (optional)'),
            style: TextStyle(color: AppColors.textMuted, fontSize: 13.5)),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                key: Key('feedback_star_$i'),
                onPressed: () => setState(() => _stars = _stars == i ? null : i),
                icon: Icon(
                  (_stars ?? 0) >= i ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: AppColors.gold,
                  size: 30,
                ),
              ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              key: const Key('feedback_error'),
              style: const TextStyle(color: Color(0xFFE57373), fontSize: 14, height: 1.4),
            ),
          ),
        const SizedBox(height: 16),
        _sending
            ? const Center(child: CircularProgressIndicator())
            : GoldButton(
                key: const Key('feedback_send'),
                label: tx('Absenden', 'Send'),
                icon: Icons.send_rounded,
                onPressed: _send,
              ),
      ];
}

/// Kleine Karte auf der Startseite: führt zur Rückmeldung. Mit dem
/// Besitzer-Konto führt sie stattdessen zum Posteingang.
class FeedbackCard extends StatelessWidget {
  const FeedbackCard({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([OnlineService.instance, OnlineAlerts.instance]),
        builder: (context, _) => OnlineService.instance.isOwner
            ? _card(
                context,
                key: const Key('home_feedback_inbox'),
                icon: Icons.inbox_outlined,
                title: tx('Rückmeldungen', 'Feedback inbox'),
                subtitle: OnlineAlerts.instance.feedback == 0
                    ? tx('Tipps und Fehler deiner Spieler', 'Tips and bugs from your players')
                    : tx('Offen: ${OnlineAlerts.instance.feedback}', 'Open: ${OnlineAlerts.instance.feedback}'),
                page: const FeedbackInboxPage(),
              )
            : _card(
                context,
                key: const Key('home_feedback'),
                icon: Icons.rate_review_outlined,
                title: tx('Testversion – Rückmeldung geben', 'Test version – give feedback'),
                subtitle:
                    tx('Fehler gefunden oder eine Idee? Schreib mir!', 'Found a bug or have an idea? Tell me!'),
                page: const FeedbackPage(),
              ),
      );

  Widget _card(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) =>
      LuxuryCard(
        key: key,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
        child: Row(
          children: [
            GoldIconBadge(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                ],
              ),
            ),
            AlertBadge(AlertKind.feedback, fallback: Icon(Icons.chevron_right, color: AppColors.gold)),
          ],
        ),
      );
}
