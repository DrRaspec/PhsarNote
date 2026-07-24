import 'package:get/get.dart';
import 'package:phsar_note/core/database/dao/app_setting_dao.dart';
import 'package:phsar_note/core/database/dao/category_dao.dart';
import 'package:phsar_note/core/database/dao/market_dao.dart';
import 'package:phsar_note/core/database/dao/price_record_dao.dart';
import 'package:phsar_note/core/database/dao/product_dao.dart';
import 'package:phsar_note/features/settings/data/repositories/app_settings_repository_impl.dart';
import 'package:phsar_note/features/settings/domain/repositories/app_setting_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(AppSettingDao.new, fenix: true);
    Get.lazyPut(CategoryDao.new, fenix: true);
    Get.lazyPut(ProductDao.new, fenix: true);
    Get.lazyPut(MarketDao.new, fenix: true);
    Get.lazyPut(PriceRecordDao.new, fenix: true);
    Get.lazyPut<AppSettingsRepository>(
      () => AppSettingsRepositoryImpl(Get.find()),
      fenix: true,
    );
  }
}
