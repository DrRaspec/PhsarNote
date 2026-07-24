import 'package:get/get.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/features/onboarding/data/sources/onboarding_local_source.dart';
import 'package:phsar_note/features/onboarding/presentation/controllers/onboarding_controller.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(
        localSource: Get.find<OnboardingLocalSource>(),
        translationController: Get.find<TranslationController>(),
      ),
    );
  }
}
