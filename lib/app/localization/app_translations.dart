import 'package:get/get_navigation/src/root/internacionalization.dart';
import 'package:phsar_note/app/localization/locale/en_locale.dart';
import 'package:phsar_note/app/localization/locale/km_locale.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': EnLocale.keys,
    'km_KH': KmLocale.keys,
  };
}
