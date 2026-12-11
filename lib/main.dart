import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/analysis/analysis_service.dart';
import 'features/storage/app_data.dart';
import 'features/storage/key_value_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Gespeicherte Daten (Profil, Partien) vom Gerät laden.
  AppData.instance = AppData(DeviceStore());
  await AppData.instance.load();
  AnalysisService.instance = AnalysisService(DeviceStore());
  await AnalysisService.instance.load();
  runApp(const ChessVerseApp());
}
