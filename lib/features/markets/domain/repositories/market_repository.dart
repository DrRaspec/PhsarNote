import 'package:phsar_note/core/database/models/market.dart';

abstract interface class MarketRepository {
  Future<List<Market>> getMarkets({
    String? search,
    bool favoritesOnly = false,
    bool includeArchived = false,
  });

  Future<Market?> getMarketById(String id);
  Future<String> insertMarket(Market market);
  Future<bool> updateMarket(Market market);
  Future<bool> setFavorite(String id, {required bool favorite});
  Future<bool> archiveMarket(String id, {bool archived = true});
}
