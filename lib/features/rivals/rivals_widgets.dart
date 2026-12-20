/// Königsbriefe: Karte auf der Startseite, Briefseite mit Siegel und die
/// Rivalen-Halle (offene Briefe, gelungene Revanchen).
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_clock.dart';
import '../board/game_page.dart';
import '../engine/chess_engine.dart';
import '../profile/game_labels.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'rival_letters.dart';
import 'rival_service.dart';

/// Rotes Siegelwachs (eigene Farbe, passt zu Gold und Pergament).
const _wax = Color(0xFF8A1E2C);
const _waxDark = Color(0xFF5E1019);
const _parchment = Color(0xFFF5F0E6);
const _parchmentDeep = Color(0xFFE3D3AE);
const _ink = Color(0xFF3A2E1A);

Listenable get _rivalListenable => Listenable.merge([AppData.instance, RivalService.instance]);

RivalState currentRivalState() => RivalService.instance.stateFor(AppData.instance.history);

/// Startet die Revanche mit denselben Einstellungen wie die verlorene Partie.
Widget revengeGamePage(GameRecord loss) {
  final s = loss.settings;
  return GamePage(
    computerLevel: EngineLevel.all[((s.computerLevel ?? 1) - 1).clamp(0, 8)],
    humanColor: s.humanColor,
    thinkTime: ThinkTime.values.firstWhere((t) => t.name == s.thinkTime, orElse: () => ThinkTime.normal),
    timeControl: s.timeBase == null ? null : TimeControl(s.timeBase!, s.timeIncrement ?? 0),
    chess960: s.chess960,
  );
}

// ── Gezeichneter Umschlag mit Wachssiegel ───────────────────────────────

class RoyalEnvelope extends StatelessWidget {
  const RoyalEnvelope({super.key, this.width = 64, this.unread = true});
  final double width;
  final bool unread;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * 0.68,
        child: CustomPaint(painter: _EnvelopePainter(unread)),
      );
}

class _EnvelopePainter extends CustomPainter {
  _EnvelopePainter(this.sealed);
  final bool sealed;

  @override
  void paint(Canvas canvas, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.width * 0.05));
    canvas.drawRRect(
      r.shift(Offset(0, s.height * 0.04)),
      Paint()..color = const Color(0x55000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, s.width * 0.03),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_parchment, _parchmentDeep],
        ).createShader(Offset.zero & s),
    );
    final line = Paint()
      ..color = const Color(0xFFB08A4E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, s.width * 0.018);
    canvas.drawRRect(r.deflate(s.width * 0.035), line..strokeWidth = math.max(0.8, s.width * 0.01));
    canvas.save();
    canvas.clipRRect(r);
    // Klappe
    final flap = Path()
      ..moveTo(0, 0)
      ..lineTo(s.width / 2, s.height * 0.58)
      ..lineTo(s.width, 0);
    canvas.drawPath(flap, line..strokeWidth = math.max(1, s.width * 0.018));
    canvas.drawLine(Offset(0, s.height), Offset(s.width * 0.4, s.height * 0.5), line);
    canvas.drawLine(Offset(s.width, s.height), Offset(s.width * 0.6, s.height * 0.5), line);
    canvas.restore();
    if (sealed) {
      final c = Offset(s.width / 2, s.height * 0.56);
      final rad = s.height * 0.2;
      // unregelmäßiger Wachsrand
      final blob = Path();
      for (var i = 0; i <= 24; i++) {
        final a = i / 24 * math.pi * 2;
        final rr = rad * (1.12 + 0.07 * math.sin(a * 5));
        final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
        i == 0 ? blob.moveTo(p.dx, p.dy) : blob.lineTo(p.dx, p.dy);
      }
      blob.close();
      canvas.drawPath(blob, Paint()..color = _waxDark);
      canvas.drawCircle(
        c,
        rad,
        Paint()
          ..shader = const RadialGradient(colors: [Color(0xFFB23A48), _wax], center: Alignment(-0.3, -0.3))
              .createShader(Rect.fromCircle(center: c, radius: rad)),
      );
      canvas.drawCircle(
        c,
        rad * 0.74,
        Paint()
          ..color = const Color(0xFFD4B477)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.8, rad * 0.08),
      );
      _crown(canvas, c, rad * 0.9);
    }
  }

  void _crown(Canvas canvas, Offset c, double w) {
    final h = w * 0.55;
    final l = c.dx - w / 2, t = c.dy - h / 2;
    final p = Path()
      ..moveTo(l, t + h)
      ..lineTo(l, t + h * 0.25)
      ..lineTo(l + w * 0.25, t + h * 0.6)
      ..lineTo(l + w * 0.5, t)
      ..lineTo(l + w * 0.75, t + h * 0.6)
      ..lineTo(l + w, t + h * 0.25)
      ..lineTo(l + w, t + h)
      ..close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFD4B477));
  }

  @override
  bool shouldRepaint(_EnvelopePainter old) => old.sealed != sealed;
}

// ── Karte auf der Startseite ─────────────────────────────────────────────

/// Zeigt eingetroffene Königsbriefe. Ohne Brief: nichts.
class RoyalLetterCard extends StatelessWidget {
  const RoyalLetterCard({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _rivalListenable,
        builder: (context, _) {
          final st = currentRivalState();
          if (st.letters.isEmpty) return const SizedBox.shrink();
          final first = st.letters.first;
          final unread = st.unread;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LuxuryCard(
              key: const Key('royal_letter_card'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => st.letters.length == 1 ? RoyalLetterPage(letterId: first.id) : const RoyalLettersPage(),
              )),
              child: Row(children: [
                RoyalEnvelope(width: 62, unread: unread > 0),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      unread == 0
                          ? tx('KÖNIGSBRIEF', 'ROYAL LETTER')
                          : unread == 1
                              ? tx('EIN KÖNIGSBRIEF IST EINGETROFFEN', 'A ROYAL LETTER HAS ARRIVED')
                              : tx('$unread KÖNIGSBRIEFE SIND EINGETROFFEN', '$unread ROYAL LETTERS HAVE ARRIVED'),
                      style: AppText.overline(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tx('${letterSender(first)} fordert Revanche', '${letterSender(first)} demands a rematch'),
                      style: AppText.display(17),
                    ),
                    const SizedBox(height: 2),
                    Text(letterSenderRank(first.level),
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                  ]),
                ),
                Icon(Icons.chevron_right, color: AppColors.gold),
              ]),
            ),
          );
        },
      );
}

// ── Briefseite ───────────────────────────────────────────────────────────

class RoyalLetterPage extends StatefulWidget {
  const RoyalLetterPage({super.key, required this.letterId});
  final String letterId;

  @override
  State<RoyalLetterPage> createState() => _RoyalLetterPageState();
}

class _RoyalLetterPageState extends State<RoyalLetterPage> {
  late bool _open;

  @override
  void initState() {
    super.initState();
    _open = RivalService.instance.isOpened(widget.letterId);
  }

  RivalLetter? get _letter =>
      currentRivalState().letters.where((l) => l.id == widget.letterId).firstOrNull;

  void _breakSeal() {
    setState(() => _open = true);
    RivalService.instance.open(widget.letterId);
  }

  @override
  Widget build(BuildContext context) {
    final l = _letter;
    return RoyalScaffold(
      appBar: AppBar(title: Text(tx('Königsbrief', 'Royal letter'), style: AppText.display(20)), centerTitle: true),
      child: l == null
          ? Center(child: Text(tx('Dieser Brief ist nicht mehr da.', 'This letter is gone.')))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (c, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: c),
                  ),
                  child: _open ? _LetterSheet(key: const Key('letter_open'), letter: l) : _sealed(l),
                ),
              ],
            ),
    );
  }

  Widget _sealed(RivalLetter l) => Column(
        key: const Key('letter_sealed'),
        children: [
          const SizedBox(height: 12),
          Text(tx('Ein versiegelter Brief', 'A sealed letter'), style: AppText.display(24)),
          const SizedBox(height: 6),
          Text(tx('von ${letterSender(l)}', 'from ${letterSender(l)}'),
              style: TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 26),
          Semantics(
            button: true,
            label: tx('Siegel brechen', 'Break the seal'),
            child: GestureDetector(
              key: const Key('letter_seal'),
              onTap: _breakSeal,
              child: const MouseRegion(
                cursor: SystemMouseCursors.click,
                child: RoyalEnvelope(width: 260),
              ),
            ),
          ),
          const SizedBox(height: 22),
          GoldButton(
            key: const Key('letter_break_seal'),
            label: tx('Siegel brechen', 'Break the seal'),
            icon: Icons.mark_email_unread_outlined,
            onPressed: _breakSeal,
          ),
        ],
      );
}

class _LetterSheet extends StatelessWidget {
  const _LetterSheet({super.key, required this.letter});
  final RivalLetter letter;

  @override
  Widget build(BuildContext context) {
    final paras = letterParagraphs(letter, AppData.instance.profile.displayName);
    final s = letter.loss.settings;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_parchment, Color(0xFFEDE2C8)],
          ),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFB08A4E), width: 1.4),
          boxShadow: [BoxShadow(color: AppColors.softShadow(0.5), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: DefaultTextStyle(
          style: const TextStyle(color: _ink, fontSize: 15.5, height: 1.45),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const CrownMark(size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(tx('KÖNIGSBRIEF', 'ROYAL LETTER'),
                    style: AppText.overline(color: const Color(0xFF8C6A2E))),
              ),
              Text(dateLabel(letter.loss.endedAt).split(',').first,
                  style: const TextStyle(color: Color(0xFF8C6A2E), fontSize: 12)),
            ]),
            const SizedBox(height: 16),
            Text(paras.first, style: AppText.display(20, color: _ink)),
            for (final p in paras.skip(1)) ...[const SizedBox(height: 10), Text(p)],
            const SizedBox(height: 18),
            Text(letterSignature(letter), style: const TextStyle(fontStyle: FontStyle.italic)),
            const SizedBox(height: 2),
            Text(letterSender(letter), style: AppText.display(18, color: _ink, weight: 700)),
            Text(letterSenderRank(letter.level), style: const TextStyle(color: Color(0xFF6B5634), fontSize: 12.5)),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        tx('Gleiche Einstellungen wie beim letzten Mal: ${settingsDetails(s)}',
            'Same settings as last time: ${settingsDetails(s)}'),
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
      ),
      const SizedBox(height: 14),
      GoldButton(
        key: const Key('letter_accept'),
        label: tx('Revanche annehmen', 'Accept the rematch'),
        icon: Icons.replay_rounded,
        onPressed: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => revengeGamePage(letter.loss)),
        ),
      ),
      const SizedBox(height: 8),
      TextButton(
        key: const Key('letter_dismiss'),
        onPressed: () {
          RivalService.instance.dismiss(letter.id);
          Navigator.of(context).maybePop();
        },
        child: Text(tx('Brief ablegen', 'Put the letter away'), style: TextStyle(color: AppColors.textMuted)),
      ),
    ]);
  }
}

// ── Rivalen-Halle ────────────────────────────────────────────────────────

class RoyalLettersPage extends StatelessWidget {
  const RoyalLettersPage({super.key});

  @override
  Widget build(BuildContext context) => RoyalScaffold(
        appBar: AppBar(title: Text(tx('Königsbriefe', 'Royal letters'), style: AppText.display(20)), centerTitle: true),
        child: ListenableBuilder(
          listenable: _rivalListenable,
          builder: (context, _) {
            final st = currentRivalState();
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              children: [
                PageHeader(
                  overline: tx('Revanche', 'Rematch'),
                  title: tx('Königsbriefe', 'Royal letters'),
                  subtitle: tx(
                      'Wer dich besiegt, schickt dir einen versiegelten Brief und fordert Revanche.',
                      'Whoever beats you sends a sealed letter and demands a rematch.'),
                ),
                const SizedBox(height: 16),
                LuxuryCard(
                  key: const Key('revenge_count'),
                  child: Row(children: [
                    GoldIconBadge(Icons.military_tech_outlined),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(tx('Gelungene Revanchen', 'Rematches won'), style: AppText.display(17)),
                    ),
                    Text('${st.revenges.length}', style: AppText.display(26, weight: 700, color: AppColors.gold)),
                  ]),
                ),
                const SizedBox(height: 22),
                SectionHeader(tx('Offene Briefe', 'Open letters')),
                const SizedBox(height: 10),
                if (st.letters.isEmpty)
                  Text(
                    tx('Gerade fordert dich niemand heraus. Verlierst du gegen den Computer, kommt hier ein Brief an.',
                        'Nobody is challenging you right now. If you lose to the computer, a letter arrives here.'),
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                for (final l in st.letters)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: LuxuryCard(
                      key: Key('rival_letter_${l.id}'),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => RoyalLetterPage(letterId: l.id))),
                      child: Row(children: [
                        RoyalEnvelope(width: 52, unread: !l.opened),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(letterSender(l), style: AppText.display(16)),
                            Text(
                              '${letterSenderRank(l.level)} · ${dateLabel(l.loss.endedAt).split(',').first}',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                          ]),
                        ),
                        if (!l.opened)
                          Text(tx('NEU', 'NEW'), style: AppText.overline()),
                      ]),
                    ),
                  ),
                if (st.revenges.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  SectionHeader(tx('Ehrenhalle', 'Hall of honour')),
                  const SizedBox(height: 10),
                  for (final r in st.revenges.take(20))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.verified_outlined, color: AppColors.gold),
                      title: Text(tx('Revanche gegen Stufe ${r.level}', 'Rematch vs level ${r.level}')),
                      subtitle: Text(
                        '${letterSenderRank(r.level)} · ${dateLabel(r.win.endedAt).split(',').first}',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      );
}
