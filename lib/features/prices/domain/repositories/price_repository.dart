import 'package:phsar_note/core/database/models/price_record.dart';

abstract interface class PriceRepository {
  Future<int> countRecords({DateTime? from, DateTime? to});
  Future<List<PriceRecord>> getRecords({DateTime? from, DateTime? to});
  Future<List<PriceRecord>> getRecentRecords({int limit = 1000});
  Future<String> insertPriceRecord(PriceRecord record);
  Future<PriceRecord?> getPriceRecordById(String id);
  Future<List<PriceRecord>> getProductHistory(
    String productId, {
    DateTime? from,
    DateTime? to,
    int? limit,
  });
  Future<List<PriceRecord>> getMarketHistory(
    String marketId, {
    DateTime? from,
    DateTime? to,
    int? limit,
  });
  Future<PriceRecord?> getLatestProductPrice(String productId);
  Future<List<PriceRecord>> compareLatestPrices({
    required String productId,
    required String currencyCode,
    required String normalizedUnitCode,
  });
  Future<bool> updatePriceRecord(PriceRecord record);
  Future<bool> deletePriceRecord(String id);
}
