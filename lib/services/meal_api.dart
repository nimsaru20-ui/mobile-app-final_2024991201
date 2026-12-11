import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // 1. Get all food categories
  static Future<List<Category>> getCategories() async {
    final url = Uri.parse('$baseUrl/categories.php');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List categories = data['categories'];


      

      return categories
          .map((item) => Category.fromJson(item))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  // 2. Get meals by category
  static Future<List<Meal>> getMealsByCategory(
      String category) async {
    final url = Uri.parse(
      '$baseUrl/filter.php?c=${Uri.encodeComponent(category)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List meals = data['meals'] ?? [];

      return meals.map((item) {
        return Meal.fromJson(item);
      }).toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  // 3. Get complete meal details
  static Future<Meal> getMealDetails(String id) async {
    final url = Uri.parse('$baseUrl/lookup.php?i=$id');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List meals = data['meals'] ?? [];

      if (meals.isEmpty) {
        throw Exception('Meal not found');
      }

      return Meal.fromJson(meals[0]);
    } else {
      throw Exception('Failed to load meal details');
    }
  }

  // 4. Search meals by name
  static Future<List<Meal>> searchMeals(String name) async {
    final url = Uri.parse(
      '$baseUrl/search.php?s=${Uri.encodeComponent(name)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List meals = data['meals'] ?? [];

      return meals.map((item) {
        return Meal.fromJson(item);
      }).toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }
}
