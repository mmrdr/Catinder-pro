class Breed {
  final String id;
  final String name;
  final String description;
  final String temperament;
  final String origin;
  final String lifeSpan;
  final bool isRare;
  final String? imageURL;
  final int intelligence;
  final int energyLevel;
  final int childFriendly;
  final int dogFriendly;

  Breed({
    required this.id,
    required this.name,
    required this.description,
    required this.temperament,
    required this.origin,
    required this.lifeSpan,
    this.isRare = false,
    required this.imageURL,
    this.intelligence = 0,
    this.energyLevel = 0,
    this.childFriendly = 0,
    this.dogFriendly = 0,
  });

  factory Breed.fromJson(Map<String, dynamic> json) {
    return Breed(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Breed',
      description:
          json['description'] as String? ?? 'No description available.',
      temperament: json['temperament'] as String? ?? 'Unknown',
      origin: json['origin'] as String? ?? 'Unknown',
      lifeSpan: json['life_span'] as String? ?? 'Unknown',
      isRare: (json['rare'] == 1),
      imageURL: json['image'] != null ? json['image']['url'] : null,
      intelligence: json['intelligence'] as int? ?? 0,
      energyLevel: json['energy_level'] as int? ?? 0,
      childFriendly: json['child_friendly'] as int? ?? 0,
      dogFriendly: json['dog_friendly'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'temperament': temperament,
      'origin': origin,
      'life_span': lifeSpan,
      'rare': isRare ? 1 : 0,
      'image': imageURL != null ? {'url': imageURL} : null,
      'intelligence': intelligence,
      'energy_level': energyLevel,
      'child_friendly': childFriendly,
      'dog_friendly': dogFriendly,
    };
  }

  @override
  String toString() => 'Breed(name: $name)';
}
