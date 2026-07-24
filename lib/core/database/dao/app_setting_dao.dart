import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/models/app_settings.dart';
import 'package:phsar_note/core/database/tables/app_settings_table.dart';

class AppSettingDao {
  Future<void> saveSettings(AppSettings settings) async {
    final db = await AppDatabase.instance.database;
    final values = settings.toMap()
      ..[AppSettingsTable.columnUpdatedAt] = DateTime.now()
          .toUtc()
          .toIso8601String();

    final updatedRows = await db.update(
      AppSettingsTable.tableName,
      values,
      where: '${AppSettingsTable.columnId} = ?',
      whereArgs: [AppSettingsTable.singletonId],
    );

    if (updatedRows == 0) {
      await db.insert(AppSettingsTable.tableName, {
        AppSettingsTable.columnId: AppSettingsTable.singletonId,
        ...values,
      });
    }
  }

  Future<AppSettings> getSettings() async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      AppSettingsTable.tableName,
      where: '${AppSettingsTable.columnId} = ?',
      whereArgs: [AppSettingsTable.singletonId],
      limit: 1,
    );

    if (maps.isEmpty) {
      throw StateError('The app settings row has not been initialized.');
    }

    return AppSettings.fromMap(maps.first);
  }
}
