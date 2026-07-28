import 'package:get/get.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:phsar_note/features/onboarding/presentation/controllers/onboarding_controller.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(
        repository: Get.find<OnboardingRepository>(),
        translationController: Get.find<TranslationController>(),
      ),
    );
  }
}
