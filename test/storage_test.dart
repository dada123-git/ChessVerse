import 'dart:convert';

import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:chessverse/features/storage/pgn.dart';
import 'package:chessverse/features/storage/rating.dart';
import 'package:flutter_test/flutter_test.dart';

ChessGame _play(List<String> uci, [ChessPosition? start]) => replayGame(
  (start ?? ChessPosition.initial()).toFen(),
  uci,
  chess960: start?.chess960 ?? false,
);

Future<GameRecord> _record(
  AppData d,
  String id,
  String result, {
  int? level = 5,
  PieceColor human = PieceColor.white,
  DateTime? ended,
}) => d.recordFinished(
  id: id,
  settings: GameSettings(
    mode: level == null ? GameMode.local : GameMode.computer,
    computerLevel: level,
    humanColor: human,
  ),
  startFen: ChessPosition.initialFen,
  moves: const ['e2e4', 'e7e5'],
  pgn: '',
  result: result,
  reason: 'checkmate',
  startedAt: DateTime(2026, 12, 11),
  endedAt: ended,
);

void main() {
  group('PGN', () {
    test('deutsche Notation wird englisch', () {
      expect(toEnglishSan('Sf3'), 'Nf3');
      expect(toEnglishSan('Lxe5+'), 'Bxe5+');
      expect(toEnglishSan('Tad1'), 'Rad1');
      expect(toEnglishSan('Dh4#'), 'Qh4#');
      expect(toEnglishSan('Kxe2'), 'Kxe2');
      expect(toEnglishSan('0-0'), 'O-O');
      expect(toEnglishSan('0-0-0+'), 'O-O-O+');
      expect(toEnglishSan('exd8=S+'), 'exd8=N+');
      expect(toEnglishSan('e4'), 'e4');
    });

    test('vollständige Partie mit Kopfzeilen', () {
      final g = _play(['f2f3', 'e7e5', 'g2g4', 'd8h4']);
      final pgn = buildPgn(
        game: g,
        white: 'M',
        black: 'Computer',
        date: DateTime(2026, 12, 11),
        outcome: g.outcome,
        timeBase: 180,
        timeIncrement: 2,
      );
      expect(pgn, contains('[Date "2026.12.11"]'));
      expect(pgn, contains('[White "M"]'));
      expect(pgn, contains('[Result "0-1"]'));
      expect(pgn, contains('[TimeControl "180+2"]'));
      expect(pgn, isNot(contains('[FEN')));
      expect(pgn.trim().split('\n').last, '1. f3 e5 2. g4 Qh4# 0-1');
    });

    test('Chess960 bekommt Variante und Start-FEN', () {
      final start = ChessPosition.chess960(100);
      final g = ChessGame(start);
      final pgn = buildPgn(
        game: g,
        white: 'A',
        black: 'B',
        date: DateTime(2026),
      );
      expect(pgn, contains('[Variant "Chess960"]'));
      expect(pgn, contains('[FEN "${start.toFen()}"]'));
      expect(pgn.trim().split('\n').last, '*');
    });
  });

  group('Nachspielen', () {
    test('Züge inkl. Umwandlung werden wiederhergestellt', () {
      const fen = '8/P7/8/8/8/8/8/k6K w - - 0 1';
      final g = replayGame(fen, ['a7a8n']);
      expect(
        g.position.pieceAt(parseSquare('a8')),
        const Piece(PieceType.knight, PieceColor.white),
      );
    });

    test('ungültiger Zug beendet das Nachspielen ohne Absturz', () {
      final g = replayGame(ChessPosition.initialFen, ['e2e4', 'e2e5', 'e7e5']);
      expect(g.moves, hasLength(1));
    });

    test('Chess960-Rochade übersteht Speichern', () {
      final start = ChessPosition.chess960(518);
      final g = _play(['e2e4', 'e7e5', 'g1f3', 'b8c6', 'f1c4', 'g8f6'], start);
      final castle = g.position.legalMoves.firstWhere((m) => m.isCastling);
      g.play(castle.from, castle.to);
      final uci = [for (final m in g.moves) m.move.uci];
      final again = replayGame(start.toFen(), uci, chess960: true);
      expect(again.position.toFen(), g.position.toFen());
    });
  });

  group('Speicher', () {
    test('Profil, laufende Partie und Verlauf überstehen Neustart', () async {
      final store = MemoryStore();
      final d = AppData(store);
      await d.load();
      final id = d.profile.id;
      await d.updateProfile(name: '  M  ', avatarColor: 3);
      await d.saveCurrent(
        SavedGame(
          id: 'g1',
          settings: const GameSettings(
            mode: GameMode.computer,
            computerLevel: 4,
            humanColor: PieceColor.black,
            thinkTime: 'long',
            timeBase: 300,
            timeIncrement: 3,
          ),
          startFen: ChessPosition.initialFen,
          moves: const ['e2e4'],
          startedAt: DateTime.utc(2026, 12, 11, 10),
          updatedAt: DateTime.utc(2026, 12, 11, 10, 5),
          whiteMs: 290000,
          blackMs: 300000,
        ),
      );
      await _record(d, 'r1', '1-0');

      final d2 = AppData(store);
      await d2.load();
      expect(d2.profile.id, id);
      expect(d2.profile.name, 'M');
      expect(d2.profile.avatarColor, 3);
      final c = d2.currentGame!;
      expect(c.settings.computerLevel, 4);
      expect(c.settings.humanColor, PieceColor.black);
      expect(c.settings.timeIncrement, 3);
      expect(c.moves, ['e2e4']);
      expect(c.whiteMs, 290000);
      expect(d2.history.single.id, 'r1');
      expect(d2.rating, d.rating);
    });

    test('leerer Name wird ignoriert', () async {
      final d = AppData(MemoryStore());
      await d.load();
      await d.updateProfile(name: '   ');
      expect(d.profile.name, 'Spieler');
    });

    test('beschädigte Daten führen nicht zum Absturz', () async {
      final store = MemoryStore({
        AppData.keyProfile: '{kaputt',
        AppData.keyHistory: jsonEncode([
          {'id': 'x'},
        ]),
        AppData.keyCurrent: 'null',
      });
      final d = AppData(store);
      await d.load();
      expect(d.isLoaded, isTrue);
      expect(d.history, isEmpty);
      expect(d.currentGame, isNull);
      expect(d.rating, kStartRating);
    });

    test('clearCurrent löscht nur die passende Partie', () async {
      final d = AppData(MemoryStore());
      await d.saveCurrent(
        SavedGame(
          id: 'a',
          settings: const GameSettings(mode: GameMode.local),
          startFen: ChessPosition.initialFen,
          moves: const ['e2e4'],
          startedAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      );
      await d.clearCurrent(id: 'b');
      expect(d.currentGame, isNotNull);
      await d.clearCurrent(id: 'a');
      expect(d.currentGame, isNull);
    });
  });

  group('Spielstärke, Level, Serie, Statistik', () {
    test('Sieg erhöht, Niederlage senkt die Spielstärke', () async {
      final d = AppData(MemoryStore());
      final win = await _record(d, 'a', '1-0');
      expect(win.ratingBefore, kStartRating);
      expect(win.ratingAfter, greaterThan(kStartRating));
      final loss = await _record(d, 'b', '1-0', human: PieceColor.black);
      expect(loss.ratingAfter, lessThan(win.ratingAfter));
      expect(d.rating, d.ratings.entryFor('b')!.after);
      expect(d.ratings.entryFor('b')!.change, lessThan(0));
    });

    test(
      'Partie mit gleicher ID wird ersetzt, nicht doppelt gezählt',
      () async {
        final d = AppData(MemoryStore());
        await _record(d, 'a', '0-1');
        final again = await _record(d, 'a', '1-0');
        expect(d.history, hasLength(1));
        expect(again.ratingBefore, kStartRating);
        expect(d.xp, xpFor(1));
      },
    );

    test('lokale Partien ändern die Spielstärke nicht', () async {
      final d = AppData(MemoryStore());
      final r = await _record(d, 'a', '1-0', level: null);
      expect(r.ratingBefore, isNull);
      expect(d.rating, kStartRating);
      final s = d.statsFor(GameMode.local);
      expect([s.games, s.wins, s.draws, s.losses], [1, 1, 0, 0]);
      expect(d.statsFor(GameMode.computer).games, 0);
    });

    test('Statistik gegen den Computer aus Sicht des Spielers', () async {
      final d = AppData(MemoryStore());
      await _record(d, 'a', '1-0');
      await _record(d, 'b', '1-0', human: PieceColor.black);
      await _record(d, 'c', '1/2-1/2');
      final s = d.statsFor(GameMode.computer);
      expect([s.games, s.wins, s.draws, s.losses], [3, 1, 1, 1]);
      expect(s.scorePercent, 50);
    });

    test('Level aus XP', () {
      expect(levelForXp(0), 1);
      expect(levelForXp(99), 1);
      expect(levelForXp(100), 2);
      expect(levelForXp(249), 2);
      expect(levelForXp(250), 3);
      expect(levelProgress(130), (30, 150));
    });

    test('Serie zählt Tage in Folge', () async {
      final d = AppData(MemoryStore());
      final today = DateTime(2026, 12, 11, 15);
      expect(d.streakDays(now: today), 0);
      await _record(d, 'a', '1-0', ended: DateTime(2026, 12, 9, 20));
      await _record(d, 'b', '1-0', ended: DateTime(2026, 12, 10, 9));
      // heute noch nicht gespielt: Serie hält trotzdem
      expect(d.streakDays(now: today), 2);
      await _record(d, 'c', '1-0', ended: DateTime(2026, 12, 11, 8));
      expect(d.streakDays(now: today), 3);
      // zwei Tage Pause: Serie vorbei
      expect(d.streakDays(now: DateTime(2026, 12, 13, 12)), 0);
    });

    test('neue IDs sind eindeutig und im UUID-Format', () {
      final ids = {for (var i = 0; i < 200; i++) newId()};
      expect(ids, hasLength(200));
      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(ids.first),
        isTrue,
      );
    });
  });
}
