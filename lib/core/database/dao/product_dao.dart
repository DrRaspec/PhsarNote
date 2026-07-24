import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/database/tables/products_table.dart';

class ProductDao {
  Future<List<Product>> getProducts({
    String? search,
    int? categoryId,
    bool favoritesOnly = false,
    bool includeArchived = false,
  }) async {
    final db = await AppDatabase.instance.database;
    final clauses = <String>[];
    final arguments = <Object?>[];

    if (!includeArchived) {
      clauses.add('${ProductsTable.columnIsArchived} = 0');
    }
    if (categoryId != null) {
      clauses.add('${ProductsTable.columnCategoryId} = ?');
      arguments.add(categoryId);
    }
    if (favoritesOnly) {
      clauses.add('${ProductsTable.columnIsFavorite} = 1');
    }
    final normalizedSearch = search?.trim();
    if (normalizedSearch != null && normalizedSearch.isNotEmpty) {
      clauses.add(
        '(${ProductsTable.columnName} LIKE ? COLLATE NOCASE '
        'OR ${ProductsTable.columnBarcode} LIKE ? COLLATE NOCASE)',
      );
      arguments
        ..add('%$normalizedSearch%')
        ..add('%$normalizedSearch%');
    }

    final maps = await db.query(
      ProductsTable.tableName,
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy: '${ProductsTable.columnName} COLLATE NOCASE ASC',
    );
    return maps.map(Product.fromMap).toList();
  }

  Future<Product?> getProductById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      ProductsTable.tableName,
      where: '${ProductsTable.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : Product.fromMap(maps.first);
  }

  Future<int> insertProduct(Product product) async {
    final db = await AppDatabase.instance.database;
    final values = product.toMap()..remove(ProductsTable.columnId);
    return db.insert(ProductsTable.tableName, values);
  }

  Future<bool> updateProduct(Product product) async {
    final id = product.id;
    if (id == null) {
      throw ArgumentError('A product ID is required for updates.');
    }

    final db = await AppDatabase.instance.database;
    final values = product.toMap()
      ..remove(ProductsTable.columnId)
      ..[ProductsTable.columnUpdatedAt] = DateTime.now()
          .toUtc()
          .toIso8601String();
    final updatedRows = await db.update(
      ProductsTable.tableName,
      values,
      where: '${ProductsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }

  Future<bool> setFavorite(int id, {required bool favorite}) async {
    return _updateFlag(
      id,
      column: ProductsTable.columnIsFavorite,
      value: favorite,
    );
  }

  Future<bool> archiveProduct(int id, {bool archived = true}) async {
    return _updateFlag(
      id,
      column: ProductsTable.columnIsArchived,
      value: archived,
    );
  }

  Future<bool> _updateFlag(
    int id, {
    required String column,
    required bool value,
  }) async {
    final db = await AppDatabase.instance.database;
    final updatedRows = await db.update(
      ProductsTable.tableName,
      {
        column: value ? 1 : 0,
        ProductsTable.columnUpdatedAt: DateTime.now().toUtc().toIso8601String(),
      },
      where: '${ProductsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }
}
