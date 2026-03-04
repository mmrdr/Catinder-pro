import 'package:cat_tinder/domain/models/cat.dart';

abstract interface class ISwipeRepository {
  Future<List<Cat>> fetchRandomCats({int limit});
}
