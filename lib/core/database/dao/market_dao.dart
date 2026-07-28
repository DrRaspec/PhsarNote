import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/core/database/tables/markets_table.dart';
import 'package:uuid/uuid.dart';

class MarketDao {
  static const _uuid = Uuid();
  Future<List<Market>> getMarkets({
    String? search,
    bool favoritesOnly = false,
    bool includeArchived = false,
  }) async {
    final db = await AppDatabase.instance.database;
    final clauses = <String>[];
    final arguments = <Object?>[];

    if (!includeArchived) {
      clauses.add('${MarketsTable.columnIsArchived} = 0');
    }
    if (favoritesOnly) {
      clauses.add('${MarketsTable.columnIsFavorite} = 1');
    }
    final normalizedSearch = search?.trim();
    if (normalizedSearch != null && normalizedSearch.isNotEmpty) {
      clauses.add(
        '(${MarketsTable.columnName} LIKE ? COLLATE NOCASE '
        'OR ${MarketsTable.columnAddress} LIKE ? COLLATE NOCASE)',
      );
      arguments
        ..add('%$normalizedSearch%')
        ..add('%$normalizedSearch%');
    }

    final maps = await db.query(
      MarketsTable.tableName,
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy:
          '${MarketsTable.columnIsFavorite} DESC, '
          '${MarketsTable.columnName} COLLATE NOCASE ASC',
    );
    return maps.map(Market.fromMap).toList();
  }

  Future<Market?> getMarketById(String id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      MarketsTable.tableName,
      where: '${MarketsTable.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : Market.fromMap(maps.first);
  }

  Future<String> insertMarket(Market market) async {
    final db = await AppDatabase.instance.database;
    final id = market.id ?? _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(MarketsTable.tableName, {
      ...market.toMap(),
      MarketsTable.columnId: id,
      MarketsTable.columnCreatedAt:
          market.createdAt?.millisecondsSinceEpoch ?? now,
      MarketsTable.columnUpdatedAt:
          market.updatedAt?.millisecondsSinceEpoch ?? now,
    });
    return id;
  }

  Future<bool> updateMarket(Market market) async {
    final id = market.id;
    if (id == null) {
      throw ArgumentError('A market ID is required for updates.');
    }

    final db = await AppDatabase.instance.database;
    final values = market.toMap()
      ..remove(MarketsTable.columnId)
      ..[MarketsTable.columnUpdatedAt] = DateTime.now().millisecondsSinceEpoch;
    final updatedRows = await db.update(
      MarketsTable.tableName,
      values,
      where: '${MarketsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }

  Future<bool> setFavorite(String id, {required bool favorite}) async {
    return _updateFlag(
      id,
      column: MarketsTable.columnIsFavorite,
      value: favorite,
    );
  }

  Future<bool> archiveMarket(String id, {bool archived = true}) async {
    return _updateFlag(
      id,
      column: MarketsTable.columnIsArchived,
      value: archived,
    );
  }

  Future<bool> _updateFlag(
    String id, {
    required String column,
    required bool value,
  }) async {
    final db = await AppDatabase.instance.database;
    final updatedRows = await db.update(
      MarketsTable.tableName,
      {
        column: value ? 1 : 0,
        MarketsTable.columnUpdatedAt: DateTime.now().millisecondsSinceEpoch,
      },
      where: '${MarketsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }
}
