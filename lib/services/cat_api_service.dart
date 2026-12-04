import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/breed.dart';
import '../models/cat.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class CatApiService {
  static const String _apiKey = String.fromEnvironment('CAT_API_KEY');

  static const String _baseUrl = String.fromEnvironment(
    'CAT_API_BASE_URL',
    defaultValue: 'https://api.thecatapi.com/v1',
  );

  final http.Client _client;

  CatApiService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> get _headers {
    if (_apiKey.isEmpty) {
      throw const ApiException('API-ключ не настроен. Проверьте конфигурацию.');
    }

    return {'x-api-key': _apiKey, 'Content-Type': 'application/json'};
  }

  Future<dynamic> _get(String path) async {
    try {
      final uri = Uri.parse(
        '${_baseUrl.replaceFirst(RegExp(r'/$'), '')}/$path',
      );

      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw const ApiException('Ошибка доступа к API. Проверьте ключ.');
        }

        throw ApiException(
          'Сервер временно недоступен (${response.statusCode}).',
        );
      }

      return jsonDecode(response.body);
    } on TimeoutException {
      throw const ApiException(
        'Сервер слишком долго отвечает. Попробуйте ещё раз.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Не удалось подключиться к серверу. Проверьте интернет.',
      );
    } on FormatException {
      throw const ApiException('Сервер вернул некорректные данные.');
    }
  }

  Future<Cat> getRandomCat() async {
    final data = await _get('images/search?has_breeds=1&limit=1');

    if (data is! List || data.isEmpty) {
      throw const ApiException('Не удалось найти котика. Попробуйте ещё раз.');
    }

    final first = data.first;

    if (first is! Map) {
      throw const ApiException('Получены некорректные данные о коте.');
    }

    try {
      final cat = Cat.fromJson(Map<String, dynamic>.from(first));

      if (cat.imageUrl.isEmpty || cat.breed.name.isEmpty) {
        throw const FormatException();
      }

      return cat;
    } on FormatException {
      throw const ApiException('Не удалось получить информацию о породе.');
    }
  }

  Future<List<Breed>> getBreeds() async {
    final data = await _get('breeds');

    if (data is! List) {
      throw const ApiException('Не удалось загрузить список пород.');
    }

    try {
      return data
          .whereType<Map>()
          .map((item) => Breed.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on FormatException {
      throw const ApiException('Ошибка обработки списка пород.');
    }
  }

  void dispose() {
    _client.close();
  }
}
