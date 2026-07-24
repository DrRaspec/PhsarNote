import 'package:phsar_note/core/database/tables/categories_table.dart';

class Category {
  const Category({
    this.id,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    this.sortOrder = 0,
    this.isSystem = false,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String name;
  final String iconKey;
  final String colorHex;
  final int sortOrder;
  final bool isSystem;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() {
    return {
      if (id != null) CategoriesTable.columnId: id,
      CategoriesTable.columnName: name.trim(),
      CategoriesTable.columnIconKey: iconKey,
      CategoriesTable.columnColorHex: colorHex,
      CategoriesTable.columnSortOrder: sortOrder,
      CategoriesTable.columnIsSystem: isSystem ? 1 : 0,
      CategoriesTable.columnIsArchived: isArchived ? 1 : 0,
      if (createdAt != null)
        CategoriesTable.columnCreatedAt: createdAt!.toUtc().toIso8601String(),
      if (updatedAt != null)
        CategoriesTable.columnUpdatedAt: updatedAt!.toUtc().toIso8601String(),
    };
  }

  factory Category.fromMap(Map<String, Object?> map) {
    return Category(
      id: (map[CategoriesTable.columnId] as num).toInt(),
      name: map[CategoriesTable.columnName] as String,
      iconKey: map[CategoriesTable.columnIconKey] as String,
      colorHex: map[CategoriesTable.columnColorHex] as String,
      sortOrder: (map[CategoriesTable.columnSortOrder] as num).toInt(),
      isSystem: (map[CategoriesTable.columnIsSystem] as num).toInt() == 1,
      isArchived: (map[CategoriesTable.columnIsArchived] as num).toInt() == 1,
      createdAt: _parseDateTime(map[CategoriesTable.columnCreatedAt]),
      updatedAt: _parseDateTime(map[CategoriesTable.columnUpdatedAt]),
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    final formatted = value.replaceFirst(' ', 'T');
    return DateTime.tryParse(
      formatted.endsWith('Z') ? formatted : '${formatted}Z',
    );
  }
}
