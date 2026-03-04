import 'package:cat_tinder/core/analytics/analytics_service.dart';
import 'package:cat_tinder/domain/repositories/i_auth_repository.dart';
import 'package:cat_tinder/domain/validators/auth_validator.dart';
import 'package:flutter/material.dart';

class AuthViewModel extends ChangeNotifier {
  final IAuthRepository _authRepo;
  final AuthValidator _validator;
  final AnalyticsService _analytics;

  bool isLogin = true;
  bool isLoading = false;
  String? errorMessage;
  bool authSuccess = false;

  AuthViewModel({
    required IAuthRepository authRepo,
    required AuthValidator validator,
    required AnalyticsService analytics,
  })  : _authRepo = authRepo,
        _validator = validator,
        _analytics = analytics;

  void toggleMode() {
    isLogin = !isLogin;
    errorMessage = null;
    notifyListeners();
  }

  String? validateEmail(String? email) => _validator.validateEmail(email);
  String? validatePassword(String? password) =>
      _validator.validatePassword(password);
  String? validateName(String? name) => _validator.validateName(name);

  Future<void> submit({
    required String email,
    required String password,
    String name = '',
  }) async {
    errorMessage = null;

    if (isLogin) {
      if (!_validator.isLoginValid(email: email, password: password)) {
        errorMessage = 'Please fix the errors above';
        notifyListeners();
        return;
      }
    } else {
      if (!_validator.isRegistrationValid(
        email: email,
        password: password,
        name: name,
      )) {
        errorMessage = 'Please fix the errors above';
        notifyListeners();
        return;
      }
    }

    isLoading = true;
    notifyListeners();

    try {
      bool success;
      if (isLogin) {
        success = await _authRepo.login(email: email, password: password);
        if (success) {
          _analytics.logEvent(AnalyticsEvents.loginSuccess, {
            'email': email,
          });
        } else {
          _analytics.logEvent(AnalyticsEvents.loginError, {
            'reason': 'invalid_credentials',
          });
          errorMessage = 'Invalid email or password';
        }
      } else {
        success = await _authRepo.register(
          email: email,
          password: password,
          name: name,
        );
        if (success) {
          _analytics.logEvent(AnalyticsEvents.registrationSuccess, {
            'email': email,
          });
        } else {
          _analytics.logEvent(AnalyticsEvents.registrationError, {
            'reason': 'email_already_exists',
          });
          errorMessage = 'User with this email already exists';
        }
      }

      authSuccess = success;
    } catch (e) {
      errorMessage = 'An unexpected error occurred';
      _analytics.logEvent(
        isLogin ? AnalyticsEvents.loginError : AnalyticsEvents.registrationError,
        {'reason': e.toString()},
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
