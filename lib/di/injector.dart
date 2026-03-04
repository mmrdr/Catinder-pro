import 'package:cat_tinder/core/analytics/analytics_service.dart';
import 'package:cat_tinder/data/api/api_client.dart';
import 'package:cat_tinder/data/repositories/auth_repository.dart';
import 'package:cat_tinder/data/repositories/breed_repository.dart';
import 'package:cat_tinder/data/repositories/favorites_repository.dart';
import 'package:cat_tinder/data/repositories/settings_repository.dart';
import 'package:cat_tinder/data/repositories/swipe_repository.dart';
import 'package:cat_tinder/domain/repositories/i_auth_repository.dart';
import 'package:cat_tinder/domain/repositories/i_breed_repository.dart';
import 'package:cat_tinder/domain/repositories/i_favorites_repository.dart';
import 'package:cat_tinder/domain/repositories/i_settings_repository.dart';
import 'package:cat_tinder/domain/repositories/i_swipe_repository.dart';
import 'package:cat_tinder/domain/services/breed_service.dart';
import 'package:cat_tinder/domain/services/swipe_service.dart';
import 'package:cat_tinder/presentation/breed/breed_view_model.dart';
import 'package:cat_tinder/presentation/swipe/swipe_view_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<SingleChildWidget> buildProviders({
  required SharedPreferences prefs,
}) {
  return [
    // Data layer
    Provider<ApiClient>(create: (_) => ApiClient()),
    Provider<FlutterSecureStorage>(
      create: (_) => const FlutterSecureStorage(),
    ),

    // Repository abstractions
    Provider<ISwipeRepository>(
      create: (ctx) => SwipeRepository(client: ctx.read<ApiClient>()),
    ),
    Provider<IBreedRepository>(
      create: (ctx) => BreedRepository(client: ctx.read<ApiClient>()),
    ),
    Provider<IFavoritesRepository>(
      create: (_) => FavoritesRepository(),
    ),
    Provider<IAuthRepository>(
      create: (ctx) => AuthRepository(
        secureStorage: ctx.read<FlutterSecureStorage>(),
        prefs: prefs,
      ),
    ),
    Provider<ISettingsRepository>(
      create: (_) => SettingsRepository(prefs: prefs),
    ),

    // Analytics
    Provider<AnalyticsService>(
      create: (_) => AppMetricaAnalyticsService(),
    ),

    // Domain services
    Provider<ISwipeService>(
      create: (ctx) => SwipeService(
        swipeRepo: ctx.read<ISwipeRepository>(),
        favoriteRepo: ctx.read<IFavoritesRepository>(),
      ),
      dispose: (_, service) => service.dispose(),
    ),
    Provider<IBreedService>(
      create: (ctx) => BreedService(
        repo: ctx.read<IBreedRepository>(),
      ),
    ),

    // Presentation ViewModels
    ChangeNotifierProvider<BreedViewModel>(
      create: (ctx) => BreedViewModel(
        service: ctx.read<IBreedService>(),
      ),
    ),
    ChangeNotifierProvider<SwipeViewModel>(
      create: (ctx) => SwipeViewModel(
        service: ctx.read<ISwipeService>(),
      ),
    ),
  ];
}
