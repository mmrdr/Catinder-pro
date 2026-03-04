import 'package:cat_tinder/core/analytics/analytics_service.dart';
import 'package:cat_tinder/domain/repositories/i_auth_repository.dart';
import 'package:cat_tinder/domain/validators/auth_validator.dart';
import 'package:cat_tinder/presentation/auth/auth_page.dart';
import 'package:cat_tinder/presentation/auth/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

class MockAnalyticsService extends Mock implements AnalyticsService {}

void main() {
  late MockAuthRepository mockAuthRepo;
  late MockAnalyticsService mockAnalytics;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
    mockAnalytics = MockAnalyticsService();
  });

  Widget buildTestWidget({required VoidCallback onAuthSuccess}) {
    return MaterialApp(
      home: ChangeNotifierProvider(
        create: (_) => AuthViewModel(
          authRepo: mockAuthRepo,
          validator: AuthValidator(),
          analytics: mockAnalytics,
        ),
        child: AuthPage(onAuthSuccess: onAuthSuccess),
      ),
    );
  }

  group('AuthPage - Login mode', () {
    testWidgets('shows login form by default', (tester) async {
      await tester.pumpWidget(buildTestWidget(onAuthSuccess: () {}));

      expect(find.text('Sign In'), findsWidgets);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text("Don't have an account?"), findsOneWidget);
    });

    testWidgets('shows validation error for empty email', (tester) async {
      await tester.pumpWidget(buildTestWidget(onAuthSuccess: () {}));

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('shows validation error for invalid email', (tester) async {
      await tester.pumpWidget(buildTestWidget(onAuthSuccess: () {}));

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'), 'bademail');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'pass123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('shows validation error for short password', (tester) async {
      await tester.pumpWidget(buildTestWidget(onAuthSuccess: () {}));

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'), 'user@example.com');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'ab');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.textContaining('at least'), findsOneWidget);
    });

    testWidgets('calls onAuthSuccess after successful login', (tester) async {
      bool authSuccessCalled = false;

      when(() => mockAuthRepo.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => true);

      await tester.pumpWidget(
        buildTestWidget(onAuthSuccess: () => authSuccessCalled = true),
      );

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'), 'user@example.com');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'pass123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(authSuccessCalled, isTrue);
    });

    testWidgets('shows error message on failed login', (tester) async {
      when(() => mockAuthRepo.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => false);

      await tester.pumpWidget(buildTestWidget(onAuthSuccess: () {}));

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'), 'user@example.com');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'pass123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Invalid email or password'), findsOneWidget);
    });
  });

  group('AuthPage - Registration mode', () {
    testWidgets('switches to registration mode', (tester) async {
      await tester.pumpWidget(buildTestWidget(onAuthSuccess: () {}));

      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Already have an account?'), findsOneWidget);
    });

    testWidgets('shows name validation error on register', (tester) async {
      await tester.pumpWidget(buildTestWidget(onAuthSuccess: () {}));

      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'), 'user@example.com');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'pass123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Name is required'), findsOneWidget);
    });

    testWidgets('successful registration calls onAuthSuccess',
        (tester) async {
      bool authSuccessCalled = false;

      when(() => mockAuthRepo.register(
            email: any(named: 'email'),
            password: any(named: 'password'),
            name: any(named: 'name'),
          )).thenAnswer((_) async => true);

      await tester.pumpWidget(
        buildTestWidget(onAuthSuccess: () => authSuccessCalled = true),
      );

      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Name'), 'Alice');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'), 'alice@example.com');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'), 'pass123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(authSuccessCalled, isTrue);
    });
  });
}
