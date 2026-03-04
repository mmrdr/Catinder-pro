import 'package:flutter/foundation.dart';
import 'package:cat_tinder/data/api/api_client.dart';
import 'package:cat_tinder/data/api/endpoints.dart';
import 'package:cat_tinder/domain/models/cat.dart';
import 'package:cat_tinder/domain/repositories/i_swipe_repository.dart';

class SwipeRepository implements ISwipeRepository {
  final ApiClient _client;

  SwipeRepository({required ApiClient client}) : _client = client;

  @override
  Future<List<Cat>> fetchRandomCats({int limit = 10}) async {
    final response = await _client.get(
      Endpoint.images,
      queryParameters: {
        'limit': limit,
        'size': 'med',
        'has_breeds': true,
        'order': 'RANDOM',
      },
    );
    return compute(_parseCats, response.data);
  }
}

List<Cat> _parseCats(dynamic data) {
  return (data as List)
      .map((json) => Cat.fromJson(json as Map<String, dynamic>))
      .toList();
}
