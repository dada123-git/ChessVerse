import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/analysis/pgn_import.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/library/library_content.dart';
import 'package:chessverse/features/library/library_page.dart';
import 'package:chessverse/features/library/library_service.dart';
import 'package:chessverse/features/library/openings_page.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AppData.instance = AppData(MemoryStore());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    LibraryService.instance = LibraryService(MemoryStore());
  });

  group('Bibliothek-Inhalte', () {
    test('Alle Eröffnungen sind gültige Zugfolgen', () {
      final ids = <String>{};
      for (final o in openings) {
        expect(ids.add(o.id), isTrue, reason: o.id);
        expect(RegExp(r'^[A-E]\d\d$').hasMatch(o.eco), isTrue, reason: o.id);
        final g = importGame(o.moves).game;
        expect(g.moves, isNotEmpty, reason: o.id);
        expect(o.name, isNotEmpty);
        expect(o.idea.length, greaterThan(20));
      }
      expect(openings.length, greaterThanOrEqualTo(25));
    });

    test('Klassische Partien sind gültig', () {
      for (final c in classicGames) {
        final imported = importGame(c.pgn);
        final g = imported.game;
        expect(imported.white, c.white);
        // Matt am Brett oder (wie bei Marshall) Aufgabe nach dem letzten Zug.
        if (g.outcome != null) {
          expect(g.outcome?.reason, GameEndReason.checkmate, reason: c.id);
          expect(g.outcome?.winner,
              c.result == '1-0' ? PieceColor.white : PieceColor.black,
              reason: c.id);
        } else {
          expect(c.pgn.split(' ').length, greaterThan(20), reason: c.id);
        }
      }
    });

    test('Begriffe sind eindeutig und vollständig', () {
      final ids = <String>{};
      for (final t in glossary) {
        expect(ids.add(t.id), isTrue, reason: t.id);
        expect(t.text.length, greaterThan(20), reason: t.id);
      }
      expect(glossary.length, greaterThanOrEqualTo(40));
      for (final c in TermCategory.values) {
        expect(glossary.where((t) => t.category == c), isNotEmpty, reason: c.name);
      }
    });
  });

  group('Bibliothek-Speicher', () {
    test('Favoriten, Notizen und Repertoire werden gespeichert', () async {
      final store = MemoryStore();
      final lib = LibraryService(store);
      await lib.toggleFavorite('opening:italian');
      await lib.setNote('opening:italian', '  Läufer nach c4!  ');
      final line = await lib.addLine('Mein Italiener', PieceColor.white, '1. e4 e5 2. Sf3');
      await lib.addLine('Caro', PieceColor.black, '1. e4 c6');

      final again = LibraryService(store);
      await again.load();
      expect(again.isFavorite('opening:italian'), isTrue);
      expect(again.note('opening:italian'), 'Läufer nach c4!');
      expect(again.linesFor(PieceColor.white).single.name, 'Mein Italiener');
      expect(again.linesFor(PieceColor.black).single.moves, '1. e4 c6');

      await again.toggleFavorite('opening:italian');
      await again.setNote('opening:italian', '   ');
      await again.toggleFavorite(line.favoriteId);
      await again.removeLine(line.id);
      expect(again.favorites, isEmpty);
      expect(again.notes, isEmpty);
      expect(again.repertoire.length, 1);
    });

    test('Deutsche Notation in Zugfolgen', () {
      expect(lineMovesLabel('1. e4 e5 2. Nf3 Nc6 3. Bb5'), '1. e4 e5 2. Sf3 Sc6 3. Lb5');
      AppStrings.current = const StringsEn();
      expect(lineMovesLabel('1. e4 e5 2. Nf3'), '1. e4 e5 2. Nf3');
    });
  });

  group('Bibliothek-Oberfläche', () {
    Widget app(Widget child) => MaterialApp(theme: AppTheme.current, home: child);

    testWidgets('Lexikon: Suche, Detail, Favorit, Repertoire', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 2400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const LibraryPage()));
      await t.tap(find.text('Eröffnungslexikon'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('opening_search')), 'sizil');
      await t.pump();
      expect(find.byKey(const Key('opening_sicilian')), findsOneWidget);
      expect(find.byKey(const Key('opening_italian')), findsNothing);
      await t.tap(find.byKey(const Key('opening_najdorf')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('viewer_board')), findsOneWidget);
      expect(find.text('10 / 10'), findsOneWidget);
      await t.tap(find.byKey(const Key('viewer_prev')));
      await t.pump();
      expect(find.text('9 / 10'), findsOneWidget);
      await t.tap(find.byKey(const Key('favorite_button')));
      await t.pump();
      expect(LibraryService.instance.isFavorite('opening:najdorf'), isTrue);
      await t.enterText(find.byKey(const Key('note_field')), 'Gegen 1.e4');
      await t.pump();
      expect(LibraryService.instance.note('opening:najdorf'), 'Gegen 1.e4');
      await t.tap(find.byKey(const Key('add_repertoire')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('rep_black')));
      await t.pumpAndSettle();
      expect(LibraryService.instance.linesFor(PieceColor.black).single.name,
          'Sizilianisch: Najdorf-Variante');
    });

    testWidgets('Begriffe: Suche klappt den Text auf', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 2400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const GlossaryPage()));
      expect(find.byKey(const Key('term_text_fork')), findsNothing);
      await t.enterText(find.byKey(const Key('glossary_search')), 'Gabel');
      await t.pump();
      expect(find.byKey(const Key('term_text_fork')), findsOneWidget);
      await t.tap(find.byKey(const Key('cat_endgame')));
      await t.pump();
      expect(find.byKey(const Key('term_fork')), findsNothing);
    });

    testWidgets('Repertoire: eigene Zugfolge, Fehler, Favoriten-Seite', (t) async {
      await t.binding.setSurfaceSize(const Size(700, 2400));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(app(const RepertoirePage()));
      expect(find.byKey(const Key('rep_empty')), findsOneWidget);
      await t.tap(find.byKey(const Key('rep_new')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('line_name')), 'Londoner');
      await t.enterText(find.byKey(const Key('line_moves')), '1. d4 d5 2. Lf4 Sf6 3. Dxh7');
      await t.tap(find.byKey(const Key('line_save')));
      await t.pump();
      expect(find.byKey(const Key('line_error')), findsOneWidget);
      await t.enterText(find.byKey(const Key('line_moves')), '1. d4 d5 2. Lf4 Sf6 3. e3');
      await t.tap(find.byKey(const Key('line_save')));
      await t.pumpAndSettle();
      final line = LibraryService.instance.linesFor(PieceColor.white).single;
      expect(find.byKey(Key('line_${line.id}')), findsOneWidget);
      await LibraryService.instance.toggleFavorite(line.favoriteId);
      await LibraryService.instance.toggleFavorite('classic:opera');

      await t.pumpWidget(app(const FavoritesPage()));
      await t.pump();
      expect(find.byKey(Key('saved_${line.favoriteId}')), findsOneWidget);
      expect(find.text('Die Opernpartie'), findsOneWidget);
      await t.tap(find.text('Die Opernpartie'));
      await t.pumpAndSettle();
      expect(find.byType(ClassicGamePage), findsOneWidget);
      expect(find.text('0 / 33'), findsOneWidget);
    });
  });
}
