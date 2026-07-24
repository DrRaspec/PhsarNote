import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/presentation/widgets/language_picker_bottom_sheet.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/features/onboarding/data/sources/onboarding_local_source.dart';

class OnboardingController extends GetxController {
  OnboardingController({
    required this._localSource,
    required this._translationController,
  });

  final OnboardingLocalSource _localSource;
  final TranslationController _translationController;

  final selectedLocale = Rx<Locale?>(null);

  @override
  void onInit() {
    super.onInit();
    selectedLocale.value = _translationController.locale.value;
  }

  Future<void> completeOnboarding() async {
    await _localSource.markCompleted();
    Get.offAllNamed(AppRoutes.home);
  }

  Future<void> onChooseLanguageTap() async {
    final context = Get.context;
    if (context == null) return;
    final selectedLocale = await LanguagePickerBottomSheet.show(
      context,
      selectedLocale: this.selectedLocale,
    );
    if (selectedLocale != null) {
      this.selectedLocale.value = selectedLocale;
    }
  }
}
