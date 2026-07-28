import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/core/database/models/category.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/core/widgets/app_snackbar.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';

class ProductDetailsController extends GetxController {
  ProductDetailsController(
    this._productRepository,
    this._marketRepository,
    this._priceRepository,
  );

  final ProductRepository _productRepository;
  final MarketRepository _marketRepository;
  final PriceRepository _priceRepository;
  final product = Rxn<Product>();
  final category = Rxn<Category>();
  final history = <PriceRecord>[].obs;
  final marketsById = <String, Market>{}.obs;
  final rangeDays = 30.obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();
  final isDeleting = false.obs;

  PriceRecord? get latestPrice => history.isEmpty ? null : history.first;

  Market? get latestMarket {
    final marketId = latestPrice?.marketId;
    return marketId == null ? null : marketsById[marketId];
  }

  List<PriceRecord> get trendHistory {
    final latest = latestPrice;
    if (latest == null) return const [];
    final cutoff = latest.recordedAt.subtract(Duration(days: rangeDays.value));
    final records = history
        .where(
          (record) =>
              record.currencyCode == latest.currencyCode &&
              record.normalizedUnitCode == latest.normalizedUnitCode &&
              !record.recordedAt.isBefore(cutoff),
        )
        .toList();
    return records.reversed.toList();
  }

  int? get lowestPrice => _trendPrices.isEmpty
      ? null
      : _trendPrices.reduce((a, b) => a < b ? a : b);

  int? get highestPrice => _trendPrices.isEmpty
      ? null
      : _trendPrices.reduce((a, b) => a > b ? a : b);

  int? get averagePrice => _trendPrices.isEmpty
      ? null
      : (_trendPrices.reduce((a, b) => a + b) / _trendPrices.length).round();

  int? get weeklyChange {
    final records = trendHistory;
    if (records.length < 2) return null;
    final latest = records.last;
    final target = latest.recordedAt.subtract(const Duration(days: 7));
    PriceRecord comparison = records.first;
    for (final record in records.reversed.skip(1)) {
      comparison = record;
      if (!record.recordedAt.isAfter(target)) break;
    }
    return latest.normalizedPriceMinor - comparison.normalizedPriceMinor;
  }

  List<int> get _trendPrices =>
      trendHistory.map((record) => record.normalizedPriceMinor).toList();

  String? get productId {
    final arguments = Get.arguments;
    if (arguments is String) return arguments;
    if (arguments is Map) return arguments['productId'] as String?;
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final id = productId;
    if (id == null) {
      errorMessage.value = 'Product not found.';
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait([
        _productRepository.getProductById(id),
        _priceRepository.getProductHistory(id),
        _marketRepository.getMarkets(includeArchived: true),
        _productRepository.getCategories(includeArchived: true),
      ]);
      product.value = results[0] as Product?;
      history.assignAll(results[1] as List<PriceRecord>);
      marketsById.assignAll({
        for (final market in results[2] as List<Market>) market.id!: market,
      });
      final categories = results[3] as List<Category>;
      category.value = categories.firstWhereOrNull(
        (item) => item.id == product.value?.categoryId,
      );
      if (product.value == null) errorMessage.value = 'Product not found.';
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void setRange(int days) => rangeDays.value = days;

  Future<void> toggleFavorite() async {
    final current = product.value;
    final id = current?.id;
    if (current == null || id == null) return;
    await _productRepository.setFavorite(id, favorite: !current.isFavorite);
    product.value = await _productRepository.getProductById(id);
  }

  Future<List<PriceRecord>> compareMarkets() async {
    final latest = latestPrice;
    if (latest == null) return const [];
    return _priceRepository.compareLatestPrices(
      productId: latest.productId,
      currencyCode: latest.currencyCode,
      normalizedUnitCode: latest.normalizedUnitCode,
    );
  }

  Future<void> addPrice() async {
    final id = productId;
    if (id == null) return;
    final saved = await Get.toNamed(
      AppRoutes.addPrice,
      arguments: {'productId': id},
    );
    if (saved == true) await load();
  }

  Future<void> editProduct() async {
    final id = productId;
    if (id == null) return;
    final updated = await Get.toNamed(
      AppRoutes.addProduct,
      arguments: {'productId': id},
    );
    if (updated is String) {
      await load();
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().load();
      }
    }
  }

  Future<void> deleteProduct() async {
    final current = product.value;
    final id = current?.id;
    if (current == null || id == null || isDeleting.value) return;
    isDeleting.value = true;
    try {
      final deleted = await _productRepository.archiveProduct(id);
      if (!deleted) return;
      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().load();
      }
      Get.back(result: true);
      AppSnackbar.success(
        title: 'Product deleted',
        message: 'The product was removed from your active products.',
      );
    } finally {
      isDeleting.value = false;
    }
  }
}
