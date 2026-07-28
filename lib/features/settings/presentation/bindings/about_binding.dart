import 'package:get/get.dart';
import 'package:phsar_note/features/settings/presentation/controllers/about_controller.dart';

class AboutBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(AboutController.new);
  }
}
