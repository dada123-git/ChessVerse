import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/features/analysis/analysis_widgets.dart';
import 'package:chessverse/features/analysis/game_analysis.dart';
import 'package:chessverse/features/legal/legal_page.dart';

void main() {
  setUp(() {
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
  });

  testWidgets('Impressum & Datenschutz: Seite zeigt beide Teile', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) => Scaffold(body: Center(child: const LegalLinks()))),
    ));
    await tester.tap(find.byKey(const Key('legal_privacy_link')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('legal_page')), findsOneWidget);
    expect(find.text('Datenschutzerklärung'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('legal_imprint')), 400,
        scrollable: find.byType(Scrollable).first);
    // Name und Anschrift stehen direkt unter der Überschrift.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pump();
    expect(find.textContaining('David Erdtmann'), findsWidgets);
    // Seit 0.98 kommen alle Schriften aus der App selbst.
    expect(find.textContaining('gstatic', skipOffstage: false), findsNothing);
  });

  test('Zug-Einstufungen: eigene Namen, nur klassische Schachzeichen', () {
    expect(MoveClass.brilliant.label, 'Glanzzug');
    expect(MoveClass.great.label, 'Starker Zug');
    expect(MoveClass.book.label, 'Theoriezug');
    const allowed = {'', '!!', '!', '?!', '?', '??', '(?)'};
    for (final c in MoveClass.values) {
      expect(allowed.contains(c.symbol), isTrue, reason: '${c.name}: ${c.symbol}');
    }
    // Alle Farben verschieden.
    final colors = MoveClass.values.map(moveClassColor).toSet();
    expect(colors.length, MoveClass.values.length);
  });
}
