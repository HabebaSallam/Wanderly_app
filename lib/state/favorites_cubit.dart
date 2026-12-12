import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit() : super(<String>{});

  static const _favKey = 'favorite_destinations';

  SharedPreferencesWithCache? _prefs;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {_favKey},
        ),
      );

      final saved = _prefs!.getStringList(_favKey) ?? [];

      if (!isClosed) emit(saved.toSet());
    } catch (e) {
      debugPrint('Favorites loading error: $e');
    }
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
