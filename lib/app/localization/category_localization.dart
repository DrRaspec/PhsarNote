import 'package:get/get.dart';
import 'package:phsar_note/app/localization/locale_keys.dart';
import 'package:phsar_note/core/database/models/category.dart';

extension CategoryLocalization on Category {
  String get localizedName {
    final key = switch (name.trim().toLowerCase()) {
      'vegetables' => LocaleKeys.vegetables,
      'meat' => LocaleKeys.meat,
      'grains' => LocaleKeys.grains,
      'dairy' || 'diary' => LocaleKeys.diary,
      'eggs' => LocaleKeys.eggs,
      'pantry' => LocaleKeys.pantry,
      'fruits' => LocaleKeys.fruits,
      'other' || 'others' => LocaleKeys.others,
      'seafood' => LocaleKeys.seafood,
      'beverages' => LocaleKeys.beverages,
      'bakery' => LocaleKeys.bakery,
      _ => null,
    };
    if (key == null) return name;
    return (isSystem || key != name) ? key.tr : name;
  }
}
