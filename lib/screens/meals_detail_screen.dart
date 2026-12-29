import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import '../services/api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final MealDetail? preloaded; // користи се за рандом рецепт

  const MealDetailScreen({super.key, required this.mealId, this.preloaded});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<MealDetail?> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.preloaded != null
        ? Future.value(widget.preloaded)
        : ApiService().getMealDetail(widget.mealId);
  }

  Future<void> _openYoutube(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не може да се отвори линкот')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Рецепт')),
      body: FutureBuilder<MealDetail?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Грешка: ${snap.error}'));
          }
          final meal = snap.data;
          if (meal == null) {
            return const Center(child: Text('Рецептот не е пронајден'));
          }
          final textTheme = Theme.of(context).textTheme;

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
  meal.thumb,
  width: double.infinity,
  height: 260,
  fit: BoxFit.cover,
  loadingBuilder: (context, child, progress) {
    if (progress == null) return child;

    return const SizedBox(
      height: 260,
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  },
  errorBuilder: (context, error, stackTrace) {
    return const SizedBox(
      height: 260,
      child: Center(
        child: Icon(Icons.restaurant, size: 60),
      ),
    );
  },
),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(meal.name, style: textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        '${meal.category} • ${meal.area}',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      Text('Состојки', style: textTheme.titleLarge),
                      const SizedBox(height: 8),
                      ...meal.ingredients.map(
                        (i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• '),
                              Expanded(child: Text(i)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Инструкции', style: textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(meal.instructions),
                      if (meal.youtube != null) ...[
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => _openYoutube(meal.youtube!),
                          icon: const Icon(Icons.play_circle),
                          label: const Text('Гледај на YouTube'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
