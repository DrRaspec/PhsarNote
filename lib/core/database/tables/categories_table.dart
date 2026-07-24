abstract final class CategoriesTable {
  static const String tableName = 'categories';

  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnIconKey = 'icon_key';
  static const String columnColorHex = 'color_hex';
  static const String columnSortOrder = 'sort_order';
  static const String columnIsSystem = 'is_system';
  static const String columnIsArchived = 'is_archived';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  static const String createTableQuery =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
      $columnName TEXT NOT NULL COLLATE NOCASE UNIQUE,
      $columnIconKey TEXT NOT NULL,
      $columnColorHex TEXT NOT NULL,
      $columnSortOrder INTEGER NOT NULL DEFAULT 0 CHECK ($columnSortOrder >= 0),
      $columnIsSystem INTEGER NOT NULL DEFAULT 0 CHECK ($columnIsSystem IN (0, 1)),
      $columnIsArchived INTEGER NOT NULL DEFAULT 0 CHECK ($columnIsArchived IN (0, 1)),
      $columnCreatedAt TEXT NOT NULL DEFAULT (datetime('now')),
      $columnUpdatedAt TEXT
    )
  ''';

  static const String createActiveIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_categories_active_sort
    ON $tableName ($columnIsArchived, $columnSortOrder, $columnName)
  ''';

  static const String dropTableQuery =
      '''
    DROP TABLE IF EXISTS $tableName
  ''';
}
