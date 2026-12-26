/// Darstellung des Royal Banners (ohne Animation).
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../achievements/royal_achievement_widgets.dart';
import '../achievements/royal_achievements.dart';
import '../profile/player_avatar.dart';
import '../rating/royal_rank.dart';
import '../storage/app_data.dart';
import '../storage/models.dart';
import 'banner_model.dart';

/// Farben einer Kollektion.
class BannerLook {
  const BannerLook({
    required this.top,
    required this.bottom,
    required this.accent,
    this.text = const Color(0xFFF5F0E6),
    this.muted = const Color(0xFFCFC6B4),
  });

  final Color top;
  final Color bottom;
  final Color accent;
  final Color text;
  final Color muted;

  static BannerLook of(BannerStyle s) => switch (s) {
    BannerStyle.royalLuxury => const BannerLook(
      top: Color(0xFF202126), bottom: Color(0xFF101114), accent: Color(0xFFD4B477)),
    BannerStyle.classic => const BannerLook(
      top: Color(0xFF3A3024), bottom: Color(0xFF1C1813), accent: Color(0xFFE3D3AE)),
    BannerStyle.vintageClub => const BannerLook(
      top: Color(0xFF2E3A2C), bottom: Color(0xFF1A1F17), accent: Color(0xFFC9A86A),
      muted: Color(0xFFD9CBA8)),
    BannerStyle.artDeco => const BannerLook(
      top: Color(0xFF15161A), bottom: Color(0xFF0B0B0D), accent: Color(0xFFE6CF9A)),
    BannerStyle.esport => const BannerLook(
      top: Color(0xFF15202B), bottom: Color(0xFF0B1118), accent: Color(0xFF4FC3D9),
      muted: Color(0xFFB4C6D2)),
    BannerStyle.obsidian => const BannerLook(
      top: Color(0xFF1A1620), bottom: Color(0xFF07060A), accent: Color(0xFF9A76D8),
      muted: Color(0xFFC5BCD6)),
    BannerStyle.emerald => const BannerLook(
      top: Color(0xFF0F3B2C), bottom: Color(0xFF07201A), accent: Color(0xFFD4B477),
      muted: Color(0xFFBFD8C9)),
    BannerStyle.crystal => const BannerLook(
      top: Color(0xFF1C3443), bottom: Color(0xFF0C1720), accent: Color(0xFFB8E4F5),
      muted: Color(0xFFC3D8E2)),
    BannerStyle.imperial => const BannerLook(
      top: Color(0xFF4A1620), bottom: Color(0xFF1C080C), accent: Color(0xFFD4B477),
      muted: Color(0xFFE2C9C2)),
    BannerStyle.legend => const BannerLook(
      top: Color(0xFF241C0C), bottom: Color(0xFF0A0805), accent: Color(0xFFF2D48A)),
  };
}

/// Werte, die das Banner zeigt.
class BannerInfo {
  const BannerInfo({
    required this.profile,
    required this.rank,
    required this.eloLabel,
    required this.provisional,
  });

  /// Aus AppData: öffentlicher Rang, sonst Computer.
  factory BannerInfo.fromData(AppData d) {
    final pub = publicRank(d.ratings);
    if (pub != null) {
      final s = d.ratings[pub.$1];
      return BannerInfo(
        profile: d.profile,
        rank: pub.$2,
        eloLabel: tx('${pub.$1.label}-Elo ${s.rating}', '${pub.$1.label} Elo ${s.rating}'),
        provisional: false,
      );
    }
    // Gegen den Computer gibt es keine Elo: ohne Online-Wertung kein Rang.
    final cat = d.ratings.headlineOnline();
    return BannerInfo(
      profile: d.profile,
      rank: null,
      eloLabel: cat == null
          ? tx('Noch keine Online-Elo', 'No online Elo yet')
          : tx('${cat.label}-Elo ${d.ratings[cat].rating}',
              '${cat.label} Elo ${d.ratings[cat].rating}'),
      provisional: true,
    );
  }

  final PlayerProfile profile;
  final RoyalRank? rank;
  final String eloLabel;
  final bool provisional;
}

/// Das Banner. Breite = verfügbare Breite, Höhe passt sich an.
class RoyalBanner extends StatelessWidget {
  const RoyalBanner({super.key, required this.banner, required this.info, this.nameKey});

  final ResolvedBanner banner;
  final BannerInfo info;

  /// Schlüssel für den Namen (Tests).
  final Key? nameKey;

  @override
  Widget build(BuildContext context) {
    final look = BannerLook.of(banner.style);
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.isFinite ? c.maxWidth : 420.0;
        final h = (w * 0.42).clamp(150.0, 210.0);
        final s = (h / 170).clamp(0.85, 1.2);
        final piece = banner.motif.piece;
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: BannerBackgroundPainter(banner.style, look)),
                ),
                if (piece != null)
                  PositionedDirectional(
                    end: -h * 0.06,
                    bottom: -h * 0.12,
                    height: h * 1.12,
                    width: h * 1.12,
                    child: Image.asset(
                      'assets/pieces/w$piece.png',
                      fit: BoxFit.contain,
                      color: look.accent.withValues(alpha: 0.16),
                      colorBlendMode: BlendMode.srcIn,
                    ),
                  ),
                Positioned.fill(
                  child: CustomPaint(painter: _EditionPainter(banner.edition, look)),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(18 * s, 16 * s, 18 * s, 14 * s),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 70 * s,
                        height: 78 * s,
                        child: Stack(
                          children: [
                            Align(
                              alignment: Alignment.topLeft,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: look.accent, width: 1.5),
                                ),
                                child: PlayerAvatar(profile: info.profile, size: 58 * s),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: RankBadge(rank: info.rank, size: 30 * s),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12 * s),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              editionName(banner.edition).toUpperCase(),
                              key: const Key('banner_edition'),
                              maxLines: 1,
                              style: TextStyle(
                                color: banner.edition == Rarity.common
                                    ? look.muted.withValues(alpha: 0.7)
                                    : banner.edition.color,
                                fontSize: 9.5 * s,
                                letterSpacing: AppText.tracking(1.6),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2 * s),
                            Text(
                              info.profile.displayName,
                              key: nameKey ?? const Key('banner_name'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.display(24 * s).copyWith(color: look.text),
                            ),
                            Text(
                              info.rank?.title ?? tx('Noch ohne Rang', 'Unranked'),
                              key: const Key('banner_rank'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: info.rank?.color ?? look.accent,
                                fontSize: 13.5 * s,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              info.eloLabel,
                              key: const Key('banner_elo'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: look.muted, fontSize: 12 * s),
                            ),
                            if (banner.achievements.isNotEmpty) ...[
                              SizedBox(height: 6 * s),
                              Row(
                                children: [
                                  for (final a in banner.achievements) ...[
                                    Tooltip(
                                      message: a.name,
                                      child: AchievementMedal(
                                        key: Key('banner_ach_${a.id}'),
                                        achievement: a,
                                        size: 26 * s,
                                      ),
                                    ),
                                    SizedBox(width: 6 * s),
                                  ],
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: 44 * s),
                    ],
                  ),
                ),
                if (banner.crest != BannerCrest.none)
                  PositionedDirectional(
                    top: 12 * s,
                    end: 14 * s,
                    width: 34 * s,
                    height: 40 * s,
                    child: CustomPaint(
                      key: const Key('banner_crest'),
                      painter: _CrestPainter(banner.crest, look),
                    ),
                  ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _FramePainter(banner.frame)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Banner des Spielers aus AppData (für Profil und Editor).
class MyRoyalBanner extends StatelessWidget {
  const MyRoyalBanner({super.key, this.config, this.nameKey});

  /// Vorschau mit dieser Auswahl statt der gespeicherten.
  final BannerConfig? config;
  final Key? nameKey;

  @override
  Widget build(BuildContext context) {
    final d = AppData.instance;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final b = config == null
            ? d.resolvedBanner
            : config!.resolve(d.bannerProgress, d.unlocked.keys.toSet());
        return RoyalBanner(banner: b, info: BannerInfo.fromData(d), nameKey: nameKey);
      },
    );
  }
}

// ── Hintergründe ──────────────────────────────────────────────────────

class BannerBackgroundPainter extends CustomPainter {
  BannerBackgroundPainter(this.style, this.look);

  final BannerStyle style;
  final BannerLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [look.top, look.bottom],
        ).createShader(r),
    );
    final a = look.accent;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    switch (style) {
      case BannerStyle.royalLuxury:
        // Feine goldene Diagonalen + Lichtschein rechts.
        line.color = a.withValues(alpha: 0.07);
        for (var x = -h; x < w; x += 14) {
          canvas.drawLine(Offset(x, h), Offset(x + h, 0), line);
        }
        _glow(canvas, Offset(w * 0.85, h * 0.2), h, a.withValues(alpha: 0.14));
      case BannerStyle.classic:
        // Großes Schachbrett rechts, links ausgeblendet.
        final sq = h / 4;
        for (var i = 0; i < (w / sq).ceil() + 1; i++) {
          for (var j = 0; j < 4; j++) {
            final light = (i + j).isEven;
            final t = (i * sq / w).clamp(0.0, 1.0);
            canvas.drawRect(
              Rect.fromLTWH(i * sq, j * sq, sq, sq),
              Paint()
                ..color = (light ? const Color(0xFFE3D3AE) : const Color(0xFF77634A))
                    .withValues(alpha: 0.05 + 0.28 * t * t),
            );
          }
        }
      case BannerStyle.vintageClub:
        // Filz mit Nadelstreifen + Brettkante unten.
        line.color = a.withValues(alpha: 0.08);
        for (var x = 0.0; x < w; x += 9) {
          canvas.drawLine(Offset(x, 0), Offset(x, h), line);
        }
        final sq = h / 12;
        for (var i = 0; i < w / sq; i++) {
          for (var j = 0; j < 2; j++) {
            canvas.drawRect(
              Rect.fromLTWH(i * sq, h - (j + 1) * sq, sq, sq),
              Paint()
                ..color = ((i + j).isEven ? const Color(0xFFE3D3AE) : const Color(0xFF3B2E20))
                    .withValues(alpha: 0.55),
            );
          }
        }
        canvas.drawLine(Offset(0, h - 2 * sq - 3), Offset(w, h - 2 * sq - 3),
            Paint()..color = a.withValues(alpha: 0.6)..strokeWidth = 1.2);
      case BannerStyle.artDeco:
        // Fächer (Sonnenstrahlen) von unten Mitte rechts + Stufenlinien.
        final c = Offset(w * 0.72, h * 1.05);
        line.color = a.withValues(alpha: 0.18);
        for (var i = 0; i <= 18; i++) {
          final ang = pi + i * pi / 18;
          canvas.drawLine(c, c + Offset(cos(ang), sin(ang)) * w, line);
        }
        for (var k = 1; k <= 4; k++) {
          canvas.drawArc(Rect.fromCircle(center: c, radius: h * 0.28 * k), pi, pi, false,
              Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = a.withValues(alpha: 0.22));
        }
        final step = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = a.withValues(alpha: 0.5);
        for (var k = 0; k < 3; k++) {
          final o = 6.0 + k * 5;
          canvas.drawPath(
              Path()
                ..moveTo(o, h * 0.35)
                ..lineTo(o, o)
                ..lineTo(h * 0.35, o),
              step);
        }
      case BannerStyle.esport:
        // Schräge Leisten + Wabenraster.
        canvas.drawPath(
            Path()
              ..moveTo(w * 0.55, 0)
              ..lineTo(w * 0.7, 0)
              ..lineTo(w * 0.5, h)
              ..lineTo(w * 0.35, h)
              ..close(),
            Paint()..color = a.withValues(alpha: 0.1));
        canvas.drawPath(
            Path()
              ..moveTo(w * 0.74, 0)
              ..lineTo(w * 0.77, 0)
              ..lineTo(w * 0.57, h)
              ..lineTo(w * 0.54, h)
              ..close(),
            Paint()..color = a.withValues(alpha: 0.35));
        line.color = a.withValues(alpha: 0.08);
        const rr = 10.0;
        for (var y = 0.0; y < h + rr; y += rr * 1.5) {
          for (var x = 0.0; x < w + rr; x += rr * sqrt(3)) {
            final off = ((y / (rr * 1.5)).round().isOdd) ? rr * sqrt(3) / 2 : 0.0;
            canvas.drawPath(_hex(Offset(x + off, y), rr * 0.9), line);
          }
        }
      case BannerStyle.obsidian:
        // Glänzende Splitter.
        final rnd = Random(7);
        for (var i = 0; i < 14; i++) {
          final p = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h);
          final path = Path()
            ..moveTo(p.dx, p.dy)
            ..lineTo(p.dx + 30 + rnd.nextDouble() * 60, p.dy + rnd.nextDouble() * 40 - 20)
            ..lineTo(p.dx + rnd.nextDouble() * 40, p.dy + 30 + rnd.nextDouble() * 40)
            ..close();
          canvas.drawPath(path, Paint()..color = Color.lerp(look.top, a, 0.12 + rnd.nextDouble() * 0.1)!.withValues(alpha: 0.5));
          canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..color = a.withValues(alpha: 0.25));
        }
      case BannerStyle.emerald:
        // Rautengitter mit Goldlinien + Edelsteine.
        line.color = a.withValues(alpha: 0.12);
        for (var x = -h; x < w + h; x += 28) {
          canvas.drawLine(Offset(x, 0), Offset(x + h, h), line);
          canvas.drawLine(Offset(x, h), Offset(x + h, 0), line);
        }
        for (final p in [Offset(w * 0.62, h * 0.25), Offset(w * 0.8, h * 0.7), Offset(w * 0.93, h * 0.3)]) {
          final g = Path()
            ..moveTo(p.dx, p.dy - 7)
            ..lineTo(p.dx + 5, p.dy)
            ..lineTo(p.dx, p.dy + 7)
            ..lineTo(p.dx - 5, p.dy)
            ..close();
          canvas.drawPath(g, Paint()..color = const Color(0xFF5FD19F).withValues(alpha: 0.55));
        }
      case BannerStyle.crystal:
        // Facetten aus Dreiecken.
        final rnd = Random(3);
        final cols = 9;
        final cw = w / cols;
        for (var i = 0; i < cols; i++) {
          for (var j = 0; j < 3; j++) {
            final x = i * cw;
            final y = j * h / 3;
            final t = Path()
              ..moveTo(x, y)
              ..lineTo(x + cw, y)
              ..lineTo(x + cw * rnd.nextDouble(), y + h / 3)
              ..close();
            canvas.drawPath(t, Paint()..color = a.withValues(alpha: 0.03 + rnd.nextDouble() * 0.07 * (i / cols + 0.3)));
          }
        }
        _glow(canvas, Offset(w * 0.8, h * 0.3), h * 0.9, a.withValues(alpha: 0.15));
      case BannerStyle.imperial:
        // Lilien-Punktmuster + doppelte Goldbordüre unten.
        final dot = Paint()..color = a.withValues(alpha: 0.13);
        for (var y = 10.0; y < h; y += 22) {
          for (var x = ((y / 22).round().isOdd ? 11.0 : 0.0); x < w; x += 22) {
            _fleur(canvas, Offset(x, y), 3.2, dot);
          }
        }
        canvas.drawRect(Rect.fromLTWH(0, h - 10, w, 2), Paint()..color = a.withValues(alpha: 0.7));
        canvas.drawRect(Rect.fromLTWH(0, h - 6, w, 1), Paint()..color = a.withValues(alpha: 0.5));
      case BannerStyle.legend:
        // Goldener Schein, Strahlen, Sterne.
        _glow(canvas, Offset(w * 0.75, h * 0.45), h * 1.3, a.withValues(alpha: 0.28));
        final c = Offset(w * 0.75, h * 0.45);
        line.color = a.withValues(alpha: 0.12);
        for (var i = 0; i < 24; i++) {
          final ang = i * pi / 12;
          canvas.drawLine(c + Offset(cos(ang), sin(ang)) * h * 0.3, c + Offset(cos(ang), sin(ang)) * w, line);
        }
        final rnd = Random(11);
        for (var i = 0; i < 18; i++) {
          canvas.drawCircle(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h), 0.6 + rnd.nextDouble() * 1.2,
              Paint()..color = a.withValues(alpha: 0.4 + rnd.nextDouble() * 0.4));
        }
    }
    // Lesbarkeit links: dunkler Verlauf hinter dem Text.
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.black.withValues(alpha: 0.35), Colors.black.withValues(alpha: 0)],
          stops: const [0, 0.6],
        ).createShader(r),
    );
  }

  static Path _hex(Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 6; i++) {
      final a = pi / 6 + i * pi / 3;
      final o = c + Offset(cos(a), sin(a)) * r;
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  static void _fleur(Canvas canvas, Offset c, double s, Paint p) {
    canvas.drawCircle(c.translate(0, -s), s * 0.7, p);
    canvas.drawCircle(c.translate(-s, s * 0.3), s * 0.55, p);
    canvas.drawCircle(c.translate(s, s * 0.3), s * 0.55, p);
  }

  @override
  bool shouldRepaint(BannerBackgroundPainter old) => old.style != style;
}

void _glow(Canvas canvas, Offset c, double r, Color color) {
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: c, radius: r)),
  );
}

// ── Edition: Eckornamente ─────────────────────────────────────────────

class _EditionPainter extends CustomPainter {
  _EditionPainter(this.edition, this.look);

  final Rarity edition;
  final BannerLook look;

  @override
  void paint(Canvas canvas, Size size) {
    if (edition == Rarity.common) return;
    final c = edition.color;
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = c.withValues(alpha: 0.8);
    final len = 16.0 + edition.index * 6;
    const m = 9.0;
    // Eckwinkel (ab Rare).
    for (final (o, dx, dy) in [
      (const Offset(m, m), 1.0, 1.0),
      (Offset(w - m, m), -1.0, 1.0),
      (Offset(m, h - m), 1.0, -1.0),
      (Offset(w - m, h - m), -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy + dy * len)
          ..lineTo(o.dx, o.dy)
          ..lineTo(o.dx + dx * len, o.dy),
        p,
      );
      if (edition.index >= Rarity.epic.index) {
        // Epic: Punkt in der Ecke.
        canvas.drawCircle(o + Offset(dx * 4, dy * 4), 2, Paint()..color = c);
      }
      if (edition.index >= Rarity.legendary.index) {
        // Legendary: zweiter, innerer Winkel.
        canvas.drawPath(
          Path()
            ..moveTo(o.dx + dx * 5, o.dy + dy * (len * 0.6 + 5))
            ..lineTo(o.dx + dx * 5, o.dy + dy * 5)
            ..lineTo(o.dx + dx * (len * 0.6 + 5), o.dy + dy * 5),
          p..strokeWidth = 0.9,
        );
      }
    }
    if (edition == Rarity.mythic) {
      // Mythic: Stern-Leiste unten Mitte.
      for (var i = -2; i <= 2; i++) {
        _star(canvas, Offset(w / 2 + i * 14, h - 9), i == 0 ? 4.5 : 3, Paint()..color = c);
      }
    }
  }

  static void _star(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rr = i.isEven ? r : r * 0.45;
      final a = -pi / 2 + i * pi / 5;
      final o = c + Offset(cos(a), sin(a)) * rr;
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(path..close(), p);
  }

  @override
  bool shouldRepaint(_EditionPainter old) => old.edition != edition;
}

// ── Wappen ────────────────────────────────────────────────────────────

class _CrestPainter extends CustomPainter {
  _CrestPainter(this.crest, this.look);

  final BannerCrest crest;
  final BannerLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final a = look.accent;
    final shield = Path()
      ..moveTo(w * 0.08, h * 0.08)
      ..lineTo(w * 0.92, h * 0.08)
      ..lineTo(w * 0.92, h * 0.5)
      ..quadraticBezierTo(w * 0.92, h * 0.82, w * 0.5, h * 0.98)
      ..quadraticBezierTo(w * 0.08, h * 0.82, w * 0.08, h * 0.5)
      ..close();
    canvas.drawPath(shield, Paint()..color = Colors.black.withValues(alpha: 0.35));
    canvas.drawPath(shield, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = a);
    final fill = Paint()..color = a;
    switch (crest) {
      case BannerCrest.none:
        break;
      case BannerCrest.tower:
        canvas.drawRect(Rect.fromLTWH(w * 0.34, h * 0.36, w * 0.32, h * 0.36), fill);
        for (var i = 0; i < 3; i++) {
          canvas.drawRect(Rect.fromLTWH(w * (0.3 + i * 0.15), h * 0.26, w * 0.1, h * 0.12), fill);
        }
      case BannerCrest.knight:
        // Pferdekopf vereinfacht.
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.34, h * 0.74)
            ..lineTo(w * 0.4, h * 0.5)
            ..lineTo(w * 0.3, h * 0.46)
            ..lineTo(w * 0.44, h * 0.26)
            ..lineTo(w * 0.62, h * 0.28)
            ..lineTo(w * 0.7, h * 0.5)
            ..lineTo(w * 0.66, h * 0.74)
            ..close(),
          fill,
        );
      case BannerCrest.lion:
        // Löwenkopf: Mähne + Gesicht.
        final c = Offset(w * 0.5, h * 0.48);
        for (var i = 0; i < 10; i++) {
          final ang = i * pi / 5;
          canvas.drawCircle(c + Offset(cos(ang), sin(ang)) * w * 0.2, w * 0.08, fill);
        }
        canvas.drawCircle(c, w * 0.17, Paint()..color = Color.lerp(a, Colors.black, 0.35)!);
        canvas.drawCircle(c.translate(-w * 0.06, -h * 0.02), w * 0.025, fill);
        canvas.drawCircle(c.translate(w * 0.06, -h * 0.02), w * 0.025, fill);
      case BannerCrest.crown:
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.26, h * 0.62)
            ..lineTo(w * 0.26, h * 0.34)
            ..lineTo(w * 0.38, h * 0.48)
            ..lineTo(w * 0.5, h * 0.28)
            ..lineTo(w * 0.62, h * 0.48)
            ..lineTo(w * 0.74, h * 0.34)
            ..lineTo(w * 0.74, h * 0.62)
            ..close(),
          fill,
        );
        canvas.drawRect(Rect.fromLTWH(w * 0.26, h * 0.65, w * 0.48, h * 0.06), fill);
    }
  }

  @override
  bool shouldRepaint(_CrestPainter old) => old.crest != crest || old.look != look;
}

// ── Rang-Rahmen ───────────────────────────────────────────────────────

class _FramePainter extends CustomPainter {
  _FramePainter(this.rank);

  final RoyalRank rank;

  @override
  void paint(Canvas canvas, Size size) {
    final c = rank.color;
    final dark = Color.lerp(c, Colors.black, 0.45)!;
    final light = Color.lerp(c, Colors.white, 0.35)!;
    final w = size.width;
    final h = size.height;
    final outer = RRect.fromRectAndRadius((Offset.zero & size).deflate(1.5), const Radius.circular(15));
    final inner = outer.deflate(5);
    Paint s(double width, Color col) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = col;

    switch (rank) {
      case RoyalRank.copper:
        canvas.drawRRect(outer, s(3, c));
      case RoyalRank.bronze:
        canvas.drawRRect(outer, s(3, c));
        // Gravur: Strichlinie innen.
        final p = Path()..addRRect(inner);
        for (final m in p.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += 9) {
            canvas.drawPath(m.extractPath(d, d + 4), s(1, dark));
          }
        }
      case RoyalRank.silver:
        canvas.drawRRect(outer, s(2, light));
        canvas.drawRRect(outer.deflate(3.5), s(1, c));
      case RoyalRank.gold:
        canvas.drawRRect(outer, s(3, c));
        canvas.drawRRect(inner, s(1, c.withValues(alpha: 0.7)));
        for (final o in [Offset(w / 2, 4), Offset(w / 2, h - 4)]) {
          _diamond(canvas, o, 6, Paint()..color = c);
        }
        for (final o in [const Offset(10, 10), Offset(w - 10, 10), Offset(10, h - 10), Offset(w - 10, h - 10)]) {
          canvas.drawCircle(o, 4, Paint()..color = c);
          canvas.drawCircle(o, 4, s(1, dark));
        }
      case RoyalRank.platinum:
        canvas.drawRRect(outer, s(5, c));
        canvas.drawRRect(outer, s(1, light));
        for (var x = 24.0; x < w - 20; x += 48) {
          canvas.drawCircle(Offset(x, 4), 1.6, Paint()..color = dark);
          canvas.drawCircle(Offset(x, h - 4), 1.6, Paint()..color = dark);
        }
      case RoyalRank.emerald:
        canvas.drawRRect(outer, s(3, const Color(0xFFD4B477)));
        for (final o in [const Offset(9, 9), Offset(w - 9, 9), Offset(9, h - 9), Offset(w - 9, h - 9), Offset(w / 2, 4), Offset(w / 2, h - 4)]) {
          _diamond(canvas, o, 6, Paint()..color = c);
          _diamond(canvas, o, 6, s(1, const Color(0xFF0E5A3C)));
        }
      case RoyalRank.diamond:
        canvas.drawRRect(outer, s(3, c));
        canvas.drawRRect(inner, s(1, Colors.white.withValues(alpha: 0.5)));
        for (final (o, dx, dy) in [
          (const Offset(4, 4), 1.0, 1.0),
          (Offset(w - 4, 4), -1.0, 1.0),
          (Offset(4, h - 4), 1.0, -1.0),
          (Offset(w - 4, h - 4), -1.0, -1.0),
        ]) {
          final t = Path()
            ..moveTo(o.dx, o.dy)
            ..lineTo(o.dx + dx * 22, o.dy)
            ..lineTo(o.dx, o.dy + dy * 22)
            ..close();
          canvas.drawPath(t, Paint()..color = c.withValues(alpha: 0.75));
          canvas.drawLine(o, o + Offset(dx * 11, dy * 11), s(1, Colors.white.withValues(alpha: 0.8)));
        }
      case RoyalRank.master:
        canvas.drawRRect(outer, s(5, const Color(0xFF15111C)));
        canvas.drawRRect(outer.deflate(2.5), s(1.2, c));
        final orn = s(1.4, c);
        for (final (o, dx, dy) in [
          (const Offset(10, 10), 1.0, 1.0),
          (Offset(w - 10, 10), -1.0, 1.0),
          (Offset(10, h - 10), 1.0, -1.0),
          (Offset(w - 10, h - 10), -1.0, -1.0),
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(o.dx, o.dy + dy * 18)
              ..quadraticBezierTo(o.dx, o.dy, o.dx + dx * 18, o.dy)
              ..moveTo(o.dx + dx * 6, o.dy + dy * 6)
              ..quadraticBezierTo(o.dx + dx * 14, o.dy + dy * 2, o.dx + dx * 14, o.dy + dy * 12),
            orn,
          );
        }
      case RoyalRank.imperial:
        canvas.drawRRect(outer, s(3, const Color(0xFFD4B477)));
        canvas.drawRRect(inner, s(1.5, c));
        // Wappen oben Mitte.
        final cx = w / 2;
        final crest = Path()
          ..moveTo(cx - 11, 0)
          ..lineTo(cx + 11, 0)
          ..lineTo(cx + 11, 10)
          ..quadraticBezierTo(cx + 11, 18, cx, 22)
          ..quadraticBezierTo(cx - 11, 18, cx - 11, 10)
          ..close();
        canvas.drawPath(crest, Paint()..color = c);
        canvas.drawPath(crest, s(1.2, const Color(0xFFD4B477)));
        _crownShape(canvas, Offset(cx, 11), 6, Paint()..color = const Color(0xFFD4B477));
      case RoyalRank.legend:
        canvas.drawRRect(outer, s(4, c));
        canvas.drawRRect(inner, s(1, c.withValues(alpha: 0.7)));
        // Große Krone oben Mitte.
        final cx = w / 2;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, 9), width: 52, height: 18), const Radius.circular(4)),
          Paint()..color = const Color(0xFF101114),
        );
        _crownShape(canvas, Offset(cx, 9), 11, Paint()..color = c);
    }
  }

  static void _diamond(Canvas canvas, Offset c, double r, Paint p) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r * 0.75, c.dy)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - r * 0.75, c.dy)
        ..close(),
      p,
    );
  }

  static void _crownShape(Canvas canvas, Offset c, double r, Paint p) {
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r * 1.6, c.dy + r * 0.6)
        ..lineTo(c.dx - r * 1.6, c.dy - r * 0.5)
        ..lineTo(c.dx - r * 0.8, c.dy + r * 0.1)
        ..lineTo(c.dx, c.dy - r * 0.8)
        ..lineTo(c.dx + r * 0.8, c.dy + r * 0.1)
        ..lineTo(c.dx + r * 1.6, c.dy - r * 0.5)
        ..lineTo(c.dx + r * 1.6, c.dy + r * 0.6)
        ..close(),
      p,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.rank != rank;
}
