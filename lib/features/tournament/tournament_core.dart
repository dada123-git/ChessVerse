/// Turnier-Kern für Karriere und Wettkampfzentrum (offline).
///
/// Formate: Schweizer System, Rundenturnier (jeder gegen jeden) und Arena.
/// Partien zwischen Computerspielern werden nach Elo-Wahrscheinlichkeit
/// ausgewürfelt (mit festem Startwert, also wiederholbar). Deine eigenen
/// Partien spielst du wirklich am Brett.
library;

import 'dart:math';

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';

enum TournamentFormat {
  swiss('Schweizer System', 'Swiss system'),
  roundRobin('Rundenturnier', 'Round robin'),
  arena('Arena', 'Arena');

  const TournamentFormat(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);

  String get description => switch (this) {
        swiss => tx('Jede Runde gegen jemanden mit ähnlich vielen Punkten.',
            'Each round against someone with a similar score.'),
        roundRobin => tx('Jeder spielt gegen jeden.', 'Everyone plays everyone.'),
        arena => tx('So viele Partien wie du willst. Ab zwei Siegen in Folge zählt jeder Sieg doppelt.',
            'As many games as you like. From two wins in a row each win counts double.'),
      };
}

/// Teilnehmer. Die ID `me` bist du.
class Entrant {
  const Entrant(this.id, this.name, this.rating, {this.country = ''});

  static const meId = 'me';

  final String id;
  final String name;
  final int rating;
  final String country;

  bool get isMe => id == meId;

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'rating': rating, 'country': country};
  static Entrant fromJson(Map<String, Object?> j) => Entrant(
      j['id'] as String, j['name'] as String, (j['rating'] as num).toInt(),
      country: j['country'] as String? ?? '');
}

/// Eine Partie. [result] aus Sicht von Weiß: 1, 0.5, 0; null = offen.
/// Freilos: [black] ist null, Weiß bekommt 1 Punkt.
class Pairing {
  Pairing(this.white, this.black, [this.result]);

  final String white;
  final String? black;
  double? result;

  bool get isBye => black == null;
  bool involves(String id) => white == id || black == id;
  String? opponentOf(String id) => white == id ? black : white;

  /// Punkte für [id] (null, wenn offen).
  double? scoreOf(String id) {
    if (isBye) return white == id ? 1 : null;
    if (result == null || !involves(id)) return null;
    return white == id ? result : 1 - result!;
  }

  Map<String, Object?> toJson() => {'w': white, 'b': black, 'r': result};
  static Pairing fromJson(Map<String, Object?> j) =>
      Pairing(j['w'] as String, j['b'] as String?, (j['r'] as num?)?.toDouble());
}

class Standing {
  Standing(this.entrant, this.points, this.games, this.wins, this.tiebreak);
  final Entrant entrant;
  final double points;
  final int games;
  final int wins;

  /// Buchholz (Summe der Gegnerpunkte).
  final double tiebreak;
}

/// Zufall für Computerpartien: Weiß gewinnt / remis / verliert.
double simulateResult(int whiteRating, int blackRating, Random rnd) {
  final expected = 1 / (1 + pow(10, (blackRating - whiteRating - 35) / 400));
  final drawChance = 0.28 - (whiteRating - blackRating).abs() / 4000;
  final d = drawChance.clamp(0.1, 0.28);
  final r = rnd.nextDouble();
  final winLine = (expected - d / 2).clamp(0.0, 1.0);
  if (r < winLine) return 1;
  if (r < winLine + d) return 0.5;
  return 0;
}

class Tournament {
  Tournament({
    required this.id,
    required this.name,
    required this.format,
    required this.entrants,
    required this.totalRounds,
    required this.seed,
    List<List<Pairing>>? rounds,
    this.arenaGames = 0,
  }) : rounds = rounds ?? [];

  final String id;
  final String name;
  final TournamentFormat format;
  final List<Entrant> entrants;

  /// Runden (Arena: Anzahl deiner Partien).
  final int totalRounds;
  final int seed;
  final List<List<Pairing>> rounds;

  /// Arena: wie viele Partien du schon gespielt hast.
  int arenaGames;

  Entrant? entrant(String id) => entrants.where((e) => e.id == id).firstOrNull;
  Entrant get me => entrant(Entrant.meId)!;

  bool get isFinished => format == TournamentFormat.arena
      ? arenaGames >= totalRounds
      : rounds.length >= totalRounds && rounds.last.every((p) => p.isBye || p.result != null);

  /// Deine offene Partie (oder null).
  Pairing? get myPairing {
    if (rounds.isEmpty) return null;
    final p = rounds.last.where((p) => p.involves(Entrant.meId)).firstOrNull;
    if (p == null || p.isBye || p.result != null) return null;
    return p;
  }

  int get currentRound => rounds.length;

  static Tournament create({
    required String id,
    required String name,
    required TournamentFormat format,
    required List<Entrant> entrants,
    required int rounds,
    required int seed,
  }) {
    var total = rounds;
    if (format == TournamentFormat.roundRobin) {
      total = entrants.length.isEven ? entrants.length - 1 : entrants.length;
    }
    final t = Tournament(
        id: id, name: name, format: format, entrants: entrants, totalRounds: total, seed: seed);
    t.startNextRound();
    return t;
  }

  /// Punkte (Arena: mit Serienbonus).
  double pointsOf(String id) {
    if (format == TournamentFormat.arena) return _arenaPoints(id);
    var s = 0.0;
    for (final r in rounds) {
      for (final p in r) {
        s += p.scoreOf(id) ?? 0;
      }
    }
    return s;
  }

  double _arenaPoints(String id) {
    var pts = 0.0;
    var streak = 0;
    for (final r in rounds) {
      for (final p in r) {
        final s = p.scoreOf(id);
        if (s == null) continue;
        if (s == 1) {
          streak++;
          pts += streak >= 3 ? 4 : 2;
        } else {
          pts += s == 0.5 ? (streak >= 2 ? 2 : 1) : 0;
          streak = 0;
        }
      }
    }
    return pts;
  }

  /// Aktuelle Siegesserie (für die Arena-Anzeige).
  int streakOf(String id) {
    var streak = 0;
    for (final r in rounds) {
      for (final p in r) {
        final s = p.scoreOf(id);
        if (s == null) continue;
        streak = s == 1 ? streak + 1 : 0;
      }
    }
    return streak;
  }

  List<Standing> standings() {
    final list = <Standing>[];
    for (final e in entrants) {
      var games = 0, wins = 0;
      var buchholz = 0.0;
      for (final r in rounds) {
        for (final p in r) {
          final s = p.scoreOf(e.id);
          if (s == null) continue;
          games++;
          if (s == 1) wins++;
          final opp = p.opponentOf(e.id);
          if (opp != null) buchholz += pointsOf(opp);
        }
      }
      list.add(Standing(e, pointsOf(e.id), games, wins, buchholz));
    }
    list.sort((a, b) {
      final c = b.points.compareTo(a.points);
      if (c != 0) return c;
      final t = b.tiebreak.compareTo(a.tiebreak);
      if (t != 0) return t;
      return b.entrant.rating.compareTo(a.entrant.rating);
    });
    return list;
  }

  /// Dein Platz (1 = Sieger).
  int get myPlace => standings().indexWhere((s) => s.entrant.isMe) + 1;

  Random _rnd(int salt) => Random(seed * 7919 + salt);

  /// Deine Partie eintragen; Computerpartien der Runde werden ausgewürfelt,
  /// danach startet die nächste Runde (falls es eine gibt).
  void recordMyResult(double myScore) {
    final p = myPairing;
    if (p == null) return;
    p.result = p.white == Entrant.meId ? myScore : 1 - myScore;
    if (format == TournamentFormat.arena) arenaGames++;
    _simulateRest();
    if (!isFinished) startNextRound();
  }

  void _simulateRest() {
    final round = rounds.length;
    final r = rounds.last;
    for (var i = 0; i < r.length; i++) {
      final p = r[i];
      if (p.isBye || p.result != null) continue;
      final w = entrant(p.white)!, b = entrant(p.black!)!;
      p.result = simulateResult(w.rating, b.rating, _rnd(round * 100 + i));
    }
  }

  /// Rest simulieren, wenn du aufgibst oder abbrichst (deine Partien = verloren).
  void forfeitRest() {
    for (var guard = 0; guard < 1000 && !isFinished; guard++) {
      if (myPairing == null && rounds.isNotEmpty &&
          rounds.last.every((p) => p.isBye || p.result != null)) {
        startNextRound();
        continue;
      }
      recordMyResult(0);
    }
  }

  void startNextRound() {
    if (format != TournamentFormat.arena && rounds.length >= totalRounds) return;
    final List<Pairing> pairs;
    switch (format) {
      case TournamentFormat.swiss:
        pairs = _swissPairings();
      case TournamentFormat.roundRobin:
        pairs = _roundRobinPairings(rounds.length);
      case TournamentFormat.arena:
        pairs = _arenaPairings();
    }
    rounds.add(pairs);
    // Hast du ein Freilos, gleich weiter.
    if (myPairing == null && !isFinished && format != TournamentFormat.arena) {
      _simulateRest();
      if (!isFinished) startNextRound();
    }
  }

  Set<String> _opponents(String id) => {
        for (final r in rounds)
          for (final p in r)
            if (p.involves(id) && !p.isBye) p.opponentOf(id)!,
      };

  int _whiteCount(String id) => rounds
      .expand((r) => r)
      .where((p) => !p.isBye && p.white == id)
      .length;

  Pairing _colored(String a, String b) {
    final wa = _whiteCount(a), wb = _whiteCount(b);
    if (wa == wb) return _rnd(rounds.length * 31 + a.codeUnits.fold(0, (x, c) => x + c) % 97).nextBool() ? Pairing(a, b) : Pairing(b, a);
    return wa < wb ? Pairing(a, b) : Pairing(b, a);
  }

  List<Pairing> _swissPairings() {
    final order = [...entrants]..sort((a, b) {
        final c = pointsOf(b.id).compareTo(pointsOf(a.id));
        return c != 0 ? c : b.rating.compareTo(a.rating);
      });
    final ids = [for (final e in order) e.id];
    final pairs = <Pairing>[];
    if (ids.length.isOdd) {
      final hadBye = {
        for (final r in rounds)
          for (final p in r)
            if (p.isBye) p.white,
      };
      final bye = ids.reversed.firstWhere((id) => !hadBye.contains(id), orElse: () => ids.last);
      ids.remove(bye);
      pairs.add(Pairing(bye, null));
    }
    while (ids.isNotEmpty) {
      final a = ids.removeAt(0);
      final played = _opponents(a);
      var j = ids.indexWhere((b) => !played.contains(b));
      if (j < 0) j = 0;
      final b = ids.removeAt(j);
      pairs.add(_colored(a, b));
    }
    return pairs;
  }

  List<Pairing> _roundRobinPairings(int round) {
    final ids = [for (final e in entrants) e.id];
    if (ids.length.isOdd) ids.add('');
    final n = ids.length;
    // Kreis-Methode: erster fest, Rest rotiert.
    final rest = ids.sublist(1);
    final rot = [for (var i = 0; i < rest.length; i++) rest[(i + round) % rest.length]];
    final circle = [ids.first, ...rot];
    final pairs = <Pairing>[];
    for (var i = 0; i < n ~/ 2; i++) {
      final a = circle[i], b = circle[n - 1 - i];
      if (a.isEmpty) {
        pairs.add(Pairing(b, null));
      } else if (b.isEmpty) {
        pairs.add(Pairing(a, null));
      } else {
        pairs.add((round + i).isEven ? Pairing(a, b) : Pairing(b, a));
      }
    }
    return pairs;
  }

  /// Arena: du gegen einen Gegner mit ähnlichen Punkten, die anderen paarweise.
  List<Pairing> _arenaPairings() {
    final rnd = _rnd(rounds.length * 13 + 5);
    final others = entrants.where((e) => !e.isMe).toList()
      ..sort((a, b) => pointsOf(b.id).compareTo(pointsOf(a.id)));
    final myPts = pointsOf(Entrant.meId);
    final last = rounds.isEmpty
        ? null
        : rounds.last.where((p) => p.involves(Entrant.meId)).firstOrNull?.opponentOf(Entrant.meId);
    final candidates = [...others]..sort((a, b) =>
        (pointsOf(a.id) - myPts).abs().compareTo((pointsOf(b.id) - myPts).abs()));
    final pool = candidates.where((e) => e.id != last).take(3).toList();
    final opp = pool[rnd.nextInt(pool.length)];
    final pairs = <Pairing>[_colored(Entrant.meId, opp.id)];
    final rest = others.where((e) => e.id != opp.id).toList()..shuffle(rnd);
    for (var i = 0; i + 1 < rest.length; i += 2) {
      pairs.add(_colored(rest[i].id, rest[i + 1].id));
    }
    return pairs;
  }

  /// Deine Farbe in der offenen Partie.
  PieceColor? get myColor {
    final p = myPairing;
    if (p == null) return null;
    return p.white == Entrant.meId ? PieceColor.white : PieceColor.black;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'format': format.name,
        'entrants': [for (final e in entrants) e.toJson()],
        'totalRounds': totalRounds,
        'seed': seed,
        'rounds': [
          for (final r in rounds) [for (final p in r) p.toJson()]
        ],
        'arenaGames': arenaGames,
      };

  static Tournament fromJson(Map<String, Object?> j) => Tournament(
        id: j['id'] as String,
        name: j['name'] as String,
        format: TournamentFormat.values.firstWhere((f) => f.name == j['format'],
            orElse: () => TournamentFormat.swiss),
        entrants: [
          for (final e in j['entrants'] as List) Entrant.fromJson((e as Map).cast<String, Object?>())
        ],
        totalRounds: (j['totalRounds'] as num).toInt(),
        seed: (j['seed'] as num).toInt(),
        rounds: [
          for (final r in j['rounds'] as List)
            [for (final p in r as List) Pairing.fromJson((p as Map).cast<String, Object?>())]
        ],
        arenaGames: (j['arenaGames'] as num?)?.toInt() ?? 0,
      );
}

/// Computer-Stufe (1–9) passend zu einer Wertung.
int levelForRating(int rating) => ((rating - 500) / 200).round().clamp(1, 9);
