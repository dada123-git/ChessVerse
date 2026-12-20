import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/core/widgets/brand_mark.dart';

void main() {
  testWidgets('Logo zeichnet von 16 bis 256 px ohne Fehler', (tester) async {
    AppColors.palette = AppPalette.dark;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: Wrap(children: [
        for (final s in [16.0, 24.0, 32.0, 64.0, 128.0, 256.0]) ...[
          BrandMark(size: s),
          BrandMark(size: s, framed: false),
        ],
        const BrandWordmark(size: 20),
      ]),
    ));
    expect(find.byType(BrandMark), findsNWidgets(12));
    expect(find.text('CHESSREGENT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
