import 'package:phsar_note/core/database/tables/app_settings_table.dart';

class AppSettings {
  const AppSettings({
    required this.languageCode,
    required this.defaultCurrencyCode,
    required this.themeMode,
    required this.stableAfterDays,
    this.createdAt,
    this.updatedAt,
  });

  final String languageCode;
  final String defaultCurrencyCode;
  final String themeMode;
  final int stableAfterDays;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() {
    return {
      AppSettingsTable.columnLanguageCode: languageCode,
      AppSettingsTable.columnDefaultCurrencyCode: defaultCurrencyCode,
      AppSettingsTable.columnThemeMode: themeMode,
      AppSettingsTable.columnStableAfterDays: stableAfterDays,
      if (createdAt != null)
        AppSettingsTable.columnCreatedAt: createdAt!.toUtc().toIso8601String(),
      if (updatedAt != null)
        AppSettingsTable.columnUpdatedAt: updatedAt!.toUtc().toIso8601String(),
    };
  }

  factory AppSettings.fromMap(Map<String, Object?> map) {
    return AppSettings(
      languageCode: map[AppSettingsTable.columnLanguageCode] as String,
      defaultCurrencyCode:
          map[AppSettingsTable.columnDefaultCurrencyCode] as String,
      themeMode: map[AppSettingsTable.columnThemeMode] as String,
      stableAfterDays: map[AppSettingsTable.columnStableAfterDays] as int,
      createdAt: _parseDateTime(map[AppSettingsTable.columnCreatedAt]),
      updatedAt: _parseDateTime(map[AppSettingsTable.columnUpdatedAt]),
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }

    final formatted = value.replaceFirst(' ', 'T');
    final hasTimezone =
        formatted.endsWith('Z') ||
        RegExp(r'[+-]\d{2}:\d{2}$').hasMatch(formatted);
    return DateTime.tryParse(hasTimezone ? formatted : '${formatted}Z');
  }
}
