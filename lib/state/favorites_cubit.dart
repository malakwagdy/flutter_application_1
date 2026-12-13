import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit() : super(<String>{}); // starts empty
  static const _favKey = 'favorite_destinations'; // your key
  SharedPreferencesWithCache? _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_favKey},
      ),
    );
    emit((_prefs!.getStringList(_favKey) ?? []).toSet());
  }

  void toggle(String name) {
    final next = Set<String>.from(state);
    if (next.contains(name)) {
      next.remove(name);
    } else {
      next.add(name);
    }
    emit(next);
    _prefs?.setStringList(_favKey, next.toList());
  }
}
