import 'package:phsar_note/core/database/tables/products_table.dart';

class Product {
  const Product({
    this.id,
    this.categoryId,
    required this.name,
    this.description,
    this.brand,
    this.variant,
    this.countryOfOrigin,
    this.barcode,
    required this.defaultUnitCode,
    this.defaultUnitQuantity = 1,
    this.iconKey,
    this.imagePath,
    this.note,
    this.isFavorite = false,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final int? categoryId;

  final String name;
  final String? description;
  final String? brand;
  final String? variant;
  final String? countryOfOrigin;
  final String? barcode;

  final String defaultUnitCode;
  final double defaultUnitQuantity;
  final String? iconKey;
  final String? imagePath;
  final String? note;

  final bool isFavorite;
  final bool isArchived;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() {
    return {
      if (id != null) ProductsTable.columnId: id,

      ProductsTable.columnCategoryId: categoryId,
      ProductsTable.columnName: name.trim(),
      ProductsTable.columnDescription: description?.trim(),
      ProductsTable.columnBrand: brand?.trim(),
      ProductsTable.columnVariant: variant?.trim(),
      ProductsTable.columnCountryOfOrigin: countryOfOrigin?.trim(),
      ProductsTable.columnBarcode: barcode?.trim(),
      ProductsTable.columnDefaultUnitCode: defaultUnitCode,
      ProductsTable.columnDefaultUnitQuantity: defaultUnitQuantity,
      ProductsTable.columnIconKey: iconKey,
      ProductsTable.columnImagePath: imagePath,
      ProductsTable.columnNote: note?.trim(),
      ProductsTable.columnIsFavorite: isFavorite ? 1 : 0,
      ProductsTable.columnIsArchived: isArchived ? 1 : 0,

      if (createdAt != null)
        ProductsTable.columnCreatedAt: createdAt!.toUtc().toIso8601String(),

      if (updatedAt != null)
        ProductsTable.columnUpdatedAt: updatedAt!.toUtc().toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: (map[ProductsTable.columnId] as num).toInt(),
      categoryId: (map[ProductsTable.columnCategoryId] as num?)?.toInt(),
      name: map[ProductsTable.columnName] as String,
      description: map[ProductsTable.columnDescription] as String?,
      brand: map[ProductsTable.columnBrand] as String?,
      variant: map[ProductsTable.columnVariant] as String?,
      countryOfOrigin: map[ProductsTable.columnCountryOfOrigin] as String?,
      barcode: map[ProductsTable.columnBarcode] as String?,
      defaultUnitCode: map[ProductsTable.columnDefaultUnitCode] as String,
      defaultUnitQuantity:
          (map[ProductsTable.columnDefaultUnitQuantity] as num?)?.toDouble() ??
          1,
      iconKey: map[ProductsTable.columnIconKey] as String?,
      imagePath: map[ProductsTable.columnImagePath] as String?,
      note: map[ProductsTable.columnNote] as String?,
      isFavorite: (map[ProductsTable.columnIsFavorite] as num).toInt() == 1,
      isArchived: (map[ProductsTable.columnIsArchived] as num).toInt() == 1,
      createdAt: _parseDateTime(map[ProductsTable.columnCreatedAt]),
      updatedAt: _parseDateTime(map[ProductsTable.columnUpdatedAt]),
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) return null;

    final formatted = value.replaceFirst(' ', 'T');

    final includesTimezone =
        formatted.endsWith('Z') ||
        RegExp(r'[+-]\d{2}:\d{2}$').hasMatch(formatted);

    return DateTime.tryParse(includesTimezone ? formatted : '${formatted}Z');
  }
}
