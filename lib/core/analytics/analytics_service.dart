import 'dart:developer' as dev;
import 'package:appmetrica_plugin/appmetrica_plugin.dart';

abstract interface class AnalyticsService {
  Future<void> init();
  void logEvent(String name, [Map<String, Object>? parameters]);
}

class AppMetricaAnalyticsService implements AnalyticsService {
  static const _apiKey = String.fromEnvironment(
    'APPMETRICA_API_KEY',
    defaultValue: '',
  );

  @override
  Future<void> init() async {
    if (_apiKey.isEmpty) {
      dev.log('AppMetrica API key not set, analytics disabled');
      return;
    }
    await AppMetrica.activate(const AppMetricaConfig(_apiKey));
  }

  @override
  void logEvent(String name, [Map<String, Object>? parameters]) {
    if (_apiKey.isEmpty) {
      dev.log('Analytics: $name ${parameters ?? ''}');
      return;
    }
    if (parameters != null) {
      final stringParams = parameters.map(
        (key, value) => MapEntry(key, value.toString()),
      );
      AppMetrica.reportEventWithMap(name, stringParams);
    } else {
      AppMetrica.reportEvent(name);
    }
  }
}

class AnalyticsEvents {
  static const registrationSuccess = 'registration_success';
  static const registrationError = 'registration_error';
  static const loginSuccess = 'login_success';
  static const loginError = 'login_error';
  static const logout = 'logout';
  static const onboardingCompleted = 'onboarding_completed';
  static const onboardingSkipped = 'onboarding_skipped';
}
