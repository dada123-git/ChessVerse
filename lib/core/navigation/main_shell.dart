import 'package:material_ui/material_ui.dart';
import '../../features/online/online_alerts.dart';

import '../../features/play/game_setup_page.dart';
import '../../features/career/career_page.dart';
import '../../features/home/home_page.dart';
import '../../features/learn/learn_page.dart';
import '../../features/play/play_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/shop/shop_page.dart';
import '../l10n/strings.dart';
import '../theme/app_colors.dart';

/// Grundgerüst mit unterer Navigationsleiste (6 Hauptbereiche).
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  /// Bereich beim Start (0 = Start … 4 = Profil, 5 = Shop).
  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  /// Schon einmal geöffnete Bereiche (bleiben danach erhalten).
  final Set<int> _opened = {};
  Widget _home = const SizedBox.shrink();

  void _select(int i) => setState(() => _index = i);

  /// „Jetzt spielen“ öffnet „Neue Partie“.
  void _openLocalGame() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const GameSetupPage()));

  @override
  Widget build(BuildContext context) {
    _opened.add(_index);
    // Start zeigt aktuelle Zahlen, wenn man zurückkommt.
    if (_index == 0) {
      _home = HomePage(onPlayNow: _openLocalGame, onOpenProfile: () => _select(4));
    }
    final pages = <Widget>[
      _home,
      const PlayPage(),
      const LearnPage(),
      const CareerPage(),
      const ProfilePage(),
      const ShopPage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: [
        // Bereiche erst aufbauen, wenn man sie das erste Mal öffnet.
        for (final (i, page) in pages.indexed)
          _opened.contains(i) ? page : const SizedBox.shrink(),
      ]),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceLow,
          border: Border(
            top: BorderSide(color: AppColors.gold.withValues(alpha: 0.25)),
          ),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              backgroundColor: Colors.transparent,
              elevation: 0,
              animationDuration: const Duration(milliseconds: 400),
              destinations: [
                NavigationDestination(
                  key: const Key('nav_home'),
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: tr.navHome,
                ),
                NavigationDestination(
                  key: const Key('nav_play'),
                  icon: const AlertDot(child: Icon(Icons.sports_esports_outlined)),
                  selectedIcon: const AlertDot(child: Icon(Icons.sports_esports)),
                  label: tr.navPlay,
                ),
                NavigationDestination(
                  key: const Key('nav_learn'),
                  icon: const Icon(Icons.school_outlined),
                  selectedIcon: const Icon(Icons.school),
                  label: tr.navLearn,
                ),
                NavigationDestination(
                  key: const Key('nav_career'),
                  icon: const Icon(Icons.emoji_events_outlined),
                  selectedIcon: const Icon(Icons.emoji_events),
                  label: tr.navCareer,
                ),
                NavigationDestination(
                  key: const Key('nav_profile'),
                  icon: const AlertDot(kind: AlertKind.feedback, child: Icon(Icons.person_outline)),
                  selectedIcon: const AlertDot(kind: AlertKind.feedback, child: Icon(Icons.person)),
                  label: tr.navProfile,
                ),
                NavigationDestination(
                  key: const Key('nav_shop'),
                  icon: const Icon(Icons.storefront_outlined),
                  selectedIcon: const Icon(Icons.storefront),
                  label: tx('Shop', 'Shop'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
