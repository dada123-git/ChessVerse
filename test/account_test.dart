import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chessverse/app.dart';
import 'package:chessverse/core/l10n/strings.dart';
import 'package:chessverse/core/navigation/main_shell.dart';
import 'package:chessverse/core/theme/app_colors.dart';
import 'package:chessverse/features/account/account_pages.dart';
import 'package:chessverse/features/account/account_service.dart';
import 'package:chessverse/features/analysis/analysis_service.dart';
import 'package:chessverse/features/board/chess_position.dart';
import 'package:chessverse/features/online/online_alerts.dart';
import 'package:chessverse/features/online/online_api.dart';
import 'package:chessverse/features/online/online_models.dart';
import 'package:chessverse/features/online/online_service.dart';
import 'package:chessverse/features/settings/settings_service.dart';
import 'package:chessverse/features/sound/sound_service.dart';
import 'package:chessverse/features/storage/app_data.dart';
import 'package:chessverse/features/storage/backup.dart';
import 'package:chessverse/features/achievements/achievements.dart';
import 'package:chessverse/features/achievements/royal_achievements.dart';
import 'package:chessverse/features/banner/banner_model.dart';
import 'package:chessverse/features/shop/shop_service.dart';
import 'package:chessverse/features/storage/key_value_store.dart';
import 'package:chessverse/features/storage/models.dart';

Future<void> _winGame(String id) => AppData.instance.recordFinished(
      id: id,
      settings: const GameSettings(mode: GameMode.computer, computerLevel: 3),
      startFen: ChessPosition.initialFen,
      moves: const ['e2e4', 'e7e5'],
      pgn: '',
      result: '1-0',
      reason: 'checkmate',
      startedAt: DateTime(2026, 12, 20),
    );

/// Ein „Gerät“: eigener Speicher, eigene Dienste, gemeinsamer Server.
late MemoryStore store;
var reloads = 0;

Future<void> _device(FakeOnlineServer server) async {
  store = MemoryStore();
  SettingsService.instance = SettingsService(store);
  AppData.instance = AppData(store);
  await AppData.instance.load();
  ShopService.instance = ShopService(store);
  OnlineService.instance = OnlineService(() => FakeOnlineApi(server));
  AccountService.instance = AccountService(store, reloadApp: () {
    reloads++;
    return true;
  });
  await AccountService.instance.load();
}

void main() {
  setUp(() {
    AppColors.palette = AppPalette.dark;
    AppStrings.current = const StringsDe();
    SoundService.instance = SoundService(SilentSoundBackend());
    AnalysisService.instance = AnalysisService(MemoryStore(), autoAnalyze: false);
    ClanDraftService.instance = ClanDraftService(MemoryStore());
    OnlineAlerts.autoRefresh = false;
    OnlineAlerts.instance = OnlineAlerts();
    reloads = 0;
  });

  test('Login-Name und E-Mail werden geprüft', () {
    expect(usernameProblem('ab'), isNotNull);
    expect(usernameProblem('Anna Lena'), isNull);
    expect(usernameProblem('Jürgen Weiß'), isNull);
    expect(usernameProblem('David Owner'), isNull);
    expect(usernameProblem('Anna  Lena'), isNotNull);
    expect(usernameProblem('Anna<3'), isNotNull);
    expect(usernameProblem('Ab.-_9'), isNull);
    expect(usernameProblem('a' * 21), isNotNull);
    expect(usernameProblem('Anna_93'), isNull);
    expect(credentialsProblem('anna', '12345678'), isNotNull);
    expect(credentialsProblem('anna@test.de', '1234567'), isNotNull);
    expect(credentialsProblem('anna@test.de', '12345678'), isNull);
  });

  test('Gast wird zum Konto: gleiche ID, Name, Profil, Spielstand in der Cloud', () async {
    final server = FakeOnlineServer();
    await _device(server);
    final online = OnlineService.instance;
    await online.connect();
    final guestId = online.api.userId;
    expect(online.hasAccount, isFalse);
    await _winGame('g1');

    await online.register(
      email: 'Anna@Test.de',
      password: 'geheim123',
      username: 'Anna_93',
      country: 'AT',
      avatarColor: 2,
      skill: 'improver',
    );
    expect(online.hasAccount, isTrue);
    expect(online.api.userId, guestId, reason: 'Online-Daten bleiben erhalten');
    expect(online.me!.username, 'Anna_93');
    expect(online.me!.name, 'Anna_93');
    expect(online.me!.country, 'AT');
    expect(online.me!.avatarColor, 2);
    expect(online.me!.skill, 'improver');
    expect(AppData.instance.profile.name, 'Anna_93');

    final account = AccountService.instance;
    expect(await account.afterSignIn(newAccount: true), isNull);
    expect(account.syncing, isTrue);
    final save = server.saves[guestId]!;
    expect(parseBackup(save.data)['chessverse.history.v1'], contains('g1'));
    expect(account.lastSaved, isNotNull);

    // Nichts geändert: kein neues Hochladen nötig, aber Erfolg.
    final before = server.saves[guestId];
    expect(await account.saveNow(onlyIfChanged: true), isTrue);
    expect(identical(server.saves[guestId], before), isTrue);
    await _winGame('g2');
    expect(await account.saveNow(onlyIfChanged: true), isTrue);
    expect(server.saves[guestId]!.data, contains('g2'));
  });

  test('Vergebener Name und vorhandene E-Mail werden abgelehnt', () async {
    final server = FakeOnlineServer();
    await _device(server);
    await OnlineService.instance.register(
        email: 'anna@test.de', password: 'geheim123', username: 'Anna');

    await _device(server);
    final online = OnlineService.instance;
    await expectLater(
      online.register(email: 'ben@test.de', password: 'geheim123', username: 'ANNA'),
      throwsA(isA<OnlineException>().having((e) => e.message, 'message', contains('vergeben'))),
    );
    await expectLater(
      online.register(email: 'ANNA@test.de', password: 'geheim123', username: 'Ben'),
      throwsA(isA<OnlineException>().having((e) => e.message, 'message', contains('schon ein Konto'))),
    );
    expect(online.hasAccount, isFalse);
    await online.register(email: 'ben@test.de', password: 'geheim123', username: 'Ben');
    expect(online.hasAccount, isTrue);
  });

  test('Anmelden auf neuem Gerät lädt den Spielstand aus dem Konto', () async {
    final server = FakeOnlineServer();
    await _device(server);
    await _winGame('alt');
    await OnlineService.instance.register(
        email: 'anna@test.de', password: 'geheim123', username: 'Anna');
    await AccountService.instance.afterSignIn(newAccount: true);

    // Zweites Gerät, leer.
    await _device(server);
    await expectLater(
      OnlineService.instance.login(email: 'anna@test.de', password: 'falsch123'),
      throwsA(isA<OnlineException>()),
    );
    await OnlineService.instance.login(email: 'anna@test.de', password: 'geheim123');
    expect(OnlineService.instance.hasAccount, isTrue);
    expect(OnlineService.instance.me!.username, 'Anna');
    final account = AccountService.instance;
    expect(account.needsChoice, isTrue);
    expect(await account.afterSignIn(newAccount: false), isNull);
    expect(reloads, 1);
    expect(account.needsChoice, isFalse);
    expect(await store.read('chessverse.history.v1'), contains('alt'));
    // Nach dem Neuladen liest die App den Spielstand.
    await AppData.instance.load();
    expect(AppData.instance.history.single.id, 'alt');
  });

  test('Gerät mit eigenem Spielstand: Wahl, nichts wird vorher überschrieben', () async {
    final server = FakeOnlineServer();
    await _device(server);
    await _winGame('konto');
    await OnlineService.instance.register(
        email: 'anna@test.de', password: 'geheim123', username: 'Anna');
    await AccountService.instance.afterSignIn(newAccount: true);
    final id = OnlineService.instance.api.userId!;

    await _device(server);
    await _winGame('geraet');
    await OnlineService.instance.login(email: 'anna@test.de', password: 'geheim123');
    final account = AccountService.instance;
    final cloud = await account.afterSignIn(newAccount: false);
    expect(cloud, isNotNull);
    expect(account.needsChoice, isTrue);
    // Automatisches Speichern wartet auf die Wahl.
    expect(await account.saveNow(), isFalse);
    expect(server.saves[id]!.data, contains('konto'));

    await account.keepDevice();
    expect(account.needsChoice, isFalse);
    expect(server.saves[id]!.data, contains('geraet'));
    expect(server.saves[id]!.data, isNot(contains('konto')));
  });

  test('Abmelden: speichert vorher, danach Startbildschirm und Gast', () async {
    final server = FakeOnlineServer();
    await _device(server);
    await OnlineService.instance.register(
        email: 'anna@test.de', password: 'geheim123', username: 'Anna');
    final account = AccountService.instance;
    await account.afterSignIn(newAccount: true);
    await account.finishWelcome();
    final id = OnlineService.instance.api.userId!;
    await _winGame('spaet');
    await account.logout();
    expect(server.saves[id]!.data, contains('spaet'));
    expect(account.welcomeDone, isFalse);
    expect(OnlineService.instance.hasAccount, isFalse);
    // Lokale Daten bleiben.
    expect(AppData.instance.history, isNotEmpty);

    // Gespeicherter Zustand übersteht einen Neustart.
    final again = AccountService(store);
    await again.load();
    expect(again.welcomeDone, isFalse);
  });

  test('Besitzer: alles frei, Premium, darf Premium verschenken', () async {
    final server = FakeOnlineServer();
    await _device(server);
    final owner = OnlineService.instance;
    await owner.register(email: 'david@test.de', password: 'geheim123', username: 'David Owner');
    expect(ShopService.instance.premium, isFalse);
    expect(AppData.instance.owner, isFalse);
    // Ohne Besitzer-Recht kein Verschenken.
    await expectLater(owner.grantPremium('David Owner'), throwsA(isA<OnlineException>()));

    // SQL 021 setzt is_admin (hier direkt im Test-Server).
    final p = server.profiles[owner.api.userId]!;
    server.profiles[p.id] = OnlineProfile(
        id: p.id, name: p.name, rating: p.rating, friendCode: p.friendCode, username: p.username, isAdmin: true);
    await owner.refreshMe();
    expect(ShopService.instance.premium, isTrue);
    expect(ShopService.instance.owner, isTrue);
    expect(ShopService.instance.owns('pack_jewel'), isTrue);
    expect(AppData.instance.owner, isTrue);
    expect(AppData.instance.unlocked.length, kRoyalAchievements.length);
    final prog = AppData.instance.bannerProgress;
    for (final s in BannerStyle.values) {
      expect(s.unlocked(prog), isTrue, reason: s.name);
    }
    for (final m in BannerMotif.values) {
      expect(m.unlocked(prog), isTrue);
    }
    for (final c in BannerCrest.values) {
      expect(c.unlocked(prog), isTrue);
    }
    expect(prog.edition, Rarity.values.last);
    expect(computeBadges().every((b) => b.earned), isTrue);

    // Ben bekommt Premium geschenkt.
    final ben = FakeOnlineApi(server);
    await ben.signIn();
    await ben.upgradeGuest(email: 'ben@test.de', password: 'geheim123');
    await ben.setAccount(username: 'Ben');
    expect(await owner.grantPremium('ben', months: 12), 'Ben');
    await expectLater(owner.grantPremium('niemand'), throwsA(isA<OnlineException>()));
    expect(await ben.myEntitlements(), {'premium_year'});
    await expectLater(ben.grantPremium('David Owner'), throwsA(isA<OnlineException>()));

    // Abmelden nimmt die Besitzer-Rechte auf dem Gerät weg.
    await AccountService.instance.logout();
    expect(ShopService.instance.premium, isFalse);
    expect(AppData.instance.owner, isFalse);
  });

  test('Geschenktes Premium kommt beim Anmelden an', () async {
    final server = FakeOnlineServer();
    await _device(server);
    await OnlineService.instance.register(email: 'ben@test.de', password: 'geheim123', username: 'Ben');
    final id = OnlineService.instance.api.userId!;
    server.gifts.add((user: id, product: 'premium_month', expires: null));
    await _device(server);
    await OnlineService.instance.login(email: 'ben@test.de', password: 'geheim123');
    expect(ShopService.instance.premium, isTrue);
    expect(ShopService.instance.owner, isFalse);
    expect(AppData.instance.owner, isFalse);
  });

  testWidgets('Startbildschirm: als Gast spielen', (tester) async {
    await _device(FakeOnlineServer());
    await tester.pumpWidget(const ChessVerseApp());
    await tester.pump();
    expect(find.byType(WelcomePage), findsOneWidget);
    await tester.tap(find.byKey(const Key('welcome_guest')));
    await tester.pump();
    await tester.pump();
    expect(find.byType(MainShell), findsOneWidget);
    expect(AccountService.instance.welcomeDone, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Startbildschirm: Konto erstellen über das Formular', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    await _device(server);
    await tester.pumpWidget(const ChessVerseApp());
    await tester.pump();
    await tester.tap(find.byKey(const Key('welcome_register')));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterPage), findsOneWidget);

    await tester.enterText(find.byKey(const Key('reg_username')), 'Anna_93');
    await tester.enterText(find.byKey(const Key('reg_email')), 'anna@test.de');
    await tester.enterText(find.byKey(const Key('reg_password')), 'geheim123');
    await tester.enterText(find.byKey(const Key('reg_password2')), 'geheim12');
    await tester.tap(find.byKey(const Key('reg_submit')));
    await tester.pump();
    expect(find.text('Die beiden Passwörter sind nicht gleich.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('reg_password2')), 'geheim123');
    await tester.tap(find.byKey(const Key('reg_submit')));
    await tester.pump();
    expect(find.textContaining('mindestens 13'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('reg_skill_beginner')));
    await tester.tap(find.byKey(const Key('reg_skill_beginner')));
    await tester.ensureVisible(find.byKey(const Key('reg_age')));
    await tester.tap(find.byKey(const Key('reg_age')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('reg_submit')));
    await tester.tap(find.byKey(const Key('reg_submit')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(MainShell), findsOneWidget);
    final me = OnlineService.instance.me!;
    expect(me.username, 'Anna_93');
    expect(me.skill, 'beginner');
    expect(me.country, 'DE');
    expect(server.saves[me.id], isNotNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Passwort vergessen: Link anfordern, neues Passwort, angemeldet', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = FakeOnlineServer();
    await _device(server);
    await OnlineService.instance.register(email: 'anna@test.de', password: 'geheim123', username: 'Anna');
    await _device(server);
    await tester.pumpWidget(const ChessVerseApp());
    await tester.pump();
    await tester.tap(find.byKey(const Key('welcome_login')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login_email')), 'anna');
    await tester.tap(find.byKey(const Key('login_forgot')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('forgot_submit')));
    await tester.pump();
    expect(find.textContaining('gültige E-Mail'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('forgot_email')), 'Anna@test.de');
    await tester.tap(find.byKey(const Key('forgot_submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('forgot_sent')), findsOneWidget);
    final link = server.passwordLinks.keys.single;
    await tester.pumpWidget(const SizedBox());

    // Mail am Handy geöffnet: anderes Gerät, noch Gast.
    await _device(server);
    AccountService.instance.openMailLink(link);
    await tester.pumpWidget(const ChessVerseApp());
    await tester.pump();
    expect(find.byType(NewPasswordPage), findsOneWidget);
    await tester.enterText(find.byKey(const Key('newpw_password')), 'nagelneu1');
    await tester.enterText(find.byKey(const Key('newpw_password2')), 'nagelneu2');
    await tester.tap(find.byKey(const Key('newpw_submit')));
    await tester.pump();
    expect(find.text('Die beiden Passwörter sind nicht gleich.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('newpw_password2')), 'nagelneu1');
    await tester.tap(find.byKey(const Key('newpw_submit')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(MainShell), findsOneWidget);
    expect(OnlineService.instance.hasAccount, isTrue);
    expect(OnlineService.instance.me!.username, 'Anna');
    expect(server.accounts['anna@test.de']!.password, 'nagelneu1');
    expect(AccountService.instance.needsChoice, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Passwort-Link abgelaufen oder schon benutzt', (tester) async {
    await _device(FakeOnlineServer());
    await tester.pumpWidget(const ChessVerseApp());
    AccountService.instance.openMailLink('error=access_denied&error_code=otp_expired&error_description=Email+link+is+invalid');
    await tester.pump();
    expect(find.byKey(const Key('newpw_expired')), findsOneWidget);
    await tester.tap(find.byKey(const Key('newpw_cancel')));
    await tester.pump();
    expect(find.byType(WelcomePage), findsOneWidget);

    AccountService.instance.openMailLink('access_token=alt&type=recovery');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('newpw_password')), 'nagelneu1');
    await tester.enterText(find.byKey(const Key('newpw_password2')), 'nagelneu1');
    await tester.tap(find.byKey(const Key('newpw_submit')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('newpw_expired')), findsOneWidget);
    expect(OnlineService.instance.hasAccount, isFalse);

    // Andere Links (z. B. E-Mail bestätigen) öffnen die Seite nicht.
    AccountService.instance.closePasswordReset();
    AccountService.instance.openMailLink('access_token=x&type=signup');
    expect(AccountService.instance.resettingPassword, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Ohne Online-Server kein Startbildschirm', (tester) async {
    store = MemoryStore();
    SettingsService.instance = SettingsService(store);
    AppData.instance = AppData(store);
    OnlineService.instance = OnlineService();
    AccountService.instance = AccountService(store);
    await tester.pumpWidget(const ChessVerseApp());
    await tester.pump();
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(WelcomePage), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
