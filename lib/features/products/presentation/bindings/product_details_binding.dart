import 'package:get/get.dart';
import 'package:phsar_note/features/products/presentation/controllers/product_details_controller.dart';

class ProductDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => ProductDetailsController(Get.find(), Get.find(), Get.find()),
    );
  }
}
