import 'package:cat_tinder/domain/models/cat.dart';
import 'package:cat_tinder/domain/models/favorite_cat.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

abstract interface class IFavoritesRepository {
  ValueListenable<Box<FavoriteCat>> get listenable;
  int get count;
  Future<void> addCat(Cat cat);
  Future<void> removeCat(String imageId);
  bool isFavorite(String imageId);
}
