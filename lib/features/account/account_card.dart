import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_alert.dart';
import '../feedback/feedback_inbox_page.dart';
import '../online/bot_brain.dart';
import '../online/online_alerts.dart';
import '../online/online_api.dart';
import '../online/online_service.dart';
import 'account_pages.dart';
import 'account_service.dart';

/// Konto im Profil: Gast -> Konto erstellen/Anmelden; mit Konto -> Name,
/// E-Mail, letzte Speicherung, „Jetzt speichern“ und „Abmelden“.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  String _time(DateTime d) {
    final now = DateTime.now();
    final hm = '${d.hour}:${d.minute.toString().padLeft(2, '0')}';
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return tx('heute, $hm', 'today, $hm');
    }
    return '${d.day}.${d.month}.${d.year}, $hm';
  }

  @override
  Widget build(BuildContext context) {
    final online = OnlineService.instance;
    final account = AccountService.instance;
    if (!online.configured) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: Listenable.merge([online, account, OnlineAlerts.instance]),
      builder: (context, _) {
        final me = online.me;
        if (!online.hasAccount) {
          return LuxuryCard(
            key: const Key('account_card_guest'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person_outline, color: AppColors.gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(tx('Du spielst als Gast', 'You are playing as a guest'),
                          style: AppText.display(18)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  tx('Mit einem Konto ist dein Spielstand sicher gespeichert und du kannst auf jedem Gerät weiterspielen.',
                      'With an account your progress is saved safely and you can continue on any device.'),
                  style: TextStyle(color: AppColors.textMuted, height: 1.4),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      key: const Key('account_register'),
                      icon: const Icon(Icons.person_add_alt_1),
                      label: Text(tx('Konto erstellen', 'Create account')),
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const RegisterPage())),
                    ),
                    OutlinedButton.icon(
                      key: const Key('account_login'),
                      icon: const Icon(Icons.login),
                      label: Text(tx('Anmelden', 'Sign in')),
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => const LoginPage())),
                    ),
                  ],
                ),
              ],
            ),
          );
        }
        final saved = account.lastSaved;
        return LuxuryCard(
          key: const Key('account_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: AppColors.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tx('Konto: ${me?.username ?? me?.name ?? ''}', 'Account: ${me?.username ?? me?.name ?? ''}'),
                      style: AppText.display(18),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (me?.isAdmin ?? false)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    tx('👑 Besitzer · alles freigeschaltet · Premium', '👑 Owner · everything unlocked · premium'),
                    key: const Key('account_owner'),
                    style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600),
                  ),
                ),
              const SizedBox(height: 6),
              Text(online.email ?? '', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 4),
              Text(
                account.saving
                    ? tx('Speichert …', 'Saving …')
                    : account.saveError != null
                        ? tx('Speichern fehlgeschlagen. Wird später nochmal versucht.',
                            'Saving failed. Will retry later.')
                        : saved == null
                            ? tx('Spielstand wird automatisch im Konto gespeichert.',
                                'Progress is saved to your account automatically.')
                            : tx('Im Konto gespeichert: ${_time(saved)}', 'Saved to account: ${_time(saved)}'),
                key: const Key('account_saved'),
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const Key('account_save_now'),
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Text(tx('Jetzt speichern', 'Save now')),
                    onPressed: account.saving ? null : () => account.saveNow(),
                  ),
                  if (me?.isAdmin ?? false)
                    FilledButton.icon(
                      key: const Key('account_feedback'),
                      icon: const Icon(Icons.inbox_outlined),
                      label: Text(OnlineAlerts.instance.feedback > 0
                          ? '${tx('Rückmeldungen', 'Feedback inbox')} (${OnlineAlerts.instance.feedback})'
                          : tx('Rückmeldungen', 'Feedback inbox')),
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const FeedbackInboxPage())),
                    ),
                  if (me?.isAdmin ?? false)
                    FilledButton.icon(
                      key: const Key('account_gift'),
                      icon: const Icon(Icons.card_giftcard),
                      label: Text(tx('Premium verschenken', 'Gift premium')),
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => const GiftPremiumDialog(),
                      ),
                    ),
                  if (me?.isAdmin ?? false)
                    OutlinedButton.icon(
                      key: const Key('account_bots'),
                      icon: const Icon(Icons.smart_toy_outlined),
                      label: Text(tx('Online-Gegner (Bots)', 'Online opponents (bots)')),
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) => const BotSettingsDialog(),
                      ),
                    ),
                  TextButton.icon(
                    key: const Key('account_logout'),
                    icon: const Icon(Icons.logout),
                    label: Text(tx('Abmelden', 'Sign out')),
                    onPressed: () async {
                      final ok = await confirmRoyal(
                        context,
                        icon: Icons.logout,
                        title: tx('Abmelden?', 'Sign out?'),
                        content: tx(
                            'Dein Spielstand wird vorher im Konto gespeichert. Danach siehst du wieder den Startbildschirm.',
                            'Your progress is saved to your account first. Then you will see the start screen again.'),
                        yesLabel: tx('Abmelden', 'Sign out'),
                        noLabel: tx('Abbrechen', 'Cancel'),
                        yesKey: const Key('account_logout_yes'),
                      );
                      if (!ok) return;
                      await account.logout();
                      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}


/// Nur Besitzer: Premium an einen Spieler verschenken.
class GiftPremiumDialog extends StatefulWidget {
  const GiftPremiumDialog({super.key});

  @override
  State<GiftPremiumDialog> createState() => _GiftPremiumDialogState();
}

class _GiftPremiumDialogState extends State<GiftPremiumDialog> {
  final _name = TextEditingController();
  int _months = 0;
  bool _busy = false;
  String? _result;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_name.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final who = await OnlineService.instance.grantPremium(_name.text, months: _months);
      if (mounted) {
        setState(() => _result = tx('$who hat jetzt Premium.', '$who now has premium.'));
      }
    } catch (e) {
      if (mounted) setState(() => _error = e is OnlineException ? e.message : '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(tx('Premium verschenken', 'Gift premium'), style: AppText.display(22)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('gift_name'),
            controller: _name,
            decoration: InputDecoration(
              labelText: tx('Login-Name oder Freundescode', 'Username or friend code'),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              for (final (m, de, en) in const [(1, '1 Monat', '1 month'), (12, '1 Jahr', '1 year'), (0, 'Für immer', 'Forever')])
                ChoiceChip(
                  key: Key('gift_months_$m'),
                  label: Text(tx(de, en)),
                  selected: _months == m,
                  onSelected: (_) => setState(() => _months = m),
                ),
            ],
          ),
          if (_result != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_result!, key: const Key('gift_ok'), style: const TextStyle(color: Color(0xFF81C784))),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: const TextStyle(color: Color(0xFFE57373))),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tx('Schließen', 'Close'))),
        FilledButton(
          key: const Key('gift_send'),
          onPressed: _busy ? null : _send,
          child: Text(tx('Verschenken', 'Gift')),
        ),
      ],
    );
  }
}


/// Nur Besitzer: Bots im Online-Modus an/aus, Wartezeit, Elo (SQL 023).
class BotSettingsDialog extends StatefulWidget {
  const BotSettingsDialog({super.key});

  @override
  State<BotSettingsDialog> createState() => _BotSettingsDialogState();
}

class _BotSettingsDialogState extends State<BotSettingsDialog> {
  BotSettings? _s;

  /// Bots in den Ranglisten (024). null = noch nicht eingerichtet.
  bool? _inRanking;
  bool _busy = false;
  String? _msg;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await OnlineService.instance.api.botSettings();
      if (mounted) setState(() => _s = s);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e is OnlineException
            ? e.message
            : tx('Noch nicht eingerichtet (SQL 023 fehlt?).', 'Not set up yet (SQL 023 missing?).'));
      }
      return;
    }
    try {
      final r = await OnlineService.instance.api.rankingBots();
      if (mounted) setState(() => _inRanking = r);
    } catch (_) {
      // Ohne SQL 024 fehlt nur dieser eine Schalter.
    }
  }

  Future<void> _save() async {
    final s = _s;
    if (s == null) return;
    setState(() {
      _busy = true;
      _msg = null;
      _error = null;
    });
    try {
      await OnlineService.instance.api
          .setBotSettings(enabled: s.enabled, waitSeconds: s.waitSeconds, rated: s.rated);
      if (_inRanking case final show?) await OnlineService.instance.api.setRankingBots(show);
      if (mounted) setState(() => _msg = tx('Gespeichert.', 'Saved.'));
    } catch (e) {
      if (mounted) setState(() => _error = e is OnlineException ? e.message : '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(tx('Online-Gegner (Bots)', 'Online opponents (bots)'), style: AppText.display(22)),
      content: s == null
          ? (_error != null
              ? Text(_error!, style: const TextStyle(color: Color(0xFFE57373)))
              : const SizedBox(height: 60, child: Center(child: CircularProgressIndicator())))
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx('${s.bots} Bots vorhanden. Findet die Suche keinen Menschen, springt nach der Wartezeit ein Bot mit ähnlicher Elo ein.',
                      '${s.bots} bots available. If no human is found, a bot with a similar rating joins after the waiting time.'),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
                SwitchListTile(
                  key: const Key('bots_enabled'),
                  contentPadding: EdgeInsets.zero,
                  value: s.enabled,
                  title: Text(tx('Bots einspringen lassen', 'Let bots join')),
                  onChanged: (v) => setState(() => _s = BotSettings(
                      enabled: v, waitSeconds: s.waitSeconds, rated: s.rated, bots: s.bots)),
                ),
                SwitchListTile(
                  key: const Key('bots_rated'),
                  contentPadding: EdgeInsets.zero,
                  value: s.rated,
                  title: Text(tx('Zählt für die Online-Elo', 'Counts for online rating')),
                  onChanged: (v) => setState(() => _s = BotSettings(
                      enabled: s.enabled, waitSeconds: s.waitSeconds, rated: v, bots: s.bots)),
                ),
                if (_inRanking case final show?)
                  SwitchListTile(
                    key: const Key('bots_ranking'),
                    contentPadding: EdgeInsets.zero,
                    value: show,
                    title: Text(tx('In den Ranglisten zeigen', 'Show in leaderboards')),
                    onChanged: (v) => setState(() => _inRanking = v),
                  ),
                const SizedBox(height: 6),
                Text(tx('Wartezeit: ${s.waitSeconds} Sekunden', 'Waiting time: ${s.waitSeconds} seconds')),
                Slider(
                  key: const Key('bots_wait'),
                  value: s.waitSeconds.toDouble().clamp(3, 60),
                  min: 3,
                  max: 60,
                  divisions: 57,
                  label: '${s.waitSeconds} s',
                  onChanged: (v) => setState(() => _s = BotSettings(
                      enabled: s.enabled, waitSeconds: v.round(), rated: s.rated, bots: s.bots)),
                ),
                if (_msg != null)
                  Text(_msg!, key: const Key('bots_saved'), style: const TextStyle(color: Color(0xFF81C784))),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Color(0xFFE57373))),
              ],
            ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tx('Schließen', 'Close'))),
        if (s != null)
          FilledButton(
            key: const Key('bots_save'),
            onPressed: _busy ? null : _save,
            child: Text(tx('Speichern', 'Save')),
          ),
      ],
    );
  }
}
