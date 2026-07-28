import 'package:phsar_note/core/database/tables/markets_table.dart';
import 'package:phsar_note/core/database/tables/products_table.dart';

abstract final class PriceRecordsTable {
  static const String tableName = 'price_records';
  static const String columnId = 'id';
  static const String columnProductId = 'product_id';
  static const String columnMarketId = 'market_id';
  static const String columnPriceMinor = 'price_minor';
  static const String columnCurrencyCode = 'currency_code';
  static const String columnQuantityValue = 'quantity_value';
  static const String columnUnitCode = 'unit_code';
  static const String columnNormalizedQuantity = 'normalized_quantity';
  static const String columnNormalizedUnitCode = 'normalized_unit_code';
  static const String columnNormalizedPriceMinor = 'normalized_price_minor';
  static const String columnSellerName = 'seller_name';
  static const String columnNote = 'note';
  static const String columnPhotoPath = 'photo_path';
  static const String columnRecordedAt = 'recorded_at';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  static const String createTableQuery =
      '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $columnId TEXT PRIMARY KEY,
      $columnProductId TEXT NOT NULL,
      $columnMarketId TEXT NOT NULL,
      $columnPriceMinor INTEGER NOT NULL CHECK ($columnPriceMinor > 0),
      $columnCurrencyCode TEXT NOT NULL CHECK ($columnCurrencyCode IN ('KHR', 'USD')),
      $columnQuantityValue REAL NOT NULL CHECK ($columnQuantityValue > 0),
      $columnUnitCode TEXT NOT NULL,
      $columnNormalizedQuantity REAL NOT NULL CHECK ($columnNormalizedQuantity > 0),
      $columnNormalizedUnitCode TEXT NOT NULL,
      $columnNormalizedPriceMinor INTEGER NOT NULL CHECK ($columnNormalizedPriceMinor > 0),
      $columnSellerName TEXT,
      $columnNote TEXT,
      $columnPhotoPath TEXT,
      $columnRecordedAt INTEGER NOT NULL,
      $columnCreatedAt INTEGER NOT NULL,
      $columnUpdatedAt INTEGER NOT NULL,
      FOREIGN KEY ($columnProductId)
        REFERENCES ${ProductsTable.tableName}(${ProductsTable.columnId})
        ON DELETE RESTRICT,
      FOREIGN KEY ($columnMarketId)
        REFERENCES ${MarketsTable.tableName}(${MarketsTable.columnId})
        ON DELETE RESTRICT
    )
  ''';

  static const String createProductHistoryIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_price_records_product_date
    ON $tableName ($columnProductId, $columnRecordedAt DESC, $columnId DESC)
  ''';

  static const String createMarketLatestIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_price_records_market_date
    ON $tableName ($columnMarketId, $columnRecordedAt DESC, $columnId DESC)
  ''';

  static const String createComparisonIndexQuery =
      '''
    CREATE INDEX IF NOT EXISTS idx_price_records_comparison
    ON $tableName (
      $columnProductId,
      $columnMarketId,
      $columnCurrencyCode,
      $columnNormalizedUnitCode,
      $columnRecordedAt DESC
    )
  ''';
}
