import 'dart:async';
import 'package:cat_tinder/domain/models/cat.dart';
import 'package:cat_tinder/domain/repositories/i_favorites_repository.dart';
import 'package:cat_tinder/domain/repositories/i_swipe_repository.dart';

abstract interface class ISwipeService {
  Stream<Cat> get likeStream;
  Future<List<Cat>> fetchCats();
  void likeCat(Cat cat);
  void dispose();
}

class SwipeService implements ISwipeService {
  final ISwipeRepository _swipeRepo;
  final IFavoritesRepository _favoriteRepo;
  final _likeController = StreamController<Cat>.broadcast();

  @override
  Stream<Cat> get likeStream => _likeController.stream;

  SwipeService({
    required ISwipeRepository swipeRepo,
    required IFavoritesRepository favoriteRepo,
  })  : _swipeRepo = swipeRepo,
        _favoriteRepo = favoriteRepo;

  @override
  Future<List<Cat>> fetchCats() => _swipeRepo.fetchRandomCats();

  @override
  void likeCat(Cat cat) {
    _likeController.add(cat);
    _favoriteRepo.addCat(cat);
  }

  @override
  void dispose() {
    _likeController.close();
  }
}
