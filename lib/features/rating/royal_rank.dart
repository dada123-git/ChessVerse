/// Royal-Ränge: zehn Stufen von Royal Copper bis ChessRegent Legend.
///
/// - Jede Wertungskategorie (Bullet, Blitz, Rapid, Computer) hat ihren
///   eigenen Rang. Vorläufige Wertungen haben noch keinen Rang.
/// - Öffentlicher Profilrang = höchster bestätigter aktueller Online-Rang.
///   Computer-Ränge werden getrennt gezeigt.
/// - Belohnungen (Banner-Rahmen ab 0.67) richten sich nach dem höchsten je
///   bestätigten Rang aus allen Kategorien (Rekord, [CategoryRating.peak]).
///   Sie bleiben deshalb auch nach einem Abstieg erhalten. Entscheidung:
///   Computer zählt hier mit, damit Belohnungen auch offline erreichbar sind.
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import 'rating_book.dart';

enum RoyalRank {
  // Reihenfolge seit 0.92 (Entscheidung M): Kupfer vor Bronze, weil Bronze
  // eine Legierung aus Kupfer und Zinn ist.
  copper(0, 'I', 'Royal Copper', Color(0xFFC0714A), 'schlichter Kupferrahmen', 'plain copper frame'),
  bronze(1000, 'II', 'Royal Bronze', Color(0xFF9C6B3E), 'gravierter Bronzerahmen', 'engraved bronze frame'),
  silver(1200, 'III', 'Royal Silver', Color(0xFFC9CED6), 'eleganter Silberrahmen', 'elegant silver frame'),
  gold(1400, 'IV', 'Royal Gold', Color(0xFFD4B477), 'ornamentierter Goldrahmen', 'ornamented gold frame'),
  platinum(1600, 'V', 'Royal Platinum', Color(0xFFAFC2CC), 'Metallrahmen in Platin', 'platinum metal frame'),
  emerald(1800, 'VI', 'Royal Emerald', Color(0xFF3FA37A), 'Rahmen mit Smaragd-Akzenten', 'frame with emerald accents'),
  diamond(2000, 'VII', 'Royal Diamond', Color(0xFF9ED8F0), 'Kristallrahmen', 'crystal frame'),
  master(2200, 'VIII', 'Royal Master', Color(0xFF9A76D8), 'Obsidian mit violetten Ornamenten', 'obsidian with violet ornaments'),
  imperial(2400, 'IX', 'Royal Imperial', Color(0xFFC8494A), 'königliches Wappen mit Ornamenten', 'royal crest and ornaments'),
  legend(2600, 'X', 'ChessRegent Legend', Color(0xFFF2D48A), 'Kronen-Design', 'crown design');

  const RoyalRank(this.minElo, this.numeral, this._title, this.color, this._rewardDe, this._rewardEn);

  /// Untergrenze (einschließlich).
  final int minElo;

  /// Römische Stufe I–X.
  final String numeral;

  /// Name (Eigenname, auf Deutsch und Englisch gleich).
  final String _title;
  String get title => tx(_title, _title);

  /// Leitfarbe des Rangs.
  final Color color;

  final String _rewardDe;
  final String _rewardEn;

  /// Kosmetische Belohnung (Banner-Rahmen).
  String get reward => tx(_rewardDe, _rewardEn);

  /// Obergrenze (ausschließlich), null bei Legend.
  int? get maxElo => this == legend ? null : RoyalRank.values[index + 1].minElo;

  RoyalRank? get next => this == legend ? null : RoyalRank.values[index + 1];

  /// Spanne als Text („1000–1199“, „unter 1000“, „ab 2600“).
  String get rangeText {
    if (this == copper) return tx('unter 1000', 'below 1000');
    if (this == legend) return tx('ab 2600', '2600+');
    return '$minElo–${maxElo! - 1}';
  }

  static RoyalRank forElo(int elo) {
    var r = copper;
    for (final x in values) {
      if (elo >= x.minElo) r = x;
    }
    return r;
  }
}

/// Rang einer Kategorie, null solange die Wertung vorläufig ist.
RoyalRank? rankOf(CategoryRating s, [DateTime? now]) =>
    s.provisional(now) ? null : RoyalRank.forElo(s.rating);

/// Öffentlicher Profilrang: höchster bestätigter aktueller Online-Rang.
(RatingCategory, RoyalRank)? publicRank(RatingBook book, [DateTime? now]) {
  final best = book.bestConfirmedOnline(now);
  if (best == null) return null;
  return (best.$1, RoyalRank.forElo(best.$2));
}

/// Höchster je erreichter Rang aus allen Kategorien (für Belohnungen).
/// Grundlage ist der Rekord jeder Kategorie, der nur bestätigte Werte zählt.
RoyalRank? highestReachedRank(RatingBook book) {
  RoyalRank? best;
  for (final c in RatingCategory.values) {
    final p = book[c].peak;
    if (p == null) continue;
    final r = RoyalRank.forElo(p);
    if (best == null || r.index > best.index) best = r;
  }
  return best;
}

/// Ist die Belohnung von [rank] freigeschaltet?
bool rankRewardUnlocked(RatingBook book, RoyalRank rank) {
  final h = highestReachedRank(book);
  return h != null && h.index >= rank.index;
}

/// Fortschritt zum nächsten Rang (0–1) und fehlende Punkte.
/// Für Legend: (1, 0).
(double, int) rankProgress(int elo) {
  final r = RoyalRank.forElo(elo);
  final next = r.next;
  if (next == null) return (1, 0);
  final lo = r == RoyalRank.copper ? 600 : r.minElo;
  final span = next.minElo - lo;
  final p = ((elo - lo) / span).clamp(0.0, 1.0);
  return (p, max(0, next.minElo - elo));
}

// ── Abzeichen ─────────────────────────────────────────────────────────

/// Rang-Abzeichen. Jede Stufe hat eine eigene Form, nicht nur eine Farbe.
/// [rank] null = noch ohne Rang (vorläufig).
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank, this.size = 40, this.locked = false, this.tint, this.label});

  final RoyalRank? rank;
  final double size;

  /// Andere Farbe bei gleicher Form (für die Computer-Stufen Holz und Eisen).
  final Color? tint;

  /// Name für Vorlesehilfen, falls abweichend vom Rang.
  final String? label;

  /// Ausgegraut (noch nicht erreicht).
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label ?? rank?.title ?? tx('Ohne Rang', 'Unranked'),
      child: SizedBox(
        width: size,
        height: size * 1.12,
        child: CustomPaint(painter: _RankPainter(rank, locked, tint)),
      ),
    );
  }
}

class _RankPainter extends CustomPainter {
  _RankPainter(this.rank, this.locked, [this.tint]);

  final RoyalRank? rank;
  final bool locked;
  final Color? tint;

  static const _ink = Color(0xFF101114);

  Color _c(Color c) {
    if (!locked) return c;
    // Gedämpft, aber die Farbe bleibt erkennbar (man sieht, was kommt).
    final g = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b;
    final grey = Color.from(alpha: c.a, red: g, green: g, blue: g);
    return Color.lerp(c, grey, 0.45)!.withValues(alpha: c.a * 0.6);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = rank;
    if (r == null) {
      _unranked(canvas, w, h);
      return;
    }
    final base = _c(tint ?? r.color);
    final dark = Color.lerp(base, _ink, 0.55)!;
    final light = Color.lerp(base, const Color(0xFFFFFFFF), 0.35)!;
    final body = _bodyPath(r, w, h);
    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: r == RoyalRank.master
            ? [_c(const Color(0xFF2A2236)), _c(const Color(0xFF120E18))]
            : [light, base, dark],
      ).createShader(Offset.zero & size);
    canvas.drawPath(body, fill);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, w * 0.045)
      ..color = r == RoyalRank.master ? base : dark;
    canvas.drawPath(body, stroke);

    switch (r) {
      case RoyalRank.copper:
        break;
      case RoyalRank.bronze:
        // Gravur: zweite, feine Innenlinie.
        canvas.drawPath(
          _shield(w, h, inset: w * 0.12),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.8, w * 0.025)
            ..color = dark.withValues(alpha: 0.8),
        );
      case RoyalRank.silver:
        // Elegant: doppelter heller Rand.
        canvas.drawPath(
          _shield(w, h, inset: w * 0.1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.8, w * 0.03)
            ..color = _c(const Color(0xFFFFFFFF)).withValues(alpha: 0.75),
        );
      case RoyalRank.gold:
        // Ornament: Lorbeer-Punkte an beiden Seiten.
        final dot = Paint()..color = _c(const Color(0xFFFFF1C8));
        for (var i = 0; i < 4; i++) {
          final y = h * (0.3 + i * 0.12);
          canvas.drawCircle(Offset(w * 0.14 + i * w * 0.03, y), w * 0.035, dot);
          canvas.drawCircle(Offset(w * 0.86 - i * w * 0.03, y), w * 0.035, dot);
        }
      case RoyalRank.platinum:
        // Metallplatte: Nieten in den Ecken.
        final rivet = Paint()..color = dark;
        for (final o in [
          Offset(w * 0.27, h * 0.2),
          Offset(w * 0.73, h * 0.2),
          Offset(w * 0.27, h * 0.8),
          Offset(w * 0.73, h * 0.8),
        ]) {
          canvas.drawCircle(o, w * 0.035, rivet);
        }
      case RoyalRank.emerald:
        // Smaragd oben.
        final gem = Path()
          ..moveTo(w * 0.5, h * 0.08)
          ..lineTo(w * 0.6, h * 0.17)
          ..lineTo(w * 0.5, h * 0.26)
          ..lineTo(w * 0.4, h * 0.17)
          ..close();
        canvas.drawPath(gem, Paint()..color = _c(const Color(0xFF7BE0B3)));
        canvas.drawPath(
          gem,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.8, w * 0.025)
            ..color = _c(const Color(0xFF0E5A3C)),
        );
      case RoyalRank.diamond:
        // Kristall-Facetten.
        final facet = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(0.7, w * 0.02)
          ..color = _c(const Color(0xFFFFFFFF)).withValues(alpha: 0.7);
        canvas.drawLine(Offset(w * 0.5, 0), Offset(w * 0.5, h), facet);
        canvas.drawLine(Offset(w * 0.06, h * 0.42), Offset(w * 0.94, h * 0.42), facet);
        canvas.drawLine(Offset(w * 0.25, h * 0.2), Offset(w * 0.5, h * 0.42), facet);
        canvas.drawLine(Offset(w * 0.75, h * 0.2), Offset(w * 0.5, h * 0.42), facet);
      case RoyalRank.master:
        // Violette Ornamente.
        final orn = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(0.9, w * 0.03)
          ..color = base;
        canvas.drawArc(Rect.fromLTWH(w * 0.12, h * 0.16, w * 0.3, h * 0.22), pi, pi * 0.9, false, orn);
        canvas.drawArc(Rect.fromLTWH(w * 0.58, h * 0.16, w * 0.3, h * 0.22), pi * 1.1, pi * 0.9, false, orn);
        _crown(canvas, w, h, base, small: true);
      case RoyalRank.imperial:
        // Wappen: Querband + Krone.
        canvas.drawRect(
          Rect.fromLTWH(w * 0.14, h * 0.55, w * 0.72, h * 0.08),
          Paint()..color = _c(const Color(0xFFD4B477)),
        );
        _crown(canvas, w, h, _c(const Color(0xFFD4B477)), small: true);
      case RoyalRank.legend:
        break;
    }

    // Römische Ziffer.
    final numeral = TextPainter(
      text: TextSpan(
        text: r.numeral,
        style: TextStyle(
          color: r == RoyalRank.master
              ? _c(const Color(0xFFE9DDFB))
              : _c(const Color(0xFF15161A)),
          fontSize: w * (r.numeral.length >= 3 ? 0.24 : 0.3),
          fontWeight: FontWeight.w800,
          fontFamily: 'serif',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final cy = r == RoyalRank.legend ? h * 0.62 : h * 0.46;
    numeral.paint(canvas, Offset((w - numeral.width) / 2, cy - numeral.height / 2));
  }

  Path _bodyPath(RoyalRank r, double w, double h) {
    switch (r) {
      case RoyalRank.platinum:
        // Achteck-Platte.
        final c = w * 0.22;
        return Path()
          ..moveTo(c, h * 0.06)
          ..lineTo(w - c, h * 0.06)
          ..lineTo(w * 0.96, h * 0.06 + c)
          ..lineTo(w * 0.96, h * 0.94 - c)
          ..lineTo(w - c, h * 0.94)
          ..lineTo(c, h * 0.94)
          ..lineTo(w * 0.04, h * 0.94 - c)
          ..lineTo(w * 0.04, h * 0.06 + c)
          ..close();
      case RoyalRank.diamond:
        // Kristall (Raute mit flacher Krone).
        return Path()
          ..moveTo(w * 0.25, h * 0.2)
          ..lineTo(w * 0.75, h * 0.2)
          ..lineTo(w * 0.96, h * 0.42)
          ..lineTo(w * 0.5, h * 0.98)
          ..lineTo(w * 0.04, h * 0.42)
          ..close();
      case RoyalRank.legend:
        // Krone.
        return Path()
          ..moveTo(w * 0.06, h * 0.3)
          ..lineTo(w * 0.28, h * 0.5)
          ..lineTo(w * 0.5, h * 0.14)
          ..lineTo(w * 0.72, h * 0.5)
          ..lineTo(w * 0.94, h * 0.3)
          ..lineTo(w * 0.86, h * 0.86)
          ..lineTo(w * 0.14, h * 0.86)
          ..close();
      default:
        return _shield(w, h);
    }
  }

  Path _shield(double w, double h, {double inset = 0}) {
    final l = w * 0.06 + inset;
    final rr = w * 0.94 - inset;
    final t = h * 0.06 + inset;
    final b = h * 0.96 - inset;
    return Path()
      ..moveTo(l, t)
      ..lineTo(rr, t)
      ..lineTo(rr, h * 0.5)
      ..quadraticBezierTo(rr, h * 0.8, w * 0.5, b)
      ..quadraticBezierTo(l, h * 0.8, l, h * 0.5)
      ..close();
  }

  void _crown(Canvas canvas, double w, double h, Color c, {bool small = false}) {
    final y = small ? h * 0.24 : h * 0.3;
    final s = small ? 0.5 : 1.0;
    final cx = w * 0.5;
    final hw = w * 0.22 * s;
    final p = Path()
      ..moveTo(cx - hw, y)
      ..lineTo(cx - hw * 0.55, y - h * 0.1 * s)
      ..lineTo(cx, y - h * 0.02)
      ..lineTo(cx + hw * 0.55, y - h * 0.1 * s)
      ..lineTo(cx + hw, y)
      ..close();
    canvas.drawPath(p, Paint()..color = c);
  }

  void _unranked(Canvas canvas, double w, double h) {
    final p = _shield(w, h);
    canvas.drawPath(p, Paint()..color = const Color(0x22D4B477));
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.0, w * 0.035)
      ..color = const Color(0x99D4B477);
    canvas.drawPath(p, dash);
    final q = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          color: const Color(0xCCD4B477),
          fontSize: w * 0.36,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    q.paint(canvas, Offset((w - q.width) / 2, h * 0.46 - q.height / 2));
  }

  @override
  bool shouldRepaint(_RankPainter old) => old.rank != rank || old.locked != locked || old.tint != tint;
}
