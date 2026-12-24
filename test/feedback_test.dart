import 'package:chessverse/features/feedback/feedback_page.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() => AppData.instance = AppData(MemoryStore()));

  testWidgets('Rückmeldung wird mit Art, Text und Sternen gesendet', (tester) async {
    Map<String, dynamic>? sent;
    feedbackSender = (p) async => sent = p;
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: FeedbackPage()));

    // Leerer Text -> Hinweis, nichts gesendet.
    await tester.tap(find.byKey(const Key('feedback_send')));
    await tester.pump();
    expect(find.byKey(const Key('feedback_error')), findsOneWidget);
    expect(sent, isNull);

    await tester.tap(find.byKey(const Key('feedback_kind_idea')));
    await tester.enterText(find.byKey(const Key('feedback_text')), 'Mehr Rätsel bitte');
    await tester.ensureVisible(find.byKey(const Key('feedback_star_4')));
    await tester.tap(find.byKey(const Key('feedback_star_4')));
    await tester.ensureVisible(find.byKey(const Key('feedback_send')));
    await tester.tap(find.byKey(const Key('feedback_send')));
    await tester.pumpAndSettle();

    expect(sent!['p_kind'], 'idea');
    expect(sent!['p_message'], 'Mehr Rätsel bitte');
    expect(sent!['p_stars'], 4);
    expect(find.byKey(const Key('feedback_thanks')), findsOneWidget);
  });

  testWidgets('Ohne Verbindung landet der Text in der Zwischenablage', (tester) async {
    String? clip;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String?;
      return null;
    });
    feedbackSender = (p) async => throw Exception('offline');
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: FeedbackPage()));
    await tester.enterText(find.byKey(const Key('feedback_text')), 'Brett hängt');
    await tester.ensureVisible(find.byKey(const Key('feedback_send')));
    await tester.tap(find.byKey(const Key('feedback_send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('feedback_error')), findsOneWidget);
    expect(clip, contains('Brett hängt'));
  });
}
