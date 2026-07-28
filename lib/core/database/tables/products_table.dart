import 'package:phsar_note/core/database/tables/categories_table.dart';

abstract final class ProductsTable {
  static const String tableName = 'products';
  static const String columnId = 'id';
  static const String columnCategoryId = 'category_id';
  static const String columnName = 'name';
  static const String columnDefaultUnitCode = 'default_unit_code';
  static const String columnIconKey = 'icon_key';
  static const String columnImagePath = 'image_path';
  static const String columnNote = 'note';
  static const String columnIsFavorite = 'is_favorite';
  static const String columnFavoriteSortOrder = 'favorite_sort_order';
  static const String columnIsArchived = 'is_archived';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  static const String createTableQuery =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $columnId TEXT PRIMARY KEY,
      $columnCategoryId TEXT,
      $columnName TEXT NOT NULL,
      $columnDefaultUnitCode TEXT NOT NULL,
      $columnIconKey TEXT,
      $columnImagePath TEXT,
      $columnNote TEXT,
      $columnIsFavorite INTEGER NOT NULL DEFAULT 0 CHECK ($columnIsFavorite IN (0, 1)),
      $columnFavoriteSortOrder INTEGER,
      $columnIsArchived INTEGER NOT NULL DEFAULT 0 CHECK ($columnIsArchived IN (0, 1)),
      $columnCreatedAt INTEGER NOT NULL,
      $columnUpdatedAt INTEGER NOT NULL,
      FOREIGN KEY ($columnCategoryId)
        REFERENCES ${CategoriesTable.tableName}(${CategoriesTable.columnId})
        ON DELETE SET NULL
    )
  ''';

  static const String createCategoryIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_products_category
    ON $tableName ($columnCategoryId, $columnIsArchived)
  ''';

  static const String createFavoriteIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_products_favorite
    ON $tableName ($columnIsFavorite, $columnFavoriteSortOrder, $columnIsArchived)
  ''';
}
