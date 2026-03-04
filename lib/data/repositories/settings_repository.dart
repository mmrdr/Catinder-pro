import 'package:cat_tinder/domain/repositories/i_settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository implements ISettingsRepository {
  final SharedPreferences _prefs;

  static const _keyOnboardingCompleted = 'onboarding_completed';

  SettingsRepository({required SharedPreferences prefs}) : _prefs = prefs;

  @override
  Future<bool> isOnboardingCompleted() async {
    return _prefs.getBool(_keyOnboardingCompleted) ?? false;
  }

  @override
  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool(_keyOnboardingCompleted, value);
  }
}
