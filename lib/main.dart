import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/analysis/analysis_service.dart';
import 'features/settings/settings_service.dart';
import 'features/sound/audio_backend.dart';
import 'features/sound/sound_service.dart';
import 'features/storage/app_data.dart';
import 'features/storage/key_value_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerLicenses();
  // Gespeicherte Daten (Einstellungen, Profil, Partien) vom Gerät laden.
  SettingsService.instance = SettingsService(DeviceStore());
  await SettingsService.instance.load();
  SoundService.instance = SoundService(AudioPlayersBackend());
  AppData.instance = AppData(DeviceStore());
  await AppData.instance.load();
  AnalysisService.instance = AnalysisService(DeviceStore());
  await AnalysisService.instance.load();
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
    'Sounds (ChessVerse, CC0)': 'assets/sounds/LICENSE.txt',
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
