import 'package:flutter_test/flutter_test.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/key_value_store.dart';

void main() {
  setUp(() {
    SettingsService.instance = SettingsService(MemoryStore());
    AppStrings.current = const StringsDe();
  });

  test('Name bleibt nach Neustart, auch auf Englisch', () async {
    final store = MemoryStore();
    final d = AppData(store);
    await d.load();
    await d.updateProfile(name: '  David Owner ');
    final d2 = AppData(store);
    await d2.load();
    expect(d2.profile.name, 'David Owner');
    AppStrings.current = const StringsEn();
    expect(d2.profile.displayName, 'David Owner');
    // Leere Eingabe überschreibt den Namen nicht.
    await d2.updateProfile(name: '   ');
    expect(d2.profile.name, 'David Owner');
  });

  test('Lokal Standardname, online eigener Name: wird zurückgeholt', () async {
    AppData.instance = AppData(MemoryStore());
    await AppData.instance.load();
    final server = FakeOnlineServer();
    final s = OnlineService(() => FakeOnlineApi(server, name: 'David Owner'));
    await s.connect();
    expect(AppData.instance.profile.name, 'David Owner');
  });

  test('Lokal eigener Name, online Standard: wird hochgeladen', () async {
    AppData.instance = AppData(MemoryStore());
    await AppData.instance.load();
    await AppData.instance.updateProfile(name: 'David Owner');
    final server = FakeOnlineServer();
    final s = OnlineService(() => FakeOnlineApi(server));
    await s.connect();
    expect(s.me?.name, 'David Owner');
    expect(AppData.instance.profile.name, 'David Owner');
  });
}
