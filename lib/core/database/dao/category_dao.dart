import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/database/tables/categories_table.dart';

class CategoryDao {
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

  Future<Category?> getCategoryById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      CategoriesTable.tableName,
      where: '${CategoriesTable.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : Category.fromMap(maps.first);
  }

  Future<int> insertCategory(Category category) async {
    final db = await AppDatabase.instance.database;
    final values = category.toMap()..remove(CategoriesTable.columnId);
    return db.insert(CategoriesTable.tableName, values);
  }

  Future<bool> updateCategory(Category category) async {
    final id = category.id;
    if (id == null) {
      throw ArgumentError('A category ID is required for updates.');
    }

    final db = await AppDatabase.instance.database;
    final values = category.toMap()
      ..remove(CategoriesTable.columnId)
      ..[CategoriesTable.columnUpdatedAt] = DateTime.now()
          .toUtc()
          .toIso8601String();
    final updatedRows = await db.update(
      CategoriesTable.tableName,
      values,
      where: '${CategoriesTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }

  Future<bool> archiveCategory(int id, {bool archived = true}) async {
    final db = await AppDatabase.instance.database;
    final updatedRows = await db.update(
      CategoriesTable.tableName,
      {
        CategoriesTable.columnIsArchived: archived ? 1 : 0,
        CategoriesTable.columnUpdatedAt: DateTime.now()
            .toUtc()
            .toIso8601String(),
      },
      where: '${CategoriesTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }
}
