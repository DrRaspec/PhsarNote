import 'package:phsar_note/core/database/tables/markets_table.dart';

class Market {
  const Market({
    this.id,
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.note,
    this.isFavorite = false,
    this.isArchived = false,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? note;
  final bool isFavorite;
  final bool isArchived;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() => {
    if (id != null) MarketsTable.columnId: id,
    MarketsTable.columnName: name.trim(),
    MarketsTable.columnAddress: _trimmed(address),
    MarketsTable.columnLatitude: latitude,
    MarketsTable.columnLongitude: longitude,
    MarketsTable.columnNote: _trimmed(note),
    MarketsTable.columnIsFavorite: isFavorite ? 1 : 0,
    MarketsTable.columnIsArchived: isArchived ? 1 : 0,
    if (createdAt != null)
      MarketsTable.columnCreatedAt: createdAt!.millisecondsSinceEpoch,
    if (updatedAt != null)
      MarketsTable.columnUpdatedAt: updatedAt!.millisecondsSinceEpoch,
  };

  factory Market.fromMap(Map<String, Object?> map) => Market(
    id: map[MarketsTable.columnId] as String,
    name: map[MarketsTable.columnName] as String,
    address: map[MarketsTable.columnAddress] as String?,
    latitude: (map[MarketsTable.columnLatitude] as num?)?.toDouble(),
    longitude: (map[MarketsTable.columnLongitude] as num?)?.toDouble(),
    note: map[MarketsTable.columnNote] as String?,
    isFavorite: (map[MarketsTable.columnIsFavorite] as num).toInt() == 1,
    isArchived: (map[MarketsTable.columnIsArchived] as num).toInt() == 1,
    createdAt: _date(map[MarketsTable.columnCreatedAt]),
    updatedAt: _date(map[MarketsTable.columnUpdatedAt]),
  );

  static String? _trimmed(String? value) {
    final result = value?.trim();
    return result == null || result.isEmpty ? null : result;
  }

  static DateTime _date(Object? value) =>
      DateTime.fromMillisecondsSinceEpoch((value as num).toInt());
}
