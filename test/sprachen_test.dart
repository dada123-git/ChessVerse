import 'dart:convert';
import 'dart:io';

import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/language_pack.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/l10n/translations.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/analysis/game_analysis.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/coach/coach_analyst.dart';
import 'package:chessverse/features/library/openings_page.dart';
import 'package:chessverse/features/profile/game_labels.dart';
import 'package:chessverse/features/home/home_page.dart';
import 'package:chessverse/features/settings/app_settings.dart';
import 'package:chessverse/features/settings/settings_page.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _tables = AppLanguage.values.where((l) => l.usesTable).toList();

Future<void> _use(AppLanguage l) async {
  await LanguagePack.prepare(l);
  LanguagePack.activate(l);
  AppStrings.current = AppStrings.of(l);
}

String _plain(String s) => s.replaceAll(RegExp('[\u2066-\u2069]'), '');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    LanguagePack.activate(AppLanguage.de);
    AppStrings.current = const StringsDe();
    Translations.missing.clear();
  });

  test('Sprachdateien sind aktuell und vollständig', () {
    final keys = [
      for (final l in File('tool/l10n/texts.txt').readAsLinesSync())
        if (l.isNotEmpty && !l.startsWith('# '))
          l.split('|').first.replaceAll('⏎', '\n'),
    ];
    final placeholder = RegExp(r'\{\d\}');
    Set<String?> values(String s) =>
        placeholder.allMatches(s).map((m) => m[0]).toSet();
    for (final l in _tables) {
      final table = (jsonDecode(
              File('assets/l10n/${l.name}.json').readAsStringSync()) as Map)
          .cast<String, String>();
      expect(table.keys, keys, reason: 'dart run tool/l10n/build.dart nötig');
      for (final e in table.entries) {
        expect(e.value.trim(), isNotEmpty, reason: '${l.name}: ${e.key}');
        expect(values(e.value), values(e.key), reason: '${l.name}: ${e.key}');
      }
    }
  });

  test('Feste Texte aller Sprachen sind übersetzt', () async {
    for (final l in _tables) {
      await _use(l);
      expect(tr.navPlay, isNot('Play'), reason: l.name);
      expect(tr.language, isNot('Language'), reason: l.name);
      expect(PieceColor.white.label, isNot('White'), reason: l.name);
      expect(GameEndReason.checkmate.label, isNot('Checkmate'), reason: l.name);
    }
    expect(Translations.missing, isEmpty);
  });

  test('Eingesetzte Werte: Zahlen, Namen und verschachtelte Texte', () async {
    await _use(AppLanguage.es);
    expect(movesLabel(1), '1 jugada');
    expect(movesLabel(24), '12 jugadas');
    // „wins“ hat zwei Bedeutungen: Siege und gewinnt.
    expect(tx('3 Siege', '3 wins'), '3 victorias');
    expect(tx('Anna gewinnt', 'Anna wins'), 'Gana Anna');
    expect(yourP(PieceType.knight), 'tu caballo');
    expect(yourP(PieceType.queen, acc: true), 'tu dama');
    // Ein unbekannter Text erscheint auf Englisch und wird gemeldet.
    expect(tx('Quatsch xyz', 'Nonsense xyz'), 'Nonsense xyz');
    expect(Translations.missing, contains('Nonsense xyz'));
  });

  test('Notation, Komma und Datum je Sprache', () async {
    await _use(AppLanguage.es);
    expect(san('Sf3'), 'Cf3');
    expect(san('Dxd8#'), 'Dxd8#');
    expect(san('exd8=D+'), 'exd8=D+');
    expect(san('0-0-0'), 'O-O-O');
    expect(formatEval(120), '+1,2');
    expect(lineMovesLabel('1. e4 e5 2. Nf3 Nc6 3. Bb5'),
        '1. e4 e5 2. Cf3 Cc6 3. Ab5');
    await _use(AppLanguage.fr);
    expect([san('Lb5'), san('Sc6'), san('Txe1'), san('Kf1')],
        ['Fb5', 'Cc6', 'Txe1', 'Rf1']);
    await _use(AppLanguage.id);
    expect([san('Dd1'), san('Th1'), san('Lc4'), san('Sf3'), san('Ke2')],
        ['Md1', 'Bh1', 'Gc4', 'Kf3', 'Re2']);
    await _use(AppLanguage.zh);
    expect(san('Sf3'), 'Nf3');
    expect(formatEval(120), '+1.2');
    expect(dateText(DateTime(2026, 12, 4)), '2026-12-04');
    await _use(AppLanguage.hi);
    expect(dateText(DateTime(2026, 12, 4)), '04/12/2026');
    await _use(AppLanguage.ru);
    expect([san('Sf3'), san('Dxd8#'), san('0-0')], ['Nf3', 'Qxd8#', 'O-O']);
    expect(formatEval(120), '+1,2');
    expect(dateText(DateTime(2026, 12, 4)), '04.12.2026');
    AppStrings.current = const StringsDe();
    expect(dateText(DateTime(2026, 12, 4)), '04.12.2026');
  });

  test('Arabisch und Urdu halten Züge und Ergebnisse von links nach rechts',
      () async {
    await _use(AppLanguage.ar);
    expect(formatEval(120), '\u2066+1.2\u2069');
    expect(ltr('1–0'), '\u20661–0\u2069');
    final t = tx('Anna gewinnt', 'Anna wins');
    expect(t, contains('\u2068Anna\u2069'));
    expect(_plain(t), 'فوز Anna');
    await _use(AppLanguage.es);
    expect(formatEval(120), '+1,2');
  });

  test('Erster Start: Sprache des Geräts, gespeicherte Wahl bleibt', () async {
    expect(AppLanguage.forDevice(['ru']), AppLanguage.ru);
    expect(AppLanguage.forDevice(['in']), AppLanguage.id);
    expect(AppLanguage.forDevice(['tr', 'de', 'en']), AppLanguage.de);
    expect(AppLanguage.forDevice(['tr']), AppLanguage.en);
    expect(AppLanguage.forDevice([]), AppLanguage.en);
    final store = MemoryStore();
    final first = SettingsService(store);
    await first.load();
    await first.useDeviceLanguage(['es']);
    expect(first.value.language, AppLanguage.es);
    final second = SettingsService(store);
    await second.load();
    await second.useDeviceLanguage(['fr']);
    expect(second.value.language, AppLanguage.es);
  });

  group('Oberfläche', () {
    setUp(() {
      SettingsService.instance = SettingsService(MemoryStore());
      SoundService.instance = SoundService(SilentSoundBackend());
      AppData.instance = AppData(MemoryStore());
      AnalysisService.instance =
          AnalysisService(MemoryStore(), autoAnalyze: false);
    });

    testWidgets('Sprache umschalten: Texte und Leserichtung', (tester) async {
      await tester.pumpWidget(const ChessVerseApp(home: SettingsPage()));
      await tester.pump(const Duration(seconds: 1));
      Future<void> pick(AppLanguage l) async {
        final chip = find.byKey(Key('lang_${l.name}'));
        await tester.scrollUntilVisible(chip, 300,
            scrollable: find.byType(Scrollable).first);
        await tester.runAsync(() async {
          await SettingsService.instance
              .update((s) => s.copyWith(language: l));
        });
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text(tr.language), findsWidgets, reason: l.name);
        expect(
            Directionality.of(tester.element(chip)),
            l.rtl ? TextDirection.rtl : TextDirection.ltr,
            reason: l.name);
        expect(tester.takeException(), isNull, reason: l.name);
      }

      for (final l in [...AppLanguage.values, AppLanguage.de]) {
        await pick(l);
      }
    });

    testWidgets('Sprachknopf auf der Startseite', (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ChessVerseApp(home: HomePage(onPlayNow: () {})));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('DE'), findsOneWidget);
      await tester.tap(find.byKey(const Key('home_language')));
      await tester.pumpAndSettle();
      final english = find.byKey(const Key('pick_lang_en'));
      await tester.tap(english);
      await tester.pumpAndSettle();
      expect(english, findsNothing);
      expect(SettingsService.instance.value.language, AppLanguage.en);
      expect(find.text('EN'), findsOneWidget);
      expect(find.text('Play now'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('Sprache bleibt nach Neustart erhalten', () async {
      final store = MemoryStore();
      final a = SettingsService(store);
      await a.update((s) => s.copyWith(language: AppLanguage.ur));
      expect(tr.settings, isNot('Settings'));
      AppStrings.current = const StringsDe();
      final b = SettingsService(store);
      await b.load();
      expect(b.value.language, AppLanguage.ur);
      expect(AppStrings.current.localeTag, 'ur-PK');
      expect(Translations.missing, isEmpty);
    });
  });
}
