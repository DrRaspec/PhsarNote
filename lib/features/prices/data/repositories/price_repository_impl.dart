import 'package:phsar_note/core/database/dao/price_record_dao.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';

class PriceRepositoryImpl implements PriceRepository {
  PriceRepositoryImpl(this._dao);

  final PriceRecordDao _dao;

  @override
  Future<int> countRecords({DateTime? from, DateTime? to}) =>
      _dao.countRecords(from: from, to: to);

  @override
  Future<List<PriceRecord>> getRecords({DateTime? from, DateTime? to}) =>
      _dao.getRecords(from: from, to: to);

  @override
  Future<List<PriceRecord>> getRecentRecords({int limit = 1000}) =>
      _dao.getRecentRecords(limit: limit);

  @override
  Future<String> insertPriceRecord(PriceRecord record) =>
      _dao.insertPriceRecord(record);

  @override
  Future<PriceRecord?> getPriceRecordById(String id) =>
      _dao.getPriceRecordById(id);

  @override
  Future<List<PriceRecord>> getProductHistory(
    String productId, {
    DateTime? from,
    DateTime? to,
    int? limit,
  }) => _dao.getProductHistory(productId, from: from, to: to, limit: limit);

  @override
  Future<List<PriceRecord>> getMarketHistory(
    String marketId, {
    DateTime? from,
    DateTime? to,
    int? limit,
  }) => _dao.getMarketHistory(marketId, from: from, to: to, limit: limit);

  @override
  Future<PriceRecord?> getLatestProductPrice(String productId) =>
      _dao.getLatestProductPrice(productId);

  @override
  Future<List<PriceRecord>> compareLatestPrices({
    required String productId,
    required String currencyCode,
    required String normalizedUnitCode,
  }) => _dao.compareLatestPrices(
    productId: productId,
    currencyCode: currencyCode,
    normalizedUnitCode: normalizedUnitCode,
  );

  @override
  Future<bool> updatePriceRecord(PriceRecord record) =>
      _dao.updatePriceRecord(record);

  @override
  Future<bool> deletePriceRecord(String id) => _dao.deletePriceRecord(id);
}
