class Breed {
  final String id;
  final String name;
  final String description;
  final String temperament;
  final String origin;
  final String lifeSpan;
  final String weight;
  final int? adaptability;
  final int? affectionLevel;
  final int? energyLevel;
  final int? childFriendly;
  final String? imageUrl;

  const Breed({
    required this.id,
    required this.name,
    required this.description,
    required this.temperament,
    required this.origin,
    required this.lifeSpan,
    required this.weight,
    this.adaptability,
    this.affectionLevel,
    this.energyLevel,
    this.childFriendly,
    this.imageUrl,
  });

  factory Breed.fromJson(Map<String, dynamic> json) {
    final weightData = json['weight'];

    final imageUrl = json['image'] is Map
        ? json['image']['url']?.toString()
        : null;

    return Breed(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown breed',
      description: json['description']?.toString() ?? '',
      temperament: json['temperament']?.toString() ?? '',
      origin: json['origin']?.toString() ?? 'Unknown',
      lifeSpan: json['life_span']?.toString() ?? '',
      weight: weightData is Map ? weightData['metric']?.toString() ?? '' : '',
      adaptability: _toInt(json['adaptability']),
      affectionLevel: _toInt(json['affection_level']),
      energyLevel: _toInt(json['energy_level']),
      childFriendly: _toInt(json['child_friendly']),
      imageUrl: imageUrl,
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }
}
