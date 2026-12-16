import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/home/progression_card.dart';
import 'package:chessverse/features/rating/rating_book.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    AppData.instance = AppData(MemoryStore());
  });

  Future<void> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: const Scaffold(body: SingleChildScrollView(child: RoyalProgressionCard())),
    ));
  }

  testWidgets('Neu: ohne Rang, 0 Erfolge, Standard Edition', (t) async {
    await pump(t);
    expect(find.text('Noch ohne Rang'), findsOneWidget);
    expect(find.text('0 von 20 Erfolgen · Banner: Standard Edition'), findsOneWidget);
    await t.tap(find.byKey(const Key('home_prog_ranks')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('public_rank')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Bestätigte Blitz-Elo zeigt Rang und Abstand', (t) async {
    AppData.instance.ratings.setOnline(RatingCategory.blitz,
        rating: 1468, rd: 70, games: 40, last: DateTime.now());
    await pump(t);
    expect(find.text('Royal Gold'), findsOneWidget);
    expect(find.text('Blitz-Elo 1468 · noch 132 bis Royal Platinum'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
