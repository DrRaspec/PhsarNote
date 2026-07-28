import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/bindings/initial_binding.dart';
import 'package:phsar_note/app/localization/app_translations.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/app/routes/app_pages.dart';
import 'package:phsar_note/app/theme/app_theme.dart';

class App extends StatelessWidget {
  const App({super.key, required this.initialThemeMode});

  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    final translationCtrl = Get.find<TranslationController>();

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PhsarNote',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: initialThemeMode,
        translations: AppTranslations(),
        locale: translationCtrl.locale.value,
        fallbackLocale: translationCtrl.fallbackLocale.value,
        supportedLocales: translationCtrl.supportedLanguages.map(
          (language) => language.locale,
        ),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        getPages: AppPages.routes,
        initialRoute: AppPages.initial,
        initialBinding: InitialBinding(),
      ),
    );
  }
}
