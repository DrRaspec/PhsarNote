import 'package:get/get.dart';
import 'package:phsar_note/features/products/domain/repositories/product_repository.dart';
import 'package:phsar_note/features/products/presentation/controllers/add_product_controller.dart';

class AddProductBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddProductController(Get.find<ProductRepository>()));
  }
}
