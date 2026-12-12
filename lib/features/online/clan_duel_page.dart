import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import 'arena_page.dart';
import 'online_api.dart';
import 'online_service.dart';

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Bedenkzeiten für Clan-Duelle: (Minuten, Sekunden Zuschlag).
const duelTimeControls = [(1, 0), (3, 0), (3, 2), (5, 0)];

/// Dauer eines Clan-Duells in Minuten.
const duelMinutes = [20, 30, 60];

// ---------------------------------------------------------------- Übersicht

/// Clan-Duelle des eigenen Clans: offene Herausforderungen, laufende und
/// beendete Duelle. Anführer und Offiziere können herausfordern und annehmen.
class ClanDuelsPage extends StatefulWidget {
  const ClanDuelsPage({super.key, required this.clan, required this.canLead});
  final OnlineClan clan;

  /// Anführer oder Offizier: darf herausfordern und annehmen.
  final bool canLead;

  @override
  State<ClanDuelsPage> createState() => _ClanDuelsPageState();
}

class _ClanDuelsPageState extends State<ClanDuelsPage> {
  List<OnlineArena>? _duels;
  final Map<String, String> _tags = {};
  Object? _error;
  Timer? _tick;

  OnlineApi get _api => OnlineService.instance.api;
  String get _mine => widget.clan.id;

  @override
  void initState() {
    super.initState();
    _load();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {});
      if (t.tick % 15 == 0) _load();
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final duels = await _api.clanDuels(_mine);
      if (_tags.length < 2 || duels.any((d) => !_tags.containsKey(d.clanA) || !_tags.containsKey(d.clanB))) {
        for (final c in await _api.clans()) {
          _tags[c.id] = c.tag;
        }
        _tags[_mine] = widget.clan.tag;
      }
      if (mounted) {
        setState(() {
          _duels = duels;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  String _other(OnlineArena d) => _tags[d.clanA == _mine ? d.clanB : d.clanA] ?? '…';

  Future<void> _answer(OnlineArena d, bool accept) async {
    try {
      final a = await _api.answerClanDuel(d.id, accept: accept);
      await _load();
      if (accept && mounted) _open(a);
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    }
  }

  Future<void> _open(OnlineArena d) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ArenaPage(arena: d)),
    );
    _load();
  }

  Future<void> _challenge() async {
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CreateClanDuelPage(clan: widget.clan)),
    );
    if (sent == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final duels = _duels ?? const <OnlineArena>[];
    final pending = [for (final d in duels) if (d.pending(now)) d];
    final live = [for (final d in duels) if (d.accepted && !d.over(now)) d];
    final done = [
      for (final d in duels)
        if (!d.pending(now) && !(d.accepted && !d.over(now))) d,
    ];
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Clan-Duelle', 'Clan duels'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Text(
            tx(
              'Clan gegen Clan: Während des Duells bekommt jedes Mitglied automatisch '
                  'Gegner aus dem anderen Clan. Jeder Sieg bringt 2 Punkte, Remis 1, '
                  'nach zwei Siegen in Folge doppelt. Der Clan mit mehr Punkten gewinnt.',
              'Clan vs clan: during the duel every member is paired automatically with '
                  'players from the other clan. A win gives 2 points, a draw 1, doubled after '
                  'two wins in a row. The clan with more points wins.',
            ),
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          if (widget.canLead)
            GoldButton(
              key: const Key('duel_create'),
              label: tx('Clan herausfordern', 'Challenge a clan'),
              icon: Icons.sports_kabaddi,
              onPressed: _challenge,
            )
          else
            Text(
              tx(
                'Herausfordern und annehmen können Anführer und Offiziere.',
                'Leaders and officers can challenge and accept.',
              ),
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
          const SizedBox(height: 16),
          if (_duels == null && _error == null)
            Center(child: CircularProgressIndicator(color: AppColors.gold))
          else if (_error != null && _duels == null)
            Text(_error.toString(), style: TextStyle(color: AppColors.textMuted))
          else if (duels.isEmpty)
            Text(
              tx('Noch keine Duelle. Fordere einen anderen Clan heraus!',
                  'No duels yet. Challenge another clan!'),
              key: const Key('duel_empty'),
              style: TextStyle(color: AppColors.textMuted),
            ),
          if (pending.isNotEmpty) ...[
            SectionHeader(tx('Offene Herausforderungen', 'Open challenges')),
            const SizedBox(height: 8),
            for (final d in pending) ...[_pendingTile(d), const SizedBox(height: 8)],
            const SizedBox(height: 10),
          ],
          if (live.isNotEmpty) ...[
            SectionHeader(tx('Laufend und geplant', 'Running and upcoming')),
            const SizedBox(height: 8),
            for (final d in live) ...[_duelTile(d, now), const SizedBox(height: 8)],
            const SizedBox(height: 10),
          ],
          if (done.isNotEmpty) ...[
            SectionHeader(tx('Beendet (7 Tage)', 'Finished (7 days)')),
            const SizedBox(height: 8),
            for (final d in done) ...[_duelTile(d, now), const SizedBox(height: 8)],
          ],
        ],
      ),
    );
  }

  Widget _pendingTile(OnlineArena d) {
    final incoming = d.clanB == _mine;
    return LuxuryCard(
      key: Key('duel_pending_${d.id}'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(incoming ? Icons.mail_outline : Icons.outbox_outlined, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      incoming
                          ? tx('[${_other(d)}] fordert euch heraus', '[${_other(d)}] challenges you')
                          : tx('Wartet auf [${_other(d)}]', 'Waiting for [${_other(d)}]'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${d.timeLabel} · ${d.minutes} min',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (incoming && widget.canLead)
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    key: Key('duel_decline_${d.id}'),
                    onPressed: () => _answer(d, false),
                    child: Text(tx('Ablehnen', 'Decline')),
                  ),
                  FilledButton(
                    key: Key('duel_accept_${d.id}'),
                    onPressed: () => _answer(d, true),
                    child: Text(tx('Annehmen', 'Accept')),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _duelTile(OnlineArena d, DateTime now) => LuxuryCard(
    key: Key('duel_open_${d.id}'),
    onTap: () => _open(d),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      children: [
        Icon(
          d.accepted && d.running(now) ? Icons.local_fire_department : Icons.shield_outlined,
          color: AppColors.gold,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx('Gegen [${_other(d)}]', 'Against [${_other(d)}]'),
                style: const TextStyle(fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${d.timeLabel} · ${arenaPhase(d, now)}',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: AppColors.gold),
      ],
    ),
  );
}

// ---------------------------------------------------------------- Herausfordern

/// Anderen Clan zum Duell herausfordern.
class CreateClanDuelPage extends StatefulWidget {
  const CreateClanDuelPage({super.key, required this.clan});
  final OnlineClan clan;

  @override
  State<CreateClanDuelPage> createState() => _CreateClanDuelPageState();
}

class _CreateClanDuelPageState extends State<CreateClanDuelPage> {
  late final Future<List<OnlineClan>> _clans = OnlineService.instance.api.clans();
  String? _other;
  int _tc = 2;
  int _min = 1;
  bool _busy = false;

  Future<void> _send() async {
    final other = _other;
    if (other == null || _busy) return;
    setState(() => _busy = true);
    final (m, inc) = duelTimeControls[_tc];
    try {
      await OnlineService.instance.api.createClanDuel(
        otherClanId: other,
        initialMs: m * 60000,
        incrementMs: inc * 1000,
        minutes: duelMinutes[_min],
      );
      if (mounted) {
        _snack(
          context,
          tx('Herausforderung gesendet. Sie gilt 24 Stunden.', 'Challenge sent. It is valid for 24 hours.'),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) _snack(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Clan herausfordern', 'Challenge a clan'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          SectionHeader(tx('Gegner-Clan', 'Opponent clan')),
          const SizedBox(height: 8),
          FutureBuilder(
            future: _clans,
            builder: (context, snap) {
              if (snap.hasError) {
                return Text(snap.error.toString(), style: TextStyle(color: AppColors.textMuted));
              }
              if (!snap.hasData) {
                return Center(child: CircularProgressIndicator(color: AppColors.gold));
              }
              final others = [for (final c in snap.data!) if (c.id != widget.clan.id) c];
              if (others.isEmpty) {
                return Text(
                  tx('Es gibt noch keinen anderen Clan.', 'There is no other clan yet.'),
                  style: TextStyle(color: AppColors.textMuted),
                );
              }
              return Column(
                children: [
                  for (final c in others) ...[
                    LuxuryCard(
                      key: Key('duel_clan_${c.tag}'),
                      onTap: () => setState(() => _other = c.id),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      background: _other == c.id
                          ? LinearGradient(colors: [AppColors.cardWarm, AppColors.surfaceHigh])
                          : null,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Color(c.color ?? 0xFFD4B477),
                            child: Text(c.tag.substring(0, 1), style: const TextStyle(color: Colors.white)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '[${c.tag}] ${c.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            tx('${c.memberCount} Mitgl.', '${c.memberCount} memb.'),
                            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                          ),
                          if (_other == c.id) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.check_circle, color: AppColors.gold),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          SectionHeader(tx('Bedenkzeit', 'Time control')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, (m, inc)) in duelTimeControls.indexed)
                ChoiceChip(
                  key: Key('duel_tc_$i'),
                  label: Text('$m+$inc'),
                  selected: _tc == i,
                  onSelected: (_) => setState(() => _tc = i),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SectionHeader(tx('Dauer', 'Duration')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, m) in duelMinutes.indexed)
                ChoiceChip(
                  key: Key('duel_min_$i'),
                  label: Text('$m min'),
                  selected: _min == i,
                  onSelected: (_) => setState(() => _min = i),
                ),
            ],
          ),
          const SizedBox(height: 20),
          GoldButton(
            key: const Key('duel_send'),
            label: tx('Herausfordern', 'Send challenge'),
            icon: Icons.send,
            onPressed: () {
              if (_other == null) {
                _snack(context, tx('Bitte zuerst einen Clan wählen.', 'Please pick a clan first.'));
              } else {
                _send();
              }
            },
          ),
          const SizedBox(height: 8),
          Text(
            tx(
              'Der andere Clan hat 24 Stunden Zeit zum Annehmen. Danach beginnt das Duell nach 2 Minuten.',
              'The other clan has 24 hours to accept. The duel then starts after 2 minutes.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
