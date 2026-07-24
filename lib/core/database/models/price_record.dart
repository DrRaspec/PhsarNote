import 'package:phsar_note/core/database/tables/price_records_table.dart';

class PriceRecord {
  const PriceRecord({
    this.id,
    required this.productId,
    required this.marketId,
    required this.priceMinor,
    required this.currencyCode,
    required this.quantity,
    required this.unitCode,
    required this.normalizedPriceMinor,
    required this.normalizedUnitCode,
    this.sellerName,
    this.note,
    this.imagePath,
    required this.recordedAt,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final int productId;
  final int marketId;

  /// Price in the currency's smallest unit (USD cents; whole KHR).
  final int priceMinor;
  final String currencyCode;
  final double quantity;
  final String unitCode;

  /// Price scaled to the product's default quantity for fast comparison.
  final int normalizedPriceMinor;
  final String normalizedUnitCode;

  final String? sellerName;
  final String? note;
  final String? imagePath;
  final DateTime recordedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static int normalizePrice({
    required int priceMinor,
    required double enteredQuantity,
    required double productDefaultQuantity,
  }) {
    if (priceMinor <= 0 ||
        enteredQuantity <= 0 ||
        productDefaultQuantity <= 0) {
      throw ArgumentError('Price and quantities must be greater than zero.');
    }

    return (priceMinor * productDefaultQuantity / enteredQuantity).round();
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) PriceRecordsTable.columnId: id,
      PriceRecordsTable.columnProductId: productId,
      PriceRecordsTable.columnMarketId: marketId,
      PriceRecordsTable.columnPriceMinor: priceMinor,
      PriceRecordsTable.columnCurrencyCode: currencyCode.toUpperCase(),
      PriceRecordsTable.columnQuantity: quantity,
      PriceRecordsTable.columnUnitCode: unitCode,
      PriceRecordsTable.columnNormalizedPriceMinor: normalizedPriceMinor,
      PriceRecordsTable.columnNormalizedUnitCode: normalizedUnitCode,
      PriceRecordsTable.columnSellerName: _trimmedOrNull(sellerName),
      PriceRecordsTable.columnNote: _trimmedOrNull(note),
      PriceRecordsTable.columnImagePath: imagePath,
      PriceRecordsTable.columnRecordedAt: recordedAt.toUtc().toIso8601String(),
      if (createdAt != null)
        PriceRecordsTable.columnCreatedAt: createdAt!.toUtc().toIso8601String(),
      if (updatedAt != null)
        PriceRecordsTable.columnUpdatedAt: updatedAt!.toUtc().toIso8601String(),
    };
  }

  factory PriceRecord.fromMap(Map<String, Object?> map) {
    return PriceRecord(
      id: (map[PriceRecordsTable.columnId] as num).toInt(),
      productId: (map[PriceRecordsTable.columnProductId] as num).toInt(),
      marketId: (map[PriceRecordsTable.columnMarketId] as num).toInt(),
      priceMinor: (map[PriceRecordsTable.columnPriceMinor] as num).toInt(),
      currencyCode: map[PriceRecordsTable.columnCurrencyCode] as String,
      quantity: (map[PriceRecordsTable.columnQuantity] as num).toDouble(),
      unitCode: map[PriceRecordsTable.columnUnitCode] as String,
      normalizedPriceMinor:
          (map[PriceRecordsTable.columnNormalizedPriceMinor] as num).toInt(),
      normalizedUnitCode:
          map[PriceRecordsTable.columnNormalizedUnitCode] as String,
      sellerName: map[PriceRecordsTable.columnSellerName] as String?,
      note: map[PriceRecordsTable.columnNote] as String?,
      imagePath: map[PriceRecordsTable.columnImagePath] as String?,
      recordedAt:
          _parseDateTime(map[PriceRecordsTable.columnRecordedAt]) ??
          (throw const FormatException('Invalid price record date.')),
      createdAt: _parseDateTime(map[PriceRecordsTable.columnCreatedAt]),
      updatedAt: _parseDateTime(map[PriceRecordsTable.columnUpdatedAt]),
    );
  }

  static String? _trimmedOrNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    final formatted = value.replaceFirst(' ', 'T');
    final hasTimezone =
        formatted.endsWith('Z') ||
        RegExp(r'[+-]\d{2}:\d{2}$').hasMatch(formatted);
    return DateTime.tryParse(hasTimezone ? formatted : '${formatted}Z');
  }
}
