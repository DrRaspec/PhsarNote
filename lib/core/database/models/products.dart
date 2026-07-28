import 'package:phsar_note/core/database/tables/products_table.dart';

class Product {
  const Product({
    this.id,
    this.categoryId,
    required this.name,
    required this.defaultUnitCode,
    this.iconKey,
    this.imagePath,
    this.note,
    this.isFavorite = false,
    this.favoriteSortOrder,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String? categoryId;
  final String name;
  final String defaultUnitCode;
  final String? iconKey;
  final String? imagePath;
  final String? note;
  final bool isFavorite;
  final int? favoriteSortOrder;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() => {
    if (id != null) ProductsTable.columnId: id,
    ProductsTable.columnCategoryId: categoryId,
    ProductsTable.columnName: name.trim(),
    ProductsTable.columnDefaultUnitCode: defaultUnitCode,
    ProductsTable.columnIconKey: iconKey,
    ProductsTable.columnImagePath: imagePath,
    ProductsTable.columnNote: _trimmed(note),
    ProductsTable.columnIsFavorite: isFavorite ? 1 : 0,
    ProductsTable.columnFavoriteSortOrder: favoriteSortOrder,
    ProductsTable.columnIsArchived: isArchived ? 1 : 0,
    if (createdAt != null)
      ProductsTable.columnCreatedAt: createdAt!.millisecondsSinceEpoch,
    if (updatedAt != null)
      ProductsTable.columnUpdatedAt: updatedAt!.millisecondsSinceEpoch,
  };

  factory Product.fromMap(Map<String, Object?> map) => Product(
    id: map[ProductsTable.columnId] as String,
    categoryId: map[ProductsTable.columnCategoryId] as String?,
    name: map[ProductsTable.columnName] as String,
    defaultUnitCode: map[ProductsTable.columnDefaultUnitCode] as String,
    iconKey: map[ProductsTable.columnIconKey] as String?,
    imagePath: map[ProductsTable.columnImagePath] as String?,
    note: map[ProductsTable.columnNote] as String?,
    isFavorite: (map[ProductsTable.columnIsFavorite] as num).toInt() == 1,
    favoriteSortOrder: (map[ProductsTable.columnFavoriteSortOrder] as num?)
        ?.toInt(),
    isArchived: (map[ProductsTable.columnIsArchived] as num).toInt() == 1,
    createdAt: _date(map[ProductsTable.columnCreatedAt]),
    updatedAt: _date(map[ProductsTable.columnUpdatedAt]),
  );

  static String? _trimmed(String? value) {
    final result = value?.trim();
    return result == null || result.isEmpty ? null : result;
  }

  static DateTime _date(Object? value) =>
      DateTime.fromMillisecondsSinceEpoch((value as num).toInt());
}
