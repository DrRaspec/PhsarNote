import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/app/routes/app_routes.dart';
import 'package:phsar_note/core/database/models/app_settings.dart';
import 'package:phsar_note/core/widgets/app_snackbar.dart';
import 'package:phsar_note/features/home/presentation/controllers/home_controller.dart';
import 'package:phsar_note/features/markets/presentation/controllers/markets_controller.dart';
import 'package:phsar_note/features/products/presentation/controllers/products_controller.dart';
import 'package:phsar_note/features/settings/data/services/data_backup_service.dart';
import 'package:phsar_note/features/settings/domain/repositories/app_setting_repository.dart';
import 'package:share_plus/share_plus.dart';

class SettingsController extends GetxController {
  SettingsController(
    this._repository,
    this._translationController,
    this._backupService,
  );

  final AppSettingsRepository _repository;
  final TranslationController _translationController;
  final DataBackupService _backupService;

  final settings = Rxn<AppSettings>();
  final isLoading = true.obs;
  final isProcessingData = false.obs;
  final errorMessage = RxnString();

  String get languageLabel =>
      _translationController.locale.value.languageCode == 'km'
      ? 'ភាសាខ្មែរ'
      : 'English';

  String get currencyLabel =>
      settings.value?.defaultCurrencyCode.toUpperCase() ?? '—';

  String get appearanceLabel {
    final mode = settings.value?.themeMode ?? 'system';
    return switch (mode) {
      'dark' => LocaleKeys.dark.tr,
      'light' => LocaleKeys.light.tr,
      _ => LocaleKeys.system.tr,
    };
  }

  String get stablePeriodLabel {
    final days = settings.value?.stableAfterDays;
    return days == null ? '—' : '$days ${LocaleKeys.days.tr}';
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final loaded = await _repository.getSettings();
      settings.value = loaded;
      if (_translationController.locale.value.languageCode !=
          loaded.languageCode) {
        await _translationController.setLocale(
          _localeForLanguageCode(loaded.languageCode),
        );
      }
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> chooseLanguage(BuildContext context) async {
    final selected = await _showOptions<String>(
      context,
      title: LocaleKeys.language.tr,
      current: _translationController.locale.value.languageCode,
      options: const [
        _SettingOption(value: 'en', label: 'English'),
        _SettingOption(value: 'km', label: 'ភាសាខ្មែរ'),
      ],
    );
    if (selected == null) return;
    if (await _save(languageCode: selected)) {
      await _translationController.setLocale(_localeForLanguageCode(selected));
    }
  }

  Future<void> chooseCurrency(BuildContext context) async {
    final selected = await _showOptions<String>(
      context,
      title: LocaleKeys.defaultCurrency.tr,
      current: settings.value?.defaultCurrencyCode,
      options: [
        _SettingOption(value: 'KHR', label: LocaleKeys.cambodianRiel.tr),
        _SettingOption(value: 'USD', label: LocaleKeys.usDollar.tr),
      ],
    );
    if (selected != null) await _save(defaultCurrencyCode: selected);
  }

  Future<void> chooseAppearance(BuildContext context) async {
    final selected = await _showOptions<String>(
      context,
      title: LocaleKeys.appearance.tr,
      current: settings.value?.themeMode,
      options: [
        _SettingOption(value: 'system', label: LocaleKeys.system.tr),
        _SettingOption(value: 'light', label: LocaleKeys.light.tr),
        _SettingOption(value: 'dark', label: LocaleKeys.dark.tr),
      ],
    );
    if (selected == null) return;
    if (await _save(themeMode: selected)) {
      _applyThemeMode(selected);
    }
  }

  Future<void> chooseStablePeriod(BuildContext context) async {
    final selected = await _showOptions<int>(
      context,
      title: LocaleKeys.stablePricePeriod.tr,
      current: settings.value?.stableAfterDays,
      options: [
        _SettingOption(value: 7, label: '7 ${LocaleKeys.days.tr}'),
        _SettingOption(value: 14, label: '14 ${LocaleKeys.days.tr}'),
        _SettingOption(value: 30, label: '30 ${LocaleKeys.days.tr}'),
        _SettingOption(value: 60, label: '60 ${LocaleKeys.days.tr}'),
        _SettingOption(value: 90, label: '90 ${LocaleKeys.days.tr}'),
      ],
    );
    if (selected != null) await _save(stableAfterDays: selected);
  }

  Future<void> exportData(BuildContext context) async {
    if (isProcessingData.value) return;
    isProcessingData.value = true;
    try {
      final bytes = await _backupService.createBackup();
      final now = DateTime.now();
      final fileName =
          'phsar_note_${now.year}-${_twoDigits(now.month)}-'
          '${_twoDigits(now.day)}.json';
      if (!context.mounted) return;
      final renderBox = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/json')],
          fileNameOverrides: [fileName],
          title: LocaleKeys.exportData.tr,
          subject: LocaleKeys.exportData.tr,
          sharePositionOrigin: renderBox == null
              ? null
              : renderBox.localToGlobal(Offset.zero) & renderBox.size,
        ),
      );
    } catch (_) {
      AppSnackbar.info(
        title: LocaleKeys.exportFailed.tr,
        message: LocaleKeys.exportFailedMessage.tr,
      );
    } finally {
      isProcessingData.value = false;
    }
  }

  Future<void> importData(BuildContext context) async {
    if (isProcessingData.value) return;
    isProcessingData.value = true;
    try {
      const backupType = XTypeGroup(
        label: 'PhsarNote backup',
        extensions: ['json'],
        mimeTypes: ['application/json'],
        uniformTypeIdentifiers: ['public.json'],
        webWildCards: ['application/json'],
      );
      final file = await openFile(acceptedTypeGroups: const [backupType]);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!context.mounted) return;

      final confirmed =
          await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(LocaleKeys.replaceLocalData.tr),
              content: Text(LocaleKeys.importWarning.tr),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(LocaleKeys.cancel.tr),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(LocaleKeys.restore.tr),
                ),
              ],
            ),
          ) ??
          false;
      if (!confirmed) return;

      await _backupService.restoreBackup(bytes);
      await load();
      _applyThemeMode(settings.value?.themeMode ?? 'system');
      await _refreshFeatureData();
      AppSnackbar.success(
        title: LocaleKeys.importComplete.tr,
        message: LocaleKeys.importCompleteMessage.tr,
      );
    } catch (_) {
      AppSnackbar.info(
        title: LocaleKeys.importFailed.tr,
        message: LocaleKeys.importFailedMessage.tr,
      );
    } finally {
      isProcessingData.value = false;
    }
  }

  void openAbout() => Get.toNamed(AppRoutes.about);

  void showPrivacy() {
    AppSnackbar.info(
      title: LocaleKeys.privacyAndStorage.tr,
      message: LocaleKeys.dataStaysOnDevice.tr,
    );
  }

  Future<bool> _save({
    String? languageCode,
    String? defaultCurrencyCode,
    String? themeMode,
    int? stableAfterDays,
  }) async {
    final current = settings.value;
    if (current == null) return false;
    final updated = AppSettings(
      languageCode: languageCode ?? current.languageCode,
      defaultCurrencyCode: defaultCurrencyCode ?? current.defaultCurrencyCode,
      themeMode: themeMode ?? current.themeMode,
      stableAfterDays: stableAfterDays ?? current.stableAfterDays,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
    );
    try {
      await _repository.saveSettings(updated);
      settings.value = updated;
      return true;
    } catch (_) {
      AppSnackbar.info(
        title: LocaleKeys.settingNotSaved.tr,
        message: LocaleKeys.settingSaveFailedMessage.tr,
      );
      return false;
    }
  }

  void _applyThemeMode(String mode) {
    Get.changeThemeMode(switch (mode) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    });
  }

  Future<void> _refreshFeatureData() async {
    await Future.wait([
      if (Get.isRegistered<HomeController>()) Get.find<HomeController>().load(),
      if (Get.isRegistered<ProductsController>())
        Get.find<ProductsController>().load(showLoading: false),
      if (Get.isRegistered<MarketsController>())
        Get.find<MarketsController>().load(),
    ]);
  }
}

Locale _localeForLanguageCode(String languageCode) =>
    languageCode == 'km' ? const Locale('km', 'KH') : const Locale('en', 'US');

String _twoDigits(int value) => value.toString().padLeft(2, '0');

class _SettingOption<T> {
  const _SettingOption({required this.value, required this.label});

  final T value;
  final String label;
}

Future<T?> _showOptions<T>(
  BuildContext context, {
  required String title,
  required T? current,
  required List<_SettingOption<T>> options,
}) {
  return showModalBottomSheet<T>(
    context: context,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final option in options)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(option.label),
                trailing: option.value == current
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(context, option.value),
              ),
          ],
        ),
      ),
    ),
  );
}
