import 'package:flutter/material.dart';

import 'workout_database.dart';

class FoodSearchPage extends StatefulWidget {
  const FoodSearchPage({super.key});

  @override
  State<FoodSearchPage> createState() => _FoodSearchPageState();
}

class _FoodSearchPageState extends State<FoodSearchPage> {
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _foods = [];

  bool _isLoading = false;
  String? _errorMessage;
  int _searchRequestId = 0;

  Future<void> _searchFoods(String keyword) async {
    final requestId = ++_searchRequestId;

    if (keyword.trim().isEmpty) {
      setState(() {
        _foods = [];
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await WorkoutDatabase.searchFoods(keyword);

      if (!mounted || requestId != _searchRequestId) {
        return;
      }

      setState(() {
        _foods = results;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _searchRequestId) {
        return;
      }

      setState(() {
        _foods = [];
        _isLoading = false;
        _errorMessage = '식품 검색 중 오류가 발생했습니다.';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('식품 검색')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: _searchFoods,
              decoration: const InputDecoration(
                hintText: '식품 이름을 입력하세요',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildSearchResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!));
    }

    if (_searchController.text.trim().isEmpty) {
      return const Center(child: Text('식품 이름을 입력해 주세요.'));
    }

    if (_foods.isEmpty) {
      return const Center(child: Text('검색 결과가 없습니다.'));
    }

    return ListView.builder(
      itemCount: _foods.length,
      itemBuilder: (context, index) {
        final food = _foods[index];

        return Card(
          child: ListTile(
            title: Text(food['name'] as String),
            subtitle: Text(
              '100g당 '
              '${food['calories_per_100g']} kcal'
              ' · 단백질 '
              '${food['protein_per_100g']}g',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context, food);
            },
          ),
        );
      },
    );
  }
}
