/// Altersfrage und Chat-Regeln: müssen vor der ersten eigenen Nachricht
/// bestätigt werden (auch von Google Play für Nutzerinhalte verlangt).
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../settings/settings_service.dart';

/// Regeln mit Altersfrage. Bestätigen schaltet den freien Chat ein.
class ChatRules extends StatefulWidget {
  const ChatRules({super.key, this.onDone});

  final VoidCallback? onDone;

  @override
  State<ChatRules> createState() => _ChatRulesState();
}

class _ChatRulesState extends State<ChatRules> {
  bool _old = false;
  bool _rules = false;

  Future<void> _accept() async {
    await SettingsService.instance.update((s) => s.copyWith(freeChat: true));
    widget.onDone?.call();
  }

  Widget _rule(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.gold),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(height: 1.35))),
      ],
    ),
  );

  Widget _check(Key key, String text, bool value, ValueChanged<bool> set) =>
      CheckboxListTile(
        key: key,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: value,
        onChanged: (v) => setState(() => set(v ?? false)),
        title: Text(text),
      );

  @override
  Widget build(BuildContext context) => ListView(
    key: const Key('chat_rules'),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
    children: [
      Text(tx('Bevor du schreibst', 'Before you write'), style: AppText.display(22)),
      const SizedBox(height: 12),
      _rule(
        Icons.favorite_border,
        tx(
          'Bleib freundlich. Beleidigungen, Hass, Drohungen und sexuelle Inhalte sind verboten.',
          'Be kind. Insults, hate, threats and sexual content are not allowed.',
        ),
      ),
      _rule(
        Icons.lock_outline,
        tx(
          'Verrate keine Adresse, Telefonnummer oder Passwörter. Triff dich nicht allein mit Leuten, die du nur aus dem Internet kennst.',
          'Never share your address, phone number or passwords. Don’t meet people alone whom you only know online.',
        ),
      ),
      _rule(
        Icons.flag_outlined,
        tx(
          'Der Filter ersetzt Schimpfwörter durch Sternchen. Alles andere kannst du mit der Fahne melden.',
          'The filter replaces swear words with asterisks. You can report anything else with the flag.',
        ),
      ),
      _check(
        const Key('chat_age'),
        tx('Ich bin mindestens 13 Jahre alt.', 'I am at least 13 years old.'),
        _old,
        (v) => _old = v,
      ),
      _check(
        const Key('chat_accept'),
        tx('Ich halte mich an die Chat-Regeln.', 'I will follow the chat rules.'),
        _rules,
        (v) => _rules = v,
      ),
      const SizedBox(height: 10),
      IgnorePointer(
        ignoring: !(_old && _rules),
        child: Opacity(
          opacity: _old && _rules ? 1 : 0.4,
          child: GoldButton(
            key: const Key('chat_unlock'),
            label: tx('Chat freischalten', 'Unlock chat'),
            icon: Icons.forum_outlined,
            onPressed: _accept,
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        tx(
          'Jünger als 13? In der Partie kannst du trotzdem fertige Kurznachrichten wie „Viel Glück!“ schicken.',
          'Under 13? You can still send ready-made quick messages such as “Good luck!” during a game.',
        ),
        style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
      ),
    ],
  );
}

/// Die Regeln als eigene Seite (aus den Einstellungen).
class ChatRulesPage extends StatelessWidget {
  const ChatRulesPage({super.key});

  @override
  Widget build(BuildContext context) => RoyalScaffold(
    decor: false,
    appBar: AppBar(
      title: Text(tx('Freier Chat', 'Free text chat'), style: AppText.display(20)),
      centerTitle: true,
    ),
    child: ChatRules(onDone: () => Navigator.of(context).maybePop()),
  );
}
