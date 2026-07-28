import 'package:get/get.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/app/shell/main_shell_controller.dart';
import 'package:phsar_note/features/home/presentation/bindings/home_binding.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';
import 'package:phsar_note/features/markets/presentation/controllers/markets_controller.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';
import 'package:phsar_note/features/products/presentation/controllers/products_controller.dart';
import 'package:phsar_note/features/settings/domain/repositories/app_setting_repository.dart';
import 'package:phsar_note/features/settings/data/services/data_backup_service.dart';
import 'package:phsar_note/features/settings/presentation/controllers/settings_controller.dart';

class MainShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(MainShellController.new);
    HomeBinding().dependencies();
    Get.lazyPut(
      () => ProductsController(
        Get.find<ProductRepository>(),
        Get.find<PriceRepository>(),
      ),
    );
    Get.lazyPut(
      () => MarketsController(
        Get.find<MarketRepository>(),
        Get.find<ProductRepository>(),
        Get.find<PriceRepository>(),
      ),
    );
    Get.lazyPut(
      () => SettingsController(
        Get.find<AppSettingsRepository>(),
        Get.find<TranslationController>(),
        Get.find<DataBackupService>(),
      ),
    );
  }
}
