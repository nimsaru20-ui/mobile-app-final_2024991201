import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController =
      TextEditingController();

  List<Meal> meals = [];
  bool isLoading = false;
  bool hasSearched = false;
  String errorMessage = '';

  Future<void> searchMeals() async {
    final searchText = searchController.text.trim();

    if (searchText.isEmpty) return;

    setState(() {
      isLoading = true;
      hasSearched = true;
      errorMessage = '';
      meals = [];
    });

    try {
      // Search recipes directly using TheMealDB API
      final result = await MealApi.searchMeals(searchText);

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
            'Something went wrong. Please try again.';
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Recipes'),
        centerTitle: true,
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search for a recipe...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
    ? IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          searchController.clear();
          setState(() {
            meals = [];
            hasSearched = false;
            errorMessage = '';
          });
        },
      )
    : IconButton(
        icon: const Icon(Icons.arrow_forward),
        onPressed: searchMeals,
      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
		onChanged: (_) => setState(() {}),
              onSubmitted: (_) => searchMeals(),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )

                : errorMessage.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Text(
                              errorMessage,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 15),
                            ElevatedButton(
                              onPressed: searchMeals,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )

                    : !hasSearched
                        ? const Center(
                            child: Text(
                              'Search for your favorite recipes!',
                            ),
                          )

                        : meals.isEmpty
                            ? const Center(
                                child: Text(
                                  'No recipes found.',
                                ),
                              )

                            : ListView.builder(
                                itemCount: meals.length,
                                itemBuilder: (context, index) {
                                  final meal = meals[index];

                                  return Card(
                                    margin:
                                        const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 6,
                                    ),
                                    child: ListTile(
                                      leading: Image.network(
                                        meal.image,
                                        width: 65,
                                        height: 65,
                                        fit: BoxFit.cover,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return const Icon(
                                            Icons.restaurant,
                                            size: 40,
                                          );
                                        },
                                      ),

                                      title: Text(meal.name),

                                      trailing: const Icon(
                                        Icons.arrow_forward_ios,
                                        size: 16,
                                      ),

                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                MealDetailScreen(
                                              mealId: meal.id,
                                            ),
                                          ),
                                        );
                                      },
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
