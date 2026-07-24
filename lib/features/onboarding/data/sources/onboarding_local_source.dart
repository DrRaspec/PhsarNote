import 'package:phsar_note/core/services/preferences_service.dart';

class OnboardingLocalSource {
  OnboardingLocalSource(this._preferences);

  static const _completedKey = 'onboarding_completed';

  final PreferencesService _preferences;

  Future<bool> isCompleted() async {
    return await _preferences.getBool(_completedKey) ?? false;
  }

  Future<void> markCompleted() {
    return _preferences.setBool(_completedKey, true);
  }

  Future<void> reset() {
    return _preferences.remove(_completedKey);
  }
}
