import 'package:get/get.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/core/database/models/market.dart';
import 'package:phsar_note/core/database/models/price_record.dart';
import 'package:phsar_note/core/database/models/products.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';

class MarketDetailsController extends GetxController {
  MarketDetailsController(
    this._marketRepository,
    this._productRepository,
    this._priceRepository,
  );

  final MarketRepository _marketRepository;
  final ProductRepository _productRepository;
  final PriceRepository _priceRepository;

  final market = Rxn<Market>();
  final history = <PriceRecord>[].obs;
  final productsById = <String, Product>{}.obs;
  final isLoading = true.obs;
  final errorMessage = RxnString();

  String? get marketId {
    final arguments = Get.arguments;
    if (arguments is String) return arguments;
    if (arguments is Map) return arguments['marketId'] as String?;
    return null;
  }

  List<PriceRecord> get availablePrices {
    final latest = <String, PriceRecord>{};
    for (final record in history) {
      latest.putIfAbsent(record.productId, () => record);
    }
    return latest.values.toList();
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final id = marketId;
    if (id == null) {
      errorMessage.value = 'Market not found.';
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await Future.wait([
        _marketRepository.getMarketById(id),
        _priceRepository.getMarketHistory(id),
        _productRepository.getProducts(includeArchived: true),
      ]);
      market.value = result[0] as Market?;
      history.assignAll(result[1] as List<PriceRecord>);
      productsById.assignAll({
        for (final product in result[2] as List<Product>) product.id!: product,
      });
      if (market.value == null) errorMessage.value = 'Market not found.';
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openProduct(String productId) async {
    await Get.toNamed(AppRoutes.productDetails, arguments: productId);
    await load();
  }

  Future<void> addPrice() async {
    final id = marketId;
    if (id == null) return;
    final saved = await Get.toNamed(
      AppRoutes.addPrice,
      arguments: {'marketId': id},
    );
    if (saved == true) await load();
  }
}
