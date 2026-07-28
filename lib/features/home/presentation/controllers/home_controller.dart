import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';

class HomeController extends GetxController {
  HomeController(
    this._productRepository,
    this._marketRepository,
    this._priceRepository,
  );

  final ProductRepository _productRepository;
  final MarketRepository _marketRepository;
  final PriceRepository _priceRepository;

  final isLoading = true.obs;
  final errorMessage = RxnString();
  final hasPriceData = false.obs;
  final todayActivityCount = 0.obs;
  final todayActivities = <HomeActivity>[].obs;
  final increases = <HomePriceMovement>[].obs;
  final decreases = <HomePriceMovement>[].obs;
  final favorites = <HomeFavoritePrice>[].obs;
  final allProducts = <Product>[].obs;
  final cheapestMarket = Rxn<HomeCheapestMarket>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final results = await Future.wait([
        _productRepository.getProducts(),
        _marketRepository.getMarkets(),
        _priceRepository.getRecentRecords(),
        _priceRepository.getRecords(
          from: start,
          to: start.add(const Duration(days: 1)),
        ),
        _priceRepository.countRecords(
          from: start,
          to: start.add(const Duration(days: 1)),
        ),
      ]);

      final products = results[0] as List<Product>;
      final markets = results[1] as List<Market>;
      final records = results[2] as List<PriceRecord>;
      final todayRecords = results[3] as List<PriceRecord>;
      todayActivityCount.value = results[4] as int;
      hasPriceData.value = records.isNotEmpty;

      final productsById = {
        for (final product in products) product.id!: product,
      };
      final marketsById = <String, Market>{
        for (final market in markets) market.id!: market,
      };
      allProducts.assignAll(products);
      _buildTodayActivities(todayRecords, productsById, marketsById);
      _buildMovements(productsById, records);
      _buildFavorites(products, records);
      _findCheapestMarket(start, records, marketsById);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void _buildMovements(
    Map<String, Product> products,
    List<PriceRecord> records,
  ) {
    final grouped = <String, Map<String, List<PriceRecord>>>{};
    for (final record in records) {
      grouped
          .putIfAbsent(record.productId, () => {})
          .putIfAbsent(record.marketId, () => [])
          .add(record);
    }

    final movements = <HomePriceMovement>[];
    for (final productEntry in grouped.entries) {
      final product = products[productEntry.key];
      if (product == null) continue;

      final currentByUnit = <String, List<int>>{};
      final previousByUnit = <String, List<int>>{};
      for (final marketRecords in productEntry.value.values) {
        if (marketRecords.length < 2) continue;
        final latest = marketRecords[0];
        final earlier = marketRecords[1];
        if (latest.currencyCode != earlier.currencyCode ||
            latest.normalizedUnitCode != earlier.normalizedUnitCode) {
          continue;
        }
        final key = '${latest.currencyCode}|${latest.normalizedUnitCode}';
        currentByUnit
            .putIfAbsent(key, () => [])
            .add(latest.normalizedPriceMinor);
        previousByUnit
            .putIfAbsent(key, () => [])
            .add(earlier.normalizedPriceMinor);
      }
      if (currentByUnit.isEmpty) continue;
      final comparisonKey = currentByUnit.keys.reduce(
        (a, b) => currentByUnit[a]!.length >= currentByUnit[b]!.length ? a : b,
      );
      final current = currentByUnit[comparisonKey]!;
      final previous = previousByUnit[comparisonKey]!;
      final parts = comparisonKey.split('|');

      final currentAverage = current.reduce((a, b) => a + b) / current.length;
      final previousAverage =
          previous.reduce((a, b) => a + b) / previous.length;
      final difference = (currentAverage - previousAverage).round();
      if (difference == 0) continue;
      movements.add(
        HomePriceMovement(
          product: product,
          differenceMinor: difference,
          percentage: difference / previousAverage * 100,
          currencyCode: parts[0],
          unitCode: parts[1],
        ),
      );
    }

    increases.assignAll(
      movements.where((item) => item.differenceMinor > 0).toList()
        ..sort((a, b) => b.percentage.abs().compareTo(a.percentage.abs())),
    );
    decreases.assignAll(
      movements.where((item) => item.differenceMinor < 0).toList()
        ..sort((a, b) => b.percentage.abs().compareTo(a.percentage.abs())),
    );
  }

  void _buildFavorites(List<Product> products, List<PriceRecord> records) {
    final latestByProduct = <String, PriceRecord>{};
    for (final record in records) {
      latestByProduct.putIfAbsent(record.productId, () => record);
    }
    favorites.assignAll(
      products
          .where((product) => product.isFavorite && product.id != null)
          .map(
            (product) => HomeFavoritePrice(
              product: product,
              price: latestByProduct[product.id],
            ),
          ),
    );
  }

  void _findCheapestMarket(
    DateTime start,
    List<PriceRecord> records,
    Map<String, Market> markets,
  ) {
    final end = start.add(const Duration(days: 1));
    final today = records
        .where(
          (record) =>
              !record.recordedAt.toLocal().isBefore(start) &&
              record.recordedAt.toLocal().isBefore(end),
        )
        .toList();
    final byProduct = <String, Map<String, PriceRecord>>{};
    for (final record in today) {
      final comparisonKey =
          '${record.marketId}|${record.currencyCode}|'
          '${record.normalizedUnitCode}';
      byProduct
          .putIfAbsent(record.productId, () => {})
          .putIfAbsent(comparisonKey, () => record);
    }
    final wins = <String, int>{};
    var comparableProducts = 0;
    for (final productRecordsByKey in byProduct.values) {
      final groupedByUnit = <String, List<PriceRecord>>{};
      for (final record in productRecordsByKey.values) {
        groupedByUnit
            .putIfAbsent(
              '${record.currencyCode}|${record.normalizedUnitCode}',
              () => [],
            )
            .add(record);
      }
      final comparison = groupedByUnit.values
          .where(
            (items) => items.map((item) => item.marketId).toSet().length >= 2,
          )
          .fold<List<PriceRecord>>(
            const [],
            (best, items) => items.length > best.length ? items : best,
          );
      if (comparison.length < 2) continue;
      comparableProducts++;
      comparison.sort(
        (a, b) => a.normalizedPriceMinor.compareTo(b.normalizedPriceMinor),
      );
      wins.update(
        comparison.first.marketId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    if (wins.isEmpty) {
      cheapestMarket.value = null;
      return;
    }
    final winner = wins.entries.reduce((a, b) => a.value >= b.value ? a : b);
    final market = markets[winner.key];
    cheapestMarket.value = market == null
        ? null
        : HomeCheapestMarket(
            market: market,
            wins: winner.value,
            comparableProducts: comparableProducts,
          );
  }

  void _buildTodayActivities(
    List<PriceRecord> records,
    Map<String, Product> products,
    Map<String, Market> markets,
  ) {
    todayActivities.assignAll(
      records.map(
        (record) => HomeActivity(
          record: record,
          product: products[record.productId],
          market: markets[record.marketId],
        ),
      ),
    );
  }

  Future<void> openProduct(Product product) async {
    final id = product.id;
    if (id == null) return;
    await Get.toNamed(AppRoutes.productDetails, arguments: id);
    await load();
  }

  Future<void> openMarket(Market market) async {
    final id = market.id;
    if (id == null) return;
    await Get.toNamed(AppRoutes.marketDetails, arguments: id);
    await load();
  }

  Future<void> toggleFavorite(Product product) async {
    final id = product.id;
    if (id == null) return;
    await _productRepository.setFavorite(id, favorite: !product.isFavorite);
    await load();
  }

  Future<void> reorderFavorites(int oldIndex, int newIndex) async {
    final ordered = favorites.map((item) => item.product).toList();
    final item = ordered.removeAt(oldIndex);
    ordered.insert(newIndex, item);
    await _productRepository.reorderFavorites(
      ordered.map((product) => product.id!).toList(),
    );
    await load();
  }
}

class HomePriceMovement {
  const HomePriceMovement({
    required this.product,
    required this.differenceMinor,
    required this.percentage,
    required this.currencyCode,
    required this.unitCode,
  });

  final Product product;
  final int differenceMinor;
  final double percentage;
  final String currencyCode;
  final String unitCode;
}

class HomeFavoritePrice {
  const HomeFavoritePrice({required this.product, required this.price});

  final Product product;
  final PriceRecord? price;
}

class HomeActivity {
  const HomeActivity({required this.record, this.product, this.market});

  final PriceRecord record;
  final Product? product;
  final Market? market;
}

class HomeCheapestMarket {
  const HomeCheapestMarket({
    required this.market,
    required this.wins,
    required this.comparableProducts,
  });

  final Market market;
  final int wins;
  final int comparableProducts;
}
