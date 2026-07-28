import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/database/tables/categories_table.dart';
import 'package:uuid/uuid.dart';

class CategoryDao {
  static const _uuid = Uuid();
  Future<List<Category>> getCategories({bool includeArchived = false}) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      CategoriesTable.tableName,
      where: includeArchived ? null : '${CategoriesTable.columnIsArchived} = 0',
      orderBy:
          '${CategoriesTable.columnSortOrder} ASC, '
          '${CategoriesTable.columnName} COLLATE NOCASE ASC',
    );
    return maps.map(Category.fromMap).toList();
  }

  Future<Category?> getCategoryById(String id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      CategoriesTable.tableName,
      where: '${CategoriesTable.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : Category.fromMap(maps.first);
  }

  Future<String> insertCategory(Category category) async {
    final db = await AppDatabase.instance.database;
    final id = category.id ?? _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(CategoriesTable.tableName, {
      ...category.toMap(),
      CategoriesTable.columnId: id,
      CategoriesTable.columnCreatedAt:
          category.createdAt?.millisecondsSinceEpoch ?? now,
      CategoriesTable.columnUpdatedAt:
          category.updatedAt?.millisecondsSinceEpoch ?? now,
    });
    return id;
  }

  Future<bool> updateCategory(Category category) async {
    final id = category.id;
    if (id == null) {
      throw ArgumentError('A category ID is required for updates.');
    }

    final db = await AppDatabase.instance.database;
    final values = category.toMap()
      ..remove(CategoriesTable.columnId)
      ..[CategoriesTable.columnUpdatedAt] =
          DateTime.now().millisecondsSinceEpoch;
    final updatedRows = await db.update(
      CategoriesTable.tableName,
      values,
      where: '${CategoriesTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }

  Future<bool> archiveCategory(String id, {bool archived = true}) async {
    final db = await AppDatabase.instance.database;
    final updatedRows = await db.update(
      CategoriesTable.tableName,
      {
        CategoriesTable.columnIsArchived: archived ? 1 : 0,
        CategoriesTable.columnUpdatedAt: DateTime.now().millisecondsSinceEpoch,
      },
      where: '${CategoriesTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }
}
