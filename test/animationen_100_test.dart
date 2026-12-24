import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/board/game_show.dart';
import 'package:chessverse/features/board/piece_walk.dart';
import 'package:chessverse/features/settings/app_settings.dart';
import 'package:chessverse/features/settings/personalization_page.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

int sq(String s) => parseSquare(s);
List<String> names(List<int> p) => [for (final s in p) squareName(s)];

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
  });

  Future<void> walkOn() => SettingsService.instance
      .update((s) => s.copyWith(pieceMotion: PieceMotion.walk));

  Future<void> open(WidgetTester t, {Widget? home, bool reduced = false}) async {
    await t.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(disableAnimations: reduced),
          child: child!),
      home: home ?? const GamePage(),
    ));
  }

  Future<void> move(WidgetTester t, String from, String to) async {
    await t.tap(find.byKey(Key('square_$from')));
    await t.pump();
    await t.tap(find.byKey(Key('square_$to')));
    await t.pump();
  }

  /// Mitte der laufenden Figur, gemessen in Feldern ab a8.
  Offset walker(WidgetTester t) {
    final f = find.descendant(
        of: find.byWidgetPredicate((w) => w is Transform && w.child is IgnorePointer),
        matching: find.byType(PieceView));
    final a8 = t.getCenter(find.byKey(const Key('square_a8')));
    final size = t.getSize(find.byKey(const Key('square_a8'))).width;
    return (t.getCenter(f) - a8) / size;
  }

  Finder walkers() => find.descendant(
      of: find.byWidgetPredicate((w) => w is Transform && w.child is IgnorePointer),
      matching: find.byType(PieceView));

  group('Weg', () {
    test('Springer geht sein L in drei Schritten', () {
      expect(names(walkPath(sq('g1'), sq('f3'))), ['g1', 'g2', 'g3', 'f3']);
      expect(names(walkPath(sq('b1'), sq('d2'))), ['b1', 'c1', 'd1', 'd2']);
    });
    test('Springer nimmt den freieren Weg', () {
      final board = List<Piece?>.filled(64, null);
      board[sq('g2')] = const Piece(PieceType.pawn, PieceColor.white);
      expect(names(walkPath(sq('g1'), sq('f3'), board)), ['g1', 'f1', 'f2', 'f3']);
    });
    test('Läufer, Turm und Bauer gehen Feld für Feld', () {
      expect(names(walkPath(sq('c1'), sq('f4'))), ['c1', 'd2', 'e3', 'f4']);
      expect(names(walkPath(sq('a8'), sq('a5'))), ['a8', 'a7', 'a6', 'a5']);
      expect(names(walkPath(sq('e2'), sq('e4'))), ['e2', 'e3', 'e4']);
    });
    test('Alle Springerzüge: jeder Schritt geht genau ein Feld weiter', () {
      final pos = [for (var i = 0; i < 64; i++) i];
      for (final a in pos) {
        for (final b in pos) {
          final df = (fileOf(a) - fileOf(b)).abs(), dr = (rankOf(a) - rankOf(b)).abs();
          if (df * dr != 2) continue;
          final p = walkPath(a, b);
          expect(p.length, 4);
          expect(p.last, b);
          for (var i = 1; i < p.length; i++) {
            expect((fileOf(p[i]) - fileOf(p[i - 1])).abs() + (rankOf(p[i]) - rankOf(p[i - 1])).abs(), 1);
          }
        }
      }
    });
    test('Dauer ist gedeckelt, Haltung beginnt und endet auf dem Feld', () {
      for (final s in AnimationSpeed.values) {
        expect(walkDuration(7, s).inMilliseconds, lessThanOrEqualTo(900));
        expect(walkDuration(1, s), lessThan(walkDuration(3, s)));
      }
      final p = walkPath(sq('g1'), sq('f3'));
      final start = walkPose(p, 0), end = walkPose(p, 1);
      expect((start.file, start.rank, start.tilt), (6, 0, 0));
      expect((end.file, end.rank, end.tilt, end.lift), (5, 2, 0, 0));
    });
  });

  group('Laufen auf dem Brett', () {
    testWidgets('Springer läuft über g2/g3 bzw. f1/f2 und kommt an', (t) async {
      await walkOn();
      await open(t);
      await t.pumpAndSettle();
      await move(t, 'g1', 'f3');
      await t.pump(const Duration(milliseconds: 199)); // ca. ein Schritt von drei
      final w = walker(t);
      // Nach einem Schritt: auf f1 oder g2, nicht auf der Diagonale.
      final onF1 = (w - const Offset(5, 7)).distance < 0.15;
      final onG2 = (w - const Offset(6, 6)).distance < 0.15;
      expect(onF1 || onG2, isTrue, reason: '$w');
      await t.pumpAndSettle();
      expect(walkers(), findsNothing);
    });

    testWidgets('Antippen kürzt ab, der nächste Zug geht sofort', (t) async {
      await walkOn();
      await open(t);
      await t.pumpAndSettle();
      await move(t, 'e2', 'e4');
      await t.pump(const Duration(milliseconds: 50));
      expect(walkers(), findsOneWidget);
      await move(t, 'e7', 'e5');
      final b = t.widget<ChessBoard>(find.byKey(const Key('chess_board')));
      expect(b.moveCount, 2);
      await t.pumpAndSettle();
    });

    testWidgets('Geschlagene Figur steht, bis die laufende da ist', (t) async {
      await walkOn();
      final before = ChessGame();
      before.play(sq('e2'), sq('e4'));
      before.play(sq('d7'), sq('d5'));
      Widget board() => Center(
            child: SizedBox(
              width: 400,
              child: ChessBoard(
                position: before.position,
                selected: null,
                lastMove: before.lastMove?.move,
                moveCount: before.moves.length,
                onSquareTap: (_) {},
                onDragStart: (_) {},
                onDrop: (_, _) {},
              ),
            ),
          );
      await t.pumpWidget(MaterialApp(home: board()));
      expect(find.byType(PieceView), findsNWidgets(32));
      before.play(sq('e4'), sq('d5'));
      await t.pumpWidget(MaterialApp(home: board()));
      await t.pump(const Duration(milliseconds: 60));
      // 31 im Brett (Läufer unsichtbar) + laufende + geschlagene Figur
      expect(find.byType(PieceView), findsNWidgets(33));
      await t.pumpAndSettle();
      expect(find.byType(PieceView), findsNWidgets(31));
    });

    testWidgets('Standard bleibt Gleiten; „Bewegung reduzieren“ schaltet Laufen ab',
        (t) async {
      expect(const AppSettings().pieceMotion, PieceMotion.glide);
      await walkOn();
      await open(t, reduced: true);
      expect(find.byType(GameIntro), findsNothing);
      await move(t, 'e2', 'e4');
      await t.pump(const Duration(milliseconds: 50));
      expect(walkers(), findsNothing);
      await t.pumpAndSettle();
    });
  });

  group('Spielanfang und Ende', () {
    testWidgets('Tor öffnet sich von selbst', (t) async {
      await open(t, home: const GamePage(whiteName: 'Anna', blackName: 'Ben'));
      expect(find.byType(GameIntro), findsOneWidget);
      await t.pump(GameShow.intro);
      await t.pump(const Duration(milliseconds: 50));
      await t.pump();
      expect(find.byType(GameIntro), findsNothing);
    });

    testWidgets('Tor sperrt nichts: Tippen wählt sofort die Figur', (t) async {
      await open(t);
      await move(t, 'e2', 'e4');
      expect(find.byType(GameIntro), findsNothing);
      expect(t.widget<ChessBoard>(find.byKey(const Key('chess_board'))).moveCount, 1);
      await t.pumpAndSettle();
    });

    testWidgets('Matt: König kippt, danach Siegerehrung mit Namen', (t) async {
      await open(t, home: const GamePage(whiteName: 'Anna', blackName: 'Ben'));
      await t.pumpAndSettle();
      for (final (a, b) in [('f2', 'f3'), ('e7', 'e5'), ('g2', 'g4'), ('d8', 'h4')]) {
        await move(t, a, b);
        await t.pump(const Duration(milliseconds: 400));
      }
      expect(find.byKey(const Key('fallen_king')), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.byKey(const Key('victory_ceremony')), findsOneWidget);
      expect(t.widget<Text>(find.byKey(const Key('ceremony_name'))).data, 'Ben');
      expect(t.hasRunningAnimations, isFalse); // steht danach still
    });

    testWidgets('Hinweis am Ende verdeckt den kippenden König nicht', (t) async {
      GamePage.endPauseMs = 3500;
      addTearDown(() => GamePage.endPauseMs = null);
      await open(t);
      await t.pumpAndSettle();
      for (final (a, b) in [('f2', 'f3'), ('e7', 'e5'), ('g2', 'g4'), ('d8', 'h4')]) {
        await move(t, a, b);
        await t.pump(const Duration(milliseconds: 400));
      }
      final banner = t.getRect(find.byKey(const Key('end_pause_banner')));
      expect(banner.overlaps(t.getRect(find.byKey(const Key('square_e1')))), isFalse);
      await t.pump(const Duration(seconds: 4));
      await t.pumpAndSettle();
    });

    testWidgets('Einstellung aus: kein Tor, Ergebnis sofort fertig', (t) async {
      await SettingsService.instance.update((s) => s.copyWith(gameShow: false));
      await open(t);
      expect(find.byType(GameIntro), findsNothing);
    });

    testWidgets('Siegerehrung passt auf ein kleines Handy', (t) async {
      for (final kind in CeremonyKind.values) {
        await t.pumpWidget(MaterialApp(
          key: ValueKey(kind),
          home: Center(child: VictoryCeremony(kind: kind, color: PieceColor.white, name: 'Ein sehr sehr langer Name hier')),
        ));
        await t.pump(const Duration(milliseconds: 700));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    });
  });

  testWidgets('Einstellung umschalten: gespeichert, Vorschau zieht einmal', (t) async {
    await open(t, home: const PersonalizationPage());
    await t.scrollUntilVisible(find.byKey(const Key('motion_walk')), 300,
        scrollable: find.byType(Scrollable).last);
    await t.ensureVisible(find.byKey(const Key('motion_walk')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('motion_walk')));
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(SettingsService.instance.value.pieceMotion, PieceMotion.walk);
    expect(walkers(), findsOneWidget);
    await t.pumpAndSettle();
    final back = AppSettings.fromJson(SettingsService.instance.value.toJson());
    expect(back.pieceMotion, PieceMotion.walk);
  });
}
