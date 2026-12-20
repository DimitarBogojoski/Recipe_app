import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/api_service.dart';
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
  late Future<List<Meal>> _future;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _future = _api.getMealsByCategory(widget.category);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final q = value.trim();
      setState(() {
        _future = q.isEmpty
            ? _api.getMealsByCategory(widget.category)
            : _api.searchMealsInCategory(q, widget.category);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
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
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 0.80,
                  ),
                  itemCount: meals.length,
                  itemBuilder: (_, i) => MealCard(
                    meal: meals[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealDetailScreen(mealId: meals[i].id),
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
