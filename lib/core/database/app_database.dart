import 'package:path/path.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/core/database/database_constants.dart';
import 'package:phsar_note/core/database/tables/app_settings_table.dart';
import 'package:phsar_note/core/database/tables/categories_table.dart';
import 'package:phsar_note/core/database/tables/markets_table.dart';
import 'package:phsar_note/core/database/tables/price_records_table.dart';
import 'package:phsar_note/core/database/tables/products_table.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._internal();

  static final AppDatabase instance = AppDatabase._internal();

  Future<Database>? _databaseFuture;

  Future<Database> get database => _databaseFuture ??= _open();

  Future<void> initializeDatabase() async {
    await database;
  }

  Future<Database> _open() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, DatabaseConstants.databaseName);

    return openDatabase(
      path,
      version: DatabaseConstants.databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seedDefaults(db);
        await db.execute(CategoriesTable.createUniqueSystemNameIndexQuery);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await _migrateLegacySettings(db);
        }

        if (oldVersion < 4) {
          await db.update(
            AppSettingsTable.tableName,
            {AppSettingsTable.columnStableAfterDays: 30},
            where: '${AppSettingsTable.columnStableAfterDays} <= 0',
          );
        }

        if (oldVersion < 6) {
          await _migrateCoreTablesToV6(db);
          await _createSchema(db);
          await _seedDefaults(db);
        }

        if (oldVersion < 7) {
          await _seedDefaults(db);
        }

        if (oldVersion < 8) {
          if (!await _columnExists(
            db,
            ProductsTable.tableName,
            ProductsTable.columnFavoriteSortOrder,
          )) {
            await db.execute(
              'ALTER TABLE ${ProductsTable.tableName} '
              'ADD COLUMN ${ProductsTable.columnFavoriteSortOrder} INTEGER',
            );
          }
          final favorites = await db.query(
            ProductsTable.tableName,
            columns: [ProductsTable.columnId],
            where: '${ProductsTable.columnIsFavorite} = 1',
            orderBy: '${ProductsTable.columnName} COLLATE NOCASE ASC',
          );
          for (var index = 0; index < favorites.length; index++) {
            await db.update(
              ProductsTable.tableName,
              {ProductsTable.columnFavoriteSortOrder: index},
              where: '${ProductsTable.columnId} = ?',
              whereArgs: [favorites[index][ProductsTable.columnId]],
            );
          }
          await db.execute(ProductsTable.createFavoriteIndexQuery);
        }

        if (oldVersion < 9) {
          await _seedDefaults(db);
        }

        if (oldVersion < 10) {
          await _seedDefaults(db);
          await _migrateSystemCategoryKeys(db);
        }

        if (oldVersion < 11) {
          await _deduplicateSystemCategories(db);
          await db.execute(CategoriesTable.createUniqueSystemNameIndexQuery);
        }
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute(AppSettingsTable.createTableQuery);
    await db.execute(CategoriesTable.createTableQuery);
    await db.execute(ProductsTable.createTableQuery);
    await db.execute(MarketsTable.createTableQuery);
    await db.execute(PriceRecordsTable.createTableQuery);

    await db.execute(CategoriesTable.createActiveIndexQuery);
    await db.execute(ProductsTable.createCategoryIndexQuery);
    await db.execute(ProductsTable.createFavoriteIndexQuery);
    await db.execute(MarketsTable.createActiveIndexQuery);
    await db.execute(MarketsTable.createFavoriteIndexQuery);
    await db.execute(PriceRecordsTable.createProductHistoryIndexQuery);
    await db.execute(PriceRecordsTable.createMarketLatestIndexQuery);
    await db.execute(PriceRecordsTable.createComparisonIndexQuery);
  }

  Future<void> _seedDefaults(Database db) async {
    await db.insert(AppSettingsTable.tableName, {
      AppSettingsTable.columnId: AppSettingsTable.singletonId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    const categories = [
      (
        '10000000-0000-4000-8000-000000000001',
        LocaleKeys.vegetables,
        'vegetables',
        '#43A96B',
      ),
      (
        '10000000-0000-4000-8000-000000000002',
        LocaleKeys.meat,
        'meat',
        '#E25C5C',
      ),
      (
        '10000000-0000-4000-8000-000000000003',
        LocaleKeys.grains,
        'grains',
        '#2F9B62',
      ),
      (
        '10000000-0000-4000-8000-000000000004',
        LocaleKeys.diary,
        'dairy',
        '#D3A11D',
      ),
      (
        '10000000-0000-4000-8000-000000000005',
        LocaleKeys.eggs,
        'eggs',
        '#D3A11D',
      ),
      (
        '10000000-0000-4000-8000-000000000006',
        LocaleKeys.pantry,
        'pantry',
        '#D3A11D',
      ),
      (
        '10000000-0000-4000-8000-000000000008',
        LocaleKeys.fruits,
        'fruits',
        '#E98C3A',
      ),
      (
        '10000000-0000-4000-8000-000000000009',
        LocaleKeys.seafood,
        'seafood',
        '#3B91C8',
      ),
      (
        '10000000-0000-4000-8000-000000000010',
        LocaleKeys.beverages,
        'beverages',
        '#6A82C9',
      ),
      (
        '10000000-0000-4000-8000-000000000011',
        LocaleKeys.bakery,
        'bakery',
        '#B67A45',
      ),
      (
        '10000000-0000-4000-8000-000000000007',
        LocaleKeys.others,
        'generic_product',
        '#607085',
      ),
    ];
    final now = DateTime.now().millisecondsSinceEpoch;

    for (var index = 0; index < categories.length; index++) {
      final category = categories[index];
      await db.rawInsert(
        '''
        INSERT INTO ${CategoriesTable.tableName} (
          ${CategoriesTable.columnId},
          ${CategoriesTable.columnName},
          ${CategoriesTable.columnIconKey},
          ${CategoriesTable.columnColorHex},
          ${CategoriesTable.columnSortOrder},
          ${CategoriesTable.columnIsSystem},
          ${CategoriesTable.columnCreatedAt},
          ${CategoriesTable.columnUpdatedAt}
        )
        SELECT ?, ?, ?, ?, ?, 1, ?, ?
        WHERE NOT EXISTS (
          SELECT 1 FROM ${CategoriesTable.tableName}
          WHERE ${CategoriesTable.columnId} = ?
        )
        ''',
        [
          category.$1,
          category.$2,
          category.$3,
          category.$4,
          index,
          now,
          now,
          category.$1,
        ],
      );
      await db.update(
        CategoriesTable.tableName,
        {
          CategoriesTable.columnName: category.$2,
          CategoriesTable.columnIconKey: category.$3,
          CategoriesTable.columnColorHex: category.$4,
          CategoriesTable.columnSortOrder: index,
          CategoriesTable.columnIsSystem: 1,
          CategoriesTable.columnUpdatedAt: now,
        },
        where: '${CategoriesTable.columnId} = ?',
        whereArgs: [category.$1],
      );
    }
  }

  Future<void> _migrateLegacySettings(Database db) async {
    if (!await _tableExists(db, AppSettingsTable.tableName)) {
      return;
    }

    const oldTableName = '${AppSettingsTable.tableName}_legacy';
    final oldRows = await db.query(
      AppSettingsTable.tableName,
      orderBy: '${AppSettingsTable.columnId} DESC',
      limit: 1,
    );

    await db.execute(
      'ALTER TABLE ${AppSettingsTable.tableName} RENAME TO $oldTableName',
    );
    await db.execute(AppSettingsTable.createTableQuery);

    if (oldRows.isNotEmpty) {
      final oldRow = oldRows.first;
      final oldStableAfterDays =
          (oldRow[AppSettingsTable.columnStableAfterDays] as num?)?.toInt();
      final values = <String, Object?>{
        AppSettingsTable.columnId: AppSettingsTable.singletonId,
        AppSettingsTable.columnLanguageCode:
            oldRow[AppSettingsTable.columnLanguageCode] ?? 'en',
        AppSettingsTable.columnDefaultCurrencyCode:
            oldRow[AppSettingsTable.columnDefaultCurrencyCode] ?? 'USD',
        AppSettingsTable.columnThemeMode:
            oldRow[AppSettingsTable.columnThemeMode] ?? 'light',
        AppSettingsTable.columnStableAfterDays:
            oldStableAfterDays == null || oldStableAfterDays <= 0
            ? 30
            : oldStableAfterDays,
        if (oldRow[AppSettingsTable.columnCreatedAt] != null)
          AppSettingsTable.columnCreatedAt:
              oldRow[AppSettingsTable.columnCreatedAt],
        if (oldRow[AppSettingsTable.columnUpdatedAt] != null)
          AppSettingsTable.columnUpdatedAt:
              oldRow[AppSettingsTable.columnUpdatedAt],
      };
      await db.insert(AppSettingsTable.tableName, values);
    }

    await db.execute('DROP TABLE $oldTableName');
  }

  Future<void> _migrateSystemCategoryKeys(Database db) async {
    final categories = await db.query(
      CategoriesTable.tableName,
      columns: [
        CategoriesTable.columnId,
        CategoriesTable.columnName,
        CategoriesTable.columnIsSystem,
      ],
      where: '${CategoriesTable.columnIsSystem} = 1',
    );
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final category in categories) {
      final name = (category[CategoriesTable.columnName] as String)
          .trim()
          .toLowerCase();
      final key = switch (name) {
        'vegetables' => LocaleKeys.vegetables,
        'meat' => LocaleKeys.meat,
        'grains' => LocaleKeys.grains,
        'dairy' || 'diary' => LocaleKeys.diary,
        'eggs' => LocaleKeys.eggs,
        'pantry' => LocaleKeys.pantry,
        'fruits' => LocaleKeys.fruits,
        'other' || 'others' => LocaleKeys.others,
        'seafood' => LocaleKeys.seafood,
        'beverages' => LocaleKeys.beverages,
        'bakery' => LocaleKeys.bakery,
        _ => null,
      };
      if (key == null) continue;
      await db.update(
        CategoriesTable.tableName,
        {CategoriesTable.columnName: key, CategoriesTable.columnUpdatedAt: now},
        where: '${CategoriesTable.columnId} = ?',
        whereArgs: [category[CategoriesTable.columnId]],
      );
    }
  }

  Future<void> _deduplicateSystemCategories(Database db) async {
    final rows = await db.query(
      CategoriesTable.tableName,
      columns: [
        CategoriesTable.columnId,
        CategoriesTable.columnName,
        CategoriesTable.columnIsSystem,
      ],
      where: '${CategoriesTable.columnIsSystem} = 1',
      orderBy: '${CategoriesTable.columnSortOrder} ASC',
    );
    final grouped = <String, List<Map<String, Object?>>>{};
    for (final row in rows) {
      final name = (row[CategoriesTable.columnName] as String)
          .trim()
          .toLowerCase();
      grouped.putIfAbsent(name, () => []).add(row);
    }

    for (final duplicates in grouped.values.where(
      (items) => items.length > 1,
    )) {
      final canonical = duplicates.firstWhere(
        (row) => (row[CategoriesTable.columnId] as String).startsWith(
          '10000000-0000-4000-8000-',
        ),
        orElse: () => duplicates.first,
      );
      final canonicalId = canonical[CategoriesTable.columnId] as String;
      for (final duplicate in duplicates) {
        final duplicateId = duplicate[CategoriesTable.columnId] as String;
        if (duplicateId == canonicalId) continue;
        await db.update(
          ProductsTable.tableName,
          {ProductsTable.columnCategoryId: canonicalId},
          where: '${ProductsTable.columnCategoryId} = ?',
          whereArgs: [duplicateId],
        );
        await db.delete(
          CategoriesTable.tableName,
          where: '${CategoriesTable.columnId} = ?',
          whereArgs: [duplicateId],
        );
      }
    }
  }

  Future<void> _migrateCoreTablesToV6(Database db) async {
    final hasCategories = await _tableExists(db, CategoriesTable.tableName);
    final hasProducts = await _tableExists(db, ProductsTable.tableName);
    final hasMarkets = await _tableExists(db, MarketsTable.tableName);
    final hasPrices = await _tableExists(db, PriceRecordsTable.tableName);
    if (!hasCategories && !hasProducts && !hasMarkets && !hasPrices) return;

    const oldCategories = 'categories_v5';
    const oldProducts = 'products_v5';
    const oldMarkets = 'markets_v5';
    const oldPrices = 'price_records_v5';
    final now = DateTime.now().millisecondsSinceEpoch;

    if (hasPrices) {
      await db.execute('ALTER TABLE price_records RENAME TO $oldPrices');
    }
    if (hasProducts) {
      await db.execute('ALTER TABLE products RENAME TO $oldProducts');
    }
    if (hasMarkets) {
      await db.execute('ALTER TABLE markets RENAME TO $oldMarkets');
    }
    if (hasCategories) {
      await db.execute('ALTER TABLE categories RENAME TO $oldCategories');
    }

    await db.execute(CategoriesTable.createTableQuery);
    await db.execute(ProductsTable.createTableQuery);
    await db.execute(MarketsTable.createTableQuery);
    await db.execute(PriceRecordsTable.createTableQuery);

    String epoch(String column) =>
        "COALESCE(CASE WHEN typeof($column) = 'integer' THEN $column "
        "ELSE CAST(strftime('%s', $column) AS INTEGER) * 1000 END, $now)";

    if (hasCategories) {
      await db.execute('''
        INSERT INTO categories
        SELECT CAST(id AS TEXT), name, icon_key, color_hex, sort_order,
          is_system, is_archived, ${epoch('created_at')}, ${epoch('updated_at')}
        FROM $oldCategories
      ''');
    }
    if (hasProducts) {
      await db.execute('''
        INSERT INTO products (
          id, category_id, name, default_unit_code, icon_key, image_path, note,
          is_favorite, is_archived, created_at, updated_at
        )
        SELECT CAST(id AS TEXT), CAST(category_id AS TEXT), name,
          default_unit_code, icon_key, NULL, note, is_favorite, is_archived,
          ${epoch('created_at')}, ${epoch('updated_at')}
        FROM $oldProducts
      ''');
    }
    if (hasMarkets) {
      await db.execute('''
        INSERT INTO markets (
          id, name, address, latitude, longitude, note, is_favorite,
          is_archived, created_at, updated_at
        )
        SELECT CAST(id AS TEXT), name, address, NULL, NULL, note, is_favorite,
          is_archived, ${epoch('created_at')}, ${epoch('updated_at')}
        FROM $oldMarkets
      ''');
    }
    if (hasPrices) {
      await db.execute('''
        INSERT INTO price_records (
          id, product_id, market_id, price_minor, currency_code,
          quantity_value, unit_code, normalized_quantity,
          normalized_unit_code, normalized_price_minor, seller_name, note,
          photo_path, recorded_at, created_at, updated_at
        )
        SELECT CAST(id AS TEXT), CAST(product_id AS TEXT), CAST(market_id AS TEXT),
          price_minor, currency_code, quantity, unit_code,
          CASE lower(unit_code)
            WHEN 'g' THEN quantity / 1000.0
            WHEN 'ml' THEN quantity / 1000.0
            WHEN 'dozen' THEN quantity * 12.0
            ELSE quantity
          END,
          CASE lower(unit_code)
            WHEN 'g' THEN 'kg'
            WHEN 'ml' THEN 'l'
            WHEN 'dozen' THEN 'item'
            WHEN 'pc' THEN 'item'
            WHEN 'piece' THEN 'item'
            ELSE lower(unit_code)
          END,
          MAX(1, CAST(ROUND(price_minor / CASE lower(unit_code)
            WHEN 'g' THEN quantity / 1000.0
            WHEN 'ml' THEN quantity / 1000.0
            WHEN 'dozen' THEN quantity * 12.0
            ELSE quantity
          END) AS INTEGER)),
          seller_name, note,
          image_path, ${epoch('recorded_at')}, ${epoch('created_at')},
          ${epoch('updated_at')}
        FROM $oldPrices
      ''');
    }

    if (hasPrices) await db.execute('DROP TABLE $oldPrices');
    if (hasProducts) await db.execute('DROP TABLE $oldProducts');
    if (hasMarkets) await db.execute('DROP TABLE $oldMarkets');
    if (hasCategories) await db.execute('DROP TABLE $oldCategories');
  }

  Future<bool> _tableExists(Database db, String tableName) async {
    final result = await db.query(
      'sqlite_master',
      columns: ['name'],
      where: 'type = ? AND name = ?',
      whereArgs: ['table', tableName],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<bool> _columnExists(
    Database db,
    String tableName,
    String columnName,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($tableName)');
    return columns.any((column) => column['name'] == columnName);
  }

  Future<void> closeDatabaseConnection() async {
    final databaseFuture = _databaseFuture;
    if (databaseFuture == null) {
      return;
    }

    final db = await databaseFuture;
    await db.close();
    _databaseFuture = null;
  }
}
