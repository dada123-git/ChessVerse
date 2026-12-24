/// Kurze Auftritte rund um eine Partie: Tor zum Spielanfang und
/// Siegerehrung am Ende.
///
/// Tempo-Regeln: Alles läuft genau einmal, danach steht das Bild still. Keine
/// Unschärfe, keine Opacity-Ebenen, nur Verschieben, Drehen und Skalieren.
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ornaments.dart';
import '../settings/settings_service.dart';
import 'chess_board.dart';
import 'chess_position.dart';

abstract final class GameShow {
  /// Dauer des Tors zum Spielanfang.
  static const intro = Duration(milliseconds: 1200);

  /// Dauer der Siegerehrung.
  static const ceremony = Duration(milliseconds: 1500);

  /// Auftritte zeigen? Aus, wenn sie oder alle Animationen in den
  /// Einstellungen aus sind oder das Gerät „Bewegung reduzieren“ meldet.
  static bool enabled(BuildContext context) {
    final s = SettingsService.instance.value;
    return s.animations && s.gameShow && !MediaQuery.disableAnimationsOf(context);
  }
}

/// Spielanfang: Zwei Torflügel mit den Namen liegen über dem Brett und
/// öffnen sich nach oben und unten.
///
/// Sperrt nichts: Tippen öffnet das Tor sofort und erreicht zugleich das
/// Brett darunter.
class GameIntro extends StatefulWidget {
  const GameIntro({
    super.key,
    required this.top,
    required this.bottom,
    required this.topColor,
    required this.onDone,
  });

  final String top;
  final String bottom;

  /// Farbe der Seite, die oben sitzt.
  final PieceColor topColor;
  final VoidCallback onDone;

  @override
  State<GameIntro> createState() => _GameIntroState();
}

class _GameIntroState extends State<GameIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: GameShow.intro)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) widget.onDone();
        })
        ..forward();

  static const _open = Interval(0.58, 1, curve: Curves.easeInCubic);
  static const _crown = Interval(0, 0.25, curve: Curves.easeOutBack);

  @override
  void initState() {
    super.initState();
    _c; // starten
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => widget.onDone(),
      child: IgnorePointer(
        child: RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LayoutBuilder(builder: (context, c) {
              final h = c.maxHeight / 2;
              final top = _wing(widget.top, widget.topColor, h, isTop: true);
              final bottom = _wing(
                  widget.bottom, widget.topColor.opposite, h, isTop: false);
              final crown = Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surfaceHigh,
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                child: const CrownMark(size: 26),
              );
              return AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final open = _open.transform(_c.value);
                  final scale = _crown.transform(_c.value) * (1 - open);
                  return Stack(children: [
                    Positioned(
                        left: 0, right: 0, top: -h * open, height: h, child: top),
                    Positioned(
                        left: 0, right: 0, bottom: -h * open, height: h, child: bottom),
                    Center(child: Transform.scale(scale: scale, child: crown)),
                  ]);
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _wing(String name, PieceColor color, double h, {required bool isTop}) {
    final edge = BorderSide(color: AppColors.gold, width: 2);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: isTop ? Border(bottom: edge) : Border(top: edge),
      ),
      padding: EdgeInsets.fromLTRB(16, isTop ? 0 : 30, 16, isTop ? 30 : 0),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          PieceView(Piece(PieceType.king, color), size: min(72, h * 0.4)),
          Text(name, maxLines: 1, style: AppText.display(24)),
          Text(color.label,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
        ]),
      ),
    );
  }
}

/// Wie die Partie für den Betrachter ausging.
enum CeremonyKind { win, loss, draw }

/// Siegerehrung: Der König der Gewinnerseite steigt aufs Podest, die Krone
/// senkt sich, goldene Rauten fliegen. Bei Niederlage kippt der eigene König,
/// bei Remis stehen beide nebeneinander.
class VictoryCeremony extends StatefulWidget {
  const VictoryCeremony({
    super.key,
    required this.kind,
    required this.color,
    this.name,
    this.animate = true,
  });

  final CeremonyKind kind;

  /// Sieg: Farbe der Gewinnerseite. Niederlage: Farbe der Verliererseite.
  final PieceColor color;

  /// Name auf dem Podest (nur bei Sieg).
  final String? name;

  /// false = sofort das fertige Bild, z. B. beim Öffnen alter Partien.
  final bool animate;

  static const height = 132.0;

  @override
  State<VictoryCeremony> createState() => _VictoryCeremonyState();
}

class _VictoryCeremonyState extends State<VictoryCeremony>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: GameShow.ceremony);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.animate && GameShow.enabled(context)) {
      _c.forward();
    } else {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _at(double a, double b, [Curve curve = Curves.easeOutCubic]) =>
      Interval(a, b, curve: curve).transform(_c.value);

  @override
  Widget build(BuildContext context) {
    // Figuren und Podest einmal bauen, je Bild nur noch bewegen.
    final own = PieceView(Piece(PieceType.king, widget.color), size: 74);
    final other =
        PieceView(Piece(PieceType.king, widget.color.opposite), size: 74);
    final podium = _podium();
    const crown = CrownMark(size: 24);
    return ExcludeSemantics(
      child: GestureDetector(
        // Antippen überspringt.
        onTap: () => _c.value = 1,
        child: RepaintBoundary(
          child: SizedBox(
            width: 260,
            height: VictoryCeremony.height,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => switch (widget.kind) {
                CeremonyKind.win => _win(own, podium, crown),
                CeremonyKind.loss => _loss(own, podium),
                CeremonyKind.draw => _draw(own, other, podium),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _podium() => Container(
        width: 170,
        height: 28,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
        ),
        child: widget.kind == CeremonyKind.win && widget.name != null
            ? Text(widget.name!,
                key: const Key('ceremony_name'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700))
            : null,
      );

  Widget _base(Widget podium) =>
      Positioned(left: 45, bottom: 0, child: podium);

  Widget _win(Widget king, Widget podium, Widget crown) {
    final rise = _at(0, 0.35);
    final drop = _at(0.35, 0.65, Curves.bounceOut);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(
        child: CustomPaint(
          painter: _BurstPainter(_at(0.45, 1, Curves.linear), AppColors.gold),
        ),
      ),
      Positioned(
          left: 93,
          bottom: 28 - 50 * (1 - rise),
          child: Transform.scale(scale: 0.5 + 0.5 * rise, child: king)),
      _base(podium),
      if (_c.value > 0.35)
        Positioned(
            left: 0, right: 0, top: -34 + 43 * drop, child: Center(child: crown)),
    ]);
  }

  Widget _loss(Widget king, Widget podium) {
    final fall = _at(0.2, 0.7, Curves.bounceOut);
    return Stack(clipBehavior: Clip.none, children: [
      _base(podium),
      Positioned(
        left: 93,
        bottom: 28 - 14 * fall,
        child: Transform.rotate(angle: 1.45 * fall, child: king),
      ),
    ]);
  }

  Widget _draw(Widget a, Widget b, Widget podium) {
    final meet = _at(0, 0.6);
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(left: 58 - 50 * (1 - meet), bottom: 28, child: a),
      Positioned(right: 58 - 50 * (1 - meet), bottom: 28, child: b),
      _base(podium),
    ]);
  }
}

/// Goldene Rauten, die einmal nach außen fliegen und liegen bleiben,
/// bis sie zu klein zum Zeichnen sind. Am Ende ist die Fläche leer.
class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.gold);

  final double t;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final colors = [gold, const Color(0xFFF5F0E6), const Color(0xFFB98A6E)];
    final paints = [for (final c in colors) Paint()..color = c];
    final center = Offset(size.width / 2, size.height * 0.45);
    final reach = 1 - (1 - t) * (1 - t);
    final rnd = Random(7);
    for (var i = 0; i < 28; i++) {
      final angle = 2 * pi * (i + rnd.nextDouble()) / 28;
      final far = 60 + 75 * rnd.nextDouble();
      final r = (3 + 3 * rnd.nextDouble()) * (1 - t);
      final p = center +
          Offset(cos(angle) * far * reach, sin(angle) * far * 0.7 * reach + 26 * t * t);
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - r * 1.5)
          ..lineTo(p.dx + r, p.dy)
          ..lineTo(p.dx, p.dy + r * 1.5)
          ..lineTo(p.dx - r, p.dy)
          ..close(),
        paints[i % paints.length],
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t || old.gold != gold;
}

/// Text für Einstellungen, wenn das Gerät Bewegung reduziert.
String? reducedMotionNote(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
        ? tx('Dein Gerät hat „Bewegung reduzieren“ an. Deshalb bleibt es hier ruhig.',
            'Your device has “Reduce motion” on, so this stays still.')
        : null;
