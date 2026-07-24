import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/core/database/tables/markets_table.dart';

class MarketDao {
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
        'OR ${MarketsTable.columnArea} LIKE ? COLLATE NOCASE '
        'OR ${MarketsTable.columnAddress} LIKE ? COLLATE NOCASE)',
      );
      arguments
        ..add('%$normalizedSearch%')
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

  Future<Market?> getMarketById(int id) async {
    final db = await AppDatabase.instance.database;
    final maps = await db.query(
      MarketsTable.tableName,
      where: '${MarketsTable.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return maps.isEmpty ? null : Market.fromMap(maps.first);
  }

  Future<int> insertMarket(Market market) async {
    final db = await AppDatabase.instance.database;
    final values = market.toMap()..remove(MarketsTable.columnId);
    return db.insert(MarketsTable.tableName, values);
  }

  Future<bool> updateMarket(Market market) async {
    final id = market.id;
    if (id == null) {
      throw ArgumentError('A market ID is required for updates.');
    }

    final db = await AppDatabase.instance.database;
    final values = market.toMap()
      ..remove(MarketsTable.columnId)
      ..[MarketsTable.columnUpdatedAt] = DateTime.now()
          .toUtc()
          .toIso8601String();
    final updatedRows = await db.update(
      MarketsTable.tableName,
      values,
      where: '${MarketsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }

  Future<bool> setFavorite(int id, {required bool favorite}) async {
    return _updateFlag(
      id,
      column: MarketsTable.columnIsFavorite,
      value: favorite,
    );
  }

  Future<bool> archiveMarket(int id, {bool archived = true}) async {
    return _updateFlag(
      id,
      column: MarketsTable.columnIsArchived,
      value: archived,
    );
  }

  Future<bool> _updateFlag(
    int id, {
    required String column,
    required bool value,
  }) async {
    final db = await AppDatabase.instance.database;
    final updatedRows = await db.update(
      MarketsTable.tableName,
      {
        column: value ? 1 : 0,
        MarketsTable.columnUpdatedAt: DateTime.now().toUtc().toIso8601String(),
      },
      where: '${MarketsTable.columnId} = ?',
      whereArgs: [id],
    );
    return updatedRows == 1;
  }
}
