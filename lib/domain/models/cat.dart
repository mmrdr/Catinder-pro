import 'breed.dart';

class Cat {
  final String id;
  final String imageUrl;
  final int width;
  final int height;
  final List<Breed> breeds;

  String get breedName => breeds.isNotEmpty ? breeds.first.name : 'Just a Cat';

  String? get temperament =>
      breeds.isNotEmpty ? breeds.first.temperament : null;

  Cat({
    required this.id,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.breeds = const [],
  });

  factory Cat.fromJson(Map<String, dynamic> json) {
    final breedsList = <Breed>[];
    if (json['breeds'] != null) {
      for (final breed in json['breeds'] as List) {
        breedsList.add(Breed.fromJson(breed as Map<String, dynamic>));
      }
    }

    return Cat(
      id: json['id'] as String,
      imageUrl: json['url'] as String,
      width: json['width'] as int? ?? 0,
      height: json['height'] as int? ?? 0,
      breeds: breedsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': imageUrl,
      'width': width,
      'height': height,
      'breeds': breeds.map((breed) => breed.toJson()).toList(),
    };
  }

  @override
  String toString() => 'Cat(id: $id, breed: $breedName)';
}
