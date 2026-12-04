import 'breed.dart';

class Cat {
  final String id;
  final String imageUrl;
  final int width;
  final int height;
  final Breed breed;

  const Cat({
    required this.id,
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.breed,
  });

  factory Cat.fromJson(Map<String, dynamic> json) {
    final breeds = json['breeds'];

    if (breeds is! List || breeds.isEmpty) {
      throw const FormatException('Cat does not have breed information');
    }

    final breedJson = breeds.first;

    if (breedJson is! Map) {
      throw const FormatException('Invalid breed information');
    }

    return Cat(
      id: json['id']?.toString() ?? '',
      imageUrl: json['url']?.toString() ?? '',
      width: json['width'] is int ? json['width'] as int : 0,
      height: json['height'] is int ? json['height'] as int : 0,
      breed: Breed.fromJson(Map<String, dynamic>.from(breedJson)),
    );
  }
}
