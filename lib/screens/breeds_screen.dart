import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/breed.dart';
import '../services/cat_api_service.dart';
import 'breed_details_screen.dart';

class BreedsScreen extends StatefulWidget {
  const BreedsScreen({super.key});

  @override
  State<BreedsScreen> createState() => _BreedsScreenState();
}

class _BreedsScreenState extends State<BreedsScreen> {
  final CatApiService _api = CatApiService();

  List<Breed> _breeds = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBreeds();
  }

  Future<void> _loadBreeds() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final breeds = await _api.getBreeds();

      if (!mounted) return;

      setState(() {
        _breeds = breeds;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = error is ApiException
            ? error.message
            : 'Не удалось загрузить породы.';
      });
    }
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildContent();
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF647C)),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 60, color: Color(0xFFFF647C)),
              const SizedBox(height: 16),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Semantics(
                identifier: 'retry_button',
                child: ElevatedButton(
                  onPressed: _loadBreeds,
                  child: const Text('Повторить'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_breeds.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Список пород пуст.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadBreeds,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _breeds.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final breed = _breeds[index];

        return Card(
          color: Colors.white,
          elevation: 1,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 8,
            ),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 60,
                height: 60,
                child: breed.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: breed.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.pets, color: Color(0xFFFF647C)),
                      )
                    : const Icon(Icons.pets, color: Color(0xFFFF647C)),
              ),
            ),
            title: Text(
              breed.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              breed.origin.isEmpty ? 'Происхождение неизвестно' : breed.origin,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BreedDetailsScreen(breed: breed),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
