import 'package:get/get.dart';
import 'package:phsar_note/core/services/local_photo_service.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/prices/presentation/controllers/add_price_controller.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';
import 'package:phsar_note/features/settings/domain/repositories/app_setting_repository.dart';

class AddPriceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => AddPriceController(
        Get.find<ProductRepository>(),
        Get.find<MarketRepository>(),
        Get.find<PriceRepository>(),
        Get.find<AppSettingsRepository>(),
        LocalPhotoService(),
      ),
    );
  }
}
