import 'package:phsar_note/core/database/tables/price_records_table.dart';

class PriceRecord {
  const PriceRecord({
    this.id,
    required this.productId,
    required this.marketId,
    required this.priceMinor,
    required this.currencyCode,
    required this.quantityValue,
    required this.unitCode,
    required this.normalizedQuantity,
    required this.normalizedUnitCode,
    required this.normalizedPriceMinor,
    this.sellerName,
    this.note,
    this.photoPath,
    required this.recordedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String productId;
  final String marketId;
  final int priceMinor;
  final String currencyCode;
  final double quantityValue;
  final String unitCode;
  final double normalizedQuantity;
  final String normalizedUnitCode;
  final int normalizedPriceMinor;
  final String? sellerName;
  final String? note;
  final String? photoPath;
  final DateTime recordedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static NormalizedQuantity normalizeQuantity(double quantity, String unit) {
    if (quantity <= 0) throw ArgumentError.value(quantity, 'quantity');
    return switch (unit.toLowerCase()) {
      'g' => NormalizedQuantity(quantity / 1000, 'kg'),
      'ml' => NormalizedQuantity(quantity / 1000, 'l'),
      'dozen' => NormalizedQuantity(quantity * 12, 'item'),
      'pc' || 'piece' => NormalizedQuantity(quantity, 'item'),
      _ => NormalizedQuantity(quantity, unit.toLowerCase()),
    };
  }

  static int normalizePrice({
    required int priceMinor,
    required double normalizedQuantity,
  }) {
    if (priceMinor <= 0 || normalizedQuantity <= 0) {
      throw ArgumentError('Price and quantity must be greater than zero.');
    }
    return (priceMinor / normalizedQuantity).round();
  }

  Map<String, Object?> toMap() => {
    if (id != null) PriceRecordsTable.columnId: id,
    PriceRecordsTable.columnProductId: productId,
    PriceRecordsTable.columnMarketId: marketId,
    PriceRecordsTable.columnPriceMinor: priceMinor,
    PriceRecordsTable.columnCurrencyCode: currencyCode.toUpperCase(),
    PriceRecordsTable.columnQuantityValue: quantityValue,
    PriceRecordsTable.columnUnitCode: unitCode,
    PriceRecordsTable.columnNormalizedQuantity: normalizedQuantity,
    PriceRecordsTable.columnNormalizedUnitCode: normalizedUnitCode,
    PriceRecordsTable.columnNormalizedPriceMinor: normalizedPriceMinor,
    PriceRecordsTable.columnSellerName: _trimmed(sellerName),
    PriceRecordsTable.columnNote: _trimmed(note),
    PriceRecordsTable.columnPhotoPath: photoPath,
    PriceRecordsTable.columnRecordedAt: recordedAt.millisecondsSinceEpoch,
    if (createdAt != null)
      PriceRecordsTable.columnCreatedAt: createdAt!.millisecondsSinceEpoch,
    if (updatedAt != null)
      PriceRecordsTable.columnUpdatedAt: updatedAt!.millisecondsSinceEpoch,
  };

  factory PriceRecord.fromMap(Map<String, Object?> map) => PriceRecord(
    id: map[PriceRecordsTable.columnId] as String,
    productId: map[PriceRecordsTable.columnProductId] as String,
    marketId: map[PriceRecordsTable.columnMarketId] as String,
    priceMinor: (map[PriceRecordsTable.columnPriceMinor] as num).toInt(),
    currencyCode: map[PriceRecordsTable.columnCurrencyCode] as String,
    quantityValue: (map[PriceRecordsTable.columnQuantityValue] as num)
        .toDouble(),
    unitCode: map[PriceRecordsTable.columnUnitCode] as String,
    normalizedQuantity: (map[PriceRecordsTable.columnNormalizedQuantity] as num)
        .toDouble(),
    normalizedUnitCode:
        map[PriceRecordsTable.columnNormalizedUnitCode] as String,
    normalizedPriceMinor:
        (map[PriceRecordsTable.columnNormalizedPriceMinor] as num).toInt(),
    sellerName: map[PriceRecordsTable.columnSellerName] as String?,
    note: map[PriceRecordsTable.columnNote] as String?,
    photoPath: map[PriceRecordsTable.columnPhotoPath] as String?,
    recordedAt: _date(map[PriceRecordsTable.columnRecordedAt])!,
    createdAt: _date(map[PriceRecordsTable.columnCreatedAt]),
    updatedAt: _date(map[PriceRecordsTable.columnUpdatedAt]),
  );

  static String? _trimmed(String? value) {
    final result = value?.trim();
    return result == null || result.isEmpty ? null : result;
  }

  static DateTime? _date(Object? value) => value == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(
          (value as num).toInt(),
          isUtc: true,
        );
}

class NormalizedQuantity {
  const NormalizedQuantity(this.value, this.unitCode);
  final double value;
  final String unitCode;
}
