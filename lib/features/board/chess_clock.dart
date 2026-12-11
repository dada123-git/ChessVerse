/// Zeitkontrollen und Schachuhr.
library;

import 'chess_position.dart';
import '../../core/l10n/strings.dart';

enum ClockCategory {
  bullet('Bullet', 'Bullet'),
  blitz('Blitz', 'Blitz'),
  rapid('Rapid', 'Rapid'),
  classical('Klassisch', 'Classical');

  const ClockCategory(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

/// Bedenkzeit pro Spieler plus Zeitgutschrift (Inkrement) pro Zug.
class TimeControl {
  const TimeControl(this.baseSeconds, this.incrementSeconds);

  final int baseSeconds;
  final int incrementSeconds;

  /// Einteilung wie auf großen Schachseiten üblich:
  /// geschätzte Dauer = Grundzeit + 40 × Inkrement.
  ClockCategory get category {
    final estimate = baseSeconds + 40 * incrementSeconds;
    if (estimate < 180) return ClockCategory.bullet;
    if (estimate < 480) return ClockCategory.blitz;
    if (estimate < 1500) return ClockCategory.rapid;
    return ClockCategory.classical;
  }

  /// z. B. "3+2" oder "½+0"
  String get label {
    final m = baseSeconds / 60;
    final minutes = baseSeconds == 30
        ? '½'
        : m == m.roundToDouble()
        ? '${m.round()}'
        : m.toStringAsFixed(1);
    return '$minutes+$incrementSeconds';
  }

  String get longLabel => '${category.label} $label';

  static const List<TimeControl> presets = [
    TimeControl(60, 0),
    TimeControl(120, 1),
    TimeControl(180, 0),
    TimeControl(180, 2),
    TimeControl(300, 0),
    TimeControl(300, 3),
    TimeControl(600, 0),
    TimeControl(600, 5),
    TimeControl(900, 10),
    TimeControl(1800, 0),
    TimeControl(1800, 20),
  ];

  @override
  bool operator ==(Object other) =>
      other is TimeControl &&
      other.baseSeconds == baseSeconds &&
      other.incrementSeconds == incrementSeconds;

  @override
  int get hashCode => Object.hash(baseSeconds, incrementSeconds);
}

/// Schachuhr. Die Zeit läuft nur für die Seite, die am Zug ist.
/// [now] ist austauschbar, damit Tests die Zeit vorspulen können.
class ChessClock {
  ChessClock(this.control, {int Function()? now})
    : _now = now ?? _systemNow,
      _remaining = [control.baseSeconds * 1000, control.baseSeconds * 1000];

  static int _systemNow() => DateTime.now().millisecondsSinceEpoch;

  final TimeControl control;
  final int Function() _now;
  final List<int> _remaining;

  PieceColor? _running;
  int _since = 0;
  bool _paused = false;

  PieceColor? get running => _running;
  bool get isPaused => _paused;
  bool get isRunning => _running != null && !_paused;

  int _i(PieceColor c) => c == PieceColor.white ? 0 : 1;

  /// Restzeit in Millisekunden (nie negativ).
  int timeLeft(PieceColor c) {
    var t = _remaining[_i(c)];
    if (_running == c && !_paused) t -= _now() - _since;
    return t < 0 ? 0 : t;
  }

  /// Uhr für [c] starten (z. B. nach dem ersten Zug von Weiß für Schwarz).
  void start(PieceColor c) {
    _commit();
    _running = c;
    _paused = false;
    _since = _now();
  }

  /// Nach einem Zug von [mover]: Zeit abziehen, Inkrement gutschreiben,
  /// Uhr des Gegners starten.
  void onMove(PieceColor mover) {
    if (_running == mover) {
      _commit();
      _remaining[_i(mover)] += control.incrementSeconds * 1000;
    }
    _running = mover.opposite;
    _since = _now();
  }

  /// Restzeiten setzen (beim Fortsetzen einer gespeicherten Partie).
  void setRemaining(int whiteMs, int blackMs) {
    _remaining[0] = whiteMs;
    _remaining[1] = blackMs;
    _since = _now();
  }

  void pause() {
    if (_running == null || _paused) return;
    _commit();
    _paused = true;
  }

  void resume() {
    if (!_paused) return;
    _paused = false;
    _since = _now();
  }

  void stop() {
    _commit();
    _running = null;
    _paused = false;
  }

  /// Ist die Zeit der laufenden Seite abgelaufen?
  PieceColor? get flagged =>
      _running != null && timeLeft(_running!) <= 0 ? _running : null;

  /// Wenig Zeit übrig? (für die Warnfarbe)
  bool isLow(PieceColor c) {
    final base = control.baseSeconds * 1000;
    final limit = (base * 0.1).clamp(10000, 30000);
    return timeLeft(c) <= limit;
  }

  void _commit() {
    if (_running != null && !_paused) {
      final i = _i(_running!);
      _remaining[i] -= _now() - _since;
      if (_remaining[i] < 0) _remaining[i] = 0;
      _since = _now();
    }
  }

  /// Anzeige: "4:59", unter 10 Sekunden "9.4", ab einer Stunde "1:05:00".
  static String format(int ms) {
    if (ms < 10000) {
      return '${ms ~/ 1000}.${(ms % 1000) ~/ 100}';
    }
    final total = (ms + 999) ~/ 1000;
    final h = total ~/ 3600, m = (total % 3600) ~/ 60, s = total % 60;
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
  }
}
