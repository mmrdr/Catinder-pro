import 'dart:async';
import 'package:cat_tinder/domain/models/cat.dart';
import 'package:cat_tinder/domain/services/swipe_service.dart';
import 'package:flutter/material.dart';

class SwipeViewModel extends ChangeNotifier {
  final ISwipeService _service;
  List<Cat> cache = [];
  final Set<String> _shownBreedIds = {};
  bool isLoading = false;
  bool isError = false;
  bool _isLoadingMore = false;

  final _errorController = StreamController<String>.broadcast();
  Stream<String> get errorStream => _errorController.stream;

  SwipeViewModel({required ISwipeService service}) : _service = service {
    _loadInitialCats();
  }

  void onSwipe(int index, {required bool isLike}) {
    if (index < cache.length) {
      final swipedCat = cache[index];
      if (isLike) {
        _service.likeCat(swipedCat);
      }
    }

    final rem = cache.length - (index + 1);
    if (rem <= 4) {
      _loadMoreCats();
    }
  }

  void retry() {
    _loadInitialCats();
  }

  List<Cat> _filterUnique(List<Cat> rawCats) {
    final List<Cat> unique = [];
    for (var cat in rawCats) {
      if (cat.breeds.isEmpty) continue;

      final breedId = cat.breeds.first.id;
      if (!_shownBreedIds.contains(breedId)) {
        _shownBreedIds.add(breedId);
        unique.add(cat);
      }
    }

    if (unique.isEmpty && rawCats.isNotEmpty) {
      _shownBreedIds.clear();
      return rawCats;
    }

    return unique;
  }

  Future<void> _loadInitialCats() async {
    isLoading = true;
    isError = false;
    notifyListeners();
    try {
      final cats = await _service.fetchCats();
      cache = _filterUnique(cats);
    } catch (error) {
      isError = true;
      _errorController.add(error.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadMoreCats() async {
    if (_isLoadingMore) return;
    _isLoadingMore = true;
    try {
      final moreCats = await _service.fetchCats();
      final uniqueCats = _filterUnique(moreCats);
      cache.addAll(uniqueCats);
      notifyListeners();
    } catch (error) {
      isError = true;
      _errorController.add(error.toString());
    } finally {
      _isLoadingMore = false;
    }
  }

  @override
  void dispose() {
    _errorController.close();
    super.dispose();
  }
}
