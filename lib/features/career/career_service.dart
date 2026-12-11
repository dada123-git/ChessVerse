import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../storage/key_value_store.dart';
import '../tournament/tournament_core.dart';
import 'career_content.dart';

enum CareerStyle {
  attacker('Angriffsspieler', 'Attacking player'),
  positional('Positionsspieler', 'Positional player'),
  allrounder('Allrounder', 'All-rounder');

  const CareerStyle(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

class CareerNews {
  const CareerNews(this.season, this.week, this.de, this.en);
  final int season;
  final int week;
  final String de;
  final String en;
  String get text => tx(de, en);

  Map<String, Object?> toJson() => {'s': season, 'w': week, 'de': de, 'en': en};
  static CareerNews fromJson(Map<String, Object?> j) => CareerNews(
      (j['s'] as num).toInt(), (j['w'] as num).toInt(), j['de'] as String, j['en'] as String);
}

class CareerResult {
  const CareerResult(this.season, this.eventId, this.place, this.field, this.points, this.prize);
  final int season;
  final String eventId;
  final int place;
  final int field;
  final double points;
  final int prize;

  Map<String, Object?> toJson() =>
      {'s': season, 'e': eventId, 'p': place, 'f': field, 'pt': points, 'pr': prize};
  static CareerResult fromJson(Map<String, Object?> j) => CareerResult(
      (j['s'] as num).toInt(), j['e'] as String, (j['p'] as num).toInt(),
      (j['f'] as num).toInt(), (j['pt'] as num).toDouble(), (j['pr'] as num).toInt());
}

/// Eintrag der virtuellen Weltrangliste.
class RankingEntry {
  const RankingEntry(this.id, this.name, this.country, this.rating);
  final String id;
  final String name;
  final String country;
  final int rating;
  bool get isMe => id == Entrant.meId;
}

/// Karrieremodus, komplett offline. Speicher: `chessverse.career.v1`.
class CareerService extends ChangeNotifier {
  CareerService(this._store, {int? seed}) : _seedOverride = seed;

  static CareerService instance = CareerService(MemoryStore());
  static const keyCareer = 'chessverse.career.v1';
  static const weeksPerSeason = 10;
  static const startRating = 800;

  final KeyValueStore _store;
  final int? _seedOverride;

  bool started = false;
  String name = '';
  String country = 'DE';
  CareerStyle style = CareerStyle.allrounder;
  int seed = 1;
  int season = 1;
  int week = 1;
  int rating = startRating;
  int peakRating = startRating;
  int money = 0;
  int fame = 0;
  int energy = 100;
  int form = 50;
  bool worldChampion = false;
  String? rivalId;
  Tournament? active;
  String? activeEventId;
  final List<String> activeSponsors = [];
  final List<CareerResult> results = [];
  final List<CareerNews> news = [];

  /// Bilanz gegen Gegner: ID → [Siege, Remis, Niederlagen].
  final Map<String, List<int>> headToHead = {};

  /// Aktuelle Wertung der Computerspieler (ändert sich je Saison).
  final Map<String, int> npcRatings = {};

  // ------------------------------------------------------------ Speichern

  Future<void> load() async {
    try {
      final raw = await _store.read(keyCareer);
      if (raw != null) _fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    } catch (e) {
      debugPrint('Karriere-Daten nicht lesbar: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    try {
      await _store.write(keyCareer, jsonEncode(_toJson()));
    } catch (e) {
      debugPrint('Karriere-Daten nicht gespeichert: $e');
    }
  }

  Map<String, Object?> _toJson() => {
        'started': started,
        'name': name,
        'country': country,
        'style': style.name,
        'seed': seed,
        'season': season,
        'week': week,
        'rating': rating,
        'peak': peakRating,
        'money': money,
        'fame': fame,
        'energy': energy,
        'form': form,
        'wc': worldChampion,
        'rival': rivalId,
        'active': active?.toJson(),
        'activeEvent': activeEventId,
        'sponsors': activeSponsors,
        'results': [for (final r in results) r.toJson()],
        'news': [for (final n in news) n.toJson()],
        'h2h': headToHead,
        'npc': npcRatings,
      };

  void _fromJson(Map<String, Object?> j) {
    started = j['started'] as bool? ?? false;
    name = j['name'] as String? ?? '';
    country = j['country'] as String? ?? 'DE';
    style = CareerStyle.values.where((s) => s.name == j['style']).firstOrNull ?? style;
    int i(String k, int d) => (j[k] as num?)?.toInt() ?? d;
    seed = i('seed', 1);
    season = i('season', 1);
    week = i('week', 1);
    rating = i('rating', startRating);
    peakRating = i('peak', rating);
    money = i('money', 0);
    fame = i('fame', 0);
    energy = i('energy', 100);
    form = i('form', 50);
    worldChampion = j['wc'] as bool? ?? false;
    rivalId = j['rival'] as String?;
    final a = j['active'];
    active = a == null ? null : Tournament.fromJson((a as Map).cast<String, Object?>());
    activeEventId = j['activeEvent'] as String?;
    activeSponsors
      ..clear()
      ..addAll((j['sponsors'] as List? ?? const []).cast<String>());
    results
      ..clear()
      ..addAll([
        for (final r in j['results'] as List? ?? const [])
          CareerResult.fromJson((r as Map).cast<String, Object?>())
      ]);
    news
      ..clear()
      ..addAll([
        for (final n in j['news'] as List? ?? const [])
          CareerNews.fromJson((n as Map).cast<String, Object?>())
      ]);
    headToHead
      ..clear()
      ..addAll((j['h2h'] as Map? ?? const {}).map((k, v) =>
          MapEntry(k as String, [for (final x in v as List) (x as num).toInt()])));
    npcRatings
      ..clear()
      ..addAll((j['npc'] as Map? ?? const {})
          .map((k, v) => MapEntry(k as String, (v as num).toInt())));
  }

  // ------------------------------------------------------------ Start

  Future<void> create({required String name, required String country, required CareerStyle style,
      DateTime? now}) async {
    started = true;
    this.name = name.trim().isEmpty ? tx('Spieler', 'Player') : name.trim();
    this.country = country;
    this.style = style;
    seed = _seedOverride ?? (now ?? DateTime.now()).millisecondsSinceEpoch % 100000;
    season = 1;
    week = 1;
    rating = startRating;
    peakRating = startRating;
    money = 200;
    fame = 0;
    energy = 100;
    form = 50;
    worldChampion = false;
    active = null;
    activeEventId = null;
    activeSponsors.clear();
    results.clear();
    news.clear();
    headToHead.clear();
    npcRatings
      ..clear()
      ..addAll({for (final n in npcPlayers) n.id: n.rating});
    rivalId = _pickRival();
    final rival = npcById(rivalId!)!;
    _news('${this.name} beginnt die Karriere als Amateur. Ziel: der Titel CV-Großmeister.',
        '${this.name} starts a career as an amateur. Goal: the CV Grandmaster title.');
    _news('${rival.name} (${rival.country}) sagt: „Du bist neu hier? Wir sehen uns am Brett.“ '
            'Dein erster Rivale.',
        '${rival.name} (${rival.country}) says: "New here? See you at the board." Your first rival.');
    await _save();
  }

  Future<void> reset() async {
    started = false;
    active = null;
    await _store.remove(keyCareer);
    notifyListeners();
  }

  void _news(String de, String en) {
    news.insert(0, CareerNews(season, week, de, en));
    if (news.length > 60) news.removeLast();
  }

  int npcRating(String id) => npcRatings[id] ?? npcById(id)?.rating ?? 1000;

  String _pickRival() {
    final above = npcPlayers.where((n) => npcRating(n.id) > rating + 40).toList()
      ..sort((a, b) => npcRating(a.id).compareTo(npcRating(b.id)));
    return (above.isEmpty ? npcPlayers.last : above.first).id;
  }

  // ------------------------------------------------------------ Status

  CareerTitle get title => careerTitles.lastWhere((t) => peakRating >= t.minPeak);

  String get titleLabel => worldChampion ? worldChampionTitle : title.label;

  CareerTitle? get nextTitle =>
      careerTitles.where((t) => t.minPeak > peakRating).firstOrNull;

  List<RankingEntry> ranking() {
    final list = [
      for (final n in npcPlayers) RankingEntry(n.id, n.name, n.country, npcRating(n.id)),
      RankingEntry(Entrant.meId, name, country, rating),
    ]..sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  int get worldRank => ranking().indexWhere((e) => e.isMe) + 1;

  /// Jedes Turnier einmal pro Saison.
  bool playedThisSeason(CareerEvent e) =>
      results.any((r) => r.season == season && r.eventId == e.id) || activeEventId == e.id;

  /// Warum du dich (noch) nicht anmelden kannst; null = Anmeldung möglich.
  String? entryBlocker(CareerEvent e) {
    if (active != null) return tx('Erst das laufende Turnier beenden.', 'Finish the current tournament first.');
    if (playedThisSeason(e)) return tx('Diese Saison schon gespielt.', 'Already played this season.');
    if (rating < e.tier.minRating) {
      return tx('Nötig: Karriere-Wertung ${e.tier.minRating}.',
          'Requires career rating ${e.tier.minRating}.');
    }
    if (money < e.entryFee) {
      return tx('Startgeld ${e.entryFee} Taler fehlt.', 'Entry fee of ${e.entryFee} coins missing.');
    }
    if (energy < 25) return tx('Zu erschöpft. Erst erholen.', 'Too tired. Rest first.');
    return null;
  }

  // ------------------------------------------------------------ Woche

  /// Turnierfreie Woche: eine Entscheidung treffen.
  Future<String?> doWeekAction(WeekAction a) async {
    if (active != null) return null;
    switch (a) {
      case WeekAction.training:
        form = min(100, form + 15);
        energy = max(0, energy - 10);
      case WeekAction.rest:
        energy = min(100, energy + 35);
      case WeekAction.media:
        fame += 6;
        energy = max(0, energy - 5);
        _news('Interview: ${_quote()}', 'Interview: ${_quoteEn()}');
      case WeekAction.coach:
        if (money < 150) return tx('Nicht genug Taler.', 'Not enough coins.');
        money -= 150;
        form = min(100, form + 30);
        energy = max(0, energy - 5);
      case WeekAction.simul:
        if (energy < 20) return tx('Zu erschöpft.', 'Too tired.');
        money += 100;
        fame += 3;
        energy -= 20;
        _news('$name spielt simultan gegen 20 Vereinsmitglieder.',
            '$name plays a simul against 20 club members.');
    }
    _advanceWeek();
    await _save();
    return null;
  }

  String _quote() => switch (style) {
        CareerStyle.attacker => '„Ich spiele immer auf Matt.“',
        CareerStyle.positional => '„Geduld gewinnt Partien.“',
        CareerStyle.allrounder => '„Ich nehme jede Stellung, wie sie kommt.“',
      };
  String _quoteEn() => switch (style) {
        CareerStyle.attacker => '"I always play for mate."',
        CareerStyle.positional => '"Patience wins games."',
        CareerStyle.allrounder => '"I take every position as it comes."',
      };

  void _advanceWeek() {
    week++;
    if (week > weeksPerSeason) _endSeason();
  }

  void _endSeason() {
    final rnd = Random(seed * 31 + season);
    for (final n in npcPlayers) {
      final r = npcRating(n.id);
      npcRatings[n.id] = (r + rnd.nextInt(81) - 40).clamp(500, 2800);
    }
    final seasonResults = results.where((r) => r.season == season).toList();
    final wins = seasonResults.where((r) => r.place == 1).length;
    _news(
        'Saison $season beendet: ${seasonResults.length} Turniere, $wins Siege, Weltrang $worldRank.',
        'Season $season finished: ${seasonResults.length} tournaments, $wins wins, world rank $worldRank.');
    season++;
    week = 1;
    energy = 100;
    form = (form + 50) ~/ 2;
  }

  // ------------------------------------------------------------ Turnier

  Future<String?> enter(CareerEvent e) async {
    final blocker = entryBlocker(e);
    if (blocker != null) return blocker;
    money -= e.entryFee;
    energy = max(0, energy - 25);
    final rnd = Random(seed * 1009 + season * 101 + week);
    final center = e.tier.minRating + e.ratingOffset + (rating - e.tier.minRating) ~/ 3;
    final pool = [...npcPlayers]..sort((a, b) =>
        (npcRating(a.id) - center).abs().compareTo((npcRating(b.id) - center).abs()));
    final field = pool.take(e.fieldSize + 4).toList()..shuffle(rnd);
    final chosen = field.take(e.fieldSize - 1).toList();
    // Rivale ist gern dabei.
    final rival = rivalId == null ? null : npcById(rivalId!);
    if (rival != null && !chosen.contains(rival) &&
        (npcRating(rival.id) - center).abs() < 500 && rnd.nextDouble() < 0.6) {
      chosen[chosen.length - 1] = rival;
    }
    active = Tournament.create(
      id: '${e.id}-s$season',
      name: e.name,
      format: e.format,
      entrants: [
        Entrant(Entrant.meId, name, rating, country: country),
        for (final n in chosen) Entrant(n.id, n.name, npcRating(n.id), country: n.country),
      ],
      rounds: e.rounds,
      seed: seed * 7 + season * 53 + week,
    );
    activeEventId = e.id;
    if (rival != null && chosen.contains(rival)) {
      _news('${rival.name} ist auch beim ${e.name} gemeldet. Das wird spannend!',
          '${rival.name} has also entered the ${e.name}. This will be exciting!');
    }
    await _save();
    return null;
  }

  /// Gegner deiner nächsten Partie.
  NpcPlayer? get nextOpponent {
    final p = active?.myPairing;
    if (p == null) return null;
    return npcById(p.opponentOf(Entrant.meId)!);
  }

  /// Ergebnis deiner Partie (1, 0.5, 0) eintragen.
  Future<void> recordGame(double score) async {
    final t = active;
    final opp = nextOpponent;
    if (t == null || opp == null) return;
    // Karriere-Wertung (Elo, K = 40).
    final expected = 1 / (1 + pow(10, (npcRating(opp.id) - rating) / 400));
    rating = max(100, rating + (40 * (score - expected)).round());
    if (rating > peakRating) {
      final before = title;
      peakRating = rating;
      if (title != before) {
        _news('Neuer Titel: ${title.label}! (virtuell, kein offizieller FIDE-Titel)',
            'New title: ${title.label}! (virtual, not an official FIDE title)');
        fame += 10;
      }
    }
    final h = headToHead.putIfAbsent(opp.id, () => [0, 0, 0]);
    h[score == 1 ? 0 : (score == 0.5 ? 1 : 2)]++;
    if (score == 1) fame += 1 + form ~/ 50;
    if (opp.id == rivalId && score == 1) {
      _news('Sieg gegen den Rivalen ${opp.name}! Die Schachpresse ist begeistert.',
          'A win against rival ${opp.name}! The chess press is thrilled.');
      fame += 4;
    }
    t.recordMyResult(score);
    if (t.isFinished) {
      _finishTournament();
    }
    await _save();
  }

  /// Turnier aufgeben: restliche Partien zählen als verloren.
  Future<void> withdraw() async {
    final t = active;
    if (t == null) return;
    t.forfeitRest();
    _finishTournament(withdrawn: true);
    await _save();
  }

  void _finishTournament({bool withdrawn = false}) {
    final t = active!;
    final e = eventById(activeEventId ?? '') ?? careerCalendar.first;
    final place = t.myPlace;
    final prizes = e.prizes;
    var prize = place <= prizes.length ? prizes[place - 1] : 0;
    prize = (prize * (1 + form / 200)).round();
    for (final id in activeSponsors) {
      final s = sponsorById(id);
      if (s == null) continue;
      prize += s.perEvent + (place == 1 ? s.winBonus : 0);
    }
    money += prize;
    if (!withdrawn) {
      fame += place == 1 ? e.tier.fame : (place <= 3 ? e.tier.fame ~/ 2 : 1);
    }
    form = max(0, form - 10);
    final pts = t.pointsOf(Entrant.meId);
    results.add(CareerResult(season, e.id, place, t.entrants.length, pts, prize));
    if (place == 1 && !withdrawn) {
      _news('🏆 $name gewinnt das ${e.name}! Preisgeld: $prize Taler.',
          '🏆 $name wins the ${e.name}! Prize money: $prize coins.');
      if (e.tier == EventTier.elite && !worldChampion) {
        worldChampion = true;
        _news('$name ist $worldChampionTitle! (virtueller Titel)',
            '$name is $worldChampionTitle! (virtual title)');
      }
    } else {
      _news('${e.name}: Platz $place von ${t.entrants.length}${prize > 0 ? ', $prize Taler' : ''}.',
          '${e.name}: place $place of ${t.entrants.length}${prize > 0 ? ', $prize coins' : ''}.');
    }
    // Neuer Rivale, wenn der alte abgehängt ist.
    final rival = rivalId == null ? null : npcRating(rivalId!);
    if (rival == null || rating > rival + 250) {
      final old = rivalId == null ? null : npcById(rivalId!);
      rivalId = _pickRival();
      if (old?.id != rivalId) {
        final r = npcById(rivalId!)!;
        _news('Neuer Rivale: ${r.name} (${npcRating(r.id)}). „${r.personality.quote}“',
            'New rival: ${r.name} (${npcRating(r.id)}). "${r.personality.quote}"');
      }
    }
    // Sponsorenangebote
    for (final s in sponsors) {
      if (fame >= s.minFame && !activeSponsors.contains(s.id) &&
          !news.any((n) => n.en.contains('offer from ${s.name}'))) {
        _news('Angebot von ${s.name}! Schau bei den Sponsoren vorbei.',
            'An offer from ${s.name}! Check the sponsors page.');
        break;
      }
    }
    active = null;
    activeEventId = null;
    _advanceWeek();
  }

  // ------------------------------------------------------------ Sponsoren

  static const maxSponsors = 2;

  List<Sponsor> get availableSponsors =>
      sponsors.where((s) => fame >= s.minFame && !activeSponsors.contains(s.id)).toList();

  Future<String?> signSponsor(Sponsor s) async {
    if (fame < s.minFame) return tx('Noch zu wenig Ruhm.', 'Not enough fame yet.');
    if (activeSponsors.length >= maxSponsors) {
      return tx('Höchstens $maxSponsors Sponsoren gleichzeitig.', 'At most $maxSponsors sponsors at once.');
    }
    activeSponsors.add(s.id);
    _news('Vertrag mit ${s.name} unterschrieben.', 'Signed a contract with ${s.name}.');
    await _save();
    return null;
  }

  Future<void> dropSponsor(Sponsor s) async {
    activeSponsors.remove(s.id);
    await _save();
  }

  // ------------------------------------------------------------ Bilanz

  int get tournamentsPlayed => results.length;
  int get tournamentWins => results.where((r) => r.place == 1).length;
  int get totalPrize => results.fold(0, (a, r) => a + r.prize);

  List<int> get record {
    final out = [0, 0, 0];
    for (final h in headToHead.values) {
      for (var i = 0; i < 3; i++) {
        out[i] += h[i];
      }
    }
    return out;
  }

  /// Gegner mit den meisten Partien gegen dich.
  List<MapEntry<NpcPlayer, List<int>>> get toughestOpponents {
    final list = [
      for (final e in headToHead.entries)
        if (npcById(e.key) case final n?) MapEntry(n, e.value),
    ]..sort((a, b) {
        final ga = a.value.fold(0, (x, y) => x + y), gb = b.value.fold(0, (x, y) => x + y);
        return gb.compareTo(ga);
      });
    return list;
  }
}
