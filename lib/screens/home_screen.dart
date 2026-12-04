import 'package:flutter/material.dart';
import '../models/cat.dart';
import '../services/cat_api_service.dart';
import '../widgets/cat_actions.dart';
import '../widgets/cat_card.dart';
import 'breeds_screen.dart';
import 'cat_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CatApiService _api = CatApiService();

  Cat? _currentCat;
  int _likes = 0;
  int _selectedTabIndex = 0;

  bool _isLoading = true;
  bool _isActing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFirstCat();
  }

  Future<void> _loadFirstCat() async {
    try {
      final cat = await _api.getRandomCat();

      if (!mounted) return;

      setState(() {
        _currentCat = cat;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _getErrorMessage(error);
      });
    }
  }

  String _getErrorMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Не удалось загрузить котика. Попробуйте ещё раз.';
  }

  Future<void> _nextCat({required bool liked}) async {
    if (_isActing || _isLoading) return;

    setState(() {
      _isActing = true;
      _isLoading = true;
      _errorMessage = null;

      if (liked) {
        _likes++;
      }
    });

    try {
      final cat = await _api.getRandomCat();

      if (!mounted) return;

      setState(() {
        _currentCat = cat;
        _isLoading = false;
        _isActing = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isActing = false;
        _errorMessage = _getErrorMessage(error);
      });
    }
  }

  Future<void> _retry() async {
    if (_isLoading || _isActing) return;

    if (_currentCat == null) {
      await _loadFirstCat();
    } else {
      await _nextCat(liked: false);
    }
  }

  void _openDetails() {
    final cat = _currentCat;

    if (cat == null || _isLoading) return;

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CatDetailsScreen(cat: cat)));
  }

  Widget _buildHomeTab() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          children: [
            const Text(
              'Найди своего любимца',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            Expanded(child: _buildContent()),
            const SizedBox(height: 20),
            CatActions(
              disabled: _isLoading || _currentCat == null,
              onLike: () => _nextCat(liked: true),
              onDislike: () => _nextCat(liked: false),
            ),
            const SizedBox(height: 12),
            Text(
              '← Пропустить       Нравится →',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_currentCat == null && _isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF647C)),
      );
    }

    if (_currentCat == null && _errorMessage != null) {
      return _buildError();
    }

    if (_currentCat == null) {
      return _buildError();
    }

    return Stack(
      children: [
        Positioned.fill(
          child: CatCard(
            cat: _currentCat!,
            onTap: _openDetails,
            onSwipe: (liked) => _nextCat(liked: liked),
          ),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          ),
        if (_errorMessage != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: _buildRetryBanner(),
          ),
      ],
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off, size: 65, color: Color(0xFFFF647C)),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Что-то пошло не так.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Semantics(
            identifier: 'retry_button',
            child: ElevatedButton(
              onPressed: _retry,
              child: const Text('Повторить'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetryBanner() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            Semantics(
              identifier: 'retry_button',
              child: TextButton(
                onPressed: _retry,
                child: const Text('Повторить'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF8F5),
        title: const Text(
          'Kototinder',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 25,
            color: Color(0xFFFF647C),
          ),
        ),
        centerTitle: true,
        actions: [
          if (_selectedTabIndex == 0)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Semantics(
                identifier: 'like_counter',
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: Color(0xFFFF647C)),
                    const SizedBox(width: 6),
                    Text(
                      '$_likes',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTabIndex,
        children: [_buildHomeTab(), const BreedsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Котики',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Породы',
          ),
        ],
      ),
    );
  }
}
