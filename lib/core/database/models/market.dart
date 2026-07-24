import 'package:phsar_note/core/database/tables/markets_table.dart';

class Market {
  const Market({
    this.id,
    required this.name,
    this.area,
    this.address,
    this.sellerInfo,
    this.note,
    this.iconKey,
    this.isFavorite = false,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String name;
  final String? area;
  final String? address;
  final String? sellerInfo;
  final String? note;
  final String? iconKey;
  final bool isFavorite;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() {
    return {
      if (id != null) MarketsTable.columnId: id,
      MarketsTable.columnName: name.trim(),
      MarketsTable.columnArea: _trimmedOrNull(area),
      MarketsTable.columnAddress: _trimmedOrNull(address),
      MarketsTable.columnSellerInfo: _trimmedOrNull(sellerInfo),
      MarketsTable.columnNote: _trimmedOrNull(note),
      MarketsTable.columnIconKey: iconKey,
      MarketsTable.columnIsFavorite: isFavorite ? 1 : 0,
      MarketsTable.columnIsArchived: isArchived ? 1 : 0,
      if (createdAt != null)
        MarketsTable.columnCreatedAt: createdAt!.toUtc().toIso8601String(),
      if (updatedAt != null)
        MarketsTable.columnUpdatedAt: updatedAt!.toUtc().toIso8601String(),
    };
  }

  factory Market.fromMap(Map<String, Object?> map) {
    return Market(
      id: (map[MarketsTable.columnId] as num).toInt(),
      name: map[MarketsTable.columnName] as String,
      area: map[MarketsTable.columnArea] as String?,
      address: map[MarketsTable.columnAddress] as String?,
      sellerInfo: map[MarketsTable.columnSellerInfo] as String?,
      note: map[MarketsTable.columnNote] as String?,
      iconKey: map[MarketsTable.columnIconKey] as String?,
      isFavorite: (map[MarketsTable.columnIsFavorite] as num).toInt() == 1,
      isArchived: (map[MarketsTable.columnIsArchived] as num).toInt() == 1,
      createdAt: _parseDateTime(map[MarketsTable.columnCreatedAt]),
      updatedAt: _parseDateTime(map[MarketsTable.columnUpdatedAt]),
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
    return DateTime.tryParse(
      formatted.endsWith('Z') ? formatted : '${formatted}Z',
    );
  }
}
