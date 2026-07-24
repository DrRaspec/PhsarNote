import 'package:phsar_note/core/database/dao/app_setting_dao.dart';
import 'package:phsar_note/core/database/models/app_settings.dart';
import 'package:phsar_note/features/settings/domain/repositories/app_setting_repository.dart';

class AppSettingsRepositoryImpl implements AppSettingsRepository {
  AppSettingsRepositoryImpl(this._appSettingDao);

  final AppSettingDao _appSettingDao;

  @override
  Future<AppSettings> getSettings() => _appSettingDao.getSettings();

  @override
  Future<void> saveSettings(AppSettings settings) {
    return _appSettingDao.saveSettings(settings);
  }
}
