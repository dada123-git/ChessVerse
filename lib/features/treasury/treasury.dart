/// Schatzkammer der Glanzzüge (ab Alpha 0.87): sammelt die besten eigenen
/// Züge aus allen Partien. Grundlage ist die Partieanalyse (brillante und
/// hervorragende Züge) und das Partieende (eigener Mattzug, auch ohne
/// Analyse).
library;

import '../../core/l10n/strings.dart';
import '../analysis/analysis_service.dart';
import '../analysis/game_analysis.dart';
import '../board/chess_position.dart';
import '../storage/models.dart';

/// Art des Schatzes, wertvollster zuerst.
enum GemKind {
  brilliant('Diamant', 'Diamond', 'Brillanter Zug', 'Brilliant move', '!!'),
  mate('Rubin', 'Ruby', 'Mattzug', 'Checkmate', '#'),
  great('Goldmünze', 'Gold coin', 'Hervorragender Zug', 'Great move', '!');

  const GemKind(this._gemDe, this._gemEn, this._de, this._en, this.symbol);
  final String _gemDe;
  final String _gemEn;
  final String _de;
  final String _en;
  final String symbol;

  /// Name des Schatzes (Diamant, Rubin, Goldmünze).
  String get gem => tx(_gemDe, _gemEn);

  /// Art des Zuges (Brillanter Zug …).
  String get label => tx(_de, _en);
}

/// Ein Glanzzug in der Schatzkammer.
class Gem {
  const Gem({
    required this.record,
    required this.ply,
    required this.kind,
    required this.san,
    required this.before,
    required this.after,
    required this.move,
    this.explanation,
  });

  final GameRecord record;

  /// Halbzug-Index (0 = erster Zug).
  final int ply;
  final GemKind kind;

  /// Zug in Kurzschreibweise, z. B. „Sxf7“.
  final String san;
  final ChessPosition before;
  final ChessPosition after;
  final ChessMove move;
  final String? explanation;

  String get id => '${record.id}#$ply';

  /// Zugnummer wie auf dem Partieformular (1. e4 = Zug 1).
  int get moveNumber => ply ~/ 2 + 1;

  /// „17. Sxf7!!“ bzw. „17… Sxf7!!“
  String get notation {
    final mark = kind == GemKind.mate || san.endsWith('#') ? '' : kind.symbol;
    return '$moveNumber${ply.isEven ? '.' : '…'} $san$mark';
  }
}

/// Partien, deren Züge in die Schatzkammer dürfen (nicht zu zweit am Gerät).
bool _counts(GameRecord r) =>
    r.mode != GameMode.local && r.isValid && !r.settings.antichess;

final Map<String, (String, List<Gem>)> _cache = {};

/// Alle Glanzzüge aus [history] (neueste Partie zuerst, innerhalb einer
/// Partie in Zugreihenfolge).
List<Gem> collectGems(List<GameRecord> history, {AnalysisService? analysis}) {
  final service = analysis ?? AnalysisService.instance;
  final out = <Gem>[];
  for (final r in history) {
    if (!_counts(r)) continue;
    final key = '${service.has(r.id)}/${service.isDeep(r.id)}/${r.moves.length}';
    final hit = _cache[r.id];
    if (hit != null && hit.$1 == key) {
      out.addAll(hit.$2);
      continue;
    }
    final gems = _gemsOf(r, service);
    _cache[r.id] = (key, gems);
    out.addAll(gems);
  }
  return out;
}

List<Gem> _gemsOf(GameRecord r, AnalysisService service) {
  try {
    final me = r.settings.humanColor;
    final game = replayGame(r.startFen, r.moves,
        chess960: r.settings.chess960, antichess: r.settings.antichess);
    final positions = game.positions;
    final played = game.moves;
    final gems = <int, Gem>{};
    final a = service.analysisFor(r.id, game);
    if (a != null) {
      for (final m in a.moves) {
        if (m.mover != me) continue;
        final kind = switch (m.moveClass) {
          MoveClass.brilliant => GemKind.brilliant,
          MoveClass.great => GemKind.great,
          _ => null,
        };
        if (kind == null || m.ply + 1 >= positions.length) continue;
        gems[m.ply] = Gem(
          record: r,
          ply: m.ply,
          kind: kind,
          san: m.playedSan,
          before: positions[m.ply],
          after: positions[m.ply + 1],
          move: m.played,
          explanation: m.explanation,
        );
      }
    }
    // Eigener Mattzug (immer, auch ohne Analyse).
    if (played.isNotEmpty) {
      final ply = played.length - 1;
      final last = positions.last;
      if (last.isCheckmate && positions[ply].sideToMove == me && gems[ply]?.kind != GemKind.brilliant) {
        gems[ply] = Gem(
          record: r,
          ply: ply,
          kind: GemKind.mate,
          san: played[ply].notation,
          before: positions[ply],
          after: last,
          move: played[ply].move,
        );
      }
    }
    final list = gems.values.toList()..sort((x, y) => x.ply.compareTo(y.ply));
    return list;
  } catch (_) {
    return const [];
  }
}

/// Anzahl je Art.
Map<GemKind, int> countGems(List<Gem> gems) => {
      for (final k in GemKind.values) k: gems.where((g) => g.kind == k).length,
    };
