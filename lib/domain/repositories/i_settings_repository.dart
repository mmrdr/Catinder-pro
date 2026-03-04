abstract interface class ISettingsRepository {
  Future<bool> isOnboardingCompleted();
  Future<void> setOnboardingCompleted(bool value);
}
