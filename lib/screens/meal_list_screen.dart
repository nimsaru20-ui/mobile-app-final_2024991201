import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import 'meal_detail_screen.dart';
import '../widgets/meal_card.dart';

class MealListScreen extends StatefulWidget {
  final String categoryName;

  const MealListScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  List<Meal> meals = [];

  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  // Load meals belonging to the selected category
  Future<void> loadMeals() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final result =
          await MealApi.getMealsByCategory(widget.categoryName);

      if (!mounted) return;

      setState(() {
        meals = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            'Failed to load meals. Please try again.';
      });
    }
  }

  // Refresh the meal list
  Future<void> refreshMeals() async {
    try {
      final result =
          await MealApi.getMealsByCategory(widget.categoryName);

      if (!mounted) return;

      setState(() {
        meals = result;
      });
    } catch (e) {
      // Keep the existing meals if refreshing fails.
    }
  }

  // Open the selected meal's detail screen
  void openMealDetails(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealDetailScreen(
          mealId: meal.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )

          : errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(errorMessage),
                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: loadMeals,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )

            : meals.isEmpty
    ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.restaurant_menu,
              size: 60,
              color: Colors.grey,
            ),
            const SizedBox(height: 15),
            const Text(
              'No meals found in this category.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: loadMeals,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      )

                  : RefreshIndicator(
                      color: const Color(0xFFF28C78),
                      onRefresh: refreshMeals,

                      child: ListView.builder(
                        physics:
                            const AlwaysScrollableScrollPhysics(),

                        padding: const EdgeInsets.all(12),
                        itemCount: meals.length,

                        itemBuilder: (context, index) {
                          final meal = meals[index];

                          return MealCard(
                            meal: meal,
                            onTap: () {
                              openMealDetails(meal);
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}
