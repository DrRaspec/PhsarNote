abstract final class MarketsTable {
  static const String tableName = 'markets';

  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnArea = 'area';
  static const String columnAddress = 'address';
  static const String columnSellerInfo = 'seller_info';
  static const String columnNote = 'note';
  static const String columnIconKey = 'icon_key';
  static const String columnIsFavorite = 'is_favorite';
  static const String columnIsArchived = 'is_archived';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  static const String createTableQuery =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
      $columnName TEXT NOT NULL COLLATE NOCASE,
      $columnArea TEXT,
      $columnAddress TEXT,
      $columnSellerInfo TEXT,
      $columnNote TEXT,
      $columnIconKey TEXT,
      $columnIsFavorite INTEGER NOT NULL DEFAULT 0
        CHECK ($columnIsFavorite IN (0, 1)),
      $columnIsArchived INTEGER NOT NULL DEFAULT 0
        CHECK ($columnIsArchived IN (0, 1)),
      $columnCreatedAt TEXT NOT NULL DEFAULT (datetime('now')),
      $columnUpdatedAt TEXT
    )
  ''';

  static const String createActiveIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_markets_active_name
    ON $tableName ($columnIsArchived, $columnName)
  ''';

  static const String createFavoriteIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_markets_favorite
    ON $tableName ($columnIsFavorite, $columnIsArchived)
  ''';

  static const String dropTableQuery =
      '''
    DROP TABLE IF EXISTS $tableName
  ''';
}
