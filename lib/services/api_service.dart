import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String _base = 'https://www.themealdb.com/api/json/v1/1';

Future<Map<String, dynamic>> _get(String path) async {
  final res = await http
      .get(Uri.parse('$_base/$path'))
      .timeout(const Duration(seconds: 15));

  if (res.statusCode != 200) {
    throw Exception(
      'Грешка при вчитување (${res.statusCode})',
    );
  }

  return json.decode(res.body) as Map<String, dynamic>;
}

  Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');
    final list = (data['categories'] as List?) ?? [];
    return list.map((e) => Category.fromJson(e)).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get('filter.php?c=${Uri.encodeComponent(category)}');
    final list = (data['meals'] as List?) ?? [];
    return list.map((e) => Meal.fromJson(e)).toList();
  }

  /// Пребарува јадења по име, а потоа ги филтрира само од избраната категорија.
  Future<List<Meal>> searchMealsInCategory(
    String query,
    String category,
  ) async {
    final data = await _get('search.php?s=${Uri.encodeComponent(query)}');
    final list = (data['meals'] as List?) ?? [];
    return list
        .where((e) => e['strCategory'] == category)
        .map((e) => Meal.fromJson(e))
        .toList();
  }

  Future<MealDetail?> getMealDetail(String id) async {
    final data = await _get('lookup.php?i=$id');
    final list = (data['meals'] as List?) ?? [];
    return list.isEmpty ? null : MealDetail.fromJson(list.first);
  }

  Future<MealDetail?> getRandomMeal() async {
    final data = await _get('random.php');
    final list = (data['meals'] as List?) ?? [];
    return list.isEmpty ? null : MealDetail.fromJson(list.first);
  }
}
