import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'online_api.dart';
import 'online_history.dart';
import 'online_service.dart';
import 'puzzle_score_sync.dart';

/// Hinweise aus dem Online-Bereich: Wo bist du am Zug, wer lädt dich ein,
/// wer möchte dein Freund sein, welcher Clan fordert euch heraus?
///
/// Fragt alle 30 Sekunden beim Server nach (nur wenn verbunden). Die Zahlen
/// erscheinen als roter Punkt auf „Spielen“, „Online spielen“, „Freunde“
/// und „Clans“ und im Browser-Tab („(2) ChessRegent“).
class OnlineAlerts extends ChangeNotifier {
  OnlineAlerts();

  static OnlineAlerts instance = OnlineAlerts();

  /// Laufende Partien, in denen du am Zug bist.
  int myTurn = 0;

  /// Herausforderungen, die direkt an dich gehen.
  int invites = 0;

  /// Offene Freundschaftsanfragen an dich.
  int friendRequests = 0;

  /// Clan-Duell-Herausforderungen an deinen Clan (für Anführer und Offiziere).
  int duelRequests = 0;

  /// Nur Besitzer: offene Rückmeldungen der Spieler. Zählt nicht zu [total],
  /// weil der Punkt dort zu „Spielen“ gehört.
  int feedback = 0;

  int get games => myTurn + invites;
  int get total => games + friendRequests + duelRequests;

  Timer? _timer;
  Future<void>? _job;
  bool _again = false;

  /// Laufende eigene Partien beim letzten Nachfragen. Fehlt eine davon jetzt,
  /// ist sie beendet -> Verlauf nachholen.
  Set<String>? _active;

  /// In Tests aus: dann wird nur einmal nachgefragt, ohne Dauer-Timer.
  static bool autoRefresh = true;

  /// Regelmäßig nachfragen (mehrfacher Aufruf ist harmlos). Nur verbunden.
  void start({Duration every = const Duration(seconds: 30)}) {
    if (!OnlineService.instance.ready) return;
    if (autoRefresh) _timer ??= Timer.periodic(every, (_) => refresh());
    refresh();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Läuft schon ein Abruf, wird danach noch einmal abgerufen; der
  /// zurückgegebene Future endet erst, wenn alles aktuell ist.
  Future<void> refresh() {
    final job = _job;
    if (job != null) {
      _again = true;
      return job;
    }
    return _job = _loop();
  }

  Future<void> _loop() async {
    try {
      do {
        _again = false;
        await _refreshOnce();
      } while (_again);
    } finally {
      _job = null;
    }
  }

  Future<void> _refreshOnce() async {
    final s = OnlineService.instance;
    if (!s.ready) {
      // Abgemeldet: keine alten Zahlen stehen lassen.
      if (s.state == OnlineState.idle) {
        _active = null;
        set();
        setFeedback(0);
      }
      return;
    }
    try {
      final api = s.api;
      await _refreshFeedback(s);
      final me = api.userId;
      final mine = await api.myGames();
      final active = {
        for (final g in mine)
          if (g.status == OnlineGameStatus.active) g.id,
      };
      final before = _active;
      _active = active;
      if (before == null || before.difference(active).isNotEmpty) {
        await syncOnlineHistory();
        await syncOnlineRatings();
      }
      await syncPuzzleScore();
      final open = await api.openGames();
      final friends = await api.friends();
      final clan = await api.myClan();
      var duels = 0;
      final lead = clan != null &&
          (clan.ownerId == me ||
              (await api.clanMembers(clan.id))
                  .any((m) => m.player.id == me && m.role == 'officer'));
      if (lead) {
        final now = DateTime.now();
        duels = (await api.clanDuels(clan.id))
            .where((d) => d.clanB == clan.id && d.pending(now))
            .length;
      }
      set(
        myTurn: mine
            .where((g) =>
                g.status == OnlineGameStatus.active &&
                g.isWhite(me) != null &&
                g.whiteToMove == g.isWhite(me))
            .length,
        invites: open.where((g) => g.invitedId != null && g.invitedId == me).length,
        friendRequests: friends.where((f) => f.incoming && !f.accepted).length,
        duelRequests: duels,
      );
    } catch (e) {
      debugPrint('Online-Hinweise nicht geladen: $e');
    }
  }

  /// Eigene Abfrage: Fehlt SQL 025, laufen die übrigen Hinweise weiter.
  Future<void> _refreshFeedback(OnlineService s) async {
    var n = 0;
    if (s.isOwner) {
      try {
        n = await s.api.openFeedback();
      } catch (e) {
        debugPrint('Rückmeldungen nicht gezählt: $e');
        return;
      }
    }
    setFeedback(n);
  }

  void setFeedback(int n) {
    if (n == feedback) return;
    feedback = n;
    notifyListeners();
  }

  /// Zahlen setzen (auch für Tests); meldet nur bei Änderung.
  void set({int myTurn = 0, int invites = 0, int friendRequests = 0, int duelRequests = 0}) {
    if (myTurn == this.myTurn &&
        invites == this.invites &&
        friendRequests == this.friendRequests &&
        duelRequests == this.duelRequests) {
      return;
    }
    this.myTurn = myTurn;
    this.invites = invites;
    this.friendRequests = friendRequests;
    this.duelRequests = duelRequests;
    if (kIsWeb) {
      SystemChrome.setApplicationSwitcherDescription(
        ApplicationSwitcherDescription(
          label: total > 0 ? '($total) ChessRegent' : 'ChessRegent',
          primaryColor: 0xFF101114,
        ),
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}

/// Welche Zahl ein [AlertBadge] zeigt.
enum AlertKind { total, games, friends, duels, feedback }

int _count(AlertKind k) {
  final a = OnlineAlerts.instance;
  return switch (k) {
    AlertKind.total => a.total,
    AlertKind.games => a.games,
    AlertKind.friends => a.friendRequests,
    AlertKind.duels => a.duelRequests,
    AlertKind.feedback => a.feedback,
  };
}

/// Roter Kreis mit Zahl. Ohne Hinweise: [fallback] (z. B. der Pfeil einer
/// Kachel) oder nichts.
class AlertBadge extends StatelessWidget {
  const AlertBadge(this.kind, {super.key, this.fallback});
  final AlertKind kind;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: OnlineAlerts.instance,
    builder: (context, _) {
      final n = _count(kind);
      if (n == 0) return fallback ?? const SizedBox.shrink();
      return Container(
        key: Key('alert_${kind.name}'),
        constraints: const BoxConstraints(minWidth: 24),
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFD9534F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.background, width: 2),
        ),
        child: Text(
          n > 99 ? '99+' : '$n',
          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      );
    },
  );
}

/// Kleiner roter Punkt oben rechts an einem Symbol (für die Navigation).
class AlertDot extends StatelessWidget {
  const AlertDot({super.key, required this.child, this.kind = AlertKind.total});
  final Widget child;
  final AlertKind kind;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: OnlineAlerts.instance,
    builder: (context, _) {
      final n = _count(kind);
      if (n == 0) return child;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          PositionedDirectional(
            end: -6,
            top: -4,
            child: Container(
              key: const Key('alert_dot'),
              constraints: const BoxConstraints(minWidth: 16),
              height: 16,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFD9534F),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                n > 9 ? '9+' : '$n',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      );
    },
  );
}
