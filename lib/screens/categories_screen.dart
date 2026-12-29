import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import 'meals_screen.dart';
import './meals_detail_screen.dart';
import '../services/favorites_service.dart';
import 'favorites_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _api = ApiService();
  late Future<List<Category>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _api.getCategories();
  }

  Future<void> _openRandom() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final meal = await _api.getRandomMeal();
      if (!mounted) return;
      Navigator.pop(context); // затвори loading
      if (meal != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MealDetailScreen(mealId: meal.id, preloaded: meal),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Грешка: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории'),
        actions: [
          IconButton(
            tooltip: 'Омилени',
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Рандом рецепт',
            icon: const Icon(Icons.casino),
            onPressed: _openRandom,
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Пребарај категории...',
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Грешка: ${snap.error}'));
                }
                final items = (snap.data ?? [])
                    .where((c) => c.name.toLowerCase().contains(_query))
                    .toList();
                if (items.isEmpty) {
                  return const Center(child: Text('Нема резултати'));
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) => CategoryCard(
                    category: items[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealsScreen(category: items[i].name),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
