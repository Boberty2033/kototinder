import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/breed.dart';

class BreedDetailsScreen extends StatelessWidget {
  final Breed breed;

  const BreedDetailsScreen({super.key, required this.breed});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        title: Text(breed.name),
        backgroundColor: const Color(0xFFFFF8F5),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (breed.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: CachedNetworkImage(
                  imageUrl: breed.imageUrl!,
                  width: double.infinity,
                  height: 240,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const SizedBox(
                    height: 240,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => const SizedBox(
                    height: 160,
                    child: Icon(Icons.pets, size: 70),
                  ),
                ),
              )
            else
              const Center(
                child: Icon(Icons.pets, size: 90, color: Color(0xFFFF647C)),
              ),
            const SizedBox(height: 20),
            Text(
              breed.name,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Text(
              breed.description.isEmpty
                  ? 'Описание пока недоступно.'
                  : breed.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 28),
            const Text(
              'Характеристики',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            _infoRow('Происхождение', breed.origin),
            _infoRow('Продолжительность жизни', breed.lifeSpan),
            _infoRow('Вес', '${breed.weight} кг'),
            _infoRow('Темперамент', breed.temperament),
            _ratingRow('Адаптивность', breed.adaptability),
            _ratingRow('Привязанность', breed.affectionLevel),
            _ratingRow('Энергичность', breed.energyLevel),
            _ratingRow('Дружелюбие к детям', breed.childFriendly),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value.isEmpty ? 'Нет данных' : value),
        ],
      ),
    );
  }

  Widget _ratingRow(String title, int? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text(
            value == null ? '—' : '$value / 5',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
