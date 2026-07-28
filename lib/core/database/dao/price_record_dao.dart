import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/tables/price_records_table.dart';
import 'package:uuid/uuid.dart';

class PriceRecordDao {
  static const _uuid = Uuid();
  Future<int> countRecords({DateTime? from, DateTime? to}) async {
    final clauses = <String>[];
    final arguments = <Object?>[];
    _addDateRange(clauses, arguments, from: from, to: to);
    final db = await AppDatabase.instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM ${PriceRecordsTable.tableName}'
      '${clauses.isEmpty ? '' : ' WHERE ${clauses.join(' AND ')}'}',
      arguments,
    );
    return (result.first['count'] as num).toInt();
  }

  Future<List<PriceRecord>> getRecentRecords({int limit = 1000}) async {
    return getRecords(limit: limit);
  }

  Future<List<PriceRecord>> getRecords({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final clauses = <String>[];
    final arguments = <Object?>[];
    _addDateRange(clauses, arguments, from: from, to: to);
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      PriceRecordsTable.tableName,
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy:
          '${PriceRecordsTable.columnRecordedAt} DESC, '
          '${PriceRecordsTable.columnId} DESC',
      limit: limit,
    );
    return maps.map(PriceRecord.fromMap).toList();
  }

  Future<String> insertPriceRecord(PriceRecord record) async {
    final db = await AppDatabase.instance.database;
    final id = record.id ?? _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(PriceRecordsTable.tableName, {
      ...record.toMap(),
      PriceRecordsTable.columnId: id,
      PriceRecordsTable.columnCreatedAt:
          record.createdAt?.millisecondsSinceEpoch ?? now,
      PriceRecordsTable.columnUpdatedAt:
          record.updatedAt?.millisecondsSinceEpoch ?? now,
    });
    return id;
  }

  Future<PriceRecord?> getPriceRecordById(String id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      PriceRecordsTable.tableName,
      where: '${PriceRecordsTable.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : PriceRecord.fromMap(maps.first);
  }

  Future<List<PriceRecord>> getProductHistory(
    String productId, {
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final clauses = ['${PriceRecordsTable.columnProductId} = ?'];
    final arguments = <Object?>[productId];
    _addDateRange(clauses, arguments, from: from, to: to);

    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      PriceRecordsTable.tableName,
      where: clauses.join(' AND '),
      whereArgs: arguments,
      orderBy:
          '${PriceRecordsTable.columnRecordedAt} DESC, '
          '${PriceRecordsTable.columnId} DESC',
      limit: limit,
    );
    return maps.map(PriceRecord.fromMap).toList();
  }

  Future<List<PriceRecord>> getMarketHistory(
    String marketId, {
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final clauses = ['${PriceRecordsTable.columnMarketId} = ?'];
    final arguments = <Object?>[marketId];
    _addDateRange(clauses, arguments, from: from, to: to);

    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      PriceRecordsTable.tableName,
      where: clauses.join(' AND '),
      whereArgs: arguments,
      orderBy:
          '${PriceRecordsTable.columnRecordedAt} DESC, '
          '${PriceRecordsTable.columnId} DESC',
      limit: limit,
    );
    return maps.map(PriceRecord.fromMap).toList();
  }

  Future<PriceRecord?> getLatestProductPrice(String productId) async {
    final records = await getProductHistory(productId, limit: 1);
    return records.isEmpty ? null : records.first;
  }

  Future<List<PriceRecord>> compareLatestPrices({
    required String productId,
    required String currencyCode,
    required String normalizedUnitCode,
  }) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.rawQuery(
      '''
      SELECT current.*
      FROM ${PriceRecordsTable.tableName} AS current
      WHERE current.${PriceRecordsTable.columnProductId} = ?
        AND current.${PriceRecordsTable.columnCurrencyCode} = ?
        AND current.${PriceRecordsTable.columnNormalizedUnitCode} = ?
        AND current.${PriceRecordsTable.columnId} = (
          SELECT candidate.${PriceRecordsTable.columnId}
          FROM ${PriceRecordsTable.tableName} AS candidate
          WHERE candidate.${PriceRecordsTable.columnProductId} =
                  current.${PriceRecordsTable.columnProductId}
            AND candidate.${PriceRecordsTable.columnMarketId} =
                  current.${PriceRecordsTable.columnMarketId}
            AND candidate.${PriceRecordsTable.columnCurrencyCode} =
                  current.${PriceRecordsTable.columnCurrencyCode}
            AND candidate.${PriceRecordsTable.columnNormalizedUnitCode} =
                  current.${PriceRecordsTable.columnNormalizedUnitCode}
          ORDER BY
            candidate.${PriceRecordsTable.columnRecordedAt} DESC,
            candidate.${PriceRecordsTable.columnId} DESC
          LIMIT 1
        )
      ORDER BY current.${PriceRecordsTable.columnNormalizedPriceMinor} ASC
      ''',
      [productId, currencyCode.toUpperCase(), normalizedUnitCode],
    );
    return maps.map(PriceRecord.fromMap).toList();
  }

  Future<bool> updatePriceRecord(PriceRecord record) async {
    final id = record.id;
    if (id == null) {
      throw ArgumentError('A price record ID is required for updates.');
    }

    final db = await AppDatabase.instance.database;
    final values = record.toMap()
      ..remove(PriceRecordsTable.columnId)
      ..[PriceRecordsTable.columnUpdatedAt] =
          DateTime.now().millisecondsSinceEpoch;
    final updatedRows = await db.update(
      PriceRecordsTable.tableName,
      values,
      where: '${PriceRecordsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }

  Future<bool> deletePriceRecord(String id) async {
    final db = await AppDatabase.instance.database;
    final deletedRows = await db.delete(
      PriceRecordsTable.tableName,
      where: '${PriceRecordsTable.columnId} = ?',
      whereArgs: [id],
    );
    return deletedRows == 1;
  }

  void _addDateRange(
    List<String> clauses,
    List<Object?> arguments, {
    DateTime? from,
    DateTime? to,
  }) {
    if (from != null) {
      clauses.add('${PriceRecordsTable.columnRecordedAt} >= ?');
      arguments.add(from.millisecondsSinceEpoch);
    }
    if (to != null) {
      clauses.add('${PriceRecordsTable.columnRecordedAt} < ?');
      arguments.add(to.millisecondsSinceEpoch);
    }
  }
}
