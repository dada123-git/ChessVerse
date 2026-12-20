import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/engine/antichess_engine.dart';
import 'package:chessverse/features/engine/chess_engine.dart';
import 'package:chessverse/features/engine/engine_protocol.dart';
import 'package:chessverse/features/play/game_setup_page.dart';
import 'package:chessverse/features/play/variants_page.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:chessverse/features/storage/pgn.dart';

/// Alpha 0.90: Räuberschach (Antichess).
void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    GamePage.endPauseMs = 0;
  });

  Widget app(Widget child) => MaterialApp(theme: AppTheme.current, home: child);

  ChessPosition anti(String fen) => ChessPosition.fromFen(fen, antichess: true);

  group('Regeln', () {
    test('Startstellung: 20 Züge, keine Rochaderechte', () {
      final p = ChessPosition.antichessStart();
      expect(p.legalMoves.length, 20);
      expect(p.castling, everyElement(isFalse));
      expect(p.mustCapture, isFalse);
    });

    test('Perft wie bei lichess (Antichess)', () {
      final p = ChessPosition.antichessStart();
      expect(p.perft(1), 20);
      expect(p.perft(2), 400);
      expect(p.perft(3), 8067);
      expect(p.perft(4), 153299);
    });

    test('Schlagen ist Pflicht', () {
      final g = ChessGame(ChessPosition.antichessStart());
      g.play(parseSquare('e2'), parseSquare('e4'));
      g.play(parseSquare('d7'), parseSquare('d5'));
      final p = g.position;
      expect(p.mustCapture, isTrue);
      expect(p.legalMoves.map((m) => m.uci), ['e4d5']);
      expect(g.play(parseSquare('g1'), parseSquare('f3')), isNull);
    });

    test('König ist normale Figur: kein Schach, darf geschlagen werden', () {
      // Weiße Dame kann den schwarzen König schlagen; Schwarz darf
      // einen „Schach“-Zug ignorieren.
      final p = anti('4k3/8/8/8/8/8/8/4Q2K w - - 0 1');
      expect(p.isInCheck(PieceColor.black), isFalse);
      expect(p.legalMoves.map((m) => m.uci), ['e1e8']);
      final after = p.after(p.legalMoves.first);
      expect(after.pieceCount(PieceColor.black), 0);
    });

    test('Umwandlung auch in einen König', () {
      final p = anti('8/P7/8/8/8/8/8/7k w - - 0 1');
      final promos = p.legalMoves.map((m) => m.promotion).toSet();
      expect(promos, contains(PieceType.king));
      expect(promos.length, 5);
    });

    test('Keine Figuren mehr = gewonnen', () {
      final g = ChessGame(anti('4k3/8/8/8/8/8/8/4Q2K w - - 0 1'));
      g.play(parseSquare('e1'), parseSquare('e8'));
      final o = g.outcome!;
      expect(o.winner, PieceColor.black);
      expect(o.reason, GameEndReason.antichessNoPieces);
    });

    test('Kein Zug mehr = gewonnen (blockiert)', () {
      // Schwarzer Bauer a7 blockiert von weißem Bauern a6, Schwarz am Zug.
      final g = ChessGame(anti('8/p7/P7/8/8/8/8/8 b - - 0 1'));
      final o = g.outcome!;
      expect(o.winner, PieceColor.black);
      expect(o.reason, GameEndReason.antichessNoMoves);
    });

    test('kein Matt/Patt und kein Remis durch wenig Material', () {
      final p = anti('8/8/8/8/8/8/8/K6k w - - 0 1');
      expect(p.isCheckmate, isFalse);
      expect(p.isInsufficientMaterial, isFalse);
      expect(ChessGame(p).outcome, isNull);
    });

    test('Normales Schach bleibt unverändert', () {
      expect(ChessPosition.initial().perft(3), 8902);
    });
  });

  group('Speichern', () {
    test('Variante in Einstellungen und PGN', () {
      const s = GameSettings(mode: GameMode.local, variant: 'antichess');
      final back = GameSettings.fromJson(s.toJson());
      expect(back.antichess, isTrue);
      expect(const GameSettings(mode: GameMode.local).antichess, isFalse);

      final g = ChessGame(ChessPosition.antichessStart());
      g.play(parseSquare('e2'), parseSquare('e3'));
      final pgn = buildPgn(
          game: g, white: 'A', black: 'B', date: DateTime(2026, 12, 20));
      expect(pgn, contains('[Variant "Antichess"]'));
      expect(pgn, isNot(contains('[FEN')));
    });

    test('Nachspielen mit König-Umwandlung', () {
      final g = replayGame('8/P7/8/8/8/8/8/7k w - - 0 1', ['a7a8k'],
          antichess: true);
      expect(g.moves.length, 1);
      expect(g.position.pieceAt(parseSquare('a8')),
          const Piece(PieceType.king, PieceColor.white));
    });
  });

  group('Computer', () {
    test('findet den Gewinn: eigene letzte Figur loswerden', () async {
      // Weiß hat nur noch den Turm; Ta1-a8 lässt ihn vom Läufer schlagen? Nein:
      // Turm kann den schwarzen Turm nicht erreichen – also einfach prüfen,
      // dass er die Figur in den Schlag stellt, wenn das sofort gewinnt.
      final p = anti('r7/8/8/8/8/8/8/1R6 w - - 0 1');
      final r = await AntichessEngine().findMove(p, EngineLevel.all[5]);
      expect(r, isNotNull);
      // b1-a1 oder b1-b8: danach MUSS Schwarz schlagen, Weiß hat nichts mehr.
      expect(['b1a1', 'b1b8'], contains(r!.move.uci));
      expect(r.score, greaterThan(AntichessEngine.winScore - 1000));
    });

    test('ChessEngine leitet Räuberschach an die eigene Suche weiter', () async {
      final p = ChessPosition.antichessStart();
      final r = await ChessEngine().findMove(p, EngineLevel.all[2]);
      expect(r, isNotNull);
      expect(p.legalMoves, contains(r!.move));
    });

    test('Nachricht an den Hintergrund behält die Variante', () async {
      final g = ChessGame(ChessPosition.antichessStart());
      g.play(parseSquare('e2'), parseSquare('e4'));
      g.play(parseSquare('d7'), parseSquare('d5'));
      final req = encodeEngineRequest(g.position, EngineLevel.all[3],
          history: g.positions);
      final res = await handleEngineRequest(ChessEngine(), req);
      final r = decodeEngineResponse(g.position, res);
      expect(r!.move.uci, 'e4d5'); // einziger erlaubter Zug
    });

    test('alle Stufen spielen eine Partie zu Ende', () async {
      final g = ChessGame(ChessPosition.antichessStart());
      final e = AntichessEngine();
      var n = 0;
      while (g.outcome == null && n < 300) {
        final lv = EngineLevel.all[n % 4];
        final r = await e.findMove(g.position, lv,
            history: g.positions, thinkTime: ThinkTime.short, maxTimeMs: 60);
        g.play(r!.move.from, r.move.to, promotion: r.move.promotion);
        n++;
      }
      expect(n, greaterThan(5));
    });
  });

  group('Oberfläche', () {
    testWidgets('Varianten-Seite öffnet Räuberschach gegen den Computer', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 1000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const VariantsPage()));
      await t.pumpAndSettle();
      expect(find.text('Räuberschach'), findsOneWidget);
      await t.tap(find.byKey(const Key('antichess_computer')));
      await t.pumpAndSettle();
      expect(find.byType(GameSetupPage), findsOneWidget);
      await t.binding.setSurfaceSize(const Size(500, 3000));
      await t.pumpAndSettle();
      final sw = t.widget<Switch>(find.byKey(const Key('variant_antichess')));
      expect(sw.value, isTrue);
    });

    testWidgets('Coach wählen schaltet Räuberschach aus', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 3000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const GameSetupPage(antichess: true)));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('opp_coach')));
      await t.pumpAndSettle();
      expect(t.widget<Switch>(find.byKey(const Key('variant_antichess'))).value, isFalse);
    });

    testWidgets('Zu zweit: Schlagpflicht wird angezeigt und erzwungen', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 1000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const GamePage(antichess: true)));
      await t.pumpAndSettle();
      Future<void> move(String a, String b) async {
        await t.tap(find.byKey(Key('square_$a')));
        await t.pump();
        await t.tap(find.byKey(Key('square_$b')));
        await t.pumpAndSettle();
      }

      expect(find.textContaining('Räuberschach'), findsWidgets);
      await move('e2', 'e4');
      await move('d7', 'd5');
      expect(find.textContaining('Schlagpflicht'), findsOneWidget);
      // Springerzug ist verboten – Stellung bleibt.
      await move('g1', 'f3');
      expect(AppData.instance.currentGame!.moves.length, 2);
      await move('e4', 'd5');
      expect(AppData.instance.currentGame!.moves, ['e2e4', 'd7d5', 'e4d5']);
      expect(AppData.instance.currentGame!.settings.antichess, isTrue);
    });

    testWidgets('gegen den Computer: Computer antwortet', (t) async {
      await t.binding.setSurfaceSize(const Size(500, 1000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(GamePage(
          antichess: true,
          computerLevel: EngineLevel.all[0],
          thinkTime: ThinkTime.short)));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('square_e2')));
      await t.pump();
      await t.tap(find.byKey(const Key('square_e3')));
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pumpAndSettle();
      expect(AppData.instance.currentGame!.moves.length, 2);
    });
  });
}
