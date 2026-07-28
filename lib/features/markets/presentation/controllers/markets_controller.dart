import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';

class MarketsController extends GetxController {
  MarketsController(
    this._marketRepository,
    this._productRepository,
    this._priceRepository,
  );

  final MarketRepository _marketRepository;
  final ProductRepository _productRepository;
  final PriceRepository _priceRepository;

  final markets = <Market>[].obs;
  final records = <PriceRecord>[].obs;
  final productsById = <String, Product>{}.obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await Future.wait([
        _marketRepository.getMarkets(),
        _productRepository.getProducts(),
        _priceRepository.getRecentRecords(),
      ]);
      markets.assignAll(result[0] as List<Market>);
      productsById.assignAll({
        for (final product in result[1] as List<Product>) product.id!: product,
      });
      records.assignAll(result[2] as List<PriceRecord>);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  List<PriceRecord> recordsFor(Market market) =>
      records.where((record) => record.marketId == market.id).toList();

  Future<void> openMarket(Market market) async {
    if (market.id == null) return;
    await Get.toNamed(AppRoutes.marketDetails, arguments: market.id);
    await load();
  }
}
