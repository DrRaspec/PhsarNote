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
      $columnId TEXT PRIMARY KEY,
      $columnName TEXT NOT NULL COLLATE NOCASE,
      $columnIconKey TEXT,
      $columnColorHex TEXT,
      $columnSortOrder INTEGER NOT NULL DEFAULT 0 CHECK ($columnSortOrder >= 0),
      $columnIsSystem INTEGER NOT NULL DEFAULT 0 CHECK ($columnIsSystem IN (0, 1)),
      $columnIsArchived INTEGER NOT NULL DEFAULT 0 CHECK ($columnIsArchived IN (0, 1)),
      $columnCreatedAt INTEGER NOT NULL,
      $columnUpdatedAt INTEGER NOT NULL
    )
  ''';

  static const String createActiveIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_categories_active_sort
    ON $tableName ($columnIsArchived, $columnSortOrder, $columnName)
  ''';

  static const String createUniqueSystemNameIndexQuery =
      '''
    CREATE UNIQUE INDEX IF NOT EXISTS idx_categories_unique_system_name
    ON $tableName ($columnName COLLATE NOCASE)
    WHERE $columnIsSystem = 1
  ''';
}
