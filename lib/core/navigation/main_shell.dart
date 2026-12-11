import 'package:material_ui/material_ui.dart';

import '../../features/play/game_setup_page.dart';
import '../../features/career/career_page.dart';
import '../../features/home/home_page.dart';
import '../../features/learn/learn_page.dart';
import '../../features/play/play_page.dart';
import '../../features/profile/profile_page.dart';
import '../theme/app_colors.dart';

/// Grundgerüst mit unterer Navigationsleiste (5 Hauptbereiche).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _select(int i) => setState(() => _index = i);

  /// „Jetzt spielen“ öffnet „Neue Partie“.
  void _openLocalGame() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const GameSetupPage()));

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(onPlayNow: _openLocalGame, onOpenProfile: () => _select(4)),
      const PlayPage(),
      const LearnPage(),
      const CareerPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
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
              destinations: const [
                NavigationDestination(
                  key: Key('nav_home'),
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  key: Key('nav_play'),
                  icon: Icon(Icons.sports_esports_outlined),
                  selectedIcon: Icon(Icons.sports_esports),
                  label: 'Spielen',
                ),
                NavigationDestination(
                  key: Key('nav_learn'),
                  icon: Icon(Icons.school_outlined),
                  selectedIcon: Icon(Icons.school),
                  label: 'Lernen',
                ),
                NavigationDestination(
                  key: Key('nav_career'),
                  icon: Icon(Icons.emoji_events_outlined),
                  selectedIcon: Icon(Icons.emoji_events),
                  label: 'Karriere',
                ),
                NavigationDestination(
                  key: Key('nav_profile'),
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
