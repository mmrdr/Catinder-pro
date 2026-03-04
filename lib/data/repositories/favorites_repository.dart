import 'package:cat_tinder/domain/models/cat.dart';
import 'package:cat_tinder/domain/models/favorite_cat.dart';
import 'package:cat_tinder/domain/repositories/i_favorites_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FavoritesRepository implements IFavoritesRepository {
  Box<FavoriteCat> get _box => Hive.box<FavoriteCat>('favorites');

  @override
  ValueListenable<Box<FavoriteCat>> get listenable => _box.listenable();

  @override
  int get count => _box.length;

  @override
  Future<void> addCat(Cat cat) async {
    if (_box.values.any((item) => item.imageId == cat.id)) return;
    final favorite = FavoriteCat()
      ..imageId = cat.id
      ..url = cat.imageUrl
      ..name = cat.breeds.firstOrNull?.name ?? 'Котик'
      ..createdAt = DateTime.now();

    await _box.put(cat.id, favorite);
  }

  @override
  Future<void> removeCat(String imageId) async {
    await _box.delete(imageId);
  }

  @override
  bool isFavorite(String imageId) {
    return _box.containsKey(imageId);
  }
}
