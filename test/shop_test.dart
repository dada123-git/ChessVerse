import 'package:chessverse/features/settings/board_themes.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/shop/shop_page.dart';
import 'package:chessverse/features/shop/shop_service.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Testkauf schaltet frei, Abo läuft ab, Daten bleiben', () async {
    var now = DateTime(2026, 12, 16);
    final store = MemoryStore();
    final shop = ShopService(store, clock: () => now);
    expect(shop.testMode, isTrue);
    expect(shop.owns('pack_gala'), isFalse);
    final r = await shop.buy(productById('premium_month')!);
    expect(r.status, PurchaseStatus.done);
    expect(shop.premium && shop.owns('pack_jewel') && shop.supporter, isTrue);
    final again = ShopService(store, clock: () => now);
    await again.load();
    expect(again.premium, isTrue);
    now = DateTime(2027, 1, 17);
    expect(shop.premium, isFalse);
    expect(shop.owns('pack_gala'), isFalse);
    await shop.buy(productById('pack_gala')!);
    expect(shop.owns('pack_gala'), isTrue);
    expect(shop.isOwned(productById('pack_gala')!), isTrue);
    expect((await shop.buy(productById('pack_gala')!)).status, PurchaseStatus.failed);
  });

  test('Gesperrtes Brett fällt auf Royal zurück', () async {
    ShopService.instance = ShopService(MemoryStore());
    final s = SettingsService(MemoryStore());
    await s.update((x) => x.copyWith(boardTheme: 'gala'));
    expect(s.board.id, BoardTheme.royal.id);
    await ShopService.instance.buy(productById('pack_gala')!);
    expect(s.board.id, 'gala');
  });

  testWidgets('Shop-Seite: kaufen mit Bestätigung', (tester) async {
    ShopService.instance = ShopService(MemoryStore());
    await tester.pumpWidget(const MaterialApp(home: ShopPage()));
    expect(find.byKey(const Key('shop_test_mode')), findsOneWidget);
    final buy = find.byKey(const Key('buy_pack_jewel'));
    await tester.scrollUntilVisible(buy, 200);
    await tester.ensureVisible(buy);
    await tester.pumpAndSettle();
    await tester.tap(buy);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shop_confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('owned_pack_jewel')), findsOneWidget);
  });
}
