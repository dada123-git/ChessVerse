import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/core/theme/app_theme.dart';
import 'package:chessverse/features/banner/banner_model.dart';
import 'package:chessverse/features/settings/backup_section.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/backup.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
  });

  test('Sicherung enthält Spielstände, aber nie die Online-Anmeldung', () async {
    final s = MemoryStore();
    await s.write('chessverse.profile.v1', '{"name":"M"}');
    await s.write('chessverse.banner.v1', '{"style":"artDeco"}');
    await s.write('chessverse.online.session.v1', '{"token":"geheim"}');
    final text = await exportBackup(s, appVersion: '0.69.0');
    expect(text.contains('geheim'), isFalse);
    final j = jsonDecode(text) as Map;
    expect(j['app'], 'ChessRegent');
    // Alte Sicherungen (vor der Umbenennung) bleiben lesbar.
    expect(parseBackup('{"app":"ChessVerse","format":1,"data":{"chessverse.profile.v1":"{}"}}'), isNotNull);
    expect((j['data'] as Map).keys, containsAll(['chessverse.profile.v1', 'chessverse.banner.v1']));
    expect(kBackupKeys.contains('chessverse.online.session.v1'), isFalse);
  });

  test('Falsche oder beschädigte Sicherungen werden abgelehnt', () {
    expect(() => parseBackup('hallo'), throwsFormatException);
    expect(() => parseBackup('{"app":"Other","data":{}}'), throwsFormatException);
    expect(() => parseBackup('{"app":"ChessRegent","format":99,"data":{"chessverse.profile.v1":"{}"}}'),
        throwsFormatException);
    expect(() => parseBackup('{"app":"ChessRegent","format":1,"data":{"chessverse.profile.v1":"{kaputt"}}'),
        throwsFormatException);
    // Fremde Schlüssel (auch die Anmeldung) werden ignoriert.
    expect(() => parseBackup('{"app":"ChessRegent","format":1,"data":{"chessverse.online.session.v1":"{}"}}'),
        throwsFormatException);
  });

  test('Export und Import: alles kommt vollständig zurück', () async {
    final a = MemoryStore();
    final d = AppData(a);
    await d.load();
    await d.saveBanner(const BannerConfig(style: BannerStyle.vintageClub));
    final text = await exportBackup(a, appVersion: '0.69.0');

    final b = MemoryStore();
    final n = await importBackup(b, text);
    expect(n, greaterThanOrEqualTo(2));
    final d2 = AppData(b);
    await d2.load();
    expect(d2.banner.style, BannerStyle.vintageClub);
    expect(d2.profile.name, d.profile.name);
  });

  testWidgets('Einstellungen: Sicherung erstellen und falschen Text ablehnen', (tester) async {
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
    final store = MemoryStore();
    backupStore = store;
    AppData.instance = AppData(store);
    await AppData.instance.load();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.current,
      home: const Scaffold(body: SingleChildScrollView(child: BackupSection())),
    ));
    await tester.tap(find.byKey(const Key('backup_export')));
    await tester.pumpAndSettle();
    expect(find.text('Sicherung kopiert'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backup_ok')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('backup_import')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('backup_text')), 'kein json');
    await tester.tap(find.byKey(const Key('backup_check')));
    await tester.pumpAndSettle();
    expect(find.text('Nicht eingespielt'), findsOneWidget);
    await tester.tap(find.byKey(const Key('backup_info_ok')));
    await tester.pumpAndSettle();

    // Gültige Sicherung mit anderem Banner einspielen.
    final other = MemoryStore();
    await AppData(other).saveBanner(const BannerConfig(style: BannerStyle.classic));
    final text = await exportBackup(other, appVersion: 'x');
    await tester.tap(find.byKey(const Key('backup_import')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('backup_text')), text);
    await tester.tap(find.byKey(const Key('backup_check')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('backup_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Sicherung eingespielt'), findsOneWidget);
    expect(AppData.instance.banner.style, BannerStyle.classic);
    backupStore = null;
  });
}
