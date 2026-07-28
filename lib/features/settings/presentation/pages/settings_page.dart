import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/theme/app_colors.dart';
import 'package:phsar_note/features/settings/presentation/controllers/settings_controller.dart';
import 'package:phsar_note/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class SettingsPage extends GetView<SettingsController> {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value != null) {
          return Center(
            child: FilledButton(
              onPressed: controller.load,
              child: Text(LocaleKeys.tryAgain.tr),
            ),
          );
        }
        final colors = Theme.of(context).colorScheme;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
          children: [
            Center(
              child: Text(
                LocaleKeys.settings.tr,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 26),
            SettingsSectionTitle(LocaleKeys.preferences.tr),
            const SizedBox(height: 10),
            SettingsCard(
              children: [
                SettingsTile(
                  assetPath: Assets.icons.settings.globe.path,
                  iconColor: colors.primary,
                  iconBackground: colors.primaryContainer,
                  title: LocaleKeys.language.tr,
                  subtitle: LocaleKeys.appDisplayLanguage.tr,
                  value: controller.languageLabel,
                  onTap: () => controller.chooseLanguage(context),
                ),
                SettingsTile(
                  assetPath: Assets.icons.settings.currency.path,
                  iconColor: colors.secondary,
                  iconBackground: colors.secondaryContainer,
                  title: LocaleKeys.defaultCurrency.tr,
                  subtitle: LocaleKeys.usedForNewPriceRecords.tr,
                  value: controller.currencyLabel,
                  onTap: () => controller.chooseCurrency(context),
                ),
                SettingsTile(
                  assetPath: Assets.icons.settings.moon.path,
                  iconColor: colors.onSurfaceVariant,
                  iconBackground: colors.surfaceContainer,
                  title: LocaleKeys.appearance.tr,
                  subtitle: LocaleKeys.appearanceSubtitle.tr,
                  value: controller.appearanceLabel,
                  onTap: () => controller.chooseAppearance(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SettingsSectionTitle(LocaleKeys.priceTracking.tr),
            const SizedBox(height: 10),
            SettingsCard(
              children: [
                SettingsTile(
                  icon: Icons.timer_outlined,
                  iconColor: AppColors.outdated,
                  iconBackground: AppColors.outdated.withValues(alpha: 0.14),
                  title: LocaleKeys.stablePricePeriod.tr,
                  subtitle: LocaleKeys.considerPriceOutdatedAfter.tr,
                  value: controller.stablePeriodLabel,
                  onTap: () => controller.chooseStablePeriod(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SettingsSectionTitle(LocaleKeys.yourData.tr),
            const SizedBox(height: 10),
            SettingsCard(
              children: [
                SettingsTile(
                  icon: Icons.file_download_outlined,
                  iconColor: colors.secondary,
                  iconBackground: colors.secondaryContainer,
                  title: LocaleKeys.exportData.tr,
                  subtitle: LocaleKeys.saveCopyOfRecords.tr,
                  onTap: () => controller.exportData(context),
                ),
                SettingsTile(
                  icon: Icons.file_upload_outlined,
                  iconColor: colors.primary,
                  iconBackground: colors.primaryContainer,
                  title: LocaleKeys.importData.tr,
                  subtitle: LocaleKeys.restoreExportedFile.tr,
                  onTap: () => controller.importData(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SettingsSectionTitle(LocaleKeys.about.tr),
            const SizedBox(height: 10),
            SettingsCard(
              children: [
                SettingsTile(
                  assetPath: Assets.icons.settings.about.path,
                  iconColor: colors.primary,
                  iconBackground: colors.primaryContainer,
                  title: LocaleKeys.aboutPhsarNote.tr,
                  subtitle: LocaleKeys.appInformationAndLicenses.tr,
                  onTap: controller.openAbout,
                ),
                SettingsTile(
                  assetPath: Assets.icons.data.shieldDevice.path,
                  iconColor: colors.onSurfaceVariant,
                  iconBackground: colors.surfaceContainer,
                  title: LocaleKeys.privacyAndStorage.tr,
                  subtitle: LocaleKeys.dataStaysOnDevice.tr,
                  onTap: controller.showPrivacy,
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
