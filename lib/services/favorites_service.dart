import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String key = "favorite_songs";

  Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList(key) ?? [];
  }

  Future<void> toggleFavorite(String path) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = prefs.getStringList(key) ?? [];

    if (favorites.contains(path)) {
      favorites.remove(path);
    } else {
      favorites.add(path);
    }

    await prefs.setStringList(key, favorites);
  }

  Future<bool> isFavorite(String path) async {
    final favorites = await getFavorites();

    return favorites.contains(path);
  }
}