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
    } else {
      final r = await runner.findMove(
        p,
        EngineLevel.all.last,
        history: positions.sublist(0, i + 1),
        maxTimeMs: msPerPosition,
      );
      if (r == null) return null;
      final s = p.sideToMove == PieceColor.white ? r.score : -r.score;
      evals.add(PositionEval(s, r.move.uci, depth: r.depth));
    }
    onProgress?.call(i + 1, positions.length);
  }
  return evals;
}

class _Job {
  _Job(this.id, this.game, this.ms, this.persist);
  final String id;
  final ChessGame game;
  final int ms;
  final bool persist;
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
  final Map<String, double> _progress = {};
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
      }
    } catch (e) {
      debugPrint('Analysen nicht lesbar: $e');
    }
    // Bonus für schon analysierte Partien nachtragen (ab Version 0.13.0).
    for (final r in AppData.instance.history) {
      if (r.pointsDelta != null && r.bonus == 0 && has(r.id)) {
        await _applyBonus(r.id);
      }
    }
    notifyListeners();
  }

  /// Bonus für starke Züge in die ChessVerse-Wertung eintragen.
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
        bonusFor(accuracy: s.accuracy, bestMoves: s.count(MoveClass.best)),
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
            },
        ]),
      );
    } catch (e) {
      debugPrint('Analysen nicht gespeichert: $e');
    }
  }

  bool has(String id) => _evals.containsKey(id);

  /// Läuft gerade eine Analyse oder wartet eine?
  bool get isBusy => _busy || _queue.isNotEmpty;

  /// Fortschritt 0–1, solange die Analyse läuft oder wartet; sonst null.
  double? progress(String id) => _progress[id];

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
          ),
        )
      : null;

  /// Nach Partie-Ende automatisch einreihen.
  void onGameFinished(GameRecord record) {
    if (!autoAnalyze) return;
    request(
      record.id,
      replayGame(
        record.startFen,
        record.moves,
        chess960: record.settings.chess960,
      ),
    );
  }

  /// Analyse anfordern. [persist] = Ergebnis dauerhaft speichern
  /// (für Partien aus dem Verlauf, nicht für eingefügte Fremdpartien).
  void request(
    String id,
    ChessGame game, {
    int msPerPosition = 250,
    bool persist = true,
  }) {
    if (_evals.containsKey(id) || _progress.containsKey(id)) return;
    _progress[id] = 0;
    _queue.add(_Job(id, game, msPerPosition, persist));
    notifyListeners();
    _pump();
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
      final runner = _runner ??= EngineRunner();
      List<PositionEval>? evals;
      try {
        evals = await evaluateGame(
          job.game,
          runner,
          msPerPosition: job.ms,
          isCancelled: () => !_progress.containsKey(job.id),
          onProgress: (done, total) {
            if (_progress.containsKey(job.id)) {
              _progress[job.id] = done / total;
              notifyListeners();
            }
          },
        );
      } catch (e) {
        debugPrint('Analyse fehlgeschlagen: $e');
      }
      _running = null;
      _progress.remove(job.id);
      if (evals != null) {
        _evals[job.id] = evals;
        if (job.persist) {
          _order.remove(job.id);
          _order.insert(0, job.id);
          while (_order.length > maxStored) {
            _evals.remove(_order.removeLast());
          }
          await _save();
        }
        await _applyBonus(job.id);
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
