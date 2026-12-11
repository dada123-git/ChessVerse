import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_list_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const entries = [
    MenuEntry('Chess DNA', Icons.fingerprint,
        subtitle: 'Dein persönlicher Spielstil'),
    MenuEntry('Statistiken', Icons.bar_chart,
        subtitle: 'Leistung und Entwicklung'),
    MenuEntry('Freunde und Clubs', Icons.groups_outlined,
        subtitle: 'Deine Schach-Community'),
    MenuEntry('Partieverlauf', Icons.history,
        subtitle: 'Alle gespielten Partien'),
    MenuEntry('Personalisierung', Icons.palette_outlined,
        subtitle: 'Bretter, Figuren, Farben'),
    MenuEntry('Einstellungen', Icons.settings_outlined,
        subtitle: 'Sound, Sprache, Konto'),
  ];

  @override
  Widget build(BuildContext context) =>
      const MenuListPage(
        overline: 'Dein Profil',
        title: 'Profil',
        subtitle: 'Spielstil, Statistiken und Einstellungen.',
        entries: entries,
      );
}
