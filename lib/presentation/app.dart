import 'package:cat_tinder/core/analytics/analytics_service.dart';
import 'package:cat_tinder/domain/repositories/i_auth_repository.dart';
import 'package:cat_tinder/domain/repositories/i_settings_repository.dart';
import 'package:cat_tinder/domain/validators/auth_validator.dart';
import 'package:cat_tinder/presentation/auth/auth_page.dart';
import 'package:cat_tinder/presentation/auth/auth_view_model.dart';
import 'package:cat_tinder/presentation/home/home_page.dart';
import 'package:cat_tinder/presentation/onboarding/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CatTinderApp extends StatelessWidget {
  const CatTinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cat Tinder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF5864),
          primary: const Color(0xFFFF5864),
          secondary: Colors.deepOrange,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const _RootNavigator(),
    );
  }
}

class _RootNavigator extends StatefulWidget {
  const _RootNavigator();

  @override
  State<_RootNavigator> createState() => _RootNavigatorState();
}

enum _AppState { loading, onboarding, auth, home }

class _RootNavigatorState extends State<_RootNavigator> {
  _AppState _state = _AppState.loading;

  @override
  void initState() {
    super.initState();
    _determineInitialState();
  }

  Future<void> _determineInitialState() async {
    final settings = context.read<ISettingsRepository>();
    final auth = context.read<IAuthRepository>();

    final onboardingDone = await settings.isOnboardingCompleted();
    if (!onboardingDone) {
      setState(() => _state = _AppState.onboarding);
      return;
    }

    final loggedIn = await auth.isLoggedIn();
    setState(() => _state = loggedIn ? _AppState.home : _AppState.auth);
  }

  void _onOnboardingCompleted() async {
    final settings = context.read<ISettingsRepository>();
    final analytics = context.read<AnalyticsService>();
    await settings.setOnboardingCompleted(true);
    analytics.logEvent(AnalyticsEvents.onboardingCompleted);
    setState(() => _state = _AppState.auth);
  }

  void _onAuthSuccess() {
    setState(() => _state = _AppState.home);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _buildScreen(),
    );
  }

  Widget _buildScreen() {
    switch (_state) {
      case _AppState.loading:
        return const Scaffold(
          key: ValueKey('loading'),
          body: Center(child: CircularProgressIndicator()),
        );
      case _AppState.onboarding:
        return OnboardingPage(
          key: const ValueKey('onboarding'),
          onCompleted: _onOnboardingCompleted,
        );
      case _AppState.auth:
        return ChangeNotifierProvider(
          key: const ValueKey('auth'),
          create: (_) => AuthViewModel(
            authRepo: context.read<IAuthRepository>(),
            validator: AuthValidator(),
            analytics: context.read<AnalyticsService>(),
          ),
          child: AuthPage(onAuthSuccess: _onAuthSuccess),
        );
      case _AppState.home:
        return const HomePage(key: ValueKey('home'));
    }
  }
}
