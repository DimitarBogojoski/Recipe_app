import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import './meals_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesService();

    return Scaffold(
      appBar: AppBar(title: const Text('Омилени рецепти')),
      body: StreamBuilder<List<Meal>>(
        stream: favorites.mealsStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Грешка: ${snap.error}'));
          }
          final meals = snap.data ?? [];
          if (meals.isEmpty) {
            return const Center(child: Text('Сè уште немаш омилени рецепти'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 0.80,
            ),
            itemCount: meals.length,
            itemBuilder: (_, i) {
              final meal = meals[i];
              return MealCard(
                meal: meal,
                isFavorite: true,
                onFavoriteTap: () => favorites.toggle(meal, isFavorite: true),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MealDetailScreen(mealId: meal.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
