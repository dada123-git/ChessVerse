import 'package:chessverse/features/board/chess_board.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/settings/board_themes.dart';
import 'package:chessverse/features/settings/personalization_page.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/shop/shop_page.dart';
import 'package:chessverse/features/shop/shop_service.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => ShopService.instance = ShopService(MemoryStore()));

  test('Alle Figuren- und Brettbilder sind in der App', () async {
    for (final s in PieceSet.all) {
      for (final c in PieceColor.values) {
        for (final t in PieceType.values) {
          await rootBundle.load(PieceView.assetFor(Piece(t, c), s));
        }
      }
    }
    for (final b in BoardTheme.all.where((b) => b.image != null)) {
      await rootBundle.load(b.image!);
      await rootBundle.load(b.thumbnail!);
    }
    await rootBundle.load('assets/pieces/LICENSE_CHESSREGENT.txt');
  });

  test('Bisher Kostenloses bleibt gratis, Neues hat ein Paket', () {
    expect(PieceSet.all.where((p) => p.product == null).map((p) => p.id),
        ['celtic', 'fantasy', 'chessnut']);
    expect(BoardTheme.all.where((b) => b.product == null).length, 6);
    final packs = {
      for (final p in kShopProducts.where((p) => p.kind == ProductKind.pack))
        ...p.grants
    };
    final used = {
      ...PieceSet.all.map((p) => p.product).nonNulls,
      ...BoardTheme.all.map((b) => b.product).nonNulls,
    };
    expect(packs, containsAll(used));
    expect(kPremiumGrants, containsAll(used));
  });

  test('Gesperrter Figurensatz fällt auf Celtic zurück', () async {
    final s = SettingsService(MemoryStore());
    await s.update((x) => x.copyWith(pieceSet: 'neon'));
    expect(s.pieceSet.id, 'celtic');
    await ShopService.instance.buy(productById('pack_play')!);
    expect(s.pieceSet.id, 'neon');
  });

  test('Hoher Kontrast nutzt klare Farben statt Bild', () {
    final b = BoardTheme.byId('lava');
    expect(b.image, isNotNull);
    expect(b.contrasted().image, isNull);
  });

  testWidgets('Auswahl: gesperrt öffnet Shop, mit Premium wählbar',
      (tester) async {
    SettingsService.instance = SettingsService(MemoryStore());
    await tester.binding.setSurfaceSize(const Size(390, 3400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: PersonalizationPage()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pieces_locked_katzenhof')), findsOneWidget);
    await tester.tap(find.byKey(const Key('pieces_katzenhof')));
    await tester.pumpAndSettle();
    expect(find.byType(ShopPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await ShopService.instance.buy(productById('premium_month')!);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pieces_locked_katzenhof')), findsNothing);
    await tester.tap(find.byKey(const Key('pieces_katzenhof')));
    await tester.tap(find.byKey(const Key('board_lava')));
    await tester.pumpAndSettle();
    expect(SettingsService.instance.pieceSet.id, 'katzenhof');
    expect(SettingsService.instance.board.id, 'lava');
    expect(
        find.descendant(
            of: find.byKey(const Key('preview_board')),
            matching: find.byType(BoardSurface)),
        findsOneWidget);
  });
}
