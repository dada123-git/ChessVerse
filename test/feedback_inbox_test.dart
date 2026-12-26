import 'package:chessverse/app.dart';
import 'package:chessverse/features/account/account_card.dart';
import 'package:chessverse/features/feedback/feedback_inbox_page.dart';
import 'package:chessverse/features/feedback/feedback_page.dart';
import 'package:chessverse/features/online/online_alerts.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<FakeOnlineServer> login(WidgetTester tester, {required bool owner, Size size = const Size(360, 1400)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final server = FakeOnlineServer();
  final api = FakeOnlineApi(server, name: 'Chef');
  OnlineService.instance = OnlineService(() => api);
  await OnlineService.instance.register(email: 'a@b.de', password: 'geheim123', username: 'Chef Test');
  final id = api.userId!;
  if (owner) {
    server.profiles[id] =
        OnlineProfile(id: id, name: 'Chef', rating: 1200, username: 'Chef Test', isAdmin: true);
  }
  await OnlineService.instance.refreshMe();
  server.feedback.addAll([
    FeedbackItem(
        id: 1, createdAt: DateTime(2026, 12, 24, 9, 5), kind: 'bug', message: 'Brett hängt', username: 'Anna'),
    FeedbackItem(
        id: 2,
        createdAt: DateTime(2026, 12, 25, 18, 30),
        kind: 'idea',
        message: 'Mehr Rätsel bitte',
        name: 'Tom',
        stars: 4,
        appVersion: 'Beta 1.4.1',
        device: 'web 390x844 de'),
    FeedbackItem(id: 3, createdAt: DateTime(2026, 12, 23), kind: 'neu?', message: 'Alt', done: true),
  ]);
  await OnlineAlerts.instance.refresh();
  return server;
}

void main() {
  setUp(() {
    AppData.instance = AppData(MemoryStore());
    OnlineAlerts.autoRefresh = false;
    OnlineAlerts.instance = OnlineAlerts();
  });
  tearDown(() => OnlineService.instance = OnlineService());

  testWidgets('Besitzer: Startseiten-Karte, Liste, abhaken, löschen', (tester) async {
    final server = await login(tester, owner: true);
    expect(OnlineAlerts.instance.feedback, 2);
    await tester.pumpWidget(const ChessVerseApp(home: Scaffold(body: FeedbackCard())));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('alert_feedback')), findsOneWidget);
    await tester.tap(find.byKey(const Key('home_feedback_inbox')));
    await tester.pumpAndSettle();

    // Neueste zuerst, Gäste gekennzeichnet, Erledigte ausgeblendet.
    expect(tester.getTopLeft(find.byKey(const Key('inbox_item_2'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('inbox_item_1'))).dy));
    expect(find.textContaining('Tom (Gast)'), findsOneWidget);
    expect(find.textContaining('Anna ·'), findsOneWidget);
    expect(find.byKey(const Key('inbox_item_3')), findsNothing);

    await tester.tap(find.byKey(const Key('inbox_done_2')));
    await tester.pumpAndSettle();
    expect(server.feedback.firstWhere((f) => f.id == 2).done, isTrue);
    expect(find.byKey(const Key('inbox_item_2')), findsNothing);
    expect(OnlineAlerts.instance.feedback, 1);

    await tester.tap(find.byKey(const Key('inbox_done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('inbox_item_3')), findsOneWidget); // unbekannte Art stürzt nicht ab
    await tester.tap(find.byKey(const Key('inbox_done_2'))); // wieder öffnen
    await tester.pumpAndSettle();
    expect(OnlineAlerts.instance.feedback, 2);

    await tester.tap(find.byKey(const Key('inbox_open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inbox_delete_1')));
    await tester.pumpAndSettle();
    expect(server.feedback.length, 3); // erst nach der Rückfrage
    await tester.tap(find.byKey(const Key('inbox_delete_yes')));
    await tester.pumpAndSettle();
    expect(server.feedback.map((f) => f.id), isNot(contains(1)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Besitzer: Knopf im Konto öffnet den Posteingang', (tester) async {
    await login(tester, owner: true);
    await tester.pumpWidget(
        const ChessVerseApp(home: Scaffold(body: SingleChildScrollView(child: AccountCard()))));
    await tester.pumpAndSettle();
    expect(find.text('Rückmeldungen (2)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('account_feedback')));
    await tester.pumpAndSettle();
    expect(find.byType(FeedbackInboxPage), findsOneWidget);
  });

  testWidgets('Andere Spieler: nur „Rückmeldung geben“, kein Lesen', (tester) async {
    await login(tester, owner: false);
    expect(OnlineAlerts.instance.feedback, 0);
    await expectLater(OnlineService.instance.api.feedbackList(), throwsA(isA<OnlineException>()));
    await tester.pumpWidget(const ChessVerseApp(
        home: Scaffold(body: SingleChildScrollView(child: Column(children: [FeedbackCard(), AccountCard()])))));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home_feedback')), findsOneWidget);
    expect(find.byKey(const Key('home_feedback_inbox')), findsNothing);
    expect(find.byKey(const Key('account_feedback')), findsNothing);
  });
}
