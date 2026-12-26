/// Online-Wertungen anderer Spieler, getrennt nach Bedenkzeit.
///
/// `profiles.rating` ist nur die Wertung der zuletzt gespielten Bedenkzeit
/// und springt deshalb zwischen Blitz und Rapid. Angezeigt wird darum immer
/// die Wertung aus `player_ratings`, beschriftet mit ihrer Bedenkzeit.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../rating/rating_book.dart';
import 'online_api.dart';
import 'online_service.dart';

/// Lädt Wertungen gesammelt (eine Abfrage für alle sichtbaren Spieler).
class PlayerRatings extends ChangeNotifier {
  PlayerRatings._();
  static final instance = PlayerRatings._();

  /// So lange gilt eine geladene Wertung als frisch.
  static const _maxAge = Duration(minutes: 1);

  final _cache = <String, Map<RatingCategory, SpeedRating>>{};
  final _loadedAt = <String, DateTime>{};
  final _waiting = <String>{};
  OnlineApi? _api;
  bool _scheduled = false;

  /// Geladene Wertungen, null = noch nicht geladen.
  Map<RatingCategory, SpeedRating>? of(String playerId) => _cache[playerId];

  /// Wertung bei Bedarf laden (auch auffrischen, wenn sie alt ist).
  void want(String playerId) {
    if (!OnlineService.instance.ready) return;
    final api = OnlineService.instance.api;
    if (!identical(api, _api)) {
      _api = api;
      _cache.clear();
      _loadedAt.clear();
      _waiting.clear();
    }
    final at = _loadedAt[playerId];
    if (at != null && DateTime.now().difference(at) < _maxAge) return;
    _waiting.add(playerId);
    if (_scheduled) return;
    _scheduled = true;
    scheduleMicrotask(_load);
  }

  /// Nach einer Partie: beim nächsten Anzeigen neu laden.
  void forget(Iterable<String> playerIds) => playerIds.forEach(_loadedAt.remove);

  Future<void> _load() async {
    _scheduled = false;
    final api = _api;
    final ids = _waiting.toList();
    _waiting.clear();
    if (api == null || ids.isEmpty) return;
    final now = DateTime.now();
    for (final id in ids) {
      _loadedAt[id] = now;
    }
    try {
      final list = await api.playerRatingsOf(ids);
      if (!identical(api, _api)) return;
      for (final id in ids) {
        _cache[id] = {for (final r in list) if (r.playerId == id && r.games > 0) r.category: r};
      }
      notifyListeners();
    } catch (_) {
      forget(ids); // Offline: beim nächsten Anzeigen noch einmal versuchen.
    }
  }
}

/// „Blitz 780 · Rapid 1010“, nur gespielte Bedenkzeiten.
/// Mit [only] nur diese eine: „Blitz 780“ oder „Noch keine Wertung“.
String speedRatingsText(Map<RatingCategory, SpeedRating> ratings, {RatingCategory? only}) {
  final parts = [
    for (final c in RatingCategory.online)
      if (only == null || c == only)
        if (ratings[c] case final r?) '${c.label} ${r.rating.round()}',
  ];
  return parts.isEmpty ? tx('Noch keine Wertung', 'No rating yet') : parts.join(' · ');
}

/// Text mit den Wertungen eines Spielers; lädt sie selbst nach.
class PlayerRatingText extends StatefulWidget {
  const PlayerRatingText({
    super.key,
    required this.playerId,
    this.only,
    this.before = '',
    this.after = '',
    this.style,
    this.maxLines = 1,
  });

  final String playerId;

  /// Nur diese Bedenkzeit (z. B. die der laufenden Partie).
  final RatingCategory? only;

  /// Text davor und danach, schon mit Trennpunkt.
  final String before;
  final String after;
  final TextStyle? style;
  final int maxLines;

  @override
  State<PlayerRatingText> createState() => _PlayerRatingTextState();
}

class _PlayerRatingTextState extends State<PlayerRatingText> {
  @override
  void initState() {
    super.initState();
    PlayerRatings.instance.want(widget.playerId);
  }

  @override
  void didUpdateWidget(PlayerRatingText old) {
    super.didUpdateWidget(old);
    PlayerRatings.instance.want(widget.playerId);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: PlayerRatings.instance,
    builder: (context, _) {
      final r = PlayerRatings.instance.of(widget.playerId);
      final text = r == null ? '…' : speedRatingsText(r, only: widget.only);
      return Text(
        '${widget.before}$text${widget.after}',
        maxLines: widget.maxLines,
        overflow: TextOverflow.ellipsis,
        style: widget.style,
      );
    },
  );
}
