import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phsar_note/app/localization/app_translations.dart';
import 'package:phsar_note/app/theme/app_theme.dart';
import 'package:phsar_note/features/settings/presentation/controllers/about_controller.dart';
import 'package:phsar_note/features/settings/presentation/pages/about_page.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(AboutController());
  });

  tearDown(Get.reset);

  testWidgets('shows About content in a scrollable Settings-style layout', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        translations: AppTranslations(),
        locale: const Locale('en', 'US'),
        home: const AboutPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('About PhsarNote'), findsOneWidget);
    expect(find.text('Yong Bunleng'), findsOneWidget);
    expect(find.text('Contact & links'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Made in Cambodia'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Open-source licences'), findsOneWidget);
    expect(find.text('Made in Cambodia'), findsOneWidget);
  });
}
