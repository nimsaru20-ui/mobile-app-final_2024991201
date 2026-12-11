import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {

  // Save favorite meal IDs
  static Future<void> saveFavorites(
      Set<String> favoriteIds) async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'favorite_meals',
      favoriteIds.toList()..sort(),
    );
  }

  // Load saved favorite meal IDs
  static Future<Set<String>> loadFavorites() async {

    final prefs = await SharedPreferences.getInstance();

    final List<String> favorites =
        prefs.getStringList('favorite_meals') ?? [];

    return favorites.toSet();
  }
}
