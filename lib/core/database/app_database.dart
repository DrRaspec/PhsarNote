import 'package:path/path.dart';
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
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await _migrateLegacySettings(db);
        }

        if (oldVersion < 4) {
          await _createSchema(db);
          await _addDefaultUnitQuantityIfMissing(db);
          await db.update(
            AppSettingsTable.tableName,
            {AppSettingsTable.columnStableAfterDays: 30},
            where: '${AppSettingsTable.columnStableAfterDays} <= 0',
          );
          await _seedDefaults(db);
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

    final batch = db.batch();
    const categories = [
      ('Vegetables', 'vegetables', '#43A96B'),
      ('Meat', 'meat', '#E25C5C'),
      ('Grains', 'grains', '#2F9B62'),
      ('Dairy', 'dairy', '#D3A11D'),
      ('Eggs', 'eggs', '#D3A11D'),
      ('Pantry', 'pantry', '#D3A11D'),
      ('Other', 'generic_product', '#607085'),
    ];

    for (var index = 0; index < categories.length; index++) {
      final category = categories[index];
      batch.insert(CategoriesTable.tableName, {
        CategoriesTable.columnName: category.$1,
        CategoriesTable.columnIconKey: category.$2,
        CategoriesTable.columnColorHex: category.$3,
        CategoriesTable.columnSortOrder: index,
        CategoriesTable.columnIsSystem: 1,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    await batch.commit(noResult: true);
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

  Future<void> _addDefaultUnitQuantityIfMissing(Database db) async {
    if (!await _columnExists(
      db,
      ProductsTable.tableName,
      ProductsTable.columnDefaultUnitQuantity,
    )) {
      await db.execute('''
        ALTER TABLE ${ProductsTable.tableName}
        ADD COLUMN ${ProductsTable.columnDefaultUnitQuantity}
          REAL NOT NULL DEFAULT 1
          CHECK (${ProductsTable.columnDefaultUnitQuantity} > 0)
        ''');
    }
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
    if (!await _tableExists(db, tableName)) {
      return false;
    }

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
