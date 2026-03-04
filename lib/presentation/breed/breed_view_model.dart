import 'dart:async';
import 'package:cat_tinder/domain/models/breed.dart';
import 'package:cat_tinder/domain/services/breed_service.dart';
import 'package:flutter/material.dart';

class BreedViewModel extends ChangeNotifier {
  final IBreedService _service;

  List<Breed> _items = [];
  bool _isLoading = false;

  final _errorController = StreamController<String>.broadcast();
  Stream<String> get errorStream => _errorController.stream;

  List<Breed> get items => _items;
  bool get isLoading => _isLoading;

  bool isSearching = false;
  Timer? _debounce;

  BreedViewModel({required IBreedService service}) : _service = service;

  Future<void> loadFirstPage() async {
    _isLoading = true;
    notifyListeners();

    try {
      _service.resetPagination();
      final newItems = await _service.fetchNextBatch();
      _items = newItems;
    } catch (e) {
      _errorController.add(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadNextPage() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      final newItems = await _service.fetchNextBatch();
      _items.addAll(newItems);
    } catch (e) {
      _errorController.add(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      isSearching = false;
      await loadFirstPage();
      return;
    }

    isSearching = true;
    _isLoading = true;
    notifyListeners();

    try {
      final results = await _service.searchBreeds(query);
      _items = results;
    } catch (e) {
      _errorController.add(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _errorController.close();
    _debounce?.cancel();
    super.dispose();
  }
}
