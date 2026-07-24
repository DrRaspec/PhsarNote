import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_key.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/core/widgets/app_bottom_sheet.dart';

class LanguagePickerBottomSheet {
  static final _translationCtrl = Get.find<TranslationController>();

  static Future<Locale?> show(
    BuildContext context, {
    required Rx<Locale?> selectedLocale,
  }) {
    return AppBottomSheet.show<Locale?>(
      context: context,
      child: SafeArea(
        child: Padding(
          padding: const .symmetric(horizontal: 8),
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Text(
                LocaleKey.chooseLanguage.tr,
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const Gap(24),

              ListView.builder(
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  final language = _translationCtrl.supportedLanguages[index];
                  final isSelected = selectedLocale.value == language.locale;
                  final isLastItem =
                      index == _translationCtrl.supportedLanguages.length - 1;

                  return GestureDetector(
                    onTap: () async {
                      if (isSelected) return;

                      selectedLocale.value = language.locale;
                      await _translationCtrl.setLocale(language.locale);
                      Get.back();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const .symmetric(vertical: 0, horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.1)
                            : null,
                        borderRadius: .circular(8),
                        border: isLastItem
                            ? null
                            : isSelected
                            ? Border.all(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.3),
                              )
                            : Border(
                                bottom: BorderSide(
                                  color: Theme.of(context).dividerColor,
                                  width: 1,
                                ),
                              ),
                      ),
                      child: ListTile(
                        contentPadding: .zero,
                        title: Text(
                          language.nativeName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        subtitle: Text(language.englishName),
                        trailing: isSelected
                            ? Container(
                                padding: const .all(4),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check,
                                  size: 16,
                                  color: AppColors.white,
                                ),
                              )
                            : null,
                      ),
                    ),
                  );
                },
                itemCount: _translationCtrl.supportedLanguages.length,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
