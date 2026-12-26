import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../settings/settings_service.dart';
import 'chat_filter.dart';
import 'chat_rules.dart';
import 'online_api.dart';
import 'online_service.dart';

/// Chat mit einem Freund ([friend]) oder im Clan ([clan]) als eigene Seite.
class ChatPage extends StatelessWidget {
  const ChatPage({super.key, this.friend, this.clan, this.pollInterval})
    : assert((friend == null) != (clan == null));

  final OnlineProfile? friend;
  final OnlineClan? clan;
  final Duration? pollInterval;

  @override
  Widget build(BuildContext context) => RoyalScaffold(
    decor: false,
    appBar: AppBar(
      title: Text(
        clan != null ? '[${clan!.tag}] ${clan!.name}' : friend!.name,
        style: AppText.display(20),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      centerTitle: true,
    ),
    child: ChatView(friend: friend, clan: clan, pollInterval: pollInterval),
  );
}

/// Der Chat selbst (Verlauf und Eingabe), auch als Blatt über einer Partie.
/// Solange die Chat-Regeln nicht bestätigt sind, stehen sie hier zuerst.
class ChatView extends StatelessWidget {
  const ChatView({super.key, this.friend, this.clan, this.pollInterval})
    : assert((friend == null) != (clan == null));

  final OnlineProfile? friend;
  final OnlineClan? clan;
  final Duration? pollInterval;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: SettingsService.instance,
    builder: (context, _) => SettingsService.instance.value.freeChat
        ? _Chat(friend: friend, clan: clan, pollInterval: pollInterval)
        : const ChatRules(),
  );
}

class _Chat extends StatefulWidget {
  const _Chat({this.friend, this.clan, this.pollInterval});

  final OnlineProfile? friend;
  final OnlineClan? clan;
  final Duration? pollInterval;

  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  List<OnlineMessage> _messages = const [];
  final Map<String, OnlineProfile> _names = {};
  StreamSubscription<OnlineMessage>? _sub;
  Timer? _poll;
  bool _loaded = false;
  bool _sending = false;
  String? _error;

  OnlineApi get _api => OnlineService.instance.api;
  String get _me => _api.userId ?? '';

  @override
  void initState() {
    super.initState();
    final f = widget.friend;
    if (f != null) _names[f.id] = f;
    final me = OnlineService.instance.me;
    if (me != null) _names[me.id] = me;
    _load();
    _sub = _api.watchMessages().listen(_incoming, onError: (_) {});
    _poll = Timer.periodic(
      widget.pollInterval ?? const Duration(seconds: 4),
      (_) => _load(),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    _poll?.cancel();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _belongs(OnlineMessage m) => widget.clan != null
      ? m.clanId == widget.clan!.id
      : m.isWithFriend(_me, widget.friend!.id);

  void _incoming(OnlineMessage m) {
    if (!mounted || !_belongs(m) || _messages.any((x) => x.id == m.id)) return;
    setState(() => _messages = [..._messages, m]);
    _names.containsKey(m.fromId) ? _toBottom() : _loadNames([m.fromId]);
  }

  Future<void> _load() async {
    try {
      final list = widget.clan != null
          ? await _api.clanMessages(widget.clan!.id)
          : await _api.friendMessages(widget.friend!.id);
      await _loadNames([for (final m in list) m.fromId]);
      if (!mounted) return;
      // Nicht die Anzahl vergleichen: geladen werden nur die neuesten.
      final grew = list.lastOrNull?.id != _messages.lastOrNull?.id;
      setState(() {
        _messages = list;
        _loaded = true;
        _error = null;
      });
      if (grew) _toBottom();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _loadNames(Iterable<String> ids) async {
    final missing = ids.where((id) => !_names.containsKey(id)).toSet();
    if (missing.isEmpty) return;
    try {
      for (final p in await _api.profilesByIds(missing)) {
        _names[p.id] = p;
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  });

  Future<void> _send() async {
    final t = _text.text.trim();
    if (t.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final m = await _api.sendMessage(
        toId: widget.friend?.id,
        clanId: widget.clan?.id,
        text: t,
      );
      if (!mounted) return;
      _text.clear();
      _incoming(m);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _report(OnlineMessage m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tx('Nachricht melden?', 'Report message?')),
        content: Text(
          tx(
            'Die Nachricht wird zur Prüfung markiert.',
            'The message will be flagged for review.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tx('Abbrechen', 'Cancel')),
          ),
          TextButton(
            key: const Key('chat_report_yes'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tx('Melden', 'Report')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _api.reportMessage(m.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tx('Danke, gemeldet.', 'Thanks, reported.'))),
        );
      }
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  String _time(DateTime t) {
    final l = t.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }

  Widget _bubble(OnlineMessage m) {
    final mine = m.fromId == _me;
    final name = _names[m.fromId]?.name ?? '…';
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: GestureDetector(
        onLongPress: mine ? null : () => _report(m),
        child: Container(
          key: Key('chat_msg_${m.id}'),
          constraints: const BoxConstraints(maxWidth: 420),
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          decoration: BoxDecoration(
            color: mine
                ? AppColors.gold.withValues(alpha: 0.22)
                : AppColors.surfaceHigh,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(14),
              topRight: const Radius.circular(14),
              bottomLeft: Radius.circular(mine ? 14 : 4),
              bottomRight: Radius.circular(mine ? 4 : 14),
            ),
            border: Border.all(
              color: AppColors.gold.withValues(alpha: mine ? 0.5 : 0.15),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!mine && widget.clan != null)
                Text(
                  name,
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              Text(
                m.reported
                    ? tx('(gemeldet)', '(reported)')
                    : filterChat(m.text),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _time(m.sentAt),
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                  if (!mine) ...[
                    const SizedBox(width: 6),
                    InkWell(
                      key: Key('chat_report_${m.id}'),
                      onTap: () => _report(m),
                      child: Icon(
                        Icons.flag_outlined,
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          Expanded(
            child: !_loaded && _error == null
                ? Center(
                    child: CircularProgressIndicator(color: AppColors.gold),
                  )
                : ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    children: [
                      if (_error != null)
                        Text(
                          _error!,
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      if (_messages.isEmpty && _error == null)
                        Padding(
                          padding: const EdgeInsets.all(30),
                          child: Text(
                            tx(
                              'Noch keine Nachrichten. Sag Hallo! 👋',
                              'No messages yet. Say hello! 👋',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                      for (final m in _messages) _bubble(m),
                    ],
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('chat_input'),
                      controller: _text,
                      maxLength: OnlineMessage.maxLength,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: tx(
                          'Nachricht schreiben …',
                          'Write a message …',
                        ),
                        counterText: '',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    key: const Key('chat_send'),
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send),
                    tooltip: tx('Senden', 'Send'),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              tx(
                'Sei freundlich. Unfreundliche Nachrichten kannst du mit der Fahne melden.',
                'Be kind. You can report unfriendly messages with the flag.',
              ),
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
        ],
    );
  }
}
