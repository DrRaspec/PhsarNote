import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/app.dart';
import 'package:phsar_note/app/localization/translation_controller.dart';
import 'package:phsar_note/core/database/app_database.dart';
import 'package:phsar_note/core/services/preferences_service.dart';
import 'package:phsar_note/features/onboarding/data/sources/onboarding_local_source.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.initializeDatabase();

  final preferencesService = PreferencesService();
  Get.put(preferencesService, permanent: true);

  final translationController = TranslationController(
    preferencesService: preferencesService,
  );
  await translationController.loadLocale();
  Get.put<TranslationController>(translationController, permanent: true);
  Get.put(OnboardingLocalSource(preferencesService), permanent: true);

  runApp(App());
}
