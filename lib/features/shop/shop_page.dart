/// Shop-Seite im Royal-Design.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_alert.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../settings/board_themes.dart';
import 'shop_service.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = ShopService.instance;
    return RoyalScaffold(
      appBar: AppBar(title: const Text('Shop'), centerTitle: true),
      child: ListenableBuilder(
        listenable: shop,
        builder: (context, _) {
          List<Widget> section(ProductKind k) => [
                for (final p in kShopProducts.where((p) => p.kind == k))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ProductCard(product: p),
                  ),
              ];
          final sub = shop.activeSubscription;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              PageHeader(
                overline: tx('ChessRegent Shop', 'ChessRegent shop'),
                title: tx('Fair und ohne Pay-to-win', 'Fair, no pay-to-win'),
                subtitle: tx(
                  'Alles zum Spielen und Lernen bleibt gratis. Hier gibt es nur Optik, Premium-Extras und die Möglichkeit, ChessRegent zu unterstützen.',
                  'Everything for playing and learning stays free. Here you only find looks, premium extras and a way to support ChessRegent.',
                ),
              ),
              const SizedBox(height: 16),
              if (shop.testMode)
                _Note(
                  key: const Key('shop_test_mode'),
                  icon: Icons.science_outlined,
                  text: tx(
                    'Testmodus: Käufe werden nur simuliert. Es wird nichts abgebucht.',
                    'Test mode: purchases are only simulated. Nothing is charged.',
                  ),
                ),
              if (shop.premium || shop.supporter)
                _Note(
                  key: const Key('shop_status'),
                  icon: Icons.workspace_premium,
                  text: [
                    if (shop.premium)
                      sub == null
                          ? tx('Premium aktiv.', 'Premium active.')
                          : tx('Premium aktiv bis ${_date(sub.expires!)}.',
                              'Premium active until ${_date(sub.expires!)}.'),
                    if (shop.supporter)
                      tx('Danke für deine Unterstützung!', 'Thanks for your support!'),
                  ].join(' '),
                ),
              const SizedBox(height: 8),
              SectionHeader(tx('Premium', 'Premium')),
              ...section(ProductKind.subscription),
              SectionHeader(tx('Designpakete', 'Design packs')),
              ...section(ProductKind.pack),
              SectionHeader(tx('Unterstützen', 'Support')),
              ...section(ProductKind.support),
              const SizedBox(height: 8),
              Text(
                tx(
                  'Keine Zufallsboxen, keine Energie-Grenzen, keine gekauften Ranglistenplätze. Abos kannst du jederzeit im Store kündigen.',
                  'No loot boxes, no energy limits, no bought leaderboard places. You can cancel subscriptions anytime in the store.',
                ),
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const Key('shop_restore'),
                    icon: const Icon(Icons.restore),
                    label: Text(tx('Käufe wiederherstellen', 'Restore purchases')),
                    onPressed: () async {
                      final n = await shop.restore();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(n == 0
                            ? tx('Keine weiteren Käufe gefunden.', 'No further purchases found.')
                            : tx('$n Käufe wiederhergestellt.', '$n purchases restored.')),
                      ));
                    },
                  ),
                  if (shop.testMode && shop.purchases.isNotEmpty)
                    TextButton(
                      key: const Key('shop_clear_test'),
                      onPressed: shop.clearTestPurchases,
                      child: Text(tx('Testkäufe zurücksetzen', 'Reset test purchases')),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

class _Note extends StatelessWidget {
  const _Note({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.gold),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: TextStyle(color: AppColors.text))),
            ],
          ),
        ),
      );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final ShopProduct product;

  IconData get _icon => switch (product.kind) {
        ProductKind.subscription => Icons.workspace_premium,
        ProductKind.pack => Icons.palette_outlined,
        ProductKind.support => Icons.favorite_outline,
      };

  @override
  Widget build(BuildContext context) {
    final shop = ShopService.instance;
    final owned = shop.isOwned(product);
    final boards = BoardTheme.all
        .where((t) => t.product != null && product.grants.contains(t.product))
        .toList();
    return LuxuryCard(
      key: Key('product_${product.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GoldIconBadge(_icon, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  product.title,
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                product.kind == ProductKind.subscription
                    ? '${product.price}${product.months == 12 ? tx(' / Jahr', ' / year') : tx(' / Monat', ' / month')}'
                    : product.price,
                style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(product.text, style: TextStyle(color: AppColors.textMuted)),
          if (product.kind == ProductKind.pack && boards.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [for (final b in boards) _MiniBoard(theme: b)],
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: owned
                ? Row(
                    key: Key('owned_${product.id}'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: AppColors.gold, size: 20),
                      const SizedBox(width: 6),
                      Text(tx('Freigeschaltet', 'Unlocked'),
                          style: TextStyle(color: AppColors.gold)),
                    ],
                  )
                : FilledButton(
                    key: Key('buy_${product.id}'),
                    onPressed: shop.busy ? null : () => _buy(context),
                    child: Text(product.kind == ProductKind.support
                        ? tx('Unterstützen', 'Support')
                        : tx('Kaufen', 'Buy')),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _buy(BuildContext context) async {
    final shop = ShopService.instance;
    final ok = await confirmRoyal(
      context,
      icon: Icons.shopping_bag_outlined,
      title: product.title,
      content: shop.testMode
          ? tx('Testkauf für ${product.price}. Es wird nichts abgebucht.',
              'Test purchase for ${product.price}. Nothing is charged.')
          : tx('Kaufen für ${product.price}?', 'Buy for ${product.price}?'),
      yesLabel: tx('Kaufen', 'Buy'),
      noLabel: tx('Abbrechen', 'Cancel'),
      yesKey: const Key('shop_confirm'),
    );
    if (!ok) return;
    final r = await shop.buy(product);
    if (!context.mounted) return;
    final text = switch (r.status) {
      PurchaseStatus.done => tx('Danke! „${product.title}“ ist freigeschaltet.',
          'Thank you! “${product.title}” is unlocked.'),
      PurchaseStatus.cancelled => tx('Kauf abgebrochen.', 'Purchase cancelled.'),
      PurchaseStatus.failed =>
        r.message ?? tx('Kauf hat nicht geklappt.', 'Purchase failed.'),
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _MiniBoard extends StatelessWidget {
  const _MiniBoard({required this.theme});
  final BoardTheme theme;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Column(
                children: [
                  for (var r = 0; r < 4; r++)
                    Expanded(
                      child: Row(
                        children: [
                          for (var c = 0; c < 4; c++)
                            Expanded(
                              child: ColoredBox(
                                color: (r + c).isEven ? theme.light : theme.dark,
                                child: const SizedBox.expand(),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(tx(theme.nameDe, theme.nameEn),
              style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ],
      );
}
