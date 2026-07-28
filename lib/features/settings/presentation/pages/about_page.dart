import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/features/settings/developer_contact.dart';
import 'package:phsar_note/features/settings/presentation/controllers/about_controller.dart';
import 'package:phsar_note/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:phsar_note/gen/assets.gen.dart';

class AboutPage extends GetView<AboutController> {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.aboutPhsarNote.tr)),
      body: SafeArea(
        top: false,
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              _AppInformation(versionLabel: controller.versionLabel),
              const SizedBox(height: 24),
              SettingsSectionTitle(LocaleKeys.about.tr),
              const SizedBox(height: 10),
              Text(
                LocaleKeys.aboutDescription.tr,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              SettingsSectionTitle(LocaleKeys.developer.tr),
              const SizedBox(height: 10),
              SettingsCard(
                children: [
                  SettingsTile(
                    icon: Icons.person_outline_rounded,
                    iconColor: colors.primary,
                    iconBackground: colors.primaryContainer,
                    title: 'Yong Bunleng',
                    subtitle:
                        '${LocaleKeys.mobileApplicationDeveloper.tr}\n'
                        '${LocaleKeys.phnomPenhCambodia.tr}',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SettingsSectionTitle(LocaleKeys.contactAndLinks.tr),
              const SizedBox(height: 10),
              SettingsCard(
                children: [
                  SettingsTile(
                    icon: Icons.language_rounded,
                    iconColor: colors.secondary,
                    iconBackground: colors.secondaryContainer,
                    title: LocaleKeys.portfolio.tr,
                    subtitle: DeveloperContact.portfolioUrl,
                    onTap: controller.openPortfolio,
                  ),
                  SettingsTile(
                    icon: Icons.code_rounded,
                    iconColor: colors.primary,
                    iconBackground: colors.primaryContainer,
                    title: LocaleKeys.github.tr,
                    subtitle: DeveloperContact.githubUrl,
                    onTap: controller.openGitHub,
                  ),
                  SettingsTile(
                    icon: Icons.email_outlined,
                    iconColor: colors.secondary,
                    iconBackground: colors.secondaryContainer,
                    title: LocaleKeys.emailDeveloper.tr,
                    subtitle: DeveloperContact.email,
                    onTap: controller.emailDeveloper,
                  ),
                  SettingsTile(
                    icon: Icons.phone_outlined,
                    iconColor: colors.primary,
                    iconBackground: colors.primaryContainer,
                    title: LocaleKeys.phone.tr,
                    subtitle: DeveloperContact.phone,
                    onTap: controller.callDeveloper,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SettingsSectionTitle(LocaleKeys.legal.tr),
              const SizedBox(height: 10),
              SettingsCard(
                children: [
                  SettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    iconColor: colors.primary,
                    iconBackground: colors.primaryContainer,
                    title: LocaleKeys.privacyPolicy.tr,
                    subtitle: LocaleKeys.privacyPolicySubtitle.tr,
                    onTap: controller.openPrivacyPolicy,
                  ),
                  SettingsTile(
                    icon: Icons.description_outlined,
                    iconColor: colors.secondary,
                    iconBackground: colors.secondaryContainer,
                    title: LocaleKeys.openSourceLicences.tr,
                    subtitle: LocaleKeys.openSourceLicencesSubtitle.tr,
                    onTap: () => _showLicences(context),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                LocaleKeys.madeInCambodia.tr,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLicences(BuildContext context) {
    showLicensePage(
      context: context,
      applicationName: 'PhsarNote',
      applicationVersion: controller.versionLabel,
      applicationIcon: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          Assets.images.common.phsarnoteAppIcon.path,
          width: 56,
          height: 56,
        ),
      ),
    );
  }
}

class _AppInformation extends StatelessWidget {
  const _AppInformation({required this.versionLabel});

  final String versionLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            Assets.images.common.phsarnoteAppIcon.path,
            width: 72,
            height: 72,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PhsarNote',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 2),
              Text(
                LocaleKeys.aboutTagline.tr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                versionLabel,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
