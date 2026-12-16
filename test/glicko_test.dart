import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/rating/glicko.dart';
import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';

Future<GameRecord> _game(
  AppData d,
  String id,
  String result, {
  int level = 5,
  bool rated = true,
  DateTime? ended,
}) => d.recordFinished(
  id: id,
  settings: GameSettings(
    mode: GameMode.computer,
    computerLevel: level,
    rated: rated,
  ),
  startFen: ChessPosition.initialFen,
  moves: const [],
  pgn: '',
  result: result,
  reason: 'checkmate',
  startedAt: DateTime(2026, 12, 14),
  endedAt: ended,
);

void main() {
  setUp(() => AppStrings.current = const StringsDe());

  group('Glicko-1 Formeln', () {
    test('Beispiel aus Glickmans Artikel: 1500/200 -> 1464/151', () {
      final r = glickoUpdateMany(const GlickoValue(1500, 200), [
        (const GlickoValue(1400, 30), 1),
        (const GlickoValue(1550, 100), 0),
        (const GlickoValue(1700, 300), 0),
      ]);
      expect(r.rating, closeTo(1464, 1));
      expect(r.rd, closeTo(151.4, 0.5));
    });

    test('Start 1200 ± 350, Sieg gegen Gleichstarken bringt viel', () {
      final r = glickoUpdate(GlickoValue.start, GlickoValue.start, 1);
      expect(r.rating, greaterThan(1300)); // hohe Unsicherheit = großer Sprung
      expect(r.rd, lessThan(350));
      final r2 = glickoUpdate(GlickoValue.start, GlickoValue.start, 0.5);
      expect(r2.rating, closeTo(1200, 0.001));
    });

    test('Kleine Unsicherheit = kleine Änderung', () {
      final r = glickoUpdate(
        const GlickoValue(1500, 50),
        const GlickoValue(1500, 50),
        1,
      );
      expect(r.rating - 1500, inInclusiveRange(3, 12));
      expect(r.rd, greaterThanOrEqualTo(kGlickoMinRd));
    });

    test('Inaktivität: Unsicherheit wächst, höchstens bis 350', () {
      const v = GlickoValue(1600, 60);
      expect(v.afterInactivity(0).rd, 60);
      expect(v.afterInactivity(30).rd, greaterThan(80));
      expect(v.afterInactivity(365).rd, greaterThan(kProvisionalRd));
      expect(v.afterInactivity(100000).rd, kGlickoStartRd);
      expect(v.afterInactivity(30).rating, 1600);
    });
  });

  group('Kategorien', () {
    test('Bedenkzeit -> Bullet/Blitz/Rapid', () {
      expect(RatingCategory.forTime(60, 0), RatingCategory.bullet);
      expect(RatingCategory.forTime(120, 1), RatingCategory.bullet);
      expect(RatingCategory.forTime(180, 0), RatingCategory.blitz);
      expect(RatingCategory.forTime(180, 2), RatingCategory.blitz);
      expect(RatingCategory.forTime(300, 5), RatingCategory.blitz);
      expect(RatingCategory.forTime(600, 0), RatingCategory.rapid);
      expect(RatingCategory.forTime(86400, 0), RatingCategory.rapid);
    });
  });

  group('Wertungsbuch', () {
    test('Vorläufig bis 10 Partien, dann Rekord', () async {
      final d = AppData(MemoryStore());
      final start = DateTime(2026, 12, 1, 12);
      for (var i = 0; i < 9; i++) {
        await _game(d, 'g$i', '1/2-1/2', ended: start.add(Duration(minutes: i)));
      }
      final c = d.ratings[RatingCategory.computer];
      expect(c.games, 9);
      expect(c.provisional(start), isTrue);
      expect(c.peak, isNull);
      await _game(d, 'g9', '1-0', ended: start.add(const Duration(minutes: 9)));
      expect(c.games, 10);
      expect(c.provisional(start.add(const Duration(minutes: 10))), isFalse);
      expect(c.peak, c.rating);
      expect(d.ratings.entryFor('g9')!.provisional, isFalse);
      expect(d.ratings.entryFor('g8')!.provisional, isTrue);
    });

    test('Partie wird nur einmal gewertet', () async {
      final d = AppData(MemoryStore());
      final first = await _game(d, 'x', '1-0');
      final elo = d.rating;
      await _game(d, 'x', '0-1'); // gleiche ID nochmal beendet
      expect(d.rating, elo);
      expect(d.ratings.entriesFor(RatingCategory.computer), hasLength(1));
      expect(d.ratings[RatingCategory.computer].games, 1);
      expect(first.id, 'x');
    });

    test('Keine Elo bei Zurücknehmen und bei Partien zu zweit', () async {
      final d = AppData(MemoryStore());
      await _game(d, 'u', '1-0', rated: false);
      await d.recordFinished(
        id: 'l',
        settings: const GameSettings(mode: GameMode.local),
        startFen: ChessPosition.initialFen,
        moves: const [],
        pgn: '',
        result: '1-0',
        reason: 'checkmate',
        startedAt: DateTime(2026, 12, 14),
      );
      expect(d.ratings.entries, isEmpty);
      expect(d.rating, 1200);
    });

    test('Stärkerer Gegner bringt beim Sieg mehr', () async {
      final a = AppData(MemoryStore());
      final b = AppData(MemoryStore());
      await _game(a, 'a', '1-0', level: 3);
      await _game(b, 'b', '1-0', level: 8);
      expect(
        b.ratings.entryFor('b')!.change,
        greaterThan(a.ratings.entryFor('a')!.change),
      );
    });

    test('Speichern, Laden und Umstieg alter Partien', () async {
      final store = MemoryStore();
      final d = AppData(store);
      await _game(d, 'a', '1-0');
      await _game(d, 'b', '0-1');
      final again = AppData(store);
      await again.load();
      expect(again.rating, d.rating);
      expect(again.ratings.entries, hasLength(2));

      // Ohne gespeicherte Wertungen (Stand vor 0.63): aus dem Verlauf nachrechnen.
      await store.write(AppData.keyRatings, 'kaputt');
      final old = AppData(MemoryStore());
      await old.load();
      final rebuilt = AppData.ratingsFromHistory(d.history);
      expect(rebuilt[RatingCategory.computer].rating, d.rating);
      expect(rebuilt.entries.map((e) => e.gameId), ['a', 'b']);
    });

    test('Online-Werte vom Server, bestätigte Online-Wertung zählt', () {
      final book = RatingBook();
      expect(book.bestConfirmedOnline(), isNull);
      book.setOnline(RatingCategory.blitz,
          rating: 1510, rd: 80, games: 25, last: DateTime.now());
      book.setOnline(RatingCategory.bullet,
          rating: 1700, rd: 200, games: 4, last: DateTime.now());
      expect(book.bestConfirmedOnline(), (RatingCategory.blitz, 1510));
      final added = book.addOnlineEntry(RatingEntry(
        gameId: 'o1',
        category: RatingCategory.blitz,
        date: DateTime(2026, 12, 14),
        before: 1500,
        after: 1510,
        rd: 80,
        opponent: 'Ben',
        score: 1,
      ));
      expect(added, isTrue);
      expect(book.addOnlineEntry(book.entryFor('o1')!), isFalse);
      final copy = RatingBook.fromJson(book.toJson());
      expect(copy[RatingCategory.blitz].rating, 1510);
      expect(copy.entryFor('o1')!.change, 10);
    });
  });
}
