import 'package:cat_tinder/domain/models/breed.dart';
import 'package:cat_tinder/domain/repositories/i_breed_repository.dart';

abstract interface class IBreedService {
  Future<List<Breed>> fetchNextBatch();
  Future<List<Breed>> searchBreeds(String query);
  void resetPagination();
}

class BreedService implements IBreedService {
  final IBreedRepository _repo;
  int _currentPage = 0;
  final int _limit = 20;
  bool _canLoadMore = true;

  BreedService({required IBreedRepository repo}) : _repo = repo;

  @override
  void resetPagination() {
    _currentPage = 0;
    _canLoadMore = true;
  }

  @override
  Future<List<Breed>> fetchNextBatch() async {
    if (!_canLoadMore) return [];

    final newItems = await _repo.fetchBreeds(
      page: _currentPage,
      limit: _limit,
    );

    if (newItems.length < _limit) {
      _canLoadMore = false;
    } else {
      _currentPage++;
    }

    return newItems;
  }

  @override
  Future<List<Breed>> searchBreeds(String query) async {
    return _repo.searchBreeds(query);
  }
}
