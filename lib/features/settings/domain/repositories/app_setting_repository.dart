import 'package:phsar_note/core/database/models/app_settings.dart';

abstract interface class AppSettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
}
