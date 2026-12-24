/// Online-Gegner, die wie echte Menschen spielen (siehe supabase/023_bots.sql).
///
/// Hier steht nur die „Persönlichkeit“: wie lange ein Bot nachdenkt, wie
/// oft er sich vertut, wann er aufgibt oder ein Remis annimmt. Rechnen tut
/// die normale Engine (Stärke wie beim Coach, passend zur Elo des Bots).
/// Alles ohne Oberfläche, damit es sich gut testen lässt.
library;

import 'dart:math';

import '../analysis/pgn_import.dart';
import '../board/chess_position.dart';
import '../coach/coach_elo.dart';
import '../engine/chess_engine.dart';
import '../library/library_content.dart';

/// Was die App über den Bot-Gegner einer Partie weiß (RPC bot_info).
class BotInfo {
  const BotInfo({
    required this.botId,
    required this.rating,
    this.tempo = 1.0,
    this.opening = '',
  });

  final String botId;

  /// Wertung in der Kategorie der Partie (Bullet/Blitz/Rapid).
  final int rating;

  /// Eher schneller (< 1) oder langsamer (> 1) Spieler.
  final double tempo;

  /// Lieblingseröffnung (ID aus der Bibliothek) oder ''.
  final String opening;

  static BotInfo fromJson(Map<String, dynamic> j) => BotInfo(
        botId: j['bot_id'] as String,
        rating: (j['rating'] as num?)?.toInt() ?? 1200,
        tempo: (j['tempo'] as num?)?.toDouble() ?? 1.0,
        opening: j['opening'] as String? ?? '',
      );
}

/// Besitzer-Schalter für die Bots (RPC admin_bot_settings).
class BotSettings {
  const BotSettings({
    this.enabled = true,
    this.waitSeconds = 8,
    this.rated = true,
    this.bots = 0,
  });

  final bool enabled;
  final int waitSeconds;
  final bool rated;

  /// Anzahl aktiver Bots (nur Anzeige).
  final int bots;

  static BotSettings fromJson(Map<String, dynamic> j) => BotSettings(
        enabled: j['enabled'] != false,
        waitSeconds: (j['wait_seconds'] as num?)?.toInt() ?? 8,
        rated: j['rated'] != false,
        bots: (j['bots'] as num?)?.toInt() ?? 0,
      );
}

/// Entscheidungen eines Bots. [random] austauschbar für Tests.
class BotBrain {
  BotBrain(this.info, {Random? random}) : _random = random ?? Random();

  final BotInfo info;
  final Random _random;

  int get elo => info.rating.clamp(100, 2000);

  /// Wie oft hintereinander der Bot klar verloren stand (für Aufgeben).
  int _lostStreak = 0;

  /// Engine-Stärke passend zur Elo. Zusätzlich:
  /// * In der Eröffnung etwas Abwechslung (Menschen spielen nicht immer
  ///   denselben Zug).
  /// * Gelegentliche menschliche Ungenauigkeit (stärker bei Zeitnot).
  /// * Rechenzeit nie länger als die geplante Bedenkzeit.
  EngineLevel levelFor({
    required int ply,
    required int thinkMs,
    required int clockMs,
  }) {
    final base = coachEngineLevel(elo);
    var noise = base.noise;
    if (ply < 14) noise = max(noise, 22);
    var slip = base.randomMoveChance;
    // Auch starke Spieler patzen manchmal.
    slip = max(slip, humanSlipChance(elo));
    if (clockMs < 15000) slip = min(0.6, slip + 0.12);
    return EngineLevel(
      number: base.number,
      name: base.nameDe,
      nameEn: base.nameEn,
      description: '',
      descriptionEn: '',
      maxDepth: base.maxDepth,
      timeMs: max(120, min(base.timeMs, (thinkMs * 0.8).round())),
      noise: noise,
      randomMoveChance: slip,
      quiescence: base.quiescence,
    );
  }

  /// Wahrscheinlichkeit für einen „menschlichen“ Fehlgriff pro Zug.
  static double humanSlipChance(int elo) {
    if (elo >= 1900) return 0.025;
    if (elo >= 1600) return 0.04;
    if (elo >= 1300) return 0.06;
    if (elo >= 1000) return 0.09;
    return 0.12;
  }

  /// Wie lange der Bot über den Zug „nachdenkt“ (Millisekunden).
  ///
  /// * Eröffnung: schnell (bekannte Züge), manchmal kurz überlegen.
  /// * Nur ein Zug möglich / Schlagen zurück: schnell.
  /// * Sonst: Zeit pro Zug aus der Uhr, zufällig gestreut, ab und zu lange.
  /// * Zeitnot: deutlich schneller.
  int thinkTimeMs({
    required ChessPosition position,
    required int ply,
    required int clockMs,
    required int incrementMs,
    ChessMove? lastMove,
  }) {
    final legal = position.legalMoves;
    final ownMoves = ply ~/ 2;
    double ms;
    if (legal.length <= 1) {
      ms = _between(350, 1100);
    } else if (ply < 10) {
      ms = _random.nextDouble() < 0.15 ? _between(2500, 6000) : _between(500, 2200);
    } else if (lastMove?.captured != null &&
        legal.any((m) => m.to == lastMove!.to && m.captured != null) &&
        _random.nextDouble() < 0.7) {
      // Zurückschlagen geht meist schnell.
      ms = _between(600, 2000);
    } else {
      final movesLeft = max(14, 38 - ownMoves);
      final budget = clockMs / movesLeft + incrementMs * 0.8;
      // Log-normal gestreut: meist um das Budget, manchmal viel länger.
      final spread = exp(_gauss() * 0.55);
      ms = budget * spread * info.tempo;
      if (_random.nextDouble() < 0.08) ms *= _between(2.0, 3.5);
      // Schwächere Spieler ziehen im Blitz oft schneller.
      if (elo < 900) ms *= 0.75;
    }
    // Zeitnot: kaum noch nachdenken.
    if (clockMs < 20000) ms = min(ms, _between(300, 1400));
    if (clockMs < 6000) ms = min(ms, _between(200, 700));
    final cap = max(300.0, min(clockMs * 0.25, 90000.0));
    return ms.clamp(250.0, cap).round();
  }

  /// Zug aus der Lieblingseröffnung, wenn die Partie bisher genau so lief.
  String? bookMove(List<String> playedUci) {
    final o = openingById(info.opening);
    if (o == null) return null;
    final line = _openingLine(o);
    if (playedUci.length >= line.length) return null;
    for (var i = 0; i < playedUci.length; i++) {
      if (line[i] != playedUci[i]) return null;
    }
    // Nicht jedes Mal stur die gleiche Linie.
    if (_random.nextDouble() < 0.1) return null;
    return line[playedUci.length];
  }

  static final Map<String, List<String>> _lines = {};
  static List<String> _openingLine(Opening o) => _lines.putIfAbsent(o.id, () {
        try {
          return [for (final m in importGame(o.moves).game.moves) m.move.uci];
        } catch (_) {
          return const <String>[];
        }
      });

  /// Gibt der Bot auf? [score] = Bewertung aus Sicht des Bots (Hundertstel).
  /// Menschen geben erst auf, wenn es wirklich aussichtslos ist; Anfänger
  /// spielen oft bis zum Matt weiter.
  bool shouldResign(int score, {required int ply}) {
    if (ply < 30) {
      _lostStreak = score < -900 ? _lostStreak + 1 : 0;
    } else {
      _lostStreak = score < -650 ? _lostStreak + 1 : 0;
    }
    final mateSoon = score <= -(ChessEngine.mateScore - 200);
    if (elo < 800) {
      // Anfänger: nur selten aufgeben.
      return _lostStreak >= 6 && _random.nextDouble() < 0.25;
    }
    if (mateSoon) return _random.nextDouble() < 0.5;
    return _lostStreak >= 3 && _random.nextDouble() < 0.55;
  }

  /// Remis annehmen? [score] aus Sicht des Bots, [ply] Halbzüge bisher.
  bool acceptDraw(int score, {required int ply}) {
    if (score < -200) return _random.nextDouble() < 0.85; // steht schlechter
    if (ply < 30) return false; // zu früh
    if (score.abs() <= 60) return _random.nextDouble() < 0.7;
    return score < 120 && _random.nextDouble() < 0.25;
  }

  /// Kurznachricht zu Beginn (Code aus emoteText) oder null.
  int? greeting() => _random.nextDouble() < 0.35 ? 0 : null; // „Viel Glück!“

  /// Kurznachricht nach der Partie oder null. [botWon]: null = Remis.
  int? farewell(bool? botWon) {
    final r = _random.nextDouble();
    if (botWon == false) return r < 0.55 ? 1 : null; // „Gut gespielt!“
    if (botWon == true) return r < 0.35 ? (r < 0.25 ? 4 : 1) : null;
    return r < 0.4 ? 1 : null;
  }

  /// Wie lange bis zur Antwort auf ein Remis-Angebot (ms).
  int reactionMs() => _between(1500, 5000).round();

  double _between(double a, double b) => a + _random.nextDouble() * (b - a);

  double _gauss() {
    // Box-Muller
    final u = max(1e-9, _random.nextDouble());
    final v = _random.nextDouble();
    return sqrt(-2 * log(u)) * cos(2 * pi * v);
  }
}
