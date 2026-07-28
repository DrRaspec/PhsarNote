import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/core/widgets/app_button.dart';
import 'package:phsar_note/core/widgets/app_text.dart';
import 'package:phsar_note/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class OnboardingPage extends GetView<OnboardingController> {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actionsPadding: const .only(right: 16),
        actions: [
          GestureDetector(
            onTap: controller.onChooseLanguageTap,
            child: Container(
              padding: const .all(8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: .center,
                children: [
                  SvgPicture.asset(
                    Assets.icons.settings.globe.path,
                    width: 24,
                    height: 24,
                  ),

                  const Gap(8),

                  GetX<TranslationController>(
                    builder: (translationCtrl) {
                      return AppText(
                        text: translationCtrl.getCurrentLanguage().nativeName,
                        style: Theme.of(context).textTheme.bodyMedium,
                      );
                    },
                  ),

                  const Gap(6),

                  SvgPicture.asset(
                    Assets.icons.actions.chevronDown.path,
                    width: 20,
                    height: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const .symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .center,
            children: [
              Center(
                child: SvgPicture.asset(
                  Assets.icons.brand.onboardingLogo.path,
                  width: MediaQuery.sizeOf(context).width * 0.25,
                  fit: BoxFit.cover,
                ),
              ),

              SizedBox(
                width: MediaQuery.sizeOf(context).width * 0.8,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Image.asset(
                      Assets.images.onboarding.phsarNoteOnboardingAsset.path,
                      width: double.infinity,
                    ),

                    const Gap(18),

                    AppText(
                      text: LocaleKeys.onboardinggTitle.tr,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Gap(12),

                    Padding(
                      padding: const .symmetric(horizontal: 16),
                      child: AppText(
                        text: LocaleKeys.onboardingSubtitle.tr,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),

              AppButton(
                text: LocaleKeys.getStarted.tr,
                onPressed: () async {
                  await controller.completeOnboarding();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
