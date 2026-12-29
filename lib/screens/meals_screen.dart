import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';
import './meals_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _api = ApiService();
  final _favorites = FavoritesService();

  late Future<List<Meal>> _future;
  Timer? _debounce;

  late final Stream<Set<String>> _favoritesStream;

  @override
  void initState() {
    super.initState();
  _future = _api.getMealsByCategory(widget.category);
  _favoritesStream = _favorites.idsStream();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      final query = value.trim();

      setState(() {
        _future = query.isEmpty
            ? _api.getMealsByCategory(widget.category)
            : _api.searchMealsInCategory(query, widget.category);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: Column(
        children: [
          SearchField(hint: 'Пребарај јадења...', onChanged: _onSearch),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snap.hasError) {
                  return Center(child: Text('Грешка: ${snap.error}'));
                }

                final meals = snap.data ?? [];

                if (meals.isEmpty) {
                  return const Center(child: Text('Нема резултати'));
                }

                return StreamBuilder<Set<String>>(
                  stream: _favoritesStream,
                  builder: (context, favSnap) {
                    if (favSnap.hasError) {
                      return const Center(
                        child: Text('Грешка при вчитување на омилени јадења'),
                      );
                    }

                    final favIds = favSnap.data ?? <String>{};

                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: screenWidth > 900 ? 4 : 2,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                        childAspectRatio: 0.80,
                      ),
                      itemCount: meals.length,
                      itemBuilder: (_, i) {
                        final meal = meals[i];
                        final isFav = favIds.contains(meal.id);

                        return MealCard(
                          meal: meal,
                          isFavorite: isFav,
                          onFavoriteTap: () {
                            _favorites.toggle(meal, isFavorite: isFav);
                          },
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    MealDetailScreen(mealId: meal.id),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
