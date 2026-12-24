import 'package:chessverse/core/navigation/main_shell.dart';
import 'package:chessverse/core/performance/smoothness.dart';
import 'package:chessverse/core/widgets/baked_paint.dart';
import 'package:chessverse/features/career/career_page.dart';
import 'package:chessverse/features/learn/learn_page.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Auflösung auf schwachen Handys', () {
    late double ratio;
    late List<double> limits;
    late SmoothnessGuard guard;
    var time = Duration.zero;

    setUp(() {
      ratio = 3;
      limits = [];
      time = Duration.zero;
      guard = SmoothnessGuard(
        resolution: () => ratio,
        limitResolution: (m) {
          limits.add(m);
          ratio = m;
        },
      );
    });

    void frames(int n, int ms, {bool animating = true}) {
      for (var i = 0; i < n; i++) {
        time += Duration(milliseconds: ms);
        guard.onFrame(time, animating: animating);
      }
    }

    test('schnelles Gerät und Stromsparmodus (30 Bilder/s) bleiben scharf', () {
      frames(500, 17);
      frames(500, 34);
      expect(limits, isEmpty);
    });

    test('ruckelndes Gerät: erst 2, dann 1,5, dann Schluss', () {
      frames(1000, 60);
      expect(limits, [2, 1.5]);
    });

    test('sehr langsames Gerät reagiert nach wenigen Sekunden', () {
      frames(22, 200);
      expect(limits, [2]);
    });

    test('einzelne Bilder und Pausen zählen nicht als Ruckeln', () {
      frames(300, 200, animating: false);
      frames(300, 5000);
      expect(limits, isEmpty);
    });
  });

  testWidgets('Fertiges Bild wird wiederverwendet statt neu gezeichnet', (tester) async {
    BakedImages.clear();
    var painted = 0;
    Widget app(double pad) => Padding(
          padding: EdgeInsets.only(left: pad, right: 20 - pad),
          child: BakedPaint(cacheKey: 'test', paint: (_, _) => painted++),
        );
    await tester.pumpWidget(app(0));
    await tester.pumpWidget(app(10));
    expect(painted, 1);
    expect(BakedImages.count, 1);
  });

  testWidgets('Bereiche werden erst beim ersten Öffnen aufgebaut', (tester) async {
    AppData.instance = AppData(MemoryStore());
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    expect(find.byType(LearnPage, skipOffstage: false), findsNothing);
    await tester.tap(find.byKey(const Key('nav_learn')));
    await tester.pump();
    expect(find.byType(LearnPage), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav_home')));
    await tester.pump();
    expect(find.byType(LearnPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(CareerPage, skipOffstage: false), findsNothing);
  });
}
