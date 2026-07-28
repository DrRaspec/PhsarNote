import 'package:get/get.dart';
import 'package:phsar_note/features/markets/presentation/controllers/market_details_controller.dart';

class MarketDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => MarketDetailsController(Get.find(), Get.find(), Get.find()),
    );
  }
}
