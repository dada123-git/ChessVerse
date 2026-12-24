/// Hält die App auf schwachen Handys flüssig.
///
/// Handys zeichnen oft mit dreifacher Auflösung. Schafft das Gerät dabei keine
/// ruckelfreien Animationen, wird die Auflösung in höchstens zwei Schritten
/// gesenkt. Aussehen und Bedienung bleiben gleich, nur feinste Kanten werden
/// etwas weicher. Schnelle Geräte merken davon nichts.
library;

import 'package:flutter/scheduler.dart';

import 'resolution_stub.dart'
    if (dart.library.js_interop) 'resolution_web.dart';

class SmoothnessGuard {
  SmoothnessGuard({
    double Function()? resolution,
    void Function(double max)? limitResolution,
  })  : _resolution = resolution ?? currentResolution,
        _limit = limitResolution ?? setMaxResolution;

  final double Function() _resolution;
  final void Function(double max) _limit;

  /// So viele zusammenhängende Bilder werden gemeinsam beurteilt, auf sehr
  /// langsamen Geräten schon nach [windowTime] mit mindestens [minFrames].
  static const window = 40;
  static const windowTime = Duration(milliseconds: 1500);
  static const minFrames = 8;

  /// Langsamer als 25 Bilder pro Sekunde gilt als Ruckeln. Bewusst über
  /// 33 ms: Im Stromsparmodus zeigen manche Handys nur 30 Bilder pro Sekunde.
  static const slow = Duration(milliseconds: 40);

  /// Längere Lücken sind Pausen (App im Hintergrund), kein Ruckeln.
  static const pause = Duration(seconds: 1);

  final List<Duration> _gaps = [];
  Duration? _last;
  bool _continues = false;
  int _slowWindows = 0;

  void start() {
    SchedulerBinding.instance.addPersistentFrameCallback((_) {
      final s = SchedulerBinding.instance;
      onFrame(s.currentSystemFrameTimeStamp, animating: s.hasScheduledFrame);
    });
  }

  /// [animating]: Es ist schon das nächste Bild bestellt, z. B. beim
  /// Ausrollen einer Liste. Nur dann sagt der Abstand etwas über das Tempo.
  void onFrame(Duration time, {required bool animating}) {
    final last = _last;
    if (last != null && _continues) {
      final gap = time - last;
      if (gap > Duration.zero && gap < pause) _gaps.add(gap);
    }
    _last = time;
    _continues = animating;
    if (_gaps.length < minFrames) return;
    final total = _gaps.fold(Duration.zero, (a, b) => a + b);
    if (_gaps.length < window && total < windowTime) return;
    _gaps.sort();
    final median = _gaps[_gaps.length ~/ 2];
    _gaps.clear();
    _slowWindows = median > slow ? _slowWindows + 1 : 0;
    // Zweimal nacheinander, damit ein einzelner Hänger nichts auslöst.
    if (_slowWindows < 2) return;
    _slowWindows = 0;
    final now = _resolution();
    if (now > 2) {
      _limit(2);
    } else if (now > 1.5) {
      _limit(1.5);
    }
  }
}
