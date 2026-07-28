import 'package:phsar_note/core/database/dao/market_dao.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl(this._dao);

  final MarketDao _dao;

  @override
  Future<List<Market>> getMarkets({
    String? search,
    bool favoritesOnly = false,
    bool includeArchived = false,
  }) {
    return _dao.getMarkets(
      search: search,
      favoritesOnly: favoritesOnly,
      includeArchived: includeArchived,
    );
  }

  @override
  Future<Market?> getMarketById(String id) => _dao.getMarketById(id);

  @override
  Future<String> insertMarket(Market market) => _dao.insertMarket(market);

  @override
  Future<bool> updateMarket(Market market) => _dao.updateMarket(market);

  @override
  Future<bool> setFavorite(String id, {required bool favorite}) =>
      _dao.setFavorite(id, favorite: favorite);

  @override
  Future<bool> archiveMarket(String id, {bool archived = true}) =>
      _dao.archiveMarket(id, archived: archived);
}
