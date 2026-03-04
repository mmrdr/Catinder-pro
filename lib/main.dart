import 'package:cat_tinder/core/analytics/analytics_service.dart';
import 'package:cat_tinder/di/injector.dart';
import 'package:cat_tinder/domain/models/favorite_cat.dart';
import 'package:cat_tinder/presentation/app.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(FavoriteCatAdapter());
  await Hive.openBox<FavoriteCat>('favorites');

  final prefs = await SharedPreferences.getInstance();

  final analytics = AppMetricaAnalyticsService();
  await analytics.init();

  runApp(
    MultiProvider(
      providers: buildProviders(prefs: prefs),
      child: const CatTinderApp(),
    ),
  );
}
