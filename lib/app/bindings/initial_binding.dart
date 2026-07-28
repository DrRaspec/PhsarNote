import 'package:get/get.dart';
import 'package:phsar_note/core/database/dao/app_setting_dao.dart';
import 'package:phsar_note/core/database/dao/category_dao.dart';
import 'package:phsar_note/core/database/dao/market_dao.dart';
import 'package:phsar_note/core/database/dao/price_record_dao.dart';
import 'package:phsar_note/core/database/dao/product_dao.dart';
import 'package:phsar_note/features/markets/data/repositories/market_repository_impl.dart';
import 'package:phsar_note/features/markets/domain/repositories/market_repository.dart';
import 'package:phsar_note/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:phsar_note/features/onboarding/data/sources/onboarding_local_source.dart';
import 'package:phsar_note/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:phsar_note/features/prices/data/repositories/price_repository_impl.dart';
import 'package:phsar_note/features/prices/domain/repositories/price_repository.dart';
import 'package:phsar_note/features/products/data/repositories/product_repository_impl.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';
import 'package:phsar_note/features/settings/data/repositories/app_settings_repository_impl.dart';
import 'package:phsar_note/features/settings/data/services/data_backup_service.dart';
import 'package:phsar_note/features/settings/domain/repositories/app_setting_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OnboardingLocalSource(Get.find()), fenix: true);
    Get.lazyPut(AppSettingDao.new, fenix: true);
    Get.lazyPut(DataBackupService.new, fenix: true);
    Get.lazyPut(CategoryDao.new, fenix: true);
    Get.lazyPut(ProductDao.new, fenix: true);
    Get.lazyPut(MarketDao.new, fenix: true);
    Get.lazyPut(PriceRecordDao.new, fenix: true);
    Get.lazyPut<ProductRepository>(
      () => ProductRepositoryImpl(Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut<MarketRepository>(
      () => MarketRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<PriceRepository>(
      () => PriceRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<AppSettingsRepository>(
      () => AppSettingsRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<OnboardingRepository>(
      () => OnboardingRepositoryImpl(Get.find()),
      fenix: true,
    );
  }
}
