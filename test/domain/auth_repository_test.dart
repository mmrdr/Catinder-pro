import 'package:cat_tinder/domain/repositories/i_auth_repository.dart';
import 'package:cat_tinder/presentation/auth/auth_view_model.dart';
import 'package:cat_tinder/domain/validators/auth_validator.dart';
import 'package:cat_tinder/core/analytics/analytics_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

class MockAnalyticsService extends Mock implements AnalyticsService {}

void main() {
  late MockAuthRepository mockAuthRepo;
  late MockAnalyticsService mockAnalytics;
  late AuthViewModel viewModel;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
    mockAnalytics = MockAnalyticsService();
    viewModel = AuthViewModel(
      authRepo: mockAuthRepo,
      validator: AuthValidator(),
      analytics: mockAnalytics,
    );
  });

  group('AuthViewModel - Login', () {
    test('successful login sets authSuccess to true', () async {
      when(() => mockAuthRepo.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => true);

      await viewModel.submit(
        email: 'user@example.com',
        password: 'pass123',
      );

      expect(viewModel.authSuccess, isTrue);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isLoading, isFalse);
      verify(() => mockAnalytics.logEvent(
            AnalyticsEvents.loginSuccess,
            any(),
          )).called(1);
    });

    test('failed login sets error message', () async {
      when(() => mockAuthRepo.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => false);

      await viewModel.submit(
        email: 'user@example.com',
        password: 'pass123',
      );

      expect(viewModel.authSuccess, isFalse);
      expect(viewModel.errorMessage, isNotNull);
      verify(() => mockAnalytics.logEvent(
            AnalyticsEvents.loginError,
            any(),
          )).called(1);
    });

    test('login with invalid email shows validation error', () async {
      await viewModel.submit(
        email: 'bad',
        password: 'pass123',
      );

      expect(viewModel.errorMessage, 'Please fix the errors above');
      expect(viewModel.authSuccess, isFalse);
      verifyNever(() => mockAuthRepo.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ));
    });
  });

  group('AuthViewModel - Registration', () {
    setUp(() {
      viewModel.toggleMode();
    });

    test('successful registration sets authSuccess to true', () async {
      when(() => mockAuthRepo.register(
            email: any(named: 'email'),
            password: any(named: 'password'),
            name: any(named: 'name'),
          )).thenAnswer((_) async => true);

      await viewModel.submit(
        email: 'new@example.com',
        password: 'pass123',
        name: 'Alice',
      );

      expect(viewModel.authSuccess, isTrue);
      expect(viewModel.errorMessage, isNull);
      verify(() => mockAnalytics.logEvent(
            AnalyticsEvents.registrationSuccess,
            any(),
          )).called(1);
    });

    test('registration with existing email shows error', () async {
      when(() => mockAuthRepo.register(
            email: any(named: 'email'),
            password: any(named: 'password'),
            name: any(named: 'name'),
          )).thenAnswer((_) async => false);

      await viewModel.submit(
        email: 'existing@example.com',
        password: 'pass123',
        name: 'Bob',
      );

      expect(viewModel.authSuccess, isFalse);
      expect(viewModel.errorMessage, contains('already exists'));
      verify(() => mockAnalytics.logEvent(
            AnalyticsEvents.registrationError,
            any(),
          )).called(1);
    });

    test('registration with weak password shows validation error', () async {
      await viewModel.submit(
        email: 'user@example.com',
        password: 'ab',
        name: 'Alice',
      );

      expect(viewModel.errorMessage, 'Please fix the errors above');
      verifyNever(() => mockAuthRepo.register(
            email: any(named: 'email'),
            password: any(named: 'password'),
            name: any(named: 'name'),
          ));
    });
  });

  group('AuthViewModel - Toggle mode', () {
    test('toggleMode switches between login and registration', () {
      expect(viewModel.isLogin, isTrue);
      viewModel.toggleMode();
      expect(viewModel.isLogin, isFalse);
      viewModel.toggleMode();
      expect(viewModel.isLogin, isTrue);
    });

    test('toggleMode clears error message', () async {
      await viewModel.submit(email: 'bad', password: 'x');
      expect(viewModel.errorMessage, isNotNull);

      viewModel.toggleMode();
      expect(viewModel.errorMessage, isNull);
    });
  });
}
