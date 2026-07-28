import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phsar_note/app/theme/app_theme.dart';
import 'package:phsar_note/features/settings/presentation/widgets/settings_widgets.dart';

void main() {
  testWidgets('keeps Khmer labels separate from trailing values', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              SettingsCard(
                children: [
                  SettingsTile(
                    icon: Icons.language,
                    iconColor: Colors.green,
                    iconBackground: Colors.green.shade50,
                    title: 'ភាសា',
                    subtitle: 'ភាសាបង្ហាញរបស់កម្មវិធី',
                    value: 'ភាសាខ្មែរ',
                    onTap: () {},
                  ),
                  SettingsTile(
                    icon: Icons.payments_outlined,
                    iconColor: Colors.blue,
                    iconBackground: Colors.blue.shade50,
                    title: 'រូបិយប័ណ្ណលំនាំដើម',
                    subtitle: 'ប្រើសម្រាប់កំណត់ត្រាតម្លៃថ្មី',
                    value: 'USD',
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final languageLabel = tester.getRect(find.text('ភាសា'));
    final languageValue = tester.getRect(find.text('ភាសាខ្មែរ'));
    expect(languageLabel.right, lessThan(languageValue.left));
    expect(tester.takeException(), isNull);
  });
}
