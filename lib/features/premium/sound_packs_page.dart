import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../settings/settings_service.dart';
import '../shop/shop_service.dart';
import '../sound/sound_packs.dart';
import '../sound/sound_service.dart';
import 'premium_features.dart';
import 'premium_widgets.dart';

/// Klangpakete: Probehören ist für alle offen, Benutzen ist Premium.
class SoundPacksPage extends StatelessWidget {
  const SoundPacksPage({super.key});

  Future<void> _listen(SoundPack p) async {
    for (final s in const [GameSound.move, GameSound.capture, GameSound.check]) {
      await SoundService.instance.play(s, force: true, pack: p);
      await Future<void>.delayed(const Duration(milliseconds: 550));
    }
    await SoundService.instance.play(GameSound.win, force: true, pack: p);
  }

  @override
  Widget build(BuildContext context) => RoyalScaffold(
        appBar: AppBar(title: Text(PremiumFeature.sounds.title), centerTitle: true),
        child: ListenableBuilder(
          listenable: Listenable.merge([SettingsService.instance, ShopService.instance]),
          builder: (context, _) {
            final shop = ShopService.instance;
            final current = SettingsService.instance.soundPack;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                PageHeader(
                  overline: 'Premium',
                  title: PremiumFeature.sounds.title,
                  subtitle: tx('Tippe auf Anhören: Zug, Schlagen, Schach, Sieg.',
                      'Tap Listen: move, capture, check, win.'),
                ),
                const SizedBox(height: 18),
                for (final p in SoundPack.all) ...[
                  LuxuryCard(
                    key: Key('pack_${p.id}'),
                    child: Row(children: [
                      GoldIconBadge(p == current ? Icons.check : Icons.graphic_eq, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          Text(p.text, style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                          if (p != current && shop.owns(p.product))
                            TextButton(
                                key: Key('use_${p.id}'),
                                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                                onPressed: () => SettingsService.instance
                                    .update((s) => s.copyWith(soundPack: p.id)),
                                child: Text(tx('Benutzen', 'Use'))),
                        ]),
                      ),
                      IconButton(
                        key: Key('listen_${p.id}'),
                        tooltip: tx('Anhören', 'Listen'),
                        color: AppColors.gold,
                        icon: const Icon(Icons.play_circle_outline),
                        onPressed: () => _listen(p),
                      ),
                      if (!shop.owns(p.product))
                        Padding(
                            key: Key('locked_${p.id}'),
                            padding: const EdgeInsets.only(right: 8),
                            child: Icon(Icons.lock_outline, size: 18, color: AppColors.gold)),
                    ]),
                  ),
                  const SizedBox(height: 10),
                ],
                if (!shop.premium) ...[
                  const SizedBox(height: 10),
                  const PremiumButtons(),
                ],
              ],
            );
          },
        ),
      );
}
