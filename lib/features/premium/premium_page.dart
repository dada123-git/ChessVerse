import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/feature_tile.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../shop/shop_service.dart';
import 'premium_features.dart';
import 'premium_widgets.dart';

/// Übersicht: alles, was Premium kann, an einem Ort.
class PremiumPage extends StatelessWidget {
  const PremiumPage({super.key});

  @override
  Widget build(BuildContext context) => RoyalScaffold(
        maxWidth: kWideContentWidth,
        appBar: AppBar(title: const Text('Premium'), centerTitle: true),
        child: ListenableBuilder(
          listenable: ShopService.instance,
          builder: (context, _) {
            final shop = ShopService.instance;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                PageHeader(
                  overline: 'ChessRegent Premium',
                  title: tx('Mehr Glanz für dein Schach', 'More shine for your chess'),
                  subtitle: tx(
                    'Premium bringt Einblicke, Komfort und schöne Designs. Es bringt nie Elo oder Vorteile in Partien.',
                    'Premium brings insight, comfort and beautiful designs. It never gives Elo or an advantage in games.',
                  ),
                ),
                const SizedBox(height: 18),
                if (shop.premium)
                  LuxuryCard(
                    key: const Key('premium_active'),
                    child: Row(children: [
                      Icon(Icons.workspace_premium, color: AppColors.gold),
                      const SizedBox(width: 12),
                      Expanded(child: Text(premiumStatusText(shop))),
                    ]),
                  )
                else
                  const PremiumButtons(),
                const SizedBox(height: 24),
                SectionHeader(tx('Deine Extras', 'Your extras')),
                const SizedBox(height: 12),
                TileGrid(children: [
                  for (final f in PremiumFeature.values)
                    FeatureTile(
                      key: Key('premium_${f.name}'),
                      title: f.title,
                      subtitle: f.subtitle,
                      icon: f.icon,
                      tall: true,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: f.page)),
                    ),
                ]),
                const SizedBox(height: 14),
                Text(
                  tx('Alles, was bisher gratis war, bleibt gratis.', 'Everything that was free so far stays free.'),
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ],
            );
          },
        ),
      );
}

String premiumStatusText(ShopService shop) {
  final e = shop.activeSubscription?.expires;
  if (e == null) return tx('Premium ist aktiv.', 'Premium is active.');
  final l = e.toLocal();
  final d = '${l.day.toString().padLeft(2, '0')}.${l.month.toString().padLeft(2, '0')}.${l.year}';
  return shop.onTrial
      ? tx('Gratis-Test läuft bis $d und endet von selbst.', 'Free trial until $d, it ends by itself.')
      : tx('Premium ist aktiv bis $d.', 'Premium is active until $d.');
}
