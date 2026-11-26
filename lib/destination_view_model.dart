import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db_helper.dart';
import 'Screens/DestinationsScreen.dart';

class DestinationsViewModel extends ChangeNotifier {
  List<Destination> destinations = [];
  Set<String> favoriteNames = {};
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const _favKey = 'favorite_destinations';
  bool isLoading = true;
  String? error = null;

  Future<void> load() async {
    await loadFavorites();
    await loadCachedDestinations();
    await fetchDestinations();
  }

  void toggleFavorite(String name) {
    if (favoriteNames.contains(name)) {
      favoriteNames.remove(name);
    } else {
      favoriteNames.add(name);
    }
    notifyListeners();
    _prefs.setStringList(_favKey, favoriteNames.toList());
  }

  Future<void> loadFavorites() async {
    final favorites = await _prefs.getStringList(_favKey) ?? [];
    favoriteNames = favorites.toSet();
    notifyListeners();
  }

  Future<void> loadCachedDestinations() async {
    final cached = await DBHelper.getCachedDestinations();
    if (destinations.isEmpty && cached.isNotEmpty) {
      destinations = cached;
      notifyListeners();
    }
  }

  Future<void> fetchDestinations() async {
    try {
      final response = await Dio().get(
        'https://countries.dev/countries?fields=name,capital,region,population,alpha2Code',
      );
      final List data = response.data as List;
      final fresh = data
          .map((e) => Destination.fromJson(e as Map<String, dynamic>))
          .toList();
      destinations = fresh;
      isLoading = false;
      error = null;
      notifyListeners();
      await DBHelper.cacheDestinations(fresh);
    } catch (e) {
      isLoading = false;
      error = 'Could not load. Check your connection.';
      notifyListeners();
    }
  }
}
