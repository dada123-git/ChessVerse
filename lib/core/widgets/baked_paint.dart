import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Zeichnet ein unbewegtes Motiv nur EINMAL und zeigt danach das fertige Bild.
///
/// Im Browser zeichnet Flutter bei jedem Scroll-Schritt alles Sichtbare neu.
/// Verläufe mit Maske sind dabei auf schwachen Handys teuer, ein fertiges
/// Bild ist billig. [cacheKey] muss alles enthalten, wovon das Motiv abhängt
/// (Farben, Deckkraft …); Größe und Bildschirm-Auflösung kommen automatisch dazu.
class BakedPaint extends StatelessWidget {
  const BakedPaint({
    super.key,
    required this.cacheKey,
    required this.paint,
    this.maxScale = 2,
  });

  final Object cacheKey;
  final void Function(Canvas canvas, Size size) paint;

  /// Höchste Auflösung des Bildes (Bildpunkte je logischem Punkt).
  final double maxScale;

  @override
  Widget build(BuildContext context) {
    final scale = math.min(MediaQuery.devicePixelRatioOf(context), maxScale);
    return CustomPaint(
      painter: _BakedPainter(cacheKey, paint, scale),
      size: Size.infinite,
    );
  }
}

class _BakedPainter extends CustomPainter {
  _BakedPainter(this.cacheKey, this.draw, this.scale);

  final Object cacheKey;
  final void Function(Canvas canvas, Size size) draw;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final w = (size.width * scale).ceil();
    final h = (size.height * scale).ceil();
    if (w <= 0 || h <= 0) return;
    final image = BakedImages._get((cacheKey, w, h), () {
      final recorder = ui.PictureRecorder();
      final c = Canvas(recorder)..scale(w / size.width, h / size.height);
      draw(c, size);
      final picture = recorder.endRecording();
      final image = picture.toImageSync(w, h);
      picture.dispose();
      return image;
    });
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_BakedPainter old) =>
      old.cacheKey != cacheKey || old.scale != scale;
}

/// Kleiner Vorrat der zuletzt gebrauchten fertigen Bilder.
class BakedImages {
  BakedImages._();

  static const maxImages = 12;
  static final LinkedHashMap<Object, ui.Image> _images = LinkedHashMap();

  @visibleForTesting
  static int get count => _images.length;

  @visibleForTesting
  static void clear() {
    for (final i in _images.values) {
      i.dispose();
    }
    _images.clear();
  }

  static ui.Image _get(Object key, ui.Image Function() create) {
    // Zuletzt benutzt = ganz hinten, das älteste Bild fliegt zuerst raus.
    final image = _images.remove(key) ?? create();
    _images[key] = image;
    if (_images.length > maxImages) {
      _images.remove(_images.keys.first)!.dispose();
    }
    return image;
  }
}
