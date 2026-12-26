import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../shop/shop_service.dart';
import '../storage/app_data.dart';
import '../treasury/share_image.dart';
import 'chronicle.dart';
import 'premium_features.dart';
import 'premium_widgets.dart';
import '../../core/widgets/left_to_right.dart';

/// Schach-Rückblick. Das Jahr ist gratis, die Monate sind Premium.
class ChroniclePage extends StatefulWidget {
  const ChroniclePage({super.key});
  @override
  State<ChroniclePage> createState() => _ChroniclePageState();
}

class _ChroniclePageState extends State<ChroniclePage> {
  final _boundary = GlobalKey();
  ChroniclePeriod? _selected;
  bool _busy = false;

  (ChroniclePeriod, int)? _cacheKey;
  Chronicle? _cache;

  Chronicle _chronicle(ChroniclePeriod p) {
    final key = (p, AppData.instance.history.length);
    if (_cacheKey != key) {
      _cacheKey = key;
      _cache = Chronicle.of(AppData.instance.history, p);
    }
    return _cache!;
  }

  Future<void> _share(Chronicle c) async {
    if (_busy) return;
    setState(() => _busy = true);
    String text;
    try {
      final ro = _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await ro.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final r = await shareImage(
        data!.buffer.asUint8List(),
        fileName: 'chessregent-${c.period.year}${c.period.month == null ? '' : '-${c.period.month}'}.png',
        text: tx('Mein Schach-Rückblick ${c.period.title} mit ChessRegent',
            'My chess recap ${c.period.title} with ChessRegent'),
      );
      text = switch (r) {
        ShareOutcome.shared => tx('Geteilt.', 'Shared.'),
        ShareOutcome.cancelled => '',
        ShareOutcome.downloaded => tx('Bild gespeichert (Downloads).', 'Picture saved (downloads).'),
        _ => tx('Teilen geht hier leider nicht.', 'Sharing is not available here.'),
      };
    } catch (_) {
      text = tx('Teilen hat nicht geklappt.', 'Sharing failed.');
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (text.isNotEmpty) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) => RoyalScaffold(
        appBar: AppBar(title: Text(PremiumFeature.chronicle.title), centerTitle: true),
        child: ListenableBuilder(
          listenable: Listenable.merge([AppData.instance, ShopService.instance]),
          builder: (context, _) {
            final history = AppData.instance.history;
            final years = chroniclePeriods(history, months: false);
            final months = chroniclePeriods(history, months: true).take(12).toList();
            if (years.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: LuxuryCard(
                    key: const Key('chronicle_empty'),
                    child: Text(tx('Noch keine beendeten Partien. Nach deiner ersten Partie beginnt dein Rückblick.',
                        'No finished games yet. Your recap starts after your first game.')),
                  ),
                ),
              );
            }
            final p = _selected ?? years.first;
            final locked = p.month != null && !ShopService.instance.premium;
            Widget chip(ChroniclePeriod x) => ChoiceChip(
                  key: Key('chronicle_${x.year}_${x.month ?? 0}'),
                  avatar: x.month != null && !ShopService.instance.premium
                      ? Icon(Icons.lock_outline, size: 15, color: AppColors.gold)
                      : null,
                  label: Text(x.title),
                  selected: x == p,
                  onSelected: (_) => setState(() => _selected = x),
                );
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final y in years) chip(y),
                  for (final m in months) chip(m),
                ]),
                const SizedBox(height: 20),
                if (locked) ...[
                  LuxuryCard(
                    key: const Key('chronicle_locked'),
                    child: PointList(PremiumFeature.chronicle.points),
                  ),
                  const SizedBox(height: 18),
                  const PremiumButtons(),
                ] else ...[
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: RepaintBoundary(
                        key: _boundary,
                        child: ChronicleCard(
                          chronicle: _chronicle(p),
                          playerName: AppData.instance.profile.displayName,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GoldButton(
                    key: const Key('chronicle_share'),
                    icon: Icons.ios_share,
                    label: tx('Als Bild teilen', 'Share as picture'),
                    onPressed: () => _share(_chronicle(p)),
                  ),
                ],
              ],
            );
          },
        ),
      );
}

// Feste Farben, damit geteilte Bilder immer gleich aussehen.
const _bg = Color(0xFF101114);
const _panel = Color(0xFF26272E);
const _gold = Color(0xFFD4B477);
const _goldLight = Color(0xFFEBD9A8);
const _text = Color(0xFFF5F0E6);
const _muted = Color(0xFFB9B0A0);

/// Bildkarte des Rückblicks, feste Größe 360 × 560.
class ChronicleCard extends StatelessWidget {
  const ChronicleCard({super.key, required this.chronicle, required this.playerName});
  final Chronicle chronicle;
  final String playerName;

  Widget _big(String value, String label) => Expanded(
        child: Column(children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, maxLines: 1, style: AppText.display(27, weight: 700, color: _goldLight)),
          ),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: _muted, fontSize: 11)),
        ]),
      );

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _text, fontSize: 12.5, fontWeight: FontWeight.w600)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final c = chronicle;
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        key: const Key('chronicle_card'),
        width: 360,
        height: 560,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_panel, _bg]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _gold, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
            child: DefaultTextStyle(
              style: const TextStyle(color: _text, fontSize: 13, decoration: TextDecoration.none),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Center(child: CrownMark(size: 40)),
                const SizedBox(height: 10),
                Text(tx('SCHACH-RÜCKBLICK', 'CHESS RECAP'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _gold, fontSize: 11, letterSpacing: AppText.tracking(3), fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(c.period.title, style: AppText.display(38, weight: 700, color: _goldLight)),
                ),
                const SizedBox(height: 4),
                Text('$playerName · ${c.honorTitle}',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 22),
                Row(children: [
                  _big('${c.games}', tx('Partien', 'games')),
                  _big('${c.tally.wins}', tx('Siege', 'wins')),
                  _big('${c.days}', tx('Spieltage', 'days played')),
                ]),
                const SizedBox(height: 18),
                Container(height: 1, color: _gold.withValues(alpha: 0.35)),
                const SizedBox(height: 10),
                _line(tx('Zeit am Brett', 'Time at the board'), c.playTime),
                _line(tx('Längste Serie', 'Longest streak'),
                    tx('${c.streak} ${c.streak == 1 ? 'Tag' : 'Tage'} in Folge', '${c.streak} ${c.streak == 1 ? 'day' : 'days'} in a row')),
                _line(tx('Längste Partie', 'Longest game'), tx('${c.longestMoves} Züge', '${c.longestMoves} moves')),
                if (c.opening != null) _line(tx('Lieblingseröffnung', 'Favourite opening'), c.opening!.name),
                if (c.bestWinText != null) _line(tx('Stärkster Sieg', 'Strongest win'), c.bestWinText!),
                if (c.gems > 0) _line(tx('Glanzzüge', 'Masterstrokes'), '${c.gems}'),
                const Spacer(),
                Text(c.period.month == null ? tx('Partien je Monat', 'Games per month') : tx('Partien je Wochentag', 'Games per weekday'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _muted, fontSize: 11)),
                const SizedBox(height: 6),
                _Bars(c.buckets, months: c.period.month == null),
                const Spacer(),
                Text(AppInfo.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _gold, fontSize: 10.5, letterSpacing: AppText.tracking(3), fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kleine Säulen; nur die höchste trägt ihre Zahl.
class _Bars extends StatelessWidget {
  const _Bars(this.values, {required this.months});
  final List<int> values;
  final bool months;

  @override
  Widget build(BuildContext context) {
    final top = values.reduce((a, b) => a > b ? a : b);
    final first = values.indexOf(top);
    final names = months
        ? const ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D']
        : [
            tx('Mo', 'Mo'),
            tx('Di', 'Tu'),
            tx('Mi', 'We'),
            tx('Do', 'Th'),
            tx('Fr', 'Fr'),
            tx('Sa', 'Sa'),
            tx('So', 'Su'),
          ];
    return LeftToRight(child: SizedBox(
      height: 78,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, v) in values.indexed)
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (i == first && top > 0)
                  Text('$v', style: const TextStyle(color: _text, fontSize: 10.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Container(
                  width: 12,
                  height: top == 0 || v == 0 ? 1.5 : 4 + 38 * v / top,
                  decoration: BoxDecoration(
                    color: v == 0 ? _muted.withValues(alpha: 0.35) : _gold,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(names[i], style: const TextStyle(color: _muted, fontSize: 10)),
              ]),
            ),
        ],
      ),
    ));
  }
}
