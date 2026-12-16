import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/settings/account_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Online-Konto löschen mit Sicherheitsfrage', (tester) async {
    final server = FakeOnlineServer();
    final s = OnlineService(() => FakeOnlineApi(server));
    OnlineService.instance = s;
    await tester.runAsync(s.connect);
    expect(s.ready, isTrue);
    final id = s.me!.id;
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: AccountSection()))));
    await tester.tap(find.byKey(const Key('delete_account')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete_account_ok')));
    await tester.pumpAndSettle();
    expect(server.profiles.containsKey(id), isFalse);
    expect(s.ready, isFalse);
    expect(s.me, isNull);
  });
}
