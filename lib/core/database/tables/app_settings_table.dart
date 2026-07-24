abstract final class AppSettingsTable {
  static const String tableName = 'app_settings';
  static const int singletonId = 1;

  static const String columnId = 'id';
  static const String columnLanguageCode = 'language_code';
  static const String columnDefaultCurrencyCode = 'default_currency_code';
  static const String columnThemeMode = 'theme_mode';
  static const String columnStableAfterDays = 'stable_after_days';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  static const String createTableQuery =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $columnId INTEGER PRIMARY KEY CHECK ($columnId = $singletonId),
      $columnLanguageCode TEXT NOT NULL DEFAULT 'en'
        CHECK (length($columnLanguageCode) > 0),
      $columnDefaultCurrencyCode TEXT NOT NULL DEFAULT 'USD'
        CHECK (length($columnDefaultCurrencyCode) = 3),
      $columnThemeMode TEXT NOT NULL DEFAULT 'light'
        CHECK ($columnThemeMode IN ('light', 'dark', 'system')),
      $columnStableAfterDays INTEGER NOT NULL
        CHECK ($columnStableAfterDays > 0) DEFAULT 30,
      $columnCreatedAt TEXT NOT NULL DEFAULT (datetime('now')),
      $columnUpdatedAt TEXT
    )
  ''';

  static const String dropTableQuery =
      '''
    DROP TABLE IF EXISTS $tableName
  ''';
}
