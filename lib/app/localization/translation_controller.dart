import 'dart:ui';

import 'package:get/get.dart';
import 'package:phsar_note/core/services/preferences_service.dart';

class LanguageModel {
  final Locale locale;
  final String englishName;
  final String nativeName;

  LanguageModel({
    required this.locale,
    required this.englishName,
    required this.nativeName,
  });
}

class TranslationController extends GetxController {
  TranslationController({required this._preferencesService});
  final PreferencesService _preferencesService;

  final Rx<Locale> _locale = const Locale('en', 'US').obs;
  final Rx<Locale> _fallbackLocale = const Locale('km', 'KH').obs;

  final String _localeKey = 'locale';

  final List<LanguageModel> supportedLanguages = [
    LanguageModel(
      locale: const Locale('en', 'US'),
      englishName: 'English',
      nativeName: 'English',
    ),
    LanguageModel(
      locale: const Locale('km', 'KH'),
      englishName: 'Khmer',
      nativeName: 'ភាសាខ្មែរ',
    ),
  ];

  Future<void> loadLocale() async {
    final localeString = await _preferencesService.getString(_localeKey);
    if (localeString != null) {
      final parts = localeString.split('_');
      if (parts.length == 2) {
        _locale.value = Locale(parts[0], parts[1]);
      }
    }
  }

  Rx<Locale> get locale => _locale;

  Rx<Locale> get fallbackLocale => _fallbackLocale;

  Future<void> setLocale(Locale locale) async {
    _locale.value = locale;
    await Get.updateLocale(locale);

    await _preferencesService.setString(
      'locale',
      '${locale.languageCode}_${locale.countryCode}',
    );
  }

  LanguageModel getCurrentLanguage() {
    final currentLocale = _locale.value;
    if (currentLocale.languageCode == 'en') {
      return LanguageModel(
        locale: currentLocale,
        englishName: 'English',
        nativeName: 'English',
      );
    } else if (currentLocale.languageCode == 'km') {
      return LanguageModel(
        locale: currentLocale,
        englishName: 'Khmer',
        nativeName: 'ភាសាខ្មែរ',
      );
    } else {
      return LanguageModel(
        locale: currentLocale,
        englishName: 'Unknown',
        nativeName: 'Unknown',
      );
    }
  }
}
