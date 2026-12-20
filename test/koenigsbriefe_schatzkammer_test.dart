import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/board/game_page.dart';
import 'package:chessverse/features/rivals/rival_service.dart';
import 'package:chessverse/features/rivals/rival_letters.dart';
import 'package:chessverse/features/rivals/rivals_widgets.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';
import 'package:chessverse/features/treasury/treasury.dart';
import 'package:chessverse/features/treasury/treasury_widgets.dart';

/// 0.87 (vorläufig): Königsbriefe (Revanche) und Schatzkammer der Glanzzüge.
void main() {
  late MemoryStore store;

  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    store = MemoryStore();
    RivalService.instance = RivalService(store);
  });

  var n = 0;
  Future<GameRecord> play({
    int? level = 3,
    required String result,
    String reason = 'checkmate',
    DateTime? at,
    List<String> moves = const ['e2e4', 'e7e5', 'g1f3', 'b8c6'],
    PieceColor human = PieceColor.white,
    String? coach,
  }) =>
      AppData.instance.recordFinished(
        id: 'g${n++}',
        settings: GameSettings(
          mode: level == null ? GameMode.local : GameMode.computer,
          computerLevel: level,
          humanColor: human,
          coach: coach,
        ),
        startFen: ChessPosition.initialFen,
        moves: moves,
        pgn: '',
        result: result,
        reason: reason,
        startedAt: at ?? DateTime.now(),
        endedAt: at ?? DateTime.now(),
      );

  RivalState state() => RivalService.instance.stateFor(AppData.instance.history);

  group('Königsbriefe', () {
    test('Niederlage bringt Brief, späterer Sieg = gelungene Revanche', () async {
      await play(result: '0-1');
      expect(state().letters, hasLength(1));
      expect(state().letters.single.level, 3);
      expect(state().unread, 1);
      await play(result: '1-0');
      expect(state().letters, isEmpty);
      expect(state().revenges, hasLength(1));
    });

    test('Serie, Remis, Trainer, zu zweit und alte Partien', () async {
      await play(result: '0-1');
      await play(result: '1/2-1/2');
      await play(result: '0-1');
      await play(result: '0-1', coach: 'leo');
      await play(level: null, result: '0-1');
      await play(level: 5, result: '0-1', at: DateTime.now().subtract(const Duration(days: 30)));
      final s = state();
      expect(s.letters, hasLength(1));
      expect(s.letters.single.lossesInRow, 2);
      final text = letterParagraphs(s.letters.single, 'M').join(' ');
      expect(text, contains('Zweimal'));
      expect(text, contains('M'));
    });

    test('Öffnen und Ablegen wird gespeichert', () async {
      final r = await play(result: '0-1');
      await RivalService.instance.open(r.id);
      expect(state().unread, 0);
      await RivalService.instance.dismiss(r.id);
      expect(state().letters, isEmpty);
      final again = RivalService(store);
      await again.load();
      expect(again.stateFor(AppData.instance.history).letters, isEmpty);
    });

    testWidgets('Karte -> Siegel brechen -> Revanche startet Partie', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.runAsync(() => play(result: '0-1', reason: 'resignation'));
      await t.pumpWidget(MaterialApp(
        theme: AppTheme.current,
        home: const Scaffold(body: RoyalLetterCard()),
      ));
      expect(find.text('EIN KÖNIGSBRIEF IST EINGETROFFEN'), findsOneWidget);
      await t.tap(find.byKey(const Key('royal_letter_card')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('letter_sealed')), findsOneWidget);
      await t.tap(find.byKey(const Key('letter_break_seal')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('letter_open')), findsOneWidget);
      expect(find.textContaining('aufgegeben'), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('letter_accept')));
      await t.tap(find.byKey(const Key('letter_accept')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(GamePage), findsOneWidget);
      final g = t.widget<GamePage>(find.byType(GamePage));
      expect(g.computerLevel!.number, 3);
    });

    testWidgets('Ohne Brief zeigt die Karte nichts', (t) async {
      await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const Scaffold(body: RoyalLetterCard())));
      expect(find.byKey(const Key('royal_letter_card')), findsNothing);
    });
  });

  group('Schatzkammer', () {
    // Schäfermatt: 1.e4 e5 2.Lc4 Sc6 3.Dh5 Sf6 4.Dxf7#
    const mate = ['e2e4', 'e7e5', 'f1c4', 'b8c6', 'd1h5', 'g8f6', 'h5f7'];

    test('Eigener Mattzug wird ein Rubin (auch ohne Analyse)', () async {
      await play(result: '1-0', moves: mate);
      await play(result: '0-1', moves: mate, human: PieceColor.black); // Matt gegen mich
      await play(level: null, result: '1-0', moves: mate); // zu zweit zählt nicht
      final gems = collectGems(AppData.instance.history);
      expect(gems, hasLength(1));
      expect(gems.single.kind, GemKind.mate);
      expect(gems.single.moveNumber, 4);
      expect(gems.single.notation, startsWith('4. D'));
      expect(countGems(gems)[GemKind.mate], 1);
    });

    test('Hervorragender Zug aus der Analyse wird eine Goldmünze', () async {
      final r = await play(result: '1-0', moves: const ['e2e4', 'f7f5', 'e4f5']);
      final aStore = MemoryStore();
      await aStore.write(AnalysisService.keyAnalyses, jsonEncode([
        {
          'id': r.id,
          'evals': [
            [30, 'e2e4', 10],
            [30, 'e7e5', 10],
            [250, 'e4f5', 10],
            [250, null, 10],
          ],
        },
      ]));
      final service = AnalysisService(aStore, autoAnalyze: false);
      await service.load();
      final gems = collectGems(AppData.instance.history, analysis: service);
      expect(gems.map((g) => g.kind), [GemKind.great]);
      expect(gems.single.notation, '2. exf5!');
    });

    testWidgets('Übersicht, Karte, Teilen (ohne Browser: Text kopiert)', (t) async {
      await t.binding.setSurfaceSize(const Size(420, 1000));
      addTearDown(() => t.binding.setSurfaceSize(null));
      String? copied;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
        if (c.method == 'Clipboard.setData') copied = (c.arguments as Map)['text'] as String;
        return null;
      });
      await t.runAsync(() => play(result: '1-0', moves: mate));
      await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const TreasuryPage()));
      await t.pumpAndSettle();
      expect(find.text('Alle (1)'), findsOneWidget);
      await t.tap(find.byType(GemCard).first);
      await t.pumpAndSettle();
      expect(find.byType(GemDetailPage), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('gem_share')));
      await t.runAsync(() async {
        await t.tap(find.byKey(const Key('gem_share')));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await t.pumpAndSettle();
      expect(copied, contains('Glanzzug'));
    });

    testWidgets('Leere Schatzkammer erklärt, wie man sie füllt', (t) async {
      await t.pumpWidget(MaterialApp(theme: AppTheme.current, home: const TreasuryPage()));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('treasury_empty')), findsOneWidget);
    });
  });
}
