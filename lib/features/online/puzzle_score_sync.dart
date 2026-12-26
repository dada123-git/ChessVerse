import '../puzzles/puzzle_service.dart';
import 'online_service.dart';

/// Zuletzt gemeldete Werte (Wertung, Bestwert, gelöst, Rekord), um doppelte Meldungen zu sparen.
(int, int, int, int)? _lastSent;

/// Für Tests: gemerkte Meldung vergessen.
void resetPuzzleScoreSync() => _lastSent = null;

/// Eigene Rätsel-Werte an den Server melden, wenn online und etwas neu ist.
/// Gibt true zurück, wenn gemeldet wurde.
Future<bool> syncPuzzleScore({bool force = false}) async {
  final s = OnlineService.instance;
  if (!s.ready) return false;
  final st = PuzzleService.instance.stats;
  if (st.solved == 0 && st.rushBest == 0) return false;
  final now = (st.rating, st.bestRating, st.solved, st.rushBest);
  if (!force && now == _lastSent) return false;
  try {
    await s.api.submitPuzzleScore(
      rating: st.rating,
      bestRating: st.bestRating,
      solved: st.solved,
      rushBest: st.rushBest,
    );
    _lastSent = now;
    return true;
  } catch (_) {
    return false;
  }
}
