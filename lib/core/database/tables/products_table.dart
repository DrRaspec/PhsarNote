import 'package:phsar_note/core/database/tables/categories_table.dart';

class ProductsTable {
  static const String tableName = 'products';

  static const String columnId = 'id';
  static const String columnCategoryId = 'category_id';
  static const String columnName = 'name';
  static const String columnDescription = 'description';
  static const String columnBrand = 'brand';
  static const String columnVariant = 'variant';
  static const String columnCountryOfOrigin = 'country_of_origin';
  static const String columnBarcode = 'barcode';
  static const String columnDefaultUnitCode = 'default_unit_code';
  static const String columnDefaultUnitQuantity = 'default_unit_quantity';
  static const String columnIconKey = 'icon_key';
  static const String columnImagePath = 'image_path';
  static const String columnNote = 'note';
  static const String columnIsFavorite = 'is_favorite';
  static const String columnIsArchived = 'is_archived';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  static const String createTableQuery =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $columnId INTEGER PRIMARY KEY AUTOINCREMENT,

      $columnCategoryId INTEGER,

      $columnName TEXT NOT NULL,
      $columnDescription TEXT,
      $columnBrand TEXT,
      $columnVariant TEXT,
      $columnCountryOfOrigin TEXT,
      $columnBarcode TEXT UNIQUE,

      $columnDefaultUnitCode TEXT NOT NULL,
      $columnDefaultUnitQuantity REAL NOT NULL DEFAULT 1
        CHECK ($columnDefaultUnitQuantity > 0),
      $columnIconKey TEXT,
      $columnImagePath TEXT,
      $columnNote TEXT,

      $columnIsFavorite INTEGER NOT NULL DEFAULT 0
        CHECK ($columnIsFavorite IN (0, 1)),

      $columnIsArchived INTEGER NOT NULL DEFAULT 0
        CHECK ($columnIsArchived IN (0, 1)),

      $columnCreatedAt TEXT NOT NULL DEFAULT (datetime('now')),
      $columnUpdatedAt TEXT,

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
    ON $tableName ($columnIsFavorite, $columnIsArchived)
  ''';

  static const String dropTableQuery =
      '''
    DROP TABLE IF EXISTS $tableName
  ''';
}
