import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/database/tables/products_table.dart';
import 'package:uuid/uuid.dart';

class ProductDao {
  static const _uuid = Uuid();
  Future<List<Product>> getProducts({
    String? search,
    String? categoryId,
    bool favoritesOnly = false,
    bool includeArchived = false,
    int? limit,
    int? offset,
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
      clauses.add('${ProductsTable.columnName} LIKE ? COLLATE NOCASE');
      arguments.add('%$normalizedSearch%');
    }

    final maps = await db.query(
      ProductsTable.tableName,
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy:
          '${ProductsTable.columnIsFavorite} DESC, '
          '${ProductsTable.columnFavoriteSortOrder} ASC, '
          '${ProductsTable.columnName} COLLATE NOCASE ASC, '
          '${ProductsTable.columnId} ASC',
      limit: limit,
      offset: offset,
    );
    return maps.map(Product.fromMap).toList();
  }

  Future<Product?> getProductById(String id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      ProductsTable.tableName,
      where: '${ProductsTable.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : Product.fromMap(maps.first);
  }

  Future<String> insertProduct(Product product) async {
    final db = await AppDatabase.instance.database;
    final id = product.id ?? _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(ProductsTable.tableName, {
      ...product.toMap(),
      ProductsTable.columnId: id,
      ProductsTable.columnCreatedAt:
          product.createdAt?.millisecondsSinceEpoch ?? now,
      ProductsTable.columnUpdatedAt:
          product.updatedAt?.millisecondsSinceEpoch ?? now,
    });
    return id;
  }

  Future<bool> updateProduct(Product product) async {
    final id = product.id;
    if (id == null) {
      throw ArgumentError('A product ID is required for updates.');
    }

    final db = await AppDatabase.instance.database;
    final values = product.toMap()
      ..remove(ProductsTable.columnId)
      ..[ProductsTable.columnUpdatedAt] = DateTime.now().millisecondsSinceEpoch;
    final updatedRows = await db.update(
      ProductsTable.tableName,
      values,
      where: '${ProductsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }

  Future<bool> setFavorite(String id, {required bool favorite}) async {
    final db = await AppDatabase.instance.database;
    int? sortOrder;
    if (favorite) {
      final result = await db.rawQuery(
        'SELECT COALESCE(MAX(${ProductsTable.columnFavoriteSortOrder}), -1) + 1 '
        'AS next_order FROM ${ProductsTable.tableName}',
      );
      sortOrder = (result.first['next_order'] as num).toInt();
    }
    final updatedRows = await db.update(
      ProductsTable.tableName,
      {
        ProductsTable.columnIsFavorite: favorite ? 1 : 0,
        ProductsTable.columnFavoriteSortOrder: sortOrder,
        ProductsTable.columnUpdatedAt: DateTime.now().millisecondsSinceEpoch,
      },
      where: '${ProductsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }

  Future<void> reorderFavorites(List<String> orderedIds) async {
    final db = await AppDatabase.instance.database;
    await db.transaction((transaction) async {
      for (var index = 0; index < orderedIds.length; index++) {
        await transaction.update(
          ProductsTable.tableName,
          {ProductsTable.columnFavoriteSortOrder: index},
          where:
              '${ProductsTable.columnId} = ? AND '
              '${ProductsTable.columnIsFavorite} = 1',
          whereArgs: [orderedIds[index]],
        );
      }
    });
  }

  Future<bool> archiveProduct(String id, {bool archived = true}) async {
    return _updateFlag(
      id,
      column: ProductsTable.columnIsArchived,
      value: archived,
    );
  }

  Future<bool> _updateFlag(
    String id, {
    required String column,
    required bool value,
  }) async {
    final db = await AppDatabase.instance.database;
    final updatedRows = await db.update(
      ProductsTable.tableName,
      {
        column: value ? 1 : 0,
        ProductsTable.columnUpdatedAt: DateTime.now().millisecondsSinceEpoch,
      },
      where: '${ProductsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }
}
