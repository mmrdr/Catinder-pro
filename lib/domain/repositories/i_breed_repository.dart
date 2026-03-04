import 'package:cat_tinder/domain/models/breed.dart';

abstract interface class IBreedRepository {
  Future<List<Breed>> fetchBreeds({required int page, int limit});
  Future<List<Breed>> searchBreeds(String query);
}
