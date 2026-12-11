import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Meal> favoriteMeals = [];

  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final favoriteIds = await FavoritesStorage.loadFavorites();

      List<Meal> loadedMeals = [];

      for (String id in favoriteIds) {
        try {
          final meal = await MealApi.getMealDetails(id);
          loadedMeals.add(meal);
        } catch (e) {
          // Skip a meal if it cannot be loaded.
        }
      }

      if (!mounted) return;

      setState(() {
        favoriteMeals = loadedMeals;
        isLoading = false;
        errorMessage = '';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load favorites.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        centerTitle: true,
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
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                          });
                          loadFavorites();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )

              : favoriteMeals.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 65,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text('No favorite recipes yet!'),
                          Text('Add recipes using the heart button.'),
                        ],
                      ),
                    )

                  : RefreshIndicator(
                      onRefresh: loadFavorites,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: favoriteMeals.length,

                        itemBuilder: (context, index) {
                          final meal = favoriteMeals[index];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(8),

                              leading: Image.network(
                                meal.image,
                                width: 75,
                                height: 75,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.restaurant,
                                    size: 40,
                                  );
                                },
                              ),

                              title: Text(
                                meal.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              trailing: const Icon(
                                Icons.favorite,
                                color: Colors.red,
                              ),

                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        MealDetailScreen(
                                      mealId: meal.id,
                                    ),
                                  ),
                                );

                                loadFavorites();
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
