import 'package:phsar_note/core/database/tables/categories_table.dart';

class Category {
  const Category({
    this.id,
    required this.name,
    this.iconKey,
    this.colorHex,
    this.sortOrder = 0,
    this.isSystem = false,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String name;
  final String? iconKey;
  final String? colorHex;
  final int sortOrder;
  final bool isSystem;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() => {
    if (id != null) CategoriesTable.columnId: id,
    CategoriesTable.columnName: name.trim(),
    CategoriesTable.columnIconKey: iconKey,
    CategoriesTable.columnColorHex: colorHex,
    CategoriesTable.columnSortOrder: sortOrder,
    CategoriesTable.columnIsSystem: isSystem ? 1 : 0,
    CategoriesTable.columnIsArchived: isArchived ? 1 : 0,
    if (createdAt != null)
      CategoriesTable.columnCreatedAt: createdAt!.millisecondsSinceEpoch,
    if (updatedAt != null)
      CategoriesTable.columnUpdatedAt: updatedAt!.millisecondsSinceEpoch,
  };

  factory Category.fromMap(Map<String, Object?> map) => Category(
    id: map[CategoriesTable.columnId] as String,
    name: map[CategoriesTable.columnName] as String,
    iconKey: map[CategoriesTable.columnIconKey] as String?,
    colorHex: map[CategoriesTable.columnColorHex] as String?,
    sortOrder: (map[CategoriesTable.columnSortOrder] as num).toInt(),
    isSystem: (map[CategoriesTable.columnIsSystem] as num).toInt() == 1,
    isArchived: (map[CategoriesTable.columnIsArchived] as num).toInt() == 1,
    createdAt: _date(map[CategoriesTable.columnCreatedAt]),
    updatedAt: _date(map[CategoriesTable.columnUpdatedAt]),
  );

  static DateTime _date(Object? value) =>
      DateTime.fromMillisecondsSinceEpoch((value as num).toInt());
}
