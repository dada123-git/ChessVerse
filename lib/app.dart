import 'package:material_ui/material_ui.dart';

import 'core/app_info.dart';
import 'core/navigation/main_shell.dart';
import 'core/theme/app_theme.dart';

/// Wurzel-Widget der App.
class ChessVerseApp extends StatelessWidget {
  const ChessVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: const MainShell(),
    );
  }
}
