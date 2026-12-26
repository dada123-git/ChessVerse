/// Führt Partieanalysen im Hintergrund aus (eigene Engine im Web Worker
/// bzw. Isolate), merkt sich die Ergebnisse und speichert sie.
library;

import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../board/chess_position.dart';
import '../engine/chess_engine.dart';
import '../engine/engine_runner.dart';
import '../storage/key_value_store.dart';
import '../storage/models.dart';
import 'game_analysis.dart';
import '../storage/app_data.dart';
import '../storage/rating.dart';

/// Bewertet jede Stellung einer Partie mit der Engine.
/// Gibt null zurück, wenn abgebrochen wurde.
Future<List<PositionEval>?> evaluateGame(
  ChessGame game,
  EngineRunner runner, {
  int msPerPosition = 250,
  void Function(int done, int total)? onProgress,
  bool Function()? isCancelled,
  PositionEval? Function(ChessPosition p)? cached,
  void Function(ChessPosition p, PositionEval e)? onEval,
  void Function(List<PositionEval> sofar)? onPartial,
}) async {
  final positions = game.positions;
  final outcome = game.outcome;
  final evals = <PositionEval>[];
  for (var i = 0; i < positions.length; i++) {
    if (isCancelled?.call() ?? false) return null;
    final p = positions[i];
    final last = i == positions.length - 1;
    if (p.isCheckmate) {
      evals.add(
        PositionEval(
          p.sideToMove == PieceColor.white ? -kMateScore : kMateScore,
          null,
        ),
      );
    } else if (p.isStalemate ||
        p.isInsufficientMaterial ||
        (last && outcome != null && outcome.winner == null)) {
      evals.add(const PositionEval(0, null));
    } else if (cached?.call(p) case final hit?) {
      // Gleiche Stellung schon bewertet: nicht neu rechnen.
      evals.add(hit);
    } else {
      final r = await runner.findMove(
        p,
        EngineLevel.all.last,
        history: positions.sublist(0, i + 1),
        maxTimeMs: msPerPosition,
      );
      if (r == null) return null;
      final s = p.sideToMove == PieceColor.white ? r.score : -r.score;
      final e = PositionEval(s, r.move.uci, depth: r.depth);
      evals.add(e);
      onEval?.call(p, e);
    }
    onPartial?.call(evals);
    onProgress?.call(i + 1, positions.length);
  }
  return evals;
}

class _Job {
  _Job(this.id, this.game, this.ms, this.persist,
      {this.deep = false, this.then = const [], this.stage = 1, this.stages = 1});
  final String id;
  final ChessGame game;
  final int ms;
  final bool persist;

  /// Gründlicher Durchgang (ersetzt eine schnelle Analyse).
  final bool deep;

  /// Nach dem schnellen Durchgang automatisch gründlich nachrechnen.
  /// Weitere Durchgänge (ms je Stellung), die danach mit mehr Tiefe laufen
  /// und das Ergebnis jeweils ersetzen.
  final List<int> then;

  /// Durchgang [stage] von [stages] (für die Anzeige).
  final int stage;
  final int stages;
}

/// Schnelle oder gründliche Analyse (Rechenzeit je Stellung).
enum AnalysisMode {
  /// Erster schneller Blick: nach wenigen Sekunden steht ein Ergebnis.
  flash(50),
  quick(150),
  deep(700);

  const AnalysisMode(this.msPerPosition);
  final int msPerPosition;
}

/// Stand einer laufenden Analyse.
class AnalysisProgress {
  AnalysisProgress(this.total, {this.deep = false, this.stage = 1, this.stages = 1})
      : started = DateTime.now();
  final int total;
  final bool deep;

  /// Durchgang [stage] von [stages] bei der schrittweisen Analyse.
  final int stage;
  final int stages;
  final DateTime started;
  int done = 0;
  bool waiting = true;

  double get value => total == 0 ? 0 : done / total;

  /// Geschätzte Restzeit (null, solange noch nichts fertig ist).
  Duration? get eta {
    if (done == 0 || waiting) return null;
    final ms = DateTime.now().difference(started).inMilliseconds;
    return Duration(milliseconds: (ms / done * (total - done)).round());
  }
}

class AnalysisService extends ChangeNotifier {
  AnalysisService(this._store, {this.autoAnalyze = true});

  static AnalysisService instance = AnalysisService(MemoryStore());

  static const keyAnalyses = 'chessverse.analysis.v1';

  /// So viele Analysen werden höchstens aufbewahrt (neueste zuerst).
  static const maxStored = 200;

  /// Beendete Partien automatisch analysieren.
  final bool autoAnalyze;

  final KeyValueStore _store;
  final Map<String, List<PositionEval>> _evals = {};
  final List<String> _order = []; // neueste zuerst
  final Queue<_Job> _queue = Queue();
  final Map<String, AnalysisProgress> _progress = {};
  final Map<String, List<PositionEval>> _partial = {};
  final Set<String> _deep = {};

  /// Bewertete Stellungen (FEN ohne Zugzähler -> Bewertung, Rechenzeit),
  /// damit gleiche Stellungen nie doppelt gerechnet werden.
  final LinkedHashMap<String, (PositionEval, int)> _posCache = LinkedHashMap();
  static const keyPositionCache = 'chessverse.analysis.cache.v1';
  static const maxCached = 4000;
  bool _cacheDirty = false;
  EngineRunner? _runner;
  bool _busy = false;
  String? _running;

  Future<void> load() async {
    try {
      final raw = await _store.read(keyAnalyses);
      if (raw == null) return;
      final list = jsonDecode(raw) as List;
      for (final e in list) {
        final m = (e as Map).cast<String, Object?>();
        final id = m['id'] as String;
        _evals[id] = [
          for (final x in m['evals'] as List)
            PositionEval.fromJson((x as List).cast<Object?>()),
        ];
        _order.add(id);
        if (m['deep'] == true) _deep.add(id);
      }
    } catch (e) {
      debugPrint('Analysen nicht lesbar: $e');
    }
    try {
      final raw = await _store.read(keyPositionCache);
      if (raw != null) {
        final m = (jsonDecode(raw) as Map).cast<String, Object?>();
        for (final e in m.entries) {
          final l = (e.value as List).cast<Object?>();
          _posCache[e.key] = (PositionEval.fromJson(l.sublist(1)), l[0] as int);
        }
      }
    } catch (e) {
      debugPrint('Stellungs-Speicher nicht lesbar: $e');
    }
    // Bonus für schon analysierte Partien nachtragen (ab Version 0.13.0).
    for (final r in AppData.instance.history) {
      if (r.pointsDelta != null && r.bonus == 0 && has(r.id)) {
        await _applyBonus(r.id);
      }
    }
    notifyListeners();
  }

  /// Bonus für starke Züge in die ChessRegent-Wertung eintragen.
  Future<void> _applyBonus(String id) async {
    try {
      final record =
          AppData.instance.history.where((r) => r.id == id).firstOrNull;
      if (record == null || record.pointsDelta == null) return;
      final a = analysisOfRecord(record);
      if (a == null) return;
      final s = a.summary(record.settings.humanColor);
      if (s.moves.isEmpty) return;
      await AppData.instance.setBonus(
        id,
        bonusFor(accuracy: s.accuracy, bestMoves: s.moves.where((m) => m.moveClass.isTop).length),
      );
    } catch (e) {
      debugPrint('Bonus nicht berechnet: $e');
    }
  }

  Future<void> _save() async {
    try {
      await _store.write(
        keyAnalyses,
        jsonEncode([
          for (final id in _order)
            {
              'id': id,
              'evals': [for (final e in _evals[id]!) e.toJson()],
              if (_deep.contains(id)) 'deep': true,
            },
        ]),
      );
      if (_cacheDirty) {
        _cacheDirty = false;
        await _store.write(keyPositionCache, jsonEncode({
          for (final e in _posCache.entries) e.key: [e.value.$2, ...e.value.$1.toJson()],
        }));
      }
    } catch (e) {
      debugPrint('Analysen nicht gespeichert: $e');
    }
  }

  bool has(String id) => _evals.containsKey(id);

  /// Läuft gerade eine Analyse oder wartet eine?
  bool get isBusy => _busy || _queue.isNotEmpty;

  /// Fortschritt 0–1, solange die Analyse läuft oder wartet; sonst null.
  double? progress(String id) => _progress[id]?.value;

  /// Genauer Stand (Züge fertig/gesamt, Restzeit); null = läuft nicht.
  AnalysisProgress? progressOf(String id) => _progress[id];

  @visibleForTesting
  int get cachedPositions => _posCache.length;

  /// Wurde gründlich analysiert?
  bool isDeep(String id) => _deep.contains(id);

  /// Zwischenergebnis während der Analyse (erste Züge schon bewertet).
  GameAnalysis? partialAnalysis(String id, ChessGame game) {
    final e = _partial[id];
    if (e == null || e.length < 2) return null;
    final n = e.length - 1; // bewertete Züge
    final sub = ChessGame(game.positions.first);
    for (final m in game.moves.take(n)) {
      sub.play(m.move.from, m.move.to, promotion: m.move.promotion);
    }
    return GameAnalysis.fromEvals(sub, e);
  }

  static String _cacheKey(ChessPosition p) {
    final f = p.toFen().split(' ');
    return f.take(4).join(' ');
  }

  PositionEval? _lookup(ChessPosition p, int ms) {
    final hit = _posCache[_cacheKey(p)];
    return hit != null && hit.$2 >= ms ? hit.$1 : null;
  }

  void _remember(ChessPosition p, PositionEval e, int ms) {
    final k = _cacheKey(p);
    _posCache.remove(k);
    _posCache[k] = (e, ms);
    while (_posCache.length > maxCached) {
      _posCache.remove(_posCache.keys.first);
    }
    _cacheDirty = true;
  }

  /// Fertige Analyse (oder null, wenn noch nicht analysiert).
  GameAnalysis? analysisFor(String id, ChessGame game) {
    final e = _evals[id];
    if (e == null || e.length != game.positions.length) return null;
    return GameAnalysis.fromEvals(game, e);
  }

  /// Analyse der gespeicherten Partie [record] (falls vorhanden).
  GameAnalysis? analysisOfRecord(GameRecord record) => has(record.id)
      ? analysisFor(
          record.id,
          replayGame(
            record.startFen,
            record.moves,
            chess960: record.settings.chess960,
        antichess: record.settings.antichess,
          ),
        )
      : null;

  /// Nach Partie-Ende automatisch einreihen.
  void onGameFinished(GameRecord record) {
    // Räuberschach hat andere Ziele; die Analyse kennt nur normales Schach.
    if (!autoAnalyze || record.settings.antichess) return;
    // Partie nach „Zurück“ neu beendet (gleiche ID): alte Analyse verwerfen.
    forget(record.id);
    request(
      record.id,
      replayGame(
        record.startFen,
        record.moves,
        chess960: record.settings.chess960,
        antichess: record.settings.antichess,
      ),
      deepAfter: true,
    );
  }

  /// Analyse anfordern. [persist] = Ergebnis dauerhaft speichern
  /// (für Partien aus dem Verlauf, nicht für eingefügte Fremdpartien).
  void request(
    String id,
    ChessGame game, {
    int? msPerPosition,
    bool persist = true,
    AnalysisMode mode = AnalysisMode.quick,
    bool deepAfter = false,
    bool stepwise = false,
  }) {
    final deep = mode == AnalysisMode.deep;
    if (_progress.containsKey(id)) return;
    if (_evals.containsKey(id) && (!deep || _deep.contains(id))) return;
    // Schrittweise: erst ein schneller Blick, dann immer genauer.
    final staged = stepwise && !deep && msPerPosition == null && !_evals.containsKey(id);
    final then = <int>[
      if (staged) AnalysisMode.quick.msPerPosition,
      if ((deepAfter || staged) && !deep) AnalysisMode.deep.msPerPosition,
    ];
    final ms = staged
        ? AnalysisMode.flash.msPerPosition
        : msPerPosition ?? mode.msPerPosition;
    final stages = 1 + then.length;
    _progress[id] = AnalysisProgress(game.positions.length, deep: deep, stages: stages);
    _queue.add(_Job(id, game, ms, persist, deep: deep, then: then, stages: stages));
    notifyListeners();
    _pump();
  }

  /// Vorhandene Analyse verwerfen (die Züge haben sich geändert).
  void forget(String id) {
    cancel(id);
    _evals.remove(id);
    _partial.remove(id);
    _deep.remove(id);
    _order.remove(id);
  }

  /// Wartende/laufende Analyse abbrechen.
  void cancel(String id) {
    _queue.removeWhere((j) => j.id == id);
    if (_running == id) _runner?.cancel();
    if (_progress.remove(id) != null) notifyListeners();
  }

  Future<void> _pump() async {
    if (_busy) return;
    _busy = true;
    while (_queue.isNotEmpty) {
      final job = _queue.removeFirst();
      _running = job.id;
      final mine = _progress[job.id]?..waiting = false;
      // Abgebrochen oder inzwischen neu angefordert?
      bool cancelled() => mine == null || !identical(_progress[job.id], mine);
      final runner = _runner ??= EngineRunner();
      List<PositionEval>? evals;
      try {
        evals = await evaluateGame(
          job.game,
          runner,
          msPerPosition: job.ms,
          isCancelled: cancelled,
          cached: (p) => _lookup(p, job.ms),
          onEval: (p, e) => _remember(p, e, job.ms),
          onPartial: (sofar) {
            // Schnell-Durchgang: Ergebnisse schon während der Rechnung zeigen.
            if (!cancelled() && !_evals.containsKey(job.id)) _partial[job.id] = List.of(sofar);
          },
          onProgress: (done, total) {
            if (!cancelled()) {
              mine!.done = done;
              notifyListeners();
            }
          },
        );
      } catch (e) {
        debugPrint('Analyse fehlgeschlagen: $e');
      }
      _running = null;
      if (cancelled()) {
        evals = null;
      } else {
        _progress.remove(job.id);
        _partial.remove(job.id);
      }
      if (evals != null) {
        _evals[job.id] = evals;
        if (job.deep) _deep.add(job.id);
        if (job.persist) {
          _order.remove(job.id);
          _order.insert(0, job.id);
          while (_order.length > maxStored) {
            _evals.remove(_order.removeLast());
          }
          await _save();
        }
        await _applyBonus(job.id);
        if (job.then.isNotEmpty) {
          // Danach in Ruhe genauer nachrechnen (ersetzt das Ergebnis).
          final ms = job.then.first;
          final deep = ms >= AnalysisMode.deep.msPerPosition;
          _progress[job.id] = AnalysisProgress(job.game.positions.length,
              deep: deep, stage: job.stage + 1, stages: job.stages);
          _queue.add(_Job(job.id, job.game, ms, job.persist,
              deep: deep, then: job.then.sublist(1),
              stage: job.stage + 1, stages: job.stages));
        }
      } else if (_cacheDirty) {
        await _save();
      }
      notifyListeners();
    }
    _busy = false;
  }

  /// Hilfe für Tests: wartet, bis alle Analysen fertig sind.
  @visibleForTesting
  Future<void> idle() async {
    while (_busy || _queue.isNotEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }
}
