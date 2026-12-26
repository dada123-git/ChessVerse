import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/performance/smoothness.dart';
import 'features/analysis/analysis_service.dart';
import 'features/settings/settings_service.dart';
import 'features/shop/shop_service.dart';
import 'features/sound/audio_backend.dart';
import 'features/sound/sound_service.dart';
import 'features/storage/app_data.dart';
import 'features/storage/key_value_store.dart';
import 'features/puzzles/puzzle_service.dart';
import 'features/academy/academy_service.dart';
import 'features/coach/coach_service.dart';
import 'features/library/library_service.dart';
import 'features/flashcards/flashcards.dart';
import 'features/career/career_service.dart';
import 'features/competition/competition_service.dart';
import 'features/online/online_models.dart';
import 'features/online/online_alerts.dart';
import 'features/storage/backup.dart';
import 'features/online/online_service.dart';
import 'features/online/supabase_api.dart';
import 'features/rivals/rival_service.dart';
import 'features/premium/collections.dart';
import 'features/account/account_service.dart';
import 'features/account/mail_link_stub.dart'
    if (dart.library.js_interop) 'features/account/mail_link_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerLicenses();
  // Gespeicherte Daten (Einstellungen, Profil, Partien) vom Gerät laden.
  SettingsService.instance = SettingsService(DeviceStore());
  ShopService.instance = ShopService(DeviceStore());
  await ShopService.instance.load();
  await SettingsService.instance.load();
  SoundService.instance = SoundService(AudioPlayersBackend());
  backupStore = DeviceStore();
  CollectionService.instance = CollectionService(DeviceStore());
  await CollectionService.instance.load();
  AppData.protectedGames = () => CollectionService.instance.protectedIds;
  AppData.instance = AppData(DeviceStore());
  await AppData.instance.load();
  AnalysisService.instance = AnalysisService(DeviceStore());
  await AnalysisService.instance.load();
  RivalService.instance = RivalService(DeviceStore());
  await RivalService.instance.load();
  PuzzleService.instance = PuzzleService(DeviceStore());
  await PuzzleService.instance.load();
  AcademyService.instance = AcademyService(DeviceStore());
  await AcademyService.instance.load();
  CoachService.instance = CoachService(DeviceStore());
  await CoachService.instance.load();
  LibraryService.instance = LibraryService(DeviceStore());
  await LibraryService.instance.load();
  FlashcardService.instance = FlashcardService(DeviceStore());
  await FlashcardService.instance.load();
  CareerService.instance = CareerService(DeviceStore());
  await CareerService.instance.load();
  CompetitionService.instance = CompetitionService(DeviceStore());
  await CompetitionService.instance.load();
  ClanDraftService.instance = ClanDraftService(DeviceStore());
  await ClanDraftService.instance.load();
  // Online nur, wenn online.json beim Start mitgegeben wurde.
  OnlineService.instance = OnlineService(onlineConfigured
      ? () => SupabaseOnlineApi(supabaseUrl, supabaseKey, DeviceStore())
      : null);
  // Konto: Startbildschirm erledigt? Spielstand automatisch ins Konto.
  AccountService.instance = AccountService(DeviceStore());
  await AccountService.instance.load();
  if (!AccountService.instance.welcomeDone && AppData.instance.history.isEmpty) {
    await SettingsService.instance.useDeviceLanguage(WidgetsBinding
        .instance.platformDispatcher.locales
        .map((l) => l.languageCode));
  }
  AccountService.instance.startAutoSave();
  // Kommt die App über den Link aus der „Passwort vergessen“-Mail?
  AccountService.instance.openMailLink(takeMailLink());
  // Wer online schon angemeldet war, bekommt Hinweise (am Zug, Anfragen)
  // gleich beim Start, ohne erst den Online-Bereich zu öffnen.
  if (onlineConfigured &&
      await DeviceStore().read(SupabaseOnlineApi.keySession) != null) {
    OnlineService.instance.connect().then((_) {
      OnlineAlerts.instance.start();
      AccountService.instance.checkCloudOnStart();
    });
  }
  SmoothnessGuard().start();
  runApp(const ChessVerseApp());
}

/// Eigene Lizenzen (Figuren, Sounds) in „Einstellungen → Lizenzen“ zeigen.
/// Die Pakete (Flutter, audioplayers …) trägt Flutter selbst ein.
void _registerLicenses() {
  const files = {
    'Figuren „Celtic“ (Maurizio Monge, MIT)': 'assets/pieces/LICENSE.txt',
    'Figuren „Fantasy“ (Maurizio Monge, MIT)':
        'assets/pieces/fantasy/LICENSE.txt',
    'Figuren „Chessnut“ (Alexis Luengas, Apache 2.0)':
        'assets/pieces/chessnut/LICENSE.txt',
    'Premium-Figuren und Bretter (ChessRegent)':
        'assets/pieces/LICENSE_CHESSREGENT.txt',
    'Sounds (ChessRegent, CC0)': 'assets/sounds/LICENSE.txt',
    'Ersatz-Schriften „Noto“ (Google, SIL Open Font License)':
        'assets/fonts/OFL-NotoSansSymbols2.txt',
    'Schriften „Noto Sans“ für Chinesisch, Hindi, Bengalisch, Arabisch und Urdu (SIL Open Font License)':
        'assets/fonts/OFL-NotoSans-Sprachen.txt',
  };
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: path) in files.entries) {
      try {
        final text = await rootBundle.loadString(path);
        yield LicenseEntryWithLineBreaks([name], text);
      } catch (e) {
        debugPrint('Lizenz nicht lesbar ($path): $e');
      }
    }
  });
}
