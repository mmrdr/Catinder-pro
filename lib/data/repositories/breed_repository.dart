import 'package:flutter/foundation.dart';
import 'package:cat_tinder/data/api/api_client.dart';
import 'package:cat_tinder/data/api/endpoints.dart';
import 'package:cat_tinder/domain/models/breed.dart';
import 'package:cat_tinder/domain/repositories/i_breed_repository.dart';

class BreedRepository implements IBreedRepository {
  final ApiClient _client;

  BreedRepository({required ApiClient client}) : _client = client;

  @override
  Future<List<Breed>> fetchBreeds({required int page, int limit = 15}) async {
    final response = await _client.get(
      Endpoint.breeds,
      queryParameters: {'limit': limit, 'page': page},
    );
    return compute(_parseBreeds, response.data);
  }

  @override
  Future<List<Breed>> searchBreeds(String query) async {
    final response = await _client.get(
      Endpoint.breedSearch,
      queryParameters: {'q': query},
    );
    return compute(_parseBreeds, response.data);
  }
}

List<Breed> _parseBreeds(dynamic data) {
  return (data as List)
      .map((json) => Breed.fromJson(json as Map<String, dynamic>))
      .toList();
}
