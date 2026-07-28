import 'dart:convert';
import 'dart:typed_data';

import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/database/tables/app_settings_table.dart';
import 'package:phsar_note/core/database/tables/categories_table.dart';
import 'package:phsar_note/core/database/tables/markets_table.dart';
import 'package:phsar_note/core/database/tables/price_records_table.dart';
import 'package:phsar_note/core/database/tables/products_table.dart';
import 'package:sqflite/sqflite.dart';

class DataBackupService {
  static const format = 'phsar_note_backup';
  static const version = 1;

  Future<Uint8List> createBackup() async {
    final db = await AppDatabase.instance.database;
    final backup = <String, Object?>{
      'format': format,
      'version': version,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': {
        AppSettingsTable.tableName: await db.query(AppSettingsTable.tableName),
        CategoriesTable.tableName: await db.query(CategoriesTable.tableName),
        ProductsTable.tableName: await db.query(ProductsTable.tableName),
        MarketsTable.tableName: await db.query(MarketsTable.tableName),
        PriceRecordsTable.tableName: await db.query(
          PriceRecordsTable.tableName,
        ),
      },
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(backup)));
  }

  Future<void> restoreBackup(Uint8List bytes) async {
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != format ||
        decoded['version'] != version ||
        decoded['tables'] is! Map<String, dynamic>) {
      throw const FormatException('Unsupported PhsarNote backup file.');
    }

    final tables = decoded['tables'] as Map<String, dynamic>;
    final settings = _rows(tables, AppSettingsTable.tableName);
    final categories = _rows(tables, CategoriesTable.tableName);
    final products = _rows(tables, ProductsTable.tableName);
    final markets = _rows(tables, MarketsTable.tableName);
    final priceRecords = _rows(tables, PriceRecordsTable.tableName);
    if (settings.length != 1) {
      throw const FormatException('The backup must contain app settings.');
    }

    final db = await AppDatabase.instance.database;
    await db.transaction((transaction) async {
      await transaction.delete(PriceRecordsTable.tableName);
      await transaction.delete(ProductsTable.tableName);
      await transaction.delete(MarketsTable.tableName);
      await transaction.delete(CategoriesTable.tableName);
      await transaction.delete(AppSettingsTable.tableName);

      await _insertRows(transaction, AppSettingsTable.tableName, settings);
      await _insertRows(transaction, CategoriesTable.tableName, categories);
      await _insertRows(transaction, MarketsTable.tableName, markets);
      await _insertRows(transaction, ProductsTable.tableName, products);
      await _insertRows(transaction, PriceRecordsTable.tableName, priceRecords);
    });
  }

  List<Map<String, Object?>> _rows(
    Map<String, dynamic> tables,
    String tableName,
  ) {
    final value = tables[tableName];
    if (value is! List) {
      throw FormatException('Backup table "$tableName" is missing.');
    }
    return value.map((row) {
      if (row is! Map<String, dynamic>) {
        throw FormatException('Backup table "$tableName" is invalid.');
      }
      return Map<String, Object?>.from(row);
    }).toList();
  }

  Future<void> _insertRows(
    Transaction transaction,
    String tableName,
    List<Map<String, Object?>> rows,
  ) async {
    for (final row in rows) {
      await transaction.insert(tableName, row);
    }
  }
}
