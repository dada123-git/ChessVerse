/// Gemeinsame Bausteine der Premium-Seiten.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_alert.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../shop/shop_page.dart';
import '../shop/shop_service.dart';
import 'premium_features.dart';

/// Startet den Gratis-Test nach Rückfrage.
Future<void> startTrialWithConfirm(BuildContext context) async {
  final ok = await confirmRoyal(
    context,
    icon: Icons.workspace_premium,
    title: kTrialProduct.title,
    content: tx(
      'Du kannst 7 Tage lang alles ausprobieren. Danach endet der Test von selbst. Es wird nichts abgebucht und es entsteht kein Abo.',
      'Try everything for 7 days. The trial then ends by itself. Nothing is charged and no subscription starts.',
    ),
    yesLabel: tx('Jetzt testen', 'Start now'),
    noLabel: tx('Später', 'Later'),
    yesKey: const Key('trial_confirm'),
  );
  if (!ok) return;
  final done = await ShopService.instance.startTrial();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(done
        ? tx('Premium ist für 7 Tage freigeschaltet. Viel Spaß!', 'Premium is unlocked for 7 days. Have fun!')
        : tx('Der Gratis-Test wurde schon benutzt.', 'The free trial has already been used.')),
  ));
}

/// Knöpfe „7 Tage gratis“ und „Zum Shop“.
class PremiumButtons extends StatelessWidget {
  const PremiumButtons({super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ShopService.instance.trialAvailable) ...[
            GoldButton(
              key: const Key('trial_start'),
              icon: Icons.workspace_premium,
              label: tx('7 Tage gratis testen', 'Try free for 7 days'),
              onPressed: () => startTrialWithConfirm(context),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            key: const Key('premium_to_shop'),
            icon: const Icon(Icons.storefront_outlined, size: 18),
            label: Text(tx('Premium im Shop ansehen', 'See premium in the shop')),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const ShopPage())),
          ),
        ],
      );
}

/// Zeigt [builder] nur mit Premium, sonst eine Seite, die das Extra erklärt.
class PremiumGate extends StatelessWidget {
  const PremiumGate({super.key, required this.feature, required this.builder});

  final PremiumFeature feature;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: ShopService.instance,
        builder: (context, _) =>
            ShopService.instance.premium ? builder(context) : PremiumTeaser(feature: feature),
      );
}

class PremiumTeaser extends StatelessWidget {
  const PremiumTeaser({super.key, required this.feature});
  final PremiumFeature feature;

  @override
  Widget build(BuildContext context) => RoyalScaffold(
        appBar: AppBar(title: Text(feature.title), centerTitle: true),
        child: ListView(
          key: Key('teaser_${feature.name}'),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Center(child: GoldIconBadge(feature.icon, size: 84)),
            const SizedBox(height: 18),
            PageHeader(overline: 'Premium', title: feature.title, subtitle: feature.subtitle),
            const SizedBox(height: 18),
            LuxuryCard(child: PointList(feature.points)),
            const SizedBox(height: 22),
            const PremiumButtons(),
          ],
        ),
      );
}

/// Liste mit goldenen Haken.
class PointList extends StatelessWidget {
  const PointList(this.points, {super.key, this.icon = Icons.check_circle_outline});
  final List<String> points;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final p in points)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 19, color: AppColors.gold),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p, style: TextStyle(color: AppColors.text, height: 1.35))),
                ],
              ),
            ),
        ],
      );
}

/// Waagerechter Balken 0–100 % mit Beschriftung und Wert als Text.
class PercentRow extends StatelessWidget {
  const PercentRow({super.key, required this.label, required this.percent, this.detail});

  final String label;

  /// null = keine Daten.
  final int? percent;
  final String? detail;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(label,
                      style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w600, fontSize: 14)),
                ),
                const SizedBox(width: 8),
                Text(percent == null ? '–' : '$percent %',
                    style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: Stack(fit: StackFit.expand, children: [
                  ColoredBox(color: AppColors.gold.withValues(alpha: 0.14)),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: ((percent ?? 0) / 100).clamp(0.0, 1.0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: 3),
              Text(detail!, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ],
        ),
      );
}
